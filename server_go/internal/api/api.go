// Package api 提供 HTTP 接口：资源分发（兼容现有 App manifest 协议）+ 账号 + 同步。
package api

import (
	"bytes"
	"context"
	"encoding/base64"
	"encoding/json"
	"errors"
	"io"
	"log/slog"
	"net"
	"net/http"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"sync"
	"time"

	"nce/server/internal/store"
)

const (
	ServiceName    = "nce-server"
	ServiceVersion = "1.0.0"
	maxPushChanges = 500
	maxBodyBytes   = 16 << 20 // 16MB 请求体上限
	maxAvatarBytes = 512 << 10 // 头像解码后上限 512KB
	maxAvatarB64   = 700 << 10 // base64 字符串长度上限（提前拒绝超大请求）
)

var errAvatarFormat = errors.New("头像格式不正确，仅支持 JPEG/PNG/WebP/GIF 的 data URL")
var errAvatarTooLarge = errors.New("头像图片不能超过 512KB")

var safeNameRe = regexp.MustCompile(`^[A-Za-z0-9_.-]+$`)

// Config 服务配置。
type Config struct {
	Store   *store.Store
	DistDir string
	Logger  *slog.Logger
}

type server struct {
	store *store.Store
	dist  string
	log   *slog.Logger
	lim   *loginLimiter
}

// NewHandler 组装全部路由（含 CORS 包装）。
func NewHandler(cfg Config) http.Handler {
	if cfg.Logger == nil {
		cfg.Logger = slog.New(slog.NewTextHandler(io.Discard, nil))
	}
	s := &server{
		store: cfg.Store,
		dist:  cfg.DistDir,
		log:   cfg.Logger,
		lim:   newLoginLimiter(10, 5*time.Minute),
	}
	mux := http.NewServeMux()
	// 资源分发（兼容 tools/resource_server 的 URL 布局）
	mux.HandleFunc("GET /health", s.handleHealth)
	mux.HandleFunc("GET /{$}", s.handleInfo)
	mux.HandleFunc("GET /manifest.json", s.handleResourceFile("manifest.json"))
	mux.HandleFunc("GET /packs/{name}", s.handleResourceFile("packs"))
	mux.HandleFunc("GET /models/manifest.json", s.handleModelsManifest)
	mux.HandleFunc("GET /models/{name}", s.handleResourceFile("models"))
	// 账号
	mux.HandleFunc("POST /api/v1/auth/register", s.handleRegister)
	mux.HandleFunc("POST /api/v1/auth/login", s.handleLogin)
	mux.HandleFunc("POST /api/v1/auth/logout", s.withAuth(s.handleLogout))
	mux.HandleFunc("GET /api/v1/me", s.withAuth(s.handleMe))
	mux.HandleFunc("PATCH /api/v1/me", s.withAuth(s.handleUpdateProfile))
	mux.HandleFunc("GET /api/v1/me/avatar", s.withAuth(s.handleAvatar))
	mux.HandleFunc("DELETE /api/v1/me", s.withAuth(s.handleDeleteMe))
	// 同步
	mux.HandleFunc("POST /api/v1/sync/push", s.withAuth(s.handlePush))
	mux.HandleFunc("GET /api/v1/sync/pull", s.withAuth(s.handlePull))
	return withCORS(mux)
}

func withCORS(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		h := w.Header()
		h.Set("Access-Control-Allow-Origin", "*")
		h.Set("Access-Control-Allow-Headers", "Authorization, Content-Type")
		h.Set("Access-Control-Allow-Methods", "GET, HEAD, POST, PATCH, PUT, DELETE, OPTIONS")
		if r.Method == http.MethodOptions {
			w.WriteHeader(http.StatusNoContent)
			return
		}
		next.ServeHTTP(w, r)
	})
}

// ------------------------------- 通用响应 -------------------------------

type errorBody struct {
	Error string `json:"error"`
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(v)
}

func writeError(w http.ResponseWriter, status int, msg string) {
	writeJSON(w, status, errorBody{Error: msg})
}

func decodeJSON(w http.ResponseWriter, r *http.Request, dst any) error {
	r.Body = http.MaxBytesReader(w, r.Body, maxBodyBytes)
	dec := json.NewDecoder(r.Body)
	if err := dec.Decode(dst); err != nil {
		return err
	}
	return nil
}

// ------------------------------- 鉴权 -------------------------------

type ctxKey string

const ctxUserKey ctxKey = "user"

func userFromCtx(r *http.Request) store.User {
	u, _ := r.Context().Value(ctxUserKey).(store.User)
	return u
}

func tokenFromRequest(r *http.Request) string {
	h := r.Header.Get("Authorization")
	if len(h) > 7 && strings.EqualFold(h[:7], "Bearer ") {
		return strings.TrimSpace(h[7:])
	}
	return ""
}

func (s *server) withAuth(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		token := tokenFromRequest(r)
		u, err := s.store.UserByToken(token)
		if err != nil {
			writeError(w, http.StatusUnauthorized, store.ErrInvalidToken.Error())
			return
		}
		ctx := context.WithValue(r.Context(), ctxUserKey, u)
		next(w, r.WithContext(ctx))
	}
}

// ------------------------------- 健康检查 / 首页 -------------------------------

func (s *server) distReady() bool {
	if s.dist == "" {
		return false
	}
	st, err := os.Stat(filepath.Join(s.dist, "manifest.json"))
	return err == nil && !st.IsDir()
}

func (s *server) handleHealth(w http.ResponseWriter, r *http.Request) {
	writeJSON(w, http.StatusOK, map[string]any{
		"status":    "ok",
		"service":   ServiceName,
		"version":   ServiceVersion,
		"distReady": s.distReady(),
		"time":      time.Now().UTC().Format(time.RFC3339),
	})
}

func (s *server) handleInfo(w http.ResponseWriter, r *http.Request) {
	writeJSON(w, http.StatusOK, map[string]any{
		"service": ServiceName,
		"version": ServiceVersion,
		"endpoints": map[string]string{
			"health":         "/health",
			"manifest":       "/manifest.json",
			"packs":          "/packs/{name}",
			"modelsManifest": "/models/manifest.json",
			"models":         "/models/{name}",
			"register":       "POST /api/v1/auth/register",
			"login":          "POST /api/v1/auth/login",
			"logout":         "POST /api/v1/auth/logout",
			"me":             "GET /api/v1/me",
			"profileUpdate":  "PATCH /api/v1/me",
			"avatar":         "GET /api/v1/me/avatar?v=<avatarVersion>",
			"syncPush":       "POST /api/v1/sync/push",
			"syncPull":       "GET /api/v1/sync/pull?since=<rev>&limit=<n>",
		},
	})
}

// ------------------------------- 资源分发 -------------------------------

// handleModelManifest 等兼容 path 统一入口：
// handleResourceFile("manifest.json") → 根下单文件；
// handleResourceFile("packs") → {dir}/{name}；
// handleResourceFile("models") → {dir}/{name}。
func (s *server) handleResourceFile(kind string) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if s.dist == "" {
			writeError(w, http.StatusNotFound, "资源目录未配置")
			return
		}
		var rel string
		switch kind {
		case "manifest.json":
			rel = "manifest.json"
		default:
			name := r.PathValue("name")
			if !safeNameRe.MatchString(name) || name == "." || name == ".." || strings.Contains(name, "..") {
				writeError(w, http.StatusNotFound, "资源不存在")
				return
			}
			rel = kind + string(os.PathSeparator) + name
		}
		full := filepath.Join(s.dist, rel)
		if !withinDir(s.dist, full) {
			writeError(w, http.StatusNotFound, "资源不存在")
			return
		}
		f, err := os.Open(full)
		if err != nil {
			writeError(w, http.StatusNotFound, "资源不存在")
			return
		}
		defer f.Close()
		st, err := f.Stat()
		if err != nil || st.IsDir() {
			writeError(w, http.StatusNotFound, "资源不存在")
			return
		}
		if strings.HasSuffix(rel, ".json") {
			w.Header().Set("Content-Type", "application/json; charset=utf-8")
		} else if strings.HasSuffix(rel, ".zip") {
			w.Header().Set("Content-Type", "application/zip")
		}
		w.Header().Set("Cache-Control", "no-store")
		// ServeContent 原生支持 Range / 206 / HEAD / If-* 条件请求；非法 Range 返回 416。
		http.ServeContent(w, r, st.Name(), st.ModTime(), f)
	}
}

func (s *server) handleModelsManifest(w http.ResponseWriter, r *http.Request) {
	full := filepath.Join(s.dist, "models", "manifest.json")
	if s.dist == "" {
		writeJSON(w, http.StatusOK, map[string]any{"models": []any{}})
		return
	}
	data, err := os.ReadFile(full)
	if err != nil {
		// 与 Python 资源服务行为一致：不存在时返回空模型清单，避免 App 模型中心报错。
		writeJSON(w, http.StatusOK, map[string]any{"models": []any{}})
		return
	}
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(http.StatusOK)
	if r.Method != http.MethodHead {
		_, _ = w.Write(data)
	}
}

func withinDir(root, target string) bool {
	absRoot, err := filepath.Abs(root)
	if err != nil {
		return false
	}
	absTarget, err := filepath.Abs(target)
	if err != nil {
		return false
	}
	rel, err := filepath.Rel(absRoot, absTarget)
	if err != nil {
		return false
	}
	return rel != ".." && !strings.HasPrefix(rel, ".."+string(os.PathSeparator)) && !filepath.IsAbs(rel)
}

// ------------------------------- 账号接口 -------------------------------

type credentialsReq struct {
	Username string `json:"username"`
	Password string `json:"password"`
	Nickname string `json:"nickname,omitempty"`
}

type authResp struct {
	Token string           `json:"token,omitempty"`
	User  store.PublicUser `json:"user"`
}

func (s *server) handleRegister(w http.ResponseWriter, r *http.Request) {
	if s.lim.blocked(clientIP(r), "register") {
		writeError(w, http.StatusTooManyRequests, "操作过于频繁，请稍后再试")
		return
	}
	var req credentialsReq
	if err := decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, "请求格式不正确")
		return
	}
	user, err := s.store.Register(req.Username, req.Password, req.Nickname)
	if err != nil {
		switch {
		case errors.Is(err, store.ErrUserExists):
			writeError(w, http.StatusConflict, err.Error())
		case errors.Is(err, store.ErrInvalidUsername),
			errors.Is(err, store.ErrInvalidPasswordFmt),
			errors.Is(err, store.ErrInvalidNickname):
			writeError(w, http.StatusBadRequest, err.Error())
		default:
			s.log.Error("register failed", "err", err)
			writeError(w, http.StatusInternalServerError, "服务器内部错误")
		}
		return
	}
	s.lim.fail(clientIP(r), "register")
	token, err := s.store.CreateSession(user.ID)
	if err != nil {
		s.log.Error("create session failed", "err", err)
		writeError(w, http.StatusInternalServerError, "服务器内部错误")
		return
	}
	writeJSON(w, http.StatusCreated, authResp{Token: token, User: user.Public()})
}

func (s *server) handleLogin(w http.ResponseWriter, r *http.Request) {
	ip := clientIP(r)
	if s.lim.blocked(ip, "login") {
		writeError(w, http.StatusTooManyRequests, "登录尝试过于频繁，请稍后再试")
		return
	}
	var req credentialsReq
	if err := decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, "请求格式不正确")
		return
	}
	user, err := s.store.Authenticate(req.Username, req.Password)
	if err != nil {
		if errors.Is(err, store.ErrInvalidPassword) {
			s.lim.fail(ip, "login")
			writeError(w, http.StatusUnauthorized, err.Error())
			return
		}
		s.log.Error("login failed", "err", err)
		writeError(w, http.StatusInternalServerError, "服务器内部错误")
		return
	}
	s.lim.reset(ip, "login")
	token, err := s.store.CreateSession(user.ID)
	if err != nil {
		s.log.Error("create session failed", "err", err)
		writeError(w, http.StatusInternalServerError, "服务器内部错误")
		return
	}
	writeJSON(w, http.StatusOK, authResp{Token: token, User: user.Public()})
}

func (s *server) handleLogout(w http.ResponseWriter, r *http.Request) {
	_ = s.store.DeleteSession(tokenFromRequest(r))
	writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
}

func (s *server) handleMe(w http.ResponseWriter, r *http.Request) {
	u := userFromCtx(r)
	fresh, err := s.store.GetUser(u.ID)
	if err != nil {
		writeError(w, http.StatusUnauthorized, store.ErrInvalidToken.Error())
		return
	}
	rev, _ := s.store.GlobalSyncRev()
	writeJSON(w, http.StatusOK, map[string]any{"user": fresh.Public(), "serverRev": rev})
}

// handleUpdateProfile 更新昵称与/或头像。
// avatar 字段省略=不变；null=清除头像；"data:image/...;base64,..."=替换头像。
func (s *server) handleUpdateProfile(w http.ResponseWriter, r *http.Request) {
	var req struct {
		Nickname *string         `json:"nickname"`
		Avatar   json.RawMessage `json:"avatar"`
	}
	if err := decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, "请求格式不正确")
		return
	}
	var nickname *string
	if req.Nickname != nil {
		clean, err := store.NormalizeNickname(*req.Nickname)
		if err != nil {
			writeError(w, http.StatusBadRequest, err.Error())
			return
		}
		nickname = &clean
	}
	var avatar *store.Avatar
	if len(req.Avatar) > 0 && string(bytes.TrimSpace(req.Avatar)) != "null" {
		var raw string
		if err := json.Unmarshal(req.Avatar, &raw); err != nil {
			writeError(w, http.StatusBadRequest, errAvatarFormat.Error())
			return
		}
		ct, data, err := parseAvatarDataURL(raw)
		if err != nil {
			if errors.Is(err, errAvatarTooLarge) {
				writeError(w, http.StatusRequestEntityTooLarge, err.Error())
			} else {
				writeError(w, http.StatusBadRequest, err.Error())
			}
			return
		}
		avatar = &store.Avatar{ContentType: ct, Data: data}
	} else if len(req.Avatar) > 0 {
		avatar = &store.Avatar{} // 显式 null：清除头像
	}
	fresh, err := s.store.UpdateProfile(userFromCtx(r).ID, nickname, avatar)
	if err != nil {
		if errors.Is(err, store.ErrInvalidNickname) {
			writeError(w, http.StatusBadRequest, err.Error())
			return
		}
		s.log.Error("update profile failed", "err", err)
		writeError(w, http.StatusInternalServerError, "服务器内部错误")
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"user": fresh.Public()})
}

func (s *server) handleAvatar(w http.ResponseWriter, r *http.Request) {
	av, err := s.store.Avatar(userFromCtx(r).ID)
	if err != nil {
		writeError(w, http.StatusNotFound, "尚未设置头像")
		return
	}
	w.Header().Set("Content-Type", av.ContentType)
	w.Header().Set("Cache-Control", "private, max-age=31536000, immutable")
	http.ServeContent(w, r, "avatar", time.UnixMilli(av.UpdatedAtMs), bytes.NewReader(av.Data))
}

// parseAvatarDataURL 校验并解码 `data:image/<type>;base64,<payload>`，按文件头识别真实图片类型。
func parseAvatarDataURL(raw string) (string, []byte, error) {
	prefixes := []struct {
		prefix      string
		contentType string
		magic       []byte
	}{
		{"data:image/jpeg;base64,", "image/jpeg", []byte{0xff, 0xd8, 0xff}},
		{"data:image/png;base64,", "image/png", []byte{0x89, 'P', 'N', 'G', 0x0d, 0x0a, 0x1a, 0x0a}},
		{"data:image/webp;base64,", "image/webp", []byte("RIFF")},
		{"data:image/gif;base64,", "image/gif", []byte("GIF8")},
	}
	for _, p := range prefixes {
		if !strings.HasPrefix(raw, p.prefix) {
			continue
		}
		encoded := raw[len(p.prefix):]
		if len(encoded) > maxAvatarB64 {
			return "", nil, errAvatarTooLarge
		}
		data, err := base64.StdEncoding.DecodeString(encoded)
		if err != nil || len(data) == 0 {
			return "", nil, errAvatarFormat
		}
		if len(data) > maxAvatarBytes {
			return "", nil, errAvatarTooLarge
		}
		if !bytes.HasPrefix(data, p.magic) {
			return "", nil, errAvatarFormat
		}
		if p.contentType == "image/webp" && (len(data) < 12 || !bytes.Equal(data[8:12], []byte("WEBP"))) {
			return "", nil, errAvatarFormat
		}
		return p.contentType, data, nil
	}
	return "", nil, errAvatarFormat
}

func (s *server) handleDeleteMe(w http.ResponseWriter, r *http.Request) {
	var req struct {
		Password string `json:"password"`
	}
	if err := decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, "请求格式不正确")
		return
	}
	if err := s.store.DeleteUser(userFromCtx(r).ID, req.Password); err != nil {
		if errors.Is(err, store.ErrInvalidPassword) {
			writeError(w, http.StatusForbidden, "密码不正确")
			return
		}
		s.log.Error("delete user failed", "err", err)
		writeError(w, http.StatusInternalServerError, "服务器内部错误")
		return
	}
	writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
}

// ------------------------------- 同步接口 -------------------------------

type pushReq struct {
	Changes []store.SyncRecord `json:"changes"`
}

func (s *server) handlePush(w http.ResponseWriter, r *http.Request) {
	var req pushReq
	if err := decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, "请求格式不正确")
		return
	}
	if len(req.Changes) > maxPushChanges {
		writeError(w, http.StatusBadRequest, "单次同步变更过多")
		return
	}
	for _, c := range req.Changes {
		if err := store.ValidateChange(c); err != nil {
			writeError(w, http.StatusBadRequest, err.Error())
			return
		}
	}
	results, serverRev, err := s.store.Push(userFromCtx(r).ID, req.Changes)
	if err != nil {
		s.log.Error("sync push failed", "err", err)
		writeError(w, http.StatusInternalServerError, "服务器内部错误")
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"results": results, "serverRev": serverRev})
}

func (s *server) handlePull(w http.ResponseWriter, r *http.Request) {
	var since int64
	if raw := r.URL.Query().Get("since"); raw != "" {
		if _, err := fmtInt64(raw, &since); err != nil || since < 0 {
			writeError(w, http.StatusBadRequest, "since 参数不正确")
			return
		}
	}
	limit := int64(200)
	if raw := r.URL.Query().Get("limit"); raw != "" {
		if _, err := fmtInt64(raw, &limit); err != nil || limit <= 0 {
			writeError(w, http.StatusBadRequest, "limit 参数不正确")
			return
		}
	}
	changes, nextRev, serverRev, hasMore, err := s.store.Pull(userFromCtx(r).ID, since, int(limit))
	if err != nil {
		s.log.Error("sync pull failed", "err", err)
		writeError(w, http.StatusInternalServerError, "服务器内部错误")
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"changes":   changes,
		"nextRev":   nextRev,
		"serverRev": serverRev,
		"hasMore":   hasMore,
	})
}

// fmtInt64 解析十进制整数（避免额外导入 strconv 在 handler 中重复判断）。
func fmtInt64(s string, out *int64) (int, error) {
	var n int64
	var i int
	if s == "" {
		return 0, errors.New("empty")
	}
	for ; i < len(s); i++ {
		c := s[i]
		if c < '0' || c > '9' {
			return 0, errors.New("invalid digit")
		}
		if n > (1<<62)/10 {
			return 0, errors.New("overflow")
		}
		n = n*10 + int64(c-'0')
	}
	*out = n
	return i, nil
}

// ------------------------------- 简易限流 -------------------------------

type limiterKey struct {
	ip     string
	action string
}

type limiterEntry struct {
	count int
	reset time.Time
}

type loginLimiter struct {
	mu      sync.Mutex
	max     int
	window  time.Duration
	entries map[limiterKey]limiterEntry
}

func newLoginLimiter(max int, window time.Duration) *loginLimiter {
	return &loginLimiter{max: max, window: window, entries: map[limiterKey]limiterEntry{}}
}

func (l *loginLimiter) blocked(ip, action string) bool {
	l.mu.Lock()
	defer l.mu.Unlock()
	k := limiterKey{ip, action}
	e, ok := l.entries[k]
	if !ok {
		return false
	}
	if time.Now().After(e.reset) {
		delete(l.entries, k)
		return false
	}
	return e.count >= l.max
}

func (l *loginLimiter) fail(ip, action string) {
	l.mu.Lock()
	defer l.mu.Unlock()
	k := limiterKey{ip, action}
	e := l.entries[k]
	if e.reset.IsZero() || time.Now().After(e.reset) {
		e = limiterEntry{reset: time.Now().Add(l.window)}
	}
	e.count++
	l.entries[k] = e
}

func (l *loginLimiter) reset(ip, action string) {
	l.mu.Lock()
	defer l.mu.Unlock()
	delete(l.entries, limiterKey{ip, action})
}

func clientIP(r *http.Request) string {
	host, _, err := net.SplitHostPort(r.RemoteAddr)
	if err != nil {
		return r.RemoteAddr
	}
	return host
}
