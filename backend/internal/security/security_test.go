package security

import (
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
)

func TestArgon2idHashAndVerify(t *testing.T) {
	pw := "MoneSaSecure!2026"
	hash, err := HashPassword(pw)
	if err != nil {
		t.Fatalf("HashPassword failed: %v", err)
	}
	if !strings.HasPrefix(hash, "$argon2id$v=19$") {
		t.Fatalf("unexpected hash format: %s", hash)
	}

	ok, err := VerifyPassword(pw, hash)
	if err != nil || !ok {
		t.Fatalf("expected password to verify, got ok=%v err=%v", ok, err)
	}

	bad, err := VerifyPassword("WrongPassword", hash)
	if err != nil {
		t.Fatalf("unexpected error verifying wrong password: %v", err)
	}
	if bad {
		t.Fatalf("expected wrong password to fail verification")
	}
}

func TestTokenManagerGenerateAndVerify(t *testing.T) {
	mgr := NewTokenManager("super-secret-test-key-with-more-than-32-chars", 15*time.Minute, 7*24*time.Hour)
	userID := uuid.New()

	token, _, err := mgr.GenerateAccessToken(userID, "YoubelMonesa")
	if err != nil {
		t.Fatalf("GenerateAccessToken failed: %v", err)
	}

	claims, err := mgr.VerifyAccessToken(token)
	if err != nil {
		t.Fatalf("VerifyAccessToken failed: %v", err)
	}
	if claims.UserID != userID || claims.Username != "YoubelMonesa" {
		t.Fatalf("unexpected claims: %+v", claims)
	}

	raw, hash, err := GenerateOpaqueRefreshToken()
	if err != nil || raw == "" || hash == "" || raw == hash {
		t.Fatalf("invalid opaque refresh token output")
	}
	if HashToken(raw) != hash {
		t.Fatalf("refresh token hash mismatch")
	}
}
