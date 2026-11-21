package application

import (
	"context"
	"fmt"
	"strings"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

type AuthUseCase struct {
	merchants domain.MerchantRepo
	users     domain.UserRepo
	audits    domain.AuditRepo
	baas      domain.LigoBaaSClient
	tokens    domain.TokenService
	hasher    domain.PasswordHasher
}

func NewAuthUseCase(
	merchants domain.MerchantRepo,
	users domain.UserRepo,
	audits domain.AuditRepo,
	baas domain.LigoBaaSClient,
	tokens domain.TokenService,
	hasher domain.PasswordHasher,
) *AuthUseCase {
	return &AuthUseCase{
		merchants: merchants,
		users:     users,
		audits:    audits,
		baas:      baas,
		tokens:    tokens,
		hasher:    hasher,
	}
}

type OnboardingInput struct {
	BusinessName  string             `json:"business_name"`
	OwnerName     string             `json:"owner_name"`
	OwnerDNI      string             `json:"owner_dni"`
	Phone         string             `json:"phone"`
	Email         string             `json:"email"`
	RUSCategory   domain.RUSCategory `json:"rus_category"`
	Username      string             `json:"username"`
	Password      string             `json:"password"`
	WithdrawalPIN string             `json:"withdrawal_pin"`
	KYCSelfieAck  bool               `json:"kyc_selfie_ack"`
}

type AuthSession struct {
	Token    string          `json:"token"`
	User     domain.User     `json:"user"`
	Merchant domain.Merchant `json:"merchant"`
}

func (uc *AuthUseCase) OnboardingRegister(ctx context.Context, in OnboardingInput) (AuthSession, error) {
	if !in.KYCSelfieAck {
		return AuthSession{}, fmt.Errorf("%w: debe completar la validación biométrica KYC (DNI + selfie)", domain.ErrValidation)
	}
	if strings.TrimSpace(in.Username) == "" || len(in.Password) < 4 || len(in.WithdrawalPIN) < 4 {
		return AuthSession{}, fmt.Errorf("%w: usuario, contraseña (>=4) y PIN de retiro (>=4) requeridos", domain.ErrValidation)
	}

	m := domain.Merchant{
		ID:           newID("mrc"),
		BusinessName: strings.TrimSpace(in.BusinessName),
		OwnerName:    strings.TrimSpace(in.OwnerName),
		OwnerDNI:     strings.TrimSpace(in.OwnerDNI),
		Phone:        strings.TrimSpace(in.Phone),
		Email:        strings.TrimSpace(in.Email),
		RUSCategory:  in.RUSCategory,
		KYCStatus:    "VERIFIED_SBS",
		CreatedAt:    time.Now().UTC(),
	}
	if err := m.Validate(); err != nil {
		return AuthSession{}, err
	}

	cci, err := uc.baas.ProvisionSegregatedAccount(ctx, m.OwnerDNI, m.BusinessName)
	if err != nil {
		return AuthSession{}, err
	}
	m.SegregatedCCI = cci

	pinHash, err := uc.hasher.Hash(in.WithdrawalPIN)
	if err != nil {
		return AuthSession{}, err
	}
	m.WithdrawalPINHash = pinHash

	passHash, err := uc.hasher.Hash(in.Password)
	if err != nil {
		return AuthSession{}, err
	}

	if err := uc.merchants.Create(ctx, m); err != nil {
		return AuthSession{}, err
	}

	owner := domain.User{
		ID:           newID("usr"),
		MerchantID:   m.ID,
		Username:     strings.TrimSpace(in.Username),
		FullName:     m.OwnerName,
		Role:         domain.RoleOwner,
		PasswordHash: passHash,
		Active:       true,
		CreatedAt:    time.Now().UTC(),
	}
	if err := uc.users.Create(ctx, owner); err != nil {
		return AuthSession{}, err
	}

	_ = uc.audits.Log(ctx, domain.AuditEvent{
		ID:         newID("aud"),
		MerchantID: m.ID,
		ActorID:    owner.ID,
		ActorRole:  owner.Role,
		Action:     "KYC_ONBOARDING_COMPLETED",
		Details:    fmt.Sprintf("Cuenta EEDE segregada provisionada con CCI %s", m.SegregatedCCI),
		CreatedAt:  time.Now().UTC(),
	})

	tok, err := uc.tokens.Issue(domain.AuthClaims{
		UserID:     owner.ID,
		MerchantID: m.ID,
		Role:       owner.Role,
		FullName:   owner.FullName,
	})
	if err != nil {
		return AuthSession{}, err
	}

	return AuthSession{Token: tok, User: owner, Merchant: m}, nil
}

func (uc *AuthUseCase) Login(ctx context.Context, username, password string) (AuthSession, error) {
	u, err := uc.users.GetByUsername(ctx, strings.TrimSpace(username))
	if err != nil || !u.Active {
		return AuthSession{}, domain.ErrUnauthorized
	}
	if !uc.hasher.Compare(u.PasswordHash, password) {
		return AuthSession{}, domain.ErrUnauthorized
	}
	m, err := uc.merchants.GetByID(ctx, u.MerchantID)
	if err != nil {
		return AuthSession{}, err
	}
	// Strip sensitive treasury info when a clerk logs in.
	if !u.IsOwner() {
		m.BalanceCents = 0
		m.SegregatedCCI = ""
	}
	tok, err := uc.tokens.Issue(domain.AuthClaims{
		UserID:     u.ID,
		MerchantID: u.MerchantID,
		Role:       u.Role,
		FullName:   u.FullName,
	})
	if err != nil {
		return AuthSession{}, err
	}
	return AuthSession{Token: tok, User: u, Merchant: m}, nil
}

type CreateOperatorInput struct {
	Username string `json:"username"`
	FullName string `json:"full_name"`
	Password string `json:"password"`
}

func (uc *AuthUseCase) CreateOperator(ctx context.Context, claims domain.AuthClaims, in CreateOperatorInput) (domain.User, error) {
	if claims.Role != domain.RoleOwner {
		return domain.User{}, domain.ErrForbidden
	}
	if strings.TrimSpace(in.Username) == "" || strings.TrimSpace(in.FullName) == "" || len(in.Password) < 4 {
		return domain.User{}, fmt.Errorf("%w: datos de operador incompletos", domain.ErrValidation)
	}
	count, err := uc.users.CountOperatorsByMerchant(ctx, claims.MerchantID)
	if err != nil {
		return domain.User{}, err
	}
	if count >= domain.MaxOperatorsPerMerchant {
		return domain.User{}, domain.ErrMaxOperatorsReached
	}
	hash, err := uc.hasher.Hash(in.Password)
	if err != nil {
		return domain.User{}, err
	}
	op := domain.User{
		ID:           newID("usr"),
		MerchantID:   claims.MerchantID,
		Username:     strings.TrimSpace(in.Username),
		FullName:     strings.TrimSpace(in.FullName),
		Role:         domain.RoleClerk,
		PasswordHash: hash,
		Active:       true,
		CreatedAt:    time.Now().UTC(),
	}
	if err := uc.users.Create(ctx, op); err != nil {
		return domain.User{}, err
	}
	_ = uc.audits.Log(ctx, domain.AuditEvent{
		ID:         newID("aud"),
		MerchantID: claims.MerchantID,
		ActorID:    claims.UserID,
		ActorRole:  claims.Role,
		Action:     "OPERATOR_CREATED",
		Details:    fmt.Sprintf("Operador %s (%s) creado con permisos limitados de mostrador", op.FullName, op.Username),
		CreatedAt:  time.Now().UTC(),
	})
	return op, nil
}

func (uc *AuthUseCase) ListOperators(ctx context.Context, claims domain.AuthClaims) ([]domain.User, error) {
	if claims.Role != domain.RoleOwner {
		return nil, domain.ErrForbidden
	}
	return uc.users.ListOperatorsByMerchant(ctx, claims.MerchantID)
}
