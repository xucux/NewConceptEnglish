package api

import (
	"bytes"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"testing"

	"nce/server/internal/store"
)

type testEnv struct {
	t   *testing.T
	srv *httptest.Server
	st  *store.Store
}

func newTestEnv(t *testing.T) *testEnv {
	t.Helper()
	dist := t.TempDir()
	mustWrite(t, filepath.Join(dist, "manifest.json"), `{"schemaVersion":3,"dataVersion":6,"books":[{"bookId":1,"packUrl":"packs/NCE1.zip"}]}`)
	packBytes := make([]byte, 4096)
	for i := range packBytes {
		packBytes[i] = byte(i % 251)
	}
	if err := os.MkdirAll(filepath.Join(dist, "packs"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dist, "packs", "NCE1.zip"), packBytes, 0o644); err != nil {
		t.Fatal(err)
	}
	mustWrite(t, filepath.Join(dist, "models", "manifest.json"), `{"models":[{"id":"asr","role":"shadowing_score"}]}`)
	mustWrite(t, filepath.Join(dist, "models", "m.onnx"), "MODELDATA")
	mustWrite(t, filepath.Join(dist, "secret.txt"), "top-secret")

	st, err := store.Open(filepath.Join(t.TempDir(), "api.db"))
	if err != nil {
		t.Fatalf("open store: %v", err)
	}
	srv := httptest.NewServer(NewHandler(Config{Store: st, DistDir: dist}))
	t.Cleanup(func() {
		srv.Close()
		_ = st.Close()
	})
	return &testEnv{t: t, srv: srv, st: st}
}

func mustWrite(t *testing.T, path, content string) {
	t.Helper()
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(path, []byte(content), 0o644); err != nil {
		t.Fatal(err)
	}
}

func (e *testEnv) do(method, path, token string, body any) (*http.Response, []byte) {
	e.t.Helper()
	var rdr io.Reader
	if body != nil {
		raw, err := json.Marshal(body)
		if err != nil {
			e.t.Fatal(err)
		}
		rdr = bytes.NewReader(raw)
	}
	req, err := http.NewRequest(method, e.srv.URL+path, rdr)
	if err != nil {
		e.t.Fatal(err)
	}
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	resp, err := http.DefaultClient.Do(req)
	if err != nil {
		e.t.Fatal(err)
	}
	defer resp.Body.Close()
	data, _ := io.ReadAll(resp.Body)
	return resp, data
}

func (e *testEnv) register(username, password string) (string, string) {
	e.t.Helper()
	resp, body := e.do(http.MethodPost, "/api/v1/auth/register", "", map[string]string{"username": username, "password": password})
	if resp.StatusCode != http.StatusCreated {
		e.t.Fatalf("register %s: status=%d body=%s", username, resp.StatusCode, body)
	}
	var out struct {
		Token string           `json:"token"`
		User  store.PublicUser `json:"user"`
	}
	if err := json.Unmarshal(body, &out); err != nil {
		e.t.Fatal(err)
	}
	return out.Token, out.User.ID
}

func TestHealthAndInfo(t *testing.T) {
	e := newTestEnv(t)
	resp, body := e.do(http.MethodGet, "/health", "", nil)
	if resp.StatusCode != 200 {
		t.Fatalf("health status=%d", resp.StatusCode)
	}
	var h map[string]any
	_ = json.Unmarshal(body, &h)
	if h["status"] != "ok" || h["distReady"] != true {
		t.Fatalf("unexpected health: %s", body)
	}
	resp, body = e.do(http.MethodGet, "/", "", nil)
	if resp.StatusCode != 200 || !bytes.Contains(body, []byte("syncPush")) {
		t.Fatalf("info wrong: %d %s", resp.StatusCode, body)
	}
}

func TestResourceServing(t *testing.T) {
	e := newTestEnv(t)

	// manifest
	resp, body := e.do(http.MethodGet, "/manifest.json", "", nil)
	if resp.StatusCode != 200 || !bytes.Contains(body, []byte("NCE1.zip")) {
		t.Fatalf("manifest: %d %s", resp.StatusCode, body)
	}
	if ct := resp.Header.Get("Content-Type"); ct != "application/json; charset=utf-8" {
		t.Fatalf("manifest content-type: %s", ct)
	}

	// HEAD
	resp, body = e.do(http.MethodHead, "/packs/NCE1.zip", "", nil)
	if resp.StatusCode != 200 || len(body) != 0 || resp.Header.Get("Content-Length") != "4096" {
		t.Fatalf("head pack: status=%d len=%d cl=%s", resp.StatusCode, len(body), resp.Header.Get("Content-Length"))
	}

	// 完整下载
	resp, body = e.do(http.MethodGet, "/packs/NCE1.zip", "", nil)
	if resp.StatusCode != 200 || len(body) != 4096 || body[0] != 0 || body[250] != 250 {
		t.Fatalf("get pack: status=%d len=%d", resp.StatusCode, len(body))
	}

	// Range 断点续传
	req, _ := http.NewRequest(http.MethodGet, e.srv.URL+"/packs/NCE1.zip", nil)
	req.Header.Set("Range", "bytes=100-199")
	resp, err := http.DefaultClient.Do(req)
	if err != nil {
		t.Fatal(err)
	}
	part, _ := io.ReadAll(resp.Body)
	resp.Body.Close()
	if resp.StatusCode != http.StatusPartialContent || len(part) != 100 || part[0] != 100 || part[99] != 199 {
		t.Fatalf("range: status=%d len=%d", resp.StatusCode, len(part))
	}
	if cr := resp.Header.Get("Content-Range"); cr != "bytes 100-199/4096" {
		t.Fatalf("content-range: %s", cr)
	}

	// 非法 Range → 416
	req, _ = http.NewRequest(http.MethodGet, e.srv.URL+"/packs/NCE1.zip", nil)
	req.Header.Set("Range", "bytes=99999-")
	resp, err = http.DefaultClient.Do(req)
	if err != nil {
		t.Fatal(err)
	}
	resp.Body.Close()
	if resp.StatusCode != http.StatusRequestedRangeNotSatisfiable {
		t.Fatalf("invalid range should be 416, got %d", resp.StatusCode)
	}

	// 模型清单 / 模型文件
	resp, body = e.do(http.MethodGet, "/models/manifest.json", "", nil)
	if resp.StatusCode != 200 || !bytes.Contains(body, []byte("shadowing_score")) {
		t.Fatalf("models manifest: %d %s", resp.StatusCode, body)
	}
	resp, body = e.do(http.MethodGet, "/models/m.onnx", "", nil)
	if resp.StatusCode != 200 || string(body) != "MODELDATA" {
		t.Fatalf("model file: %d %s", resp.StatusCode, body)
	}

	// 白名单外 / 穿越 / 不存在
	for _, p := range []string{"/packs/missing.zip", "/packs/..%2Fsecret.txt", "/models/..%2Fsecret.txt", "/secret.txt", "/packs/not-safe!.zip"} {
		resp, _ := e.do(http.MethodGet, p, "", nil)
		if resp.StatusCode != http.StatusNotFound {
			t.Fatalf("%s should be 404, got %d", p, resp.StatusCode)
		}
	}

	// 缺失 models/manifest.json 时返回空清单
	empty := newTestEnvNoModels(t)
	resp, body = empty.do(http.MethodGet, "/models/manifest.json", "", nil)
	if resp.StatusCode != 200 || !bytes.Contains(body, []byte(`"models":[]`)) {
		t.Fatalf("empty models manifest: %d %s", resp.StatusCode, body)
	}
}

func newTestEnvNoModels(t *testing.T) *testEnv {
	t.Helper()
	st, err := store.Open(filepath.Join(t.TempDir(), "api2.db"))
	if err != nil {
		t.Fatal(err)
	}
	srv := httptest.NewServer(NewHandler(Config{Store: st, DistDir: t.TempDir()}))
	t.Cleanup(func() { srv.Close(); _ = st.Close() })
	return &testEnv{t: t, srv: srv, st: st}
}

func TestAuthFlow(t *testing.T) {
	e := newTestEnv(t)

	// 注册
	resp, body := e.do(http.MethodPost, "/api/v1/auth/register", "", map[string]string{"username": "tester", "password": "pass1234"})
	if resp.StatusCode != http.StatusCreated {
		t.Fatalf("register: %d %s", resp.StatusCode, body)
	}
	var reg struct {
		Token string           `json:"token"`
		User  store.PublicUser `json:"user"`
	}
	_ = json.Unmarshal(body, &reg)
	if reg.Token == "" || reg.User.Username != "tester" {
		t.Fatalf("register body: %s", body)
	}

	// 重复注册
	resp, _ = e.do(http.MethodPost, "/api/v1/auth/register", "", map[string]string{"username": "TESTER", "password": "pass1234"})
	if resp.StatusCode != http.StatusConflict {
		t.Fatalf("duplicate register: %d", resp.StatusCode)
	}
	// 非法参数
	resp, _ = e.do(http.MethodPost, "/api/v1/auth/register", "", map[string]string{"username": "x", "password": "pass1234"})
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("short username: %d", resp.StatusCode)
	}
	resp, _ = e.do(http.MethodPost, "/api/v1/auth/register", "", map[string]string{"username": "okname", "password": "123"})
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("short password: %d", resp.StatusCode)
	}
	// 畸形 JSON
	resp, _ = e.do(http.MethodPost, "/api/v1/auth/login", "", []int{1, 2})
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("bad json: %d", resp.StatusCode)
	}

	// 登录
	resp, body = e.do(http.MethodPost, "/api/v1/auth/login", "", map[string]string{"username": "tester", "password": "pass1234"})
	if resp.StatusCode != 200 {
		t.Fatalf("login: %d %s", resp.StatusCode, body)
	}
	var login struct {
		Token string `json:"token"`
	}
	_ = json.Unmarshal(body, &login)

	// 错误密码
	resp, _ = e.do(http.MethodPost, "/api/v1/auth/login", "", map[string]string{"username": "tester", "password": "wrongpass"})
	if resp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("wrong password: %d", resp.StatusCode)
	}

	// me 需要鉴权
	resp, _ = e.do(http.MethodGet, "/api/v1/me", "", nil)
	if resp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("me without token: %d", resp.StatusCode)
	}
	resp, body = e.do(http.MethodGet, "/api/v1/me", login.Token, nil)
	if resp.StatusCode != 200 || !bytes.Contains(body, []byte("tester")) {
		t.Fatalf("me: %d %s", resp.StatusCode, body)
	}

	// 登出后失效
	resp, _ = e.do(http.MethodPost, "/api/v1/auth/logout", login.Token, nil)
	if resp.StatusCode != 200 {
		t.Fatalf("logout: %d", resp.StatusCode)
	}
	resp, _ = e.do(http.MethodGet, "/api/v1/me", login.Token, nil)
	if resp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("me after logout: %d", resp.StatusCode)
	}

	// 注销账号（带密码）
	resp, _ = e.do(http.MethodDelete, "/api/v1/me", reg.Token, map[string]string{"password": "bad"})
	if resp.StatusCode != http.StatusForbidden {
		t.Fatalf("delete me wrong password: %d", resp.StatusCode)
	}
	resp, body = e.do(http.MethodDelete, "/api/v1/me", reg.Token, map[string]string{"password": "pass1234"})
	if resp.StatusCode != 200 {
		t.Fatalf("delete me: %d %s", resp.StatusCode, body)
	}
	resp, _ = e.do(http.MethodGet, "/api/v1/me", reg.Token, nil)
	if resp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("me after delete: %d", resp.StatusCode)
	}
}

func TestSyncFlow(t *testing.T) {
	e := newTestEnv(t)
	tokenA, _ := e.register("sync_a", "pass1234")
	tokenB, _ := e.register("sync_b", "pass1234")

	// 未鉴权
	resp, _ := e.do(http.MethodPost, "/api/v1/sync/push", "", map[string]any{"changes": []any{}})
	if resp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("push without token: %d", resp.StatusCode)
	}

	// 推送 2 条
	resp, body := e.do(http.MethodPost, "/api/v1/sync/push", tokenA, map[string]any{
		"changes": []map[string]any{
			{"table": "wordbook", "key": "excuse", "data": map[string]any{"lemma": "excuse", "meaningCn": "原谅"}, "updatedAtMs": 100},
			{"table": "study_progress", "key": "1:1", "data": map[string]any{"bookId": 1, "lessonId": 1, "lastSentenceSeq": 2}, "updatedAtMs": 100},
		},
	})
	if resp.StatusCode != 200 {
		t.Fatalf("push: %d %s", resp.StatusCode, body)
	}
	var pushResp struct {
		Results   []store.PushResult `json:"results"`
		ServerRev int64              `json:"serverRev"`
	}
	_ = json.Unmarshal(body, &pushResp)
	if len(pushResp.Results) != 2 || !pushResp.Results[0].Accepted || pushResp.Results[1].Accepted == false || pushResp.ServerRev != 2 {
		t.Fatalf("push resp: %s", body)
	}

	// 旧时间戳被拒
	resp, body = e.do(http.MethodPost, "/api/v1/sync/push", tokenA, map[string]any{
		"changes": []map[string]any{
			{"table": "wordbook", "key": "excuse", "data": map[string]any{"lemma": "excuse", "meaningCn": "旧"}, "updatedAtMs": 50},
		},
	})
	if resp.StatusCode != 200 {
		t.Fatalf("stale push: %d %s", resp.StatusCode, body)
	}
	_ = json.Unmarshal(body, &pushResp)
	if pushResp.Results[0].Accepted {
		t.Fatalf("stale change should be rejected: %s", body)
	}

	// 拉取
	resp, body = e.do(http.MethodGet, "/api/v1/sync/pull?since=0&limit=100", tokenA, nil)
	if resp.StatusCode != 200 {
		t.Fatalf("pull: %d %s", resp.StatusCode, body)
	}
	var pullResp struct {
		Changes   []store.SyncRecord `json:"changes"`
		NextRev   int64              `json:"nextRev"`
		ServerRev int64              `json:"serverRev"`
		HasMore   bool               `json:"hasMore"`
	}
	_ = json.Unmarshal(body, &pullResp)
	if len(pullResp.Changes) != 2 || pullResp.NextRev != 2 || pullResp.ServerRev != 2 || pullResp.HasMore {
		t.Fatalf("pull resp: %s", body)
	}
	if pullResp.Changes[0].Table != "wordbook" || string(pullResp.Changes[0].Data) == "" {
		t.Fatalf("first change: %+v", pullResp.Changes[0])
	}

	// 用户隔离：B 看不到 A 的数据
	pullResp = struct {
		Changes   []store.SyncRecord `json:"changes"`
		NextRev   int64              `json:"nextRev"`
		ServerRev int64              `json:"serverRev"`
		HasMore   bool               `json:"hasMore"`
	}{}
	resp, body = e.do(http.MethodGet, "/api/v1/sync/pull?since=0", tokenB, nil)
	if resp.StatusCode != 200 {
		t.Fatalf("pull B: %d", resp.StatusCode)
	}
	_ = json.Unmarshal(body, &pullResp)
	if len(pullResp.Changes) != 0 || pullResp.NextRev != 0 || pullResp.ServerRev != 2 {
		t.Fatalf("user isolation broken: %s", body)
	}

	// 非法表 / 非法 since / 超限
	resp, _ = e.do(http.MethodPost, "/api/v1/sync/push", tokenA, map[string]any{
		"changes": []map[string]any{{"table": "books", "key": "x", "data": map[string]any{}, "updatedAtMs": 1}},
	})
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("invalid table: %d", resp.StatusCode)
	}
	resp, _ = e.do(http.MethodGet, "/api/v1/sync/pull?since=abc", tokenA, nil)
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("invalid since: %d", resp.StatusCode)
	}
	tooMany := make([]map[string]any, 0, maxPushChanges+1)
	for i := 0; i < maxPushChanges+1; i++ {
		tooMany = append(tooMany, map[string]any{"table": "wordbook", "key": fmt.Sprintf("k%d", i), "data": map[string]any{"x": 1}, "updatedAtMs": 1})
	}
	resp, _ = e.do(http.MethodPost, "/api/v1/sync/push", tokenA, map[string]any{"changes": tooMany})
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("too many changes: %d", resp.StatusCode)
	}

	// 墓碑同步
	resp, body = e.do(http.MethodPost, "/api/v1/sync/push", tokenA, map[string]any{
		"changes": []map[string]any{{"table": "study_progress", "key": "1:1", "deleted": true, "updatedAtMs": 999}},
	})
	if resp.StatusCode != 200 || !bytes.Contains(body, []byte(`"accepted":true`)) {
		t.Fatalf("tombstone push: %d %s", resp.StatusCode, body)
	}
	resp, body = e.do(http.MethodGet, "/api/v1/sync/pull?since=2", tokenA, nil)
	if resp.StatusCode != 200 || !bytes.Contains(body, []byte(`"deleted":true`)) {
		t.Fatalf("tombstone pull: %d %s", resp.StatusCode, body)
	}

	// CORS 预检
	req, _ := http.NewRequest(http.MethodOptions, e.srv.URL+"/api/v1/auth/login", nil)
	resp2, err := http.DefaultClient.Do(req)
	if err != nil {
		t.Fatal(err)
	}
	resp2.Body.Close()
	if resp2.StatusCode != http.StatusNoContent || resp2.Header.Get("Access-Control-Allow-Origin") != "*" {
		t.Fatalf("cors preflight: %d", resp2.StatusCode)
	}
}

func TestProfileAndAvatarFlow(t *testing.T) {
	e := newTestEnv(t)
	resp, body := e.do(http.MethodPost, "/api/v1/auth/register", "", map[string]string{
		"username": "profile_user", "password": "pass1234", "nickname": "小明",
	})
	if resp.StatusCode != http.StatusCreated || !bytes.Contains(body, []byte(`"nickname":"小明"`)) {
		t.Fatalf("register with nickname: %d %s", resp.StatusCode, body)
	}
	var reg struct {
		Token string `json:"token"`
		User  struct {
			ID            string `json:"id"`
			Nickname      string `json:"nickname"`
			AvatarVersion int64  `json:"avatarVersion"`
		} `json:"user"`
	}
	_ = json.Unmarshal(body, &reg)
	if reg.User.AvatarVersion != 0 {
		t.Fatalf("new user should have no avatar: %s", body)
	}

	// 未设置头像
	resp, _ = e.do(http.MethodGet, "/api/v1/me/avatar", reg.Token, nil)
	if resp.StatusCode != http.StatusNotFound {
		t.Fatalf("empty avatar should be 404, got %d", resp.StatusCode)
	}

	// 非法昵称
	resp, _ = e.do(http.MethodPatch, "/api/v1/me", reg.Token, map[string]any{"nickname": "   "})
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("blank nickname: %d", resp.StatusCode)
	}

	// 非法头像（data URL 声明 jpeg 但内容不是）
	resp, _ = e.do(http.MethodPatch, "/api/v1/me", reg.Token, map[string]any{
		"avatar": "data:image/jpeg;base64," + base64.StdEncoding.EncodeToString([]byte("NOT-AN-IMAGE")),
	})
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("bad avatar magic: %d", resp.StatusCode)
	}

	// 上传头像 + 同时改昵称
	jpegBytes := []byte{0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 'J', 'F', 'I', 'F'}
	avatarURL := "data:image/jpeg;base64," + base64.StdEncoding.EncodeToString(jpegBytes)
	resp, body = e.do(http.MethodPatch, "/api/v1/me", reg.Token, map[string]any{
		"nickname": " 英语学习者 ", "avatar": avatarURL,
	})
	if resp.StatusCode != http.StatusOK {
		t.Fatalf("update profile: %d %s", resp.StatusCode, body)
	}
	_ = json.Unmarshal(body, &reg)
	if reg.User.Nickname != "英语学习者" || reg.User.AvatarVersion == 0 {
		t.Fatalf("updated user: %s", body)
	}

	// 登录/me 返回资料
	resp, body = e.do(http.MethodPost, "/api/v1/auth/login", "", map[string]string{
		"username": "profile_user", "password": "pass1234",
	})
	if resp.StatusCode != http.StatusOK || !bytes.Contains(body, []byte(`"nickname":"英语学习者"`)) || !bytes.Contains(body, []byte(`"avatarVersion":`)) {
		t.Fatalf("login profile: %d %s", resp.StatusCode, body)
	}
	resp, body = e.do(http.MethodGet, "/api/v1/me", reg.Token, nil)
	if resp.StatusCode != http.StatusOK || !bytes.Contains(body, []byte(`"nickname":"英语学习者"`)) {
		t.Fatalf("me profile: %d %s", resp.StatusCode, body)
	}

	// 读取头像（需鉴权）
	resp, _ = e.do(http.MethodGet, "/api/v1/me/avatar", "", nil)
	if resp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("avatar without token: %d", resp.StatusCode)
	}
	resp, body = e.do(http.MethodGet, "/api/v1/me/avatar", reg.Token, nil)
	if resp.StatusCode != http.StatusOK || !bytes.Equal(body, jpegBytes) || resp.Header.Get("Content-Type") != "image/jpeg" {
		t.Fatalf("avatar get: %d %q ct=%s", resp.StatusCode, body, resp.Header.Get("Content-Type"))
	}

	// 清除头像
	resp, body = e.do(http.MethodPatch, "/api/v1/me", reg.Token, map[string]any{"avatar": nil})
	if resp.StatusCode != http.StatusOK || !bytes.Contains(body, []byte(`"avatarVersion":0`)) {
		t.Fatalf("clear avatar: %d %s", resp.StatusCode, body)
	}
	resp, _ = e.do(http.MethodGet, "/api/v1/me/avatar", reg.Token, nil)
	if resp.StatusCode != http.StatusNotFound {
		t.Fatalf("cleared avatar should be 404, got %d", resp.StatusCode)
	}
}
