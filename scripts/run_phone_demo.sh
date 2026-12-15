#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="/home/alvaro9rqc/develop/flutter/bin:$PATH"

PORT="${PORT:-8080}"
DB_PATH="${DB_PATH:-/tmp/microerp_phone_demo.db}"
RESET_DB="${RESET_DB:-1}"
NO_MIRROR=0
DEVICE_ID="${DEVICE_ID:-}"

for arg in "$@"; do
  case "$arg" in
    --reset-db) RESET_DB=1 ;;
    --keep-db) RESET_DB=0 ;;
    --no-mirror) NO_MIRROR=1 ;;
    *) DEVICE_ID="$arg" ;;
  esac
done

# 1. Detectar celular Android conectado por USB-C (priorizando dispositivos físicos sobre emuladores)
if [[ -z "$DEVICE_ID" ]]; then
  DEVICE_ID="$(adb devices | awk 'NR>1 && $2=="device" && $1 !~ /^emulator-/ {print $1; exit}')"
fi
if [[ -z "$DEVICE_ID" ]]; then
  DEVICE_ID="$(adb devices | awk 'NR>1 && $2=="device" {print $1; exit}')"
fi
if [[ -z "$DEVICE_ID" ]]; then
  echo "ERROR: No se detectó ningún dispositivo Android por ADB. Conecta tu celular con Depuración USB activada." >&2
  exit 1
fi

echo "==> Dispositivo Android detectado: $DEVICE_ID"

# 2. Verificar/instalar scrcpy para ver y controlar la pantalla del celular en el PC
if [[ "$NO_MIRROR" -eq 0 ]] && ! command -v scrcpy >/dev/null 2>&1; then
  echo "==> 'scrcpy' no está instalado. Instalando desde repositorios oficiales (Arch/EndeavourOS)..."
  if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed scrcpy
  else
    echo "ADVERTENCIA: Instala 'scrcpy' manualmente para proyectar la pantalla del celular." >&2
    NO_MIRROR=1
  fi
fi

BACKEND_PID=""
SCRCPY_PID=""

cleanup() {
  echo ""
  echo "==> Cerrando procesos de demostración..."
  [[ -n "$SCRCPY_PID" ]] && kill "$SCRCPY_PID" 2>/dev/null || true
  [[ -n "$BACKEND_PID" ]] && kill "$BACKEND_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

# 3. Compilar (si falta) y levantar el backend Go
if [[ "$RESET_DB" -eq 1 ]]; then
  rm -f "${DB_PATH}"*
fi

echo "==> Compilando e iniciando backend Go en :$PORT (DB: $DB_PATH)..."
(cd "$ROOT_DIR/backend" && go build -o bin/microerp-server ./cmd/server)
"$ROOT_DIR/backend/bin/microerp-server" -addr ":$PORT" -db "$DB_PATH" -seed > /tmp/microerp_phone_backend.log 2>&1 &
BACKEND_PID=$!

for _ in $(seq 1 30); do
  if curl -fsS "http://127.0.0.1:$PORT/health" >/dev/null 2>&1; then
    break
  fi
  sleep 0.3
done
curl -fsS "http://127.0.0.1:$PORT/health"
echo ""

# 4. Túnel USB-C para que el celular alcance el backend Go vía 127.0.0.1:$PORT
echo "==> Configurando túnel USB-C (adb reverse tcp:$PORT tcp:$PORT)..."
adb -s "$DEVICE_ID" reverse "tcp:$PORT" "tcp:$PORT"

# 5. Proyectar pantalla del celular en la computadora
if [[ "$NO_MIRROR" -eq 0 ]] && command -v scrcpy >/dev/null 2>&1; then
  echo "==> Abriendo espejo de pantalla con scrcpy..."
  scrcpy -s "$DEVICE_ID" --window-title="Micro-ERP POS ($DEVICE_ID)" --stay-awake > /tmp/scrcpy_phone.log 2>&1 &
  SCRCPY_PID=$!
fi

# 6. Ejecutar la app Flutter directamente en el celular conectado por USB-C
echo "==> Ejecutando Flutter en $DEVICE_ID conectado a http://127.0.0.1:$PORT ..."
echo "    (Credenciales demo: titular/1234 | cajero1/1234 | PIN PayOut: 4321)"
cd "$ROOT_DIR/mobile_app"
flutter run -d "$DEVICE_ID" --dart-define="API_URL=http://127.0.0.1:$PORT"
