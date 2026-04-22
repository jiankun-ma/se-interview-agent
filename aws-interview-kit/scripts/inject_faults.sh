#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  inject_faults.sh net-delay <iface> [delay_ms]
  inject_faults.sh disk-io <target_file>
  inject_faults.sh cpu [workers] [seconds]
  inject_faults.sh clear <iface>

Examples:
  sudo ./inject_faults.sh net-delay eth0 100
  sudo ./inject_faults.sh disk-io /data/loadtest.bin
  sudo ./inject_faults.sh cpu 4 600
  sudo ./inject_faults.sh clear eth0
EOF
}

require_root() {
  if [[ ${EUID} -ne 0 ]]; then
    echo "This script must run as root." >&2
    exit 1
  fi
}

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing command: $1" >&2
    exit 1
  fi
}

net_delay() {
  local iface="$1"
  local delay_ms="${2:-100}"

  require_cmd tc
  tc qdisc replace dev "$iface" root netem delay "${delay_ms}ms"
  echo "Applied ${delay_ms}ms delay on $iface"
}

disk_io() {
  local target_file="$1"

  require_cmd fio
  fio \
    --name=loadtest \
    --filename="$target_file" \
    --size=10G \
    --ioengine=libaio \
    --rw=randwrite \
    --bs=4k \
    --direct=1 \
    --numjobs=4 \
    --runtime=600 \
    --time_based
}

cpu_stress() {
  local workers="${1:-4}"
  local seconds="${2:-600}"

  require_cmd stress-ng
  stress-ng --cpu "$workers" --timeout "$seconds"
}

clear_fault() {
  local iface="$1"

  require_cmd tc
  tc qdisc del dev "$iface" root >/dev/null 2>&1 || true
  echo "Cleared qdisc rules on $iface"
}

main() {
  if [[ $# -lt 1 ]]; then
    usage
    exit 1
  fi

  require_root

  case "$1" in
    net-delay)
      [[ $# -ge 2 ]] || { usage; exit 1; }
      net_delay "$2" "${3:-100}"
      ;;
    disk-io)
      [[ $# -ge 2 ]] || { usage; exit 1; }
      disk_io "$2"
      ;;
    cpu)
      cpu_stress "${2:-4}" "${3:-600}"
      ;;
    clear)
      [[ $# -ge 2 ]] || { usage; exit 1; }
      clear_fault "$2"
      ;;
    *)
      usage
      exit 1
      ;;
  esac
}

main "$@"