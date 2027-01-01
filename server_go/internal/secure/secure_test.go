package secure

import "testing"

func TestHashAndVerifyPassword(t *testing.T) {
	h, err := HashPassword("secret123")
	if err != nil {
		t.Fatalf("hash: %v", err)
	}
	if h == "secret123" || len(h) < 40 {
		t.Fatalf("unexpected hash: %q", h)
	}
	if !VerifyPassword("secret123", h) {
		t.Fatal("correct password rejected")
	}
	if VerifyPassword("secret124", h) {
		t.Fatal("wrong password accepted")
	}
	if VerifyPassword("secret123", "garbage") || VerifyPassword("secret123", "argon2id$v=19$m=0,t=2,p=1$aa$bb") {
		t.Fatal("malformed hash accepted")
	}
	h2, _ := HashPassword("secret123")
	if h == h2 {
		t.Fatal("hashes should be salted")
	}
}

func TestTokensAndIDs(t *testing.T) {
	a, err := RandomToken()
	if err != nil || len(a) < 40 {
		t.Fatalf("token: %q %v", a, err)
	}
	b, _ := RandomToken()
	if a == b {
		t.Fatal("tokens should differ")
	}
	if HashToken(a) == a || len(HashToken(a)) != 64 {
		t.Fatal("token hash wrong")
	}
	id, err := RandomID()
	if err != nil || len(id) != 24 {
		t.Fatalf("id: %q %v", id, err)
	}
}
