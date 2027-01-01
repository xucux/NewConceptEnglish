// Package store 基于 bbolt 的内嵌单文件数据库：用户、会话、同步状态与变更日志。
package store

import (
	"encoding/binary"
	"encoding/json"
	"errors"
	"fmt"
	"regexp"
	"strings"
	"time"

	bolt "go.etcd.io/bbolt"
	"nce/server/internal/secure"
)

// 同步允许的表（与 App 端 8 张用户学习数据表一一对应）。
var SyncTables = map[string]bool{
	"study_progress":    true,
	"study_sessions":    true,
	"word_review":       true,
	"practice_attempts": true,
	"wrong_questions":   true,
	"practice_sessions": true,
	"shadowing_records": true,
	"wordbook":          true,
}

const (
	sessionTTL              = 90 * 24 * time.Hour
	maxKeyLen               = 256
	maxDataLen              = 256 * 1024
	minUsernameLen          = 3
	maxUsernameLen          = 32
	minPasswordLen          = 6
	maxPasswordLen          = 128
	userRevisionStart int64 = 0
)

var (
	ErrUserExists         = errors.New("用户名已被注册")
	ErrUserNotFound       = errors.New("用户不存在")
	ErrInvalidPassword    = errors.New("用户名或密码错误")
	ErrInvalidUsername    = errors.New("用户名需为 3-32 位字母、数字或下划线")
	ErrInvalidPasswordFmt = errors.New("密码长度需为 6-128 位")
	ErrInvalidToken       = errors.New("未登录或登录已过期")
	ErrInvalidChange      = errors.New("同步数据不合法")
	ErrInvalidTable       = errors.New("不支持的同步表")
	ErrNotFound           = errors.New("不存在")
)

var usernameRe = regexp.MustCompile(`^[A-Za-z0-9_]{3,32}$`)

var (
	bucketUsers    = []byte("users")    // usernameLower -> User JSON
	bucketUserIDs  = []byte("user_ids") // userID -> usernameLower
	bucketSessions = []byte("sessions") // tokenHashHex -> Session JSON
	bucketMeta     = []byte("meta")     // 统计信息等
)

// User 内部存储结构（含密码哈希，不直接序列化给客户端）。
type User struct {
	ID           string `json:"id"`
	Username     string `json:"username"`
	PasswordHash string `json:"passwordHash"`
	CreatedAtMs  int64  `json:"createdAtMs"`
	NextRev      int64  `json:"nextRev"`
}

// PublicUser 可返回给客户端的字段。
type PublicUser struct {
	ID          string `json:"id"`
	Username    string `json:"username"`
	CreatedAtMs int64  `json:"createdAtMs"`
	SyncRev     int64  `json:"syncRev"`
}

func (u User) Public() PublicUser {
	return PublicUser{ID: u.ID, Username: u.Username, CreatedAtMs: u.CreatedAtMs, SyncRev: u.NextRev}
}

// Session 登录会话（只存令牌摘要）。
type Session struct {
	UserID      string `json:"userId"`
	CreatedAtMs int64  `json:"createdAtMs"`
	ExpiresAtMs int64  `json:"expiresAtMs"`
}

// SyncRecord 一条同步变更 / 一份记录的最新状态。
// Data 为对应数据表整行 JSON（不含自增 id 等本机字段，由客户端决定）；Deleted=true 时为墓碑。
type SyncRecord struct {
	Table       string          `json:"table"`
	Key         string          `json:"key"`
	Deleted     bool            `json:"deleted,omitempty"`
	Data        json.RawMessage `json:"data,omitempty"`
	UpdatedAtMs int64           `json:"updatedAtMs"`
	Rev         int64           `json:"rev,omitempty"`
}

// PushResult 单条变更的落库结果。Accepted=false 表示服务端已有更新的版本（被拒绝）。
type PushResult struct {
	Table       string          `json:"table"`
	Key         string          `json:"key"`
	Accepted    bool            `json:"accepted"`
	Rev         int64           `json:"rev"`
	Deleted     bool            `json:"deleted,omitempty"`
	Data        json.RawMessage `json:"data,omitempty"`
	UpdatedAtMs int64           `json:"updatedAtMs,omitempty"`
}

// Store 包装 bbolt 数据库。
type Store struct {
	db  *bolt.DB
	now func() time.Time
}

// Open 打开（或创建）内嵌数据库文件。
func Open(path string) (*Store, error) {
	db, err := bolt.Open(path, 0o600, &bolt.Options{Timeout: 5 * time.Second})
	if err != nil {
		return nil, fmt.Errorf("open db: %w", err)
	}
	s := &Store{db: db, now: time.Now}
	if err := db.Update(func(tx *bolt.Tx) error {
		for _, b := range [][]byte{bucketUsers, bucketUserIDs, bucketSessions, bucketMeta} {
			if _, err := tx.CreateBucketIfNotExists(b); err != nil {
				return err
			}
		}
		return nil
	}); err != nil {
		_ = db.Close()
		return nil, err
	}
	return s, nil
}

// Close 关闭数据库。
func (s *Store) Close() error { return s.db.Close() }

// NowMs 当前毫秒时间戳（测试可替换时钟）。
func (s *Store) NowMs() int64 { return s.now().UnixMilli() }

func stateBucket(userID string) []byte   { return []byte("state:" + userID) }
func changesBucket(userID string) []byte { return []byte("changes:" + userID) }

func encodeRev(rev int64) []byte {
	var b [8]byte
	binary.BigEndian.PutUint64(b[:], uint64(rev))
	return b[:]
}

func decodeRev(b []byte) int64 {
	if len(b) != 8 {
		return 0
	}
	return int64(binary.BigEndian.Uint64(b))
}

func stateKey(table, key string) []byte {
	return []byte(table + "\x00" + key)
}

func syncRevisionKey() []byte { return []byte("sync_rev") }

// GlobalSyncRev 返回全局同步修订号（所有用户共享单调递增空间，便于客户端/运维对账）。
func (s *Store) GlobalSyncRev() (int64, error) {
	var rev int64
	err := s.db.View(func(tx *bolt.Tx) error {
		if v := tx.Bucket(bucketMeta).Get(syncRevisionKey()); len(v) == 8 {
			rev = decodeRev(v)
		}
		return nil
	})
	return rev, err
}

func nextGlobalRev(tx *bolt.Tx) (int64, error) {
	b := tx.Bucket(bucketMeta)
	rev := int64(0)
	if v := b.Get(syncRevisionKey()); len(v) == 8 {
		rev = decodeRev(v)
	}
	rev++
	if err := b.Put(syncRevisionKey(), encodeRev(rev)); err != nil {
		return 0, err
	}
	return rev, nil
}

// ------------------------------- 用户与会话 -------------------------------

// Register 注册新用户并创建空的同步空间。
func (s *Store) Register(username, password string) (User, error) {
	if !usernameRe.MatchString(username) {
		return User{}, ErrInvalidUsername
	}
	if n := len([]rune(password)); n < minPasswordLen || n > maxPasswordLen {
		return User{}, ErrInvalidPasswordFmt
	}
	hash, err := secure.HashPassword(password)
	if err != nil {
		return User{}, err
	}
	id, err := secure.RandomID()
	if err != nil {
		return User{}, err
	}
	user := User{ID: id, Username: username, PasswordHash: hash, CreatedAtMs: s.NowMs(), NextRev: userRevisionStart}
	key := strings.ToLower(username)
	err = s.db.Update(func(tx *bolt.Tx) error {
		users := tx.Bucket(bucketUsers)
		if users.Get([]byte(key)) != nil {
			return ErrUserExists
		}
		raw, _ := json.Marshal(user)
		if err := users.Put([]byte(key), raw); err != nil {
			return err
		}
		if err := tx.Bucket(bucketUserIDs).Put([]byte(id), []byte(key)); err != nil {
			return err
		}
		if _, err := tx.CreateBucketIfNotExists(stateBucket(id)); err != nil {
			return err
		}
		if _, err := tx.CreateBucketIfNotExists(changesBucket(id)); err != nil {
			return err
		}
		return nil
	})
	if err != nil {
		return User{}, err
	}
	// 重新读取以获得一致字段
	return user, nil
}

func getUserByUsername(tx *bolt.Tx, username string) (User, error) {
	raw := tx.Bucket(bucketUsers).Get([]byte(strings.ToLower(username)))
	if raw == nil {
		return User{}, ErrUserNotFound
	}
	var u User
	if err := json.Unmarshal(raw, &u); err != nil {
		return User{}, err
	}
	return u, nil
}

// Authenticate 校验用户名密码并返回用户。
func (s *Store) Authenticate(username, password string) (User, error) {
	var u User
	err := s.db.View(func(tx *bolt.Tx) error {
		var err error
		u, err = getUserByUsername(tx, username)
		return err
	})
	if errors.Is(err, ErrUserNotFound) {
		return User{}, ErrInvalidPassword
	}
	if err != nil {
		return User{}, err
	}
	if !secure.VerifyPassword(password, u.PasswordHash) {
		return User{}, ErrInvalidPassword
	}
	return u, nil
}

// CreateSession 为已认证用户签发新令牌，返回明文令牌。
func (s *Store) CreateSession(userID string) (string, error) {
	token, err := secure.RandomToken()
	if err != nil {
		return "", err
	}
	now := s.NowMs()
	sess := Session{UserID: userID, CreatedAtMs: now, ExpiresAtMs: time.UnixMilli(now).Add(sessionTTL).UnixMilli()}
	raw, _ := json.Marshal(sess)
	err = s.db.Update(func(tx *bolt.Tx) error {
		return tx.Bucket(bucketSessions).Put([]byte(secure.HashToken(token)), raw)
	})
	if err != nil {
		return "", err
	}
	return token, nil
}

// UserByToken 通过令牌查找用户（过期会话自动失效）。
func (s *Store) UserByToken(token string) (User, error) {
	if token == "" {
		return User{}, ErrInvalidToken
	}
	hashKey := secure.HashToken(token)
	var u User
	var expired bool
	err := s.db.Update(func(tx *bolt.Tx) error {
		sessions := tx.Bucket(bucketSessions)
		raw := sessions.Get([]byte(hashKey))
		if raw == nil {
			return ErrInvalidToken
		}
		var sess Session
		if err := json.Unmarshal(raw, &sess); err != nil {
			return ErrInvalidToken
		}
		if sess.ExpiresAtMs <= s.NowMs() {
			expired = true
			return sessions.Delete([]byte(hashKey))
		}
		idKey := []byte(sess.UserID)
		userIDToName := tx.Bucket(bucketUserIDs).Get(idKey)
		if userIDToName == nil {
			return ErrInvalidToken
		}
		usernameKey := tx.Bucket(bucketUsers).Get(userIDToName)
		if usernameKey == nil {
			return ErrInvalidToken
		}
		return json.Unmarshal(usernameKey, &u)
	})
	if expired {
		return User{}, ErrInvalidToken
	}
	if err != nil {
		return User{}, err
	}
	return u, nil
}

// DeleteSession 注销令牌。
func (s *Store) DeleteSession(token string) error {
	return s.db.Update(func(tx *bolt.Tx) error {
		return tx.Bucket(bucketSessions).Delete([]byte(secure.HashToken(token)))
	})
}

// GetUser 按 ID 读取用户。
func (s *Store) GetUser(userID string) (User, error) {
	var u User
	err := s.db.View(func(tx *bolt.Tx) error {
		name := tx.Bucket(bucketUserIDs).Get([]byte(userID))
		if name == nil {
			return ErrUserNotFound
		}
		raw := tx.Bucket(bucketUsers).Get(name)
		if raw == nil {
			return ErrUserNotFound
		}
		return json.Unmarshal(raw, &u)
	})
	return u, err
}

// DeleteUser 校验密码后注销账号并清除其会话与全部同步数据。
func (s *Store) DeleteUser(userID, password string) error {
	u, err := s.GetUser(userID)
	if err != nil {
		return err
	}
	if !secure.VerifyPassword(password, u.PasswordHash) {
		return ErrInvalidPassword
	}
	return s.db.Update(func(tx *bolt.Tx) error {
		if err := tx.Bucket(bucketUsers).Delete([]byte(strings.ToLower(u.Username))); err != nil {
			return err
		}
		if err := tx.Bucket(bucketUserIDs).Delete([]byte(u.ID)); err != nil {
			return err
		}
		sessions := tx.Bucket(bucketSessions)
		var stale [][]byte
		_ = sessions.ForEach(func(k, v []byte) error {
			var sess Session
			if json.Unmarshal(v, &sess) == nil && sess.UserID == u.ID {
				stale = append(stale, append([]byte(nil), k...))
			}
			return nil
		})
		for _, k := range stale {
			if err := sessions.Delete(k); err != nil {
				return err
			}
		}
		for _, b := range [][]byte{stateBucket(u.ID), changesBucket(u.ID)} {
			if tx.Bucket(b) != nil {
				if err := tx.DeleteBucket(b); err != nil {
					return err
				}
			}
		}
		return nil
	})
}

// ------------------------------- 同步 -------------------------------

// ValidateChange 校验单条变更的合法性。
func ValidateChange(c SyncRecord) error {
	if !SyncTables[c.Table] {
		return ErrInvalidTable
	}
	if c.Key == "" || len(c.Key) > maxKeyLen {
		return ErrInvalidChange
	}
	if c.UpdatedAtMs <= 0 {
		return ErrInvalidChange
	}
	if c.Deleted {
		return nil
	}
	if len(c.Data) == 0 || len(c.Data) > maxDataLen {
		return ErrInvalidChange
	}
	var probe map[string]any
	if err := json.Unmarshal(c.Data, &probe); err != nil {
		return ErrInvalidChange
	}
	return nil
}

// Push 批量应用客户端变更（LWW：UpdatedAtMs 更新者胜；相同时间戳后来者覆盖）。
// 返回每条变更的结果与用户最新 revision。
func (s *Store) Push(userID string, changes []SyncRecord) ([]PushResult, int64, error) {
	results := make([]PushResult, 0, len(changes))
	var serverRev int64
	err := s.db.Update(func(tx *bolt.Tx) error {
		u, err := userFromTx(tx, userID)
		if err != nil {
			return err
		}
		states := tx.Bucket(stateBucket(userID))
		changesB := tx.Bucket(changesBucket(userID))
		if states == nil || changesB == nil {
			return ErrNotFound
		}
		for _, c := range changes {
			sk := stateKey(c.Table, c.Key)
			var existing SyncRecord
			hasExisting := false
			if raw := states.Get(sk); raw != nil {
				if err := json.Unmarshal(raw, &existing); err == nil {
					hasExisting = true
				}
			}
			if hasExisting && existing.UpdatedAtMs > c.UpdatedAtMs {
				// 拒绝旧版本：把服务端当前版本一并返回，客户端可直接用其覆盖本地，无需额外拉取。
				results = append(results, PushResult{
					Table: c.Table, Key: c.Key, Accepted: false, Rev: existing.Rev,
					Deleted: existing.Deleted, Data: existing.Data, UpdatedAtMs: existing.UpdatedAtMs,
				})
				continue
			}
			rev, err := nextGlobalRev(tx)
			if err != nil {
				return err
			}
			rec := SyncRecord{Table: c.Table, Key: c.Key, Deleted: c.Deleted, UpdatedAtMs: c.UpdatedAtMs, Rev: rev}
			if !c.Deleted {
				rec.Data = append(json.RawMessage(nil), c.Data...)
			}
			raw, err := json.Marshal(rec)
			if err != nil {
				return err
			}
			if err := states.Put(sk, raw); err != nil {
				return err
			}
			if err := changesB.Put(encodeRev(rev), raw); err != nil {
				return err
			}
			results = append(results, PushResult{Table: c.Table, Key: c.Key, Accepted: true, Rev: rev})
			serverRev = rev
		}
		if serverRev == 0 {
			if v := tx.Bucket(bucketMeta).Get(syncRevisionKey()); len(v) == 8 {
				serverRev = decodeRev(v)
			}
		}
		if u.NextRev < serverRev {
			u.NextRev = serverRev
			if err := putUser(tx, u); err != nil {
				return err
			}
		}
		return nil
	})
	if err != nil {
		return nil, 0, err
	}
	return results, serverRev, nil
}

// Pull 返回修订号 > since 的变更（按 revision 升序，最多 limit 条）。
func (s *Store) Pull(userID string, since int64, limit int) ([]SyncRecord, int64, int64, bool, error) {
	if since < 0 {
		since = 0
	}
	if limit <= 0 {
		limit = 200
	}
	if limit > 500 {
		limit = 500
	}
	out := make([]SyncRecord, 0)
	nextRev := since
	var serverRev int64
	var hasMore bool
	err := s.db.View(func(tx *bolt.Tx) error {
		if v := tx.Bucket(bucketMeta).Get(syncRevisionKey()); len(v) == 8 {
			serverRev = decodeRev(v)
		}
		c := tx.Bucket(changesBucket(userID))
		if c == nil {
			return ErrNotFound
		}
		cursor := c.Cursor()
		k, v := cursor.Seek(encodeRev(since + 1))
		for ; k != nil && len(out) < limit; k, v = cursor.Next() {
			var rec SyncRecord
			if err := json.Unmarshal(v, &rec); err != nil {
				return err
			}
			out = append(out, rec)
			nextRev = rec.Rev
		}
		hasMore = k != nil
		return nil
	})
	if err != nil {
		return nil, since, 0, false, err
	}
	return out, nextRev, serverRev, hasMore, nil
}

func userFromTx(tx *bolt.Tx, userID string) (User, error) {
	name := tx.Bucket(bucketUserIDs).Get([]byte(userID))
	if name == nil {
		return User{}, ErrUserNotFound
	}
	raw := tx.Bucket(bucketUsers).Get(name)
	if raw == nil {
		return User{}, ErrUserNotFound
	}
	var u User
	if err := json.Unmarshal(raw, &u); err != nil {
		return User{}, err
	}
	return u, nil
}

func putUser(tx *bolt.Tx, u User) error {
	raw, err := json.Marshal(u)
	if err != nil {
		return err
	}
	return tx.Bucket(bucketUsers).Put([]byte(strings.ToLower(u.Username)), raw)
}
