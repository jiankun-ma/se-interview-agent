#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/terraform"
DESTROY_SCRIPT="${ROOT_DIR}/scripts/destroy_interview_env.sh"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/post_interview_cleanup.sh [--auto-approve] [--tfvars <path>] [--keep-key]

Description:
  1) 先调用 destroy_interview_env.sh 销毁云端资源
  2) 再清理本地 Terraform 状态和缓存文件，避免资源残留与敏感信息遗留
EOF
}

AUTO_APPROVE="false"
KEEP_KEY="false"
TFVARS_FILE="${TF_DIR}/terraform.tfvars"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --auto-approve)
      AUTO_APPROVE="true"
      shift
      ;;
    --keep-key)
      KEEP_KEY="true"
      shift
      ;;
    --tfvars)
      [[ $# -ge 2 ]] || { usage; exit 1; }
      TFVARS_FILE="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ ! -f "$DESTROY_SCRIPT" ]]; then
  echo "Destroy script not found: $DESTROY_SCRIPT" >&2
  exit 1
fi

destroy_args=(--tfvars "$TFVARS_FILE")
if [[ "$AUTO_APPROVE" == "true" ]]; then
  destroy_args+=(--auto-approve)
fi

bash "$DESTROY_SCRIPT" "${destroy_args[@]}"

echo "Cleaning Terraform local files ..."
rm -rf "${TF_DIR}/.terraform" \
       "${TF_DIR}/.terraform.lock.hcl" \
       "${TF_DIR}/terraform.tfstate" \
       "${TF_DIR}/terraform.tfstate.backup" \
       "${TF_DIR}/tfplan"

if [[ "$KEEP_KEY" != "true" ]]; then
  rm -f "${TF_DIR}/alluxio-interview.pem"
fi

echo "Cleanup completed."
