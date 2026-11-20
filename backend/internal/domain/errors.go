package domain

import "errors"

var (
	ErrUnauthorized        = errors.New("no autorizado")
	ErrForbidden           = errors.New("acceso denegado para este rol")
	ErrNotFound            = errors.New("recurso no encontrado")
	ErrValidation          = errors.New("datos de entrada inválidos")
	ErrConflict            = errors.New("conflicto de estado o duplicado")
	ErrInsufficientStock   = errors.New("stock insuficiente")
	ErrCreditLimitExceeded = errors.New("excede la línea de crédito del cliente")
	ErrMaxOperatorsReached = errors.New("límite máximo de 4 operadores alcanzado")
	ErrShiftAlreadyOpen    = errors.New("ya existe un turno de caja abierto")
	ErrNoOpenShift         = errors.New("no hay un turno de caja abierto")
	ErrInvalidSignature    = errors.New("firma HMAC inválida: posible fraude")
)
