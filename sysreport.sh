#!/usr/bin/env bash
#
# sysreport.sh - Laporan ringkas kondisi sistem (JOB 4)
#
# Mengotomasi pemeriksaan manual dari JOB 3: kapasitas disk, pemakaian
# memori, beban sistem, dan (opsional) status sebuah layanan systemd.
#
# Pemakaian:
#   ./sysreport.sh [-s NAMA_LAYANAN] [-o BERKAS_OUTPUT] [-h]
#
# Kode keluar:
#   0  Semua pemeriksaan berhasil dijalankan
#   1  Argumen tidak valid / opsi salah
#   2  Perkakas yang dibutuhkan tidak ditemukan di sistem
#   3  Layanan yang diminta tidak ditemukan atau tidak aktif

set -euo pipefail

readonly SCRIPT_NAME="${0##*/}"

# --- Fungsi logging terstruktur ---------------------------------------
log() {
  local level="$1"
  shift
  printf '[%s] [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$level" "$*"
}

log_info()  { log "INFO"  "$*"; }
log_warn()  { log "WARN"  "$*"; }
log_error() { log "ERROR" "$*" >&2; }

# Tangkap kegagalan tak terduga agar mudah dilacak baris penyebabnya.
trap 'log_error "Kegagalan tak terduga pada baris ${LINENO} (exit ${?})."' ERR

usage() {
  cat <<USAGE
Pemakaian: ${SCRIPT_NAME} [-s NAMA_LAYANAN] [-o BERKAS_OUTPUT] [-h]

  -s NAMA_LAYANAN   Nama unit systemd yang ingin diperiksa (opsional)
  -o BERKAS_OUTPUT  Simpan laporan ke berkas ini, selain ditampilkan di layar
  -h                Tampilkan bantuan ini

Kode keluar:
  0  Semua pemeriksaan berhasil dijalankan
  1  Argumen tidak valid / opsi salah
  2  Perkakas yang dibutuhkan tidak ditemukan di sistem
  3  Layanan yang diminta tidak ditemukan atau tidak aktif
USAGE
}

# --- Validasi dependensi ------------------------------------------------
check_dependencies() {
  local missing=0
  local tool
  for tool in df free uptime; do
    if ! command -v "$tool" >/dev/null 2>&1; then
      log_error "Perkakas '${tool}' tidak ditemukan di PATH."
      missing=1
    fi
  done
  return "$missing"
}

# --- Bagian-bagian laporan ----------------------------------------------
section_disk() {
  echo "--- Kapasitas Disk (df -h /) ---"
  df -h /
}

section_memory() {
  echo "--- Pemakaian Memori (free -h) ---"
  free -h
}

section_uptime() {
  echo "--- Waktu Aktif & Beban Sistem (uptime) ---"
  uptime
}

# Mengembalikan 0 bila layanan aktif, 3 bila tidak ditemukan/tidak aktif.
section_service() {
  local svc="$1"

  if ! command -v systemctl >/dev/null 2>&1; then
    log_warn "systemctl tidak tersedia (kemungkinan WSL2 tanpa systemd)."
    echo "--- Alternatif: proses yang cocok dengan '${svc}' ---"
    pgrep -af "$svc" || log_warn "Tidak ada proses yang cocok dengan '${svc}'."
    return 0
  fi

  echo "--- Status Layanan: ${svc} ---"
  if ! systemctl status "$svc" --no-pager 2>&1; then
    log_error "Layanan '${svc}' tidak ditemukan atau tidak aktif."
    return 3
  fi
}

# --- Program utama -------------------------------------------------------
main() {
  local service_name=""
  local output_file=""
  local opt

  log_info "Memulai ${SCRIPT_NAME}..."

  while getopts ":s:o:h" opt; do
    case "$opt" in
      s) service_name="$OPTARG" ;;
      o) output_file="$OPTARG" ;;
      h) usage; exit 0 ;;
      \?) log_error "Opsi tidak dikenal: -${OPTARG}"; usage; exit 1 ;;
      :)  log_error "Opsi -${OPTARG} membutuhkan argumen."; usage; exit 1 ;;
    esac
  done
  shift $((OPTIND - 1))

  if (( $# > 0 )); then
    log_error "Argumen tambahan tidak dikenali: $*"
    usage
    exit 1
  fi

  if ! check_dependencies; then
    exit 2
  fi

  local report
  report="$(
    echo "=== Laporan Sistem: $(date '+%F %T') ==="
    echo
    section_disk
    echo
    section_memory
    echo
    section_uptime
  )"

  local status=0
  if [[ -n "$service_name" ]]; then
    local svc_report=""
    if svc_report="$(section_service "$service_name")"; then
      report+=$'\n\n'"${svc_report}"
    else
      status=$?
      report+=$'\n\n'"${svc_report}"
    fi
  fi

  if [[ -n "$output_file" ]]; then
    printf '%s\n' "$report" | tee "$output_file"
  else
    printf '%s\n' "$report"
  fi

  exit "$status"
}

main "$@"
