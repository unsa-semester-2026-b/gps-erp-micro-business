package auth

import (
	"crypto/hmac"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"strings"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

type Service struct {
	jwtSecret []byte
}

func NewService(jwtSecret string) *Service {
	if jwtSecret == "" {
		jwtSecret = "gps-microerp-dev-secret-2026"
	}
	return &Service{jwtSecret: []byte(jwtSecret)}
}

func (s *Service) Hash(raw string) (string, error) {
	salt := make([]byte, 8)
	if _, err := rand.Read(salt); err != nil {
		return "", err
	}
	sum := sha256.Sum256(append(salt, []byte(raw)...))
	return hex.EncodeToString(salt) + ":" + hex.EncodeToString(sum[:]), nil
}

func (s *Service) Compare(hashed, raw string) bool {
	parts := strings.Split(hashed, ":")
	if len(parts) != 2 {
		return false
	}
	salt, err := hex.DecodeString(parts[0])
	if err != nil {
		return false
	}
	expected, err := hex.DecodeString(parts[1])
	if err != nil {
		return false
	}
	sum := sha256.Sum256(append(salt, []byte(raw)...))
	return hmac.Equal(sum[:], expected)
}

type jwtPayload struct {
	domain.AuthClaims
	Exp int64 `json:"exp"`
}

func (s *Service) Issue(claims domain.AuthClaims) (string, error) {
	header := base64.RawURLEncoding.EncodeToString([]byte(`{"alg":"HS256","typ":"JWT"}`))
	payloadBytes, err := json.Marshal(jwtPayload{
		AuthClaims: claims,
		Exp:        time.Now().Add(24 * time.Hour).Unix(),
	})
	if err != nil {
		return "", err
	}
	body := base64.RawURLEncoding.EncodeToString(payloadBytes)
	signingInput := header + "." + body
	mac := hmac.New(sha256.New, s.jwtSecret)
	mac.Write([]byte(signingInput))
	sig := base64.RawURLEncoding.EncodeToString(mac.Sum(nil))
	return signingInput + "." + sig, nil
}

func (s *Service) Verify(token string) (domain.AuthClaims, error) {
	parts := strings.Split(token, ".")
	if len(parts) != 3 {
		return domain.AuthClaims{}, fmt.Errorf("%w: token malformado", domain.ErrUnauthorized)
	}
	signingInput := parts[0] + "." + parts[1]
	mac := hmac.New(sha256.New, s.jwtSecret)
	mac.Write([]byte(signingInput))
	expectedSig := mac.Sum(nil)

	gotSig, err := base64.RawURLEncoding.DecodeString(parts[2])
	if err != nil || !hmac.Equal(gotSig, expectedSig) {
		return domain.AuthClaims{}, fmt.Errorf("%w: firma de token inválida", domain.ErrUnauthorized)
	}

	payloadJSON, err := base64.RawURLEncoding.DecodeString(parts[1])
	if err != nil {
		return domain.AuthClaims{}, domain.ErrUnauthorized
	}
	var p jwtPayload
	if err := json.Unmarshal(payloadJSON, &p); err != nil {
		return domain.AuthClaims{}, domain.ErrUnauthorized
	}
	if time.Now().Unix() > p.Exp {
		return domain.AuthClaims{}, fmt.Errorf("%w: sesión expirada", domain.ErrUnauthorized)
	}
	return p.AuthClaims, nil
}
