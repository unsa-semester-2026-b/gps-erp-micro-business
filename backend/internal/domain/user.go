package domain

import "time"

const MaxOperatorsPerMerchant = 4

// Role defines asymmetric RBAC permissions.
type Role string

const (
	RoleOwner Role = "OWNER"
	RoleClerk Role = "CLERK"
)

// User represents either the business owner (Titular) or a counter operator (Operador).
type User struct {
	ID           string    `json:"id"`
	MerchantID   string    `json:"merchant_id"`
	Username     string    `json:"username"`
	FullName     string    `json:"full_name"`
	Role         Role      `json:"role"`
	PasswordHash string    `json:"-"`
	Active       bool      `json:"active"`
	CreatedAt    time.Time `json:"created_at"`
}

func (u User) IsOwner() bool {
	return u.Role == RoleOwner
}
