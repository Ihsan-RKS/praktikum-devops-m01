#!/usr/bin/env bash
# setup.sh - Otomasi penyiapan & verifikasi aplikasi (The First Way: Flow)
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="$APP_DIR/.venv"
PORT="${PORT:-5000}"

# shellcheck source=lib/common.sh
source "$APP_DIR/lib/common.sh"

log_info "Memulai setup.sh untuk aplikasi app-sentra..."

log_info "[1/5] Memeriksa prasyarat..."
command -v python3 >/dev/null || die "GAGAL: python3 tidak ditemukan." 1
python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3,10) else 1)' \
  || die "GAGAL: dibutuhkan Python 3.10 atau lebih baru." 1

log_info "[2/5] Menyiapkan virtual environment..."
if [ -d "$VENV_DIR" ]; then
  log_info "Virtual environment sudah ada di $VENV_DIR, dilewati."
else
  python3 -m venv "$VENV_DIR"
  log_info "Virtual environment baru dibuat di $VENV_DIR."
fi
# shellcheck source=/dev/null
source "$VENV_DIR/bin/activate"

log_info "[3/5] Memasang dependensi terkunci..."
pip install --quiet --upgrade pip
pip install --quiet -r "$APP_DIR/requirements.txt"

log_info "[4/5] Menjalankan aplikasi pada port $PORT..."
PORT="$PORT" python3 "$APP_DIR/src/app.py" &
APP_PID=$!
trap 'kill "$APP_PID" 2>/dev/null || true' EXIT
sleep 3

log_info "[5/5] Melakukan smoke test..."
if curl -fsS "http://127.0.0.1:$PORT/health" >/dev/null; then
  log_info "SUKSES: aplikasi berjalan dan lulus health check (PID $APP_PID)."
else
  die "GAGAL: aplikasi tidak merespons health check." 1
fi

log_info "Tekan Ctrl+C untuk menghentikan aplikasi."
wait "$APP_PID"
