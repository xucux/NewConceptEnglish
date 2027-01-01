package store

import (
	"errors"
	"path/filepath"
	"testing"
)

func newTestStore(t *testing.T) *Store {
	t.Helper()
	s, err := Open(filepath.Join(t.TempDir(), "test.db"))
	if err != nil {
		t.Fatalf("open store: %v", err)
	}
	t.Cleanup(func() { _ = s.Close() })
	return s
}

func TestRegisterLoginAndSession(t *testing.T) {
	s := newTestStore(t)

	u, err := s.Register("Alice_01", "secret123", "")
	if err != nil {
		t.Fatalf("register: %v", err)
	}
	if u.ID == "" || u.Username != "Alice_01" {
		t.Fatalf("unexpected user: %+v", u)
	}
	if u.PasswordHash == "secret123" {
		t.Fatal("password must be hashed")
	}
	if _, err := s.Register("alice_01", "another1", ""); !errors.Is(err, ErrUserExists) {
		t.Fatalf("want ErrUserExists, got %v", err)
	}
	for _, bad := range []string{"ab", "a b c", "中文名字", "has-dash", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"} {
		if _, err := s.Register(bad, "secret123", ""); !errors.Is(err, ErrInvalidUsername) {
			t.Fatalf("username %q: want ErrInvalidUsername, got %v", bad, err)
		}
	}
	if _, err := s.Register("bob", "123", ""); !errors.Is(err, ErrInvalidPasswordFmt) {
		t.Fatalf("want ErrInvalidPasswordFmt, got %v", err)
	}

	if _, err := s.Authenticate("alice_01", "wrong-pass"); !errors.Is(err, ErrInvalidPassword) {
		t.Fatalf("want ErrInvalidPassword, got %v", err)
	}
	if _, err := s.Authenticate("nobody", "secret123"); !errors.Is(err, ErrInvalidPassword) {
		t.Fatalf("unknown user should not leak: %v", err)
	}
	got, err := s.Authenticate("alice_01", "secret123")
	if err != nil || got.ID != u.ID {
		t.Fatalf("authenticate failed: %+v %v", got, err)
	}

	token, err := s.CreateSession(u.ID)
	if err != nil {
		t.Fatalf("create session: %v", err)
	}
	byToken, err := s.UserByToken(token)
	if err != nil || byToken.ID != u.ID {
		t.Fatalf("UserByToken: %+v %v", byToken, err)
	}
	if err := s.DeleteSession(token); err != nil {
		t.Fatalf("delete session: %v", err)
	}
	if _, err := s.UserByToken(token); !errors.Is(err, ErrInvalidToken) {
		t.Fatalf("want ErrInvalidToken after logout, got %v", err)
	}
	if _, err := s.UserByToken("bogus"); !errors.Is(err, ErrInvalidToken) {
		t.Fatalf("want ErrInvalidToken, got %v", err)
	}
}

func TestPushPullAndLWW(t *testing.T) {
	s := newTestStore(t)
	u1, _ := s.Register("user_one", "secret123", "")
	u2, _ := s.Register("user_two", "secret123", "")

	// 用户 1 推两条记录
	res, rev, err := s.Push(u1.ID, []SyncRecord{
		{Table: "wordbook", Key: "excuse", Data: []byte(`{"lemma":"excuse","meaningCn":"原谅"}`), UpdatedAtMs: 1000},
		{Table: "study_progress", Key: "1:1", Data: []byte(`{"bookId":1,"lessonId":1,"lastSentenceSeq":3}`), UpdatedAtMs: 1000},
	})
	if err != nil {
		t.Fatalf("push: %v", err)
	}
	if len(res) != 2 || !res[0].Accepted || !res[1].Accepted {
		t.Fatalf("unexpected results: %+v", res)
	}
	if rev != 2 {
		t.Fatalf("want rev 2, got %d", rev)
	}

	// 旧的更新时间必须被拒绝（LWW）
	res, rev2, err := s.Push(u1.ID, []SyncRecord{
		{Table: "wordbook", Key: "excuse", Data: []byte(`{"lemma":"excuse","meaningCn":"过期覆盖"}`), UpdatedAtMs: 500},
	})
	if err != nil {
		t.Fatalf("push stale: %v", err)
	}
	if res[0].Accepted || res[0].Rev != 1 || rev2 != 2 {
		t.Fatalf("stale change should be rejected: %+v rev=%d", res[0], rev2)
	}
	// 被拒绝时回传服务端当前版本，供客户端直接覆盖本地
	if string(res[0].Data) == "" || res[0].UpdatedAtMs != 1000 {
		t.Fatalf("rejected result should carry server record: %+v", res[0])
	}

	// 更新的时间戳被接受并产生新 revision
	res, rev3, err := s.Push(u1.ID, []SyncRecord{
		{Table: "wordbook", Key: "excuse", Data: []byte(`{"lemma":"excuse","meaningCn":"原谅；借口"}`), UpdatedAtMs: 2000},
	})
	if err != nil {
		t.Fatalf("push newer: %v", err)
	}
	if !res[0].Accepted || res[0].Rev != 3 || rev3 != 3 {
		t.Fatalf("newer change should be accepted: %+v rev=%d", res[0], rev3)
	}

	// 墓碑
	res, rev4, err := s.Push(u1.ID, []SyncRecord{
		{Table: "study_progress", Key: "1:1", Deleted: true, UpdatedAtMs: 3000},
	})
	if err != nil || !res[0].Accepted || rev4 != 4 {
		t.Fatalf("tombstone push: %+v rev=%d err=%v", res, rev4, err)
	}

	// 拉取自 since=0，应按 revision 升序返回 4 条
	changes, next, serverRev, hasMore, err := s.Pull(u1.ID, 0, 200)
	if err != nil {
		t.Fatalf("pull: %v", err)
	}
	if len(changes) != 4 || next != 4 || serverRev != 4 || hasMore {
		t.Fatalf("unexpected pull: len=%d next=%d server=%d more=%v", len(changes), next, serverRev, hasMore)
	}
	for i, c := range changes {
		if c.Rev != int64(i+1) {
			t.Fatalf("changes not ordered by rev: %+v", changes)
		}
	}
	if changes[3].Deleted != true || changes[3].Table != "study_progress" {
		t.Fatalf("last change should be tombstone: %+v", changes[3])
	}
	// 最新状态返回最新一次 wordbook 的内容
	if string(changes[2].Data) == "" || changes[2].Table != "wordbook" {
		t.Fatalf("unexpected change[2]: %+v", changes[2])
	}

	// 增量拉取：since=4 无变更
	changes, next, _, _, err = s.Pull(u1.ID, 4, 200)
	if err != nil || len(changes) != 0 || next != 4 {
		t.Fatalf("incremental pull wrong: %v %d %v", changes, next, err)
	}

	// 分页：limit=2
	page1, n1, sr, more, err := s.Pull(u1.ID, 0, 2)
	if err != nil || len(page1) != 2 || n1 != 2 || !more || sr != 4 {
		t.Fatalf("page1 wrong: len=%d n=%d more=%v sr=%d err=%v", len(page1), n1, more, sr, err)
	}
	page2, n2, _, more2, err := s.Pull(u1.ID, n1, 2)
	if err != nil || len(page2) != 2 || n2 != 4 || more2 {
		t.Fatalf("page2 wrong: len=%d n=%d more=%v err=%v", len(page2), n2, more2, err)
	}

	// 用户隔离
	other, _, _, _, err := s.Pull(u2.ID, 0, 200)
	if err != nil || len(other) != 0 {
		t.Fatalf("user2 should see no data from user1: %+v %v", other, err)
	}
}

func TestValidateChange(t *testing.T) {
	valid := SyncRecord{Table: "wordbook", Key: "excuse", Data: []byte(`{"lemma":"excuse"}`), UpdatedAtMs: 1000}
	if err := ValidateChange(valid); err != nil {
		t.Fatalf("valid change rejected: %v", err)
	}
	cases := []SyncRecord{
		{Table: "users", Key: "x", Data: []byte(`{}`), UpdatedAtMs: 1},
		{Table: "wordbook", Key: "", Data: []byte(`{}`), UpdatedAtMs: 1},
		{Table: "wordbook", Key: "x", Data: []byte(`not-json`), UpdatedAtMs: 1},
		{Table: "wordbook", Key: "x", Data: []byte(`[1,2]`), UpdatedAtMs: 1},
		{Table: "wordbook", Key: "x", Data: []byte(`{}`), UpdatedAtMs: 0},
	}
	for i, c := range cases {
		if err := ValidateChange(c); err == nil {
			t.Fatalf("case %d should be rejected", i)
		}
	}
	if err := ValidateChange(SyncRecord{Table: "wordbook", Key: "x", Deleted: true, UpdatedAtMs: 1}); err != nil {
		t.Fatalf("tombstone without data should be valid: %v", err)
	}
}

func TestDeleteUserRemovesEverything(t *testing.T) {
	s := newTestStore(t)
	u, _ := s.Register("carol", "secret123", "")
	token, _ := s.CreateSession(u.ID)
	if _, _, err := s.Push(u.ID, []SyncRecord{{Table: "wordbook", Key: "a", Data: []byte(`{"a":1}`), UpdatedAtMs: 1}}); err != nil {
		t.Fatalf("push: %v", err)
	}
	if err := s.DeleteUser(u.ID, "wrong"); !errors.Is(err, ErrInvalidPassword) {
		t.Fatalf("want ErrInvalidPassword, got %v", err)
	}
	if err := s.DeleteUser(u.ID, "secret123"); err != nil {
		t.Fatalf("delete: %v", err)
	}
	if _, err := s.UserByToken(token); !errors.Is(err, ErrInvalidToken) {
		t.Fatalf("session should be removed: %v", err)
	}
	if _, err := s.Authenticate("carol", "secret123"); !errors.Is(err, ErrInvalidPassword) {
		t.Fatalf("user should be removed: %v", err)
	}
	// 同名可重新注册
	if _, err := s.Register("carol", "newpass1", ""); err != nil {
		t.Fatalf("re-register: %v", err)
	}
}

func TestPersistenceAcrossReopen(t *testing.T) {
	dir := t.TempDir()
	path := filepath.Join(dir, "persist.db")
	s1, err := Open(path)
	if err != nil {
		t.Fatalf("open: %v", err)
	}
	u, _ := s1.Register("dave", "secret123", "")
	token, _ := s1.CreateSession(u.ID)
	if _, _, err := s1.Push(u.ID, []SyncRecord{{Table: "wordbook", Key: "k", Data: []byte(`{"v":1}`), UpdatedAtMs: 10}}); err != nil {
		t.Fatalf("push: %v", err)
	}
	_ = s1.Close()

	s2, err := Open(path)
	if err != nil {
		t.Fatalf("reopen: %v", err)
	}
	defer s2.Close()
	if _, err := s2.UserByToken(token); err != nil {
		t.Fatalf("session should persist: %v", err)
	}
	changes, _, _, _, err := s2.Pull(u.ID, 0, 10)
	if err != nil || len(changes) != 1 {
		t.Fatalf("data should persist: %+v %v", changes, err)
	}
}

func TestProfileNicknameAndAvatar(t *testing.T) {
	s := newTestStore(t)
	u, err := s.Register("alice", "secret123", "  小 明  ")
	if err != nil {
		t.Fatalf("register: %v", err)
	}
	if u.Nickname != "小 明" || u.AvatarVersion != 0 {
		t.Fatalf("unexpected profile: %+v", u)
	}
	defaultU, err := s.Register("bob", "secret123", " ")
	if err != nil || defaultU.Nickname != "bob" {
		t.Fatalf("default nickname: %+v %v", defaultU, err)
	}
	if _, err := NormalizeNickname("a\nb"); !errors.Is(err, ErrInvalidNickname) {
		t.Fatalf("control char should be rejected: %v", err)
	}

	name := "新昵称"
	got, err := s.UpdateProfile(u.ID, &name, nil)
	if err != nil || got.Nickname != "新昵称" || got.AvatarVersion != 0 {
		t.Fatalf("update nickname: %+v %v", got, err)
	}
	got, err = s.UpdateProfile(u.ID, nil, &Avatar{ContentType: "image/jpeg", Data: []byte{0xff, 0xd8, 0xff}})
	if err != nil || got.Nickname != "新昵称" || got.AvatarVersion == 0 {
		t.Fatalf("set avatar: %+v %v", got, err)
	}
	av, err := s.Avatar(u.ID)
	if err != nil || string(av.Data) != "\xff\xd8\xff" {
		t.Fatalf("avatar read: %+v %v", av, err)
	}
	v1 := got.AvatarVersion
	got, err = s.UpdateProfile(u.ID, nil, &Avatar{})
	if err != nil || got.AvatarVersion != 0 {
		t.Fatalf("clear avatar: %+v %v", got, err)
	}
	if _, err := s.Avatar(u.ID); !errors.Is(err, ErrNotFound) {
		t.Fatalf("avatar should be gone: %v", err)
	}
	got, err = s.UpdateProfile(u.ID, nil, &Avatar{ContentType: "image/png", Data: []byte{0x89, 'P'}})
	if err != nil || got.AvatarVersion <= v1 {
		t.Fatalf("avatar version should be monotonic: %d <= %d", got.AvatarVersion, v1)
	}
	if err := s.DeleteUser(u.ID, "secret123"); err != nil {
		t.Fatalf("delete user: %v", err)
	}
	if _, err := s.Avatar(u.ID); !errors.Is(err, ErrNotFound) {
		t.Fatalf("avatar should be deleted with user: %v", err)
	}
}
