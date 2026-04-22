#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/terraform"
TFVARS_FILE="${TF_DIR}/terraform.tfvars"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/provision_interview_env.sh [--auto-approve] [--tfvars <path>]

Description:
  1) 从 tfvars 读取 aws_access_key/aws_secret_key/aws_session_token
  2) 如果 tfvars 凭证为空，则回退到本机 AWS 环境变量或 AWS_PROFILE
  3) 执行 terraform init + terraform apply
EOF
}

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing command: $1" >&2
    exit 1
  fi
}

trim() {
  local value="$1"
  value="${value#${value%%[![:space:]]*}}"
  value="${value%${value##*[![:space:]]}}"
  printf '%s' "$value"
}

read_tfvar() {
  local key="$1"
  local value

  value="$(awk -F'=' -v k="$key" '
    $0 ~ "^[[:space:]]*"k"[[:space:]]*=" {
      v=$2
      sub(/^[[:space:]]+/, "", v)
      sub(/[[:space:]]+$/, "", v)
      gsub(/^"|"$/, "", v)
      print v
      exit
    }
  ' "$TFVARS_FILE")"

  trim "$value"
}

AUTO_APPROVE="false"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --auto-approve)
      AUTO_APPROVE="true"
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

require_cmd terraform
require_cmd aws

if [[ ! -f "$TFVARS_FILE" ]]; then
  echo "tfvars file not found: $TFVARS_FILE" >&2
  echo "Tip: cp ${TF_DIR}/terraform.tfvars.example ${TFVARS_FILE}" >&2
  exit 1
fi

ORIG_AWS_ACCESS_KEY_ID="${AWS_ACCESS_KEY_ID:-}"
ORIG_AWS_SECRET_ACCESS_KEY="${AWS_SECRET_ACCESS_KEY:-}"
ORIG_AWS_SESSION_TOKEN="${AWS_SESSION_TOKEN:-}"

AWS_ACCESS_KEY_ID="$(read_tfvar aws_access_key)"
AWS_SECRET_ACCESS_KEY="$(read_tfvar aws_secret_key)"
AWS_SESSION_TOKEN="$(read_tfvar aws_session_token)"

if [[ -n "$AWS_ACCESS_KEY_ID" && -n "$AWS_SECRET_ACCESS_KEY" ]]; then
  export AWS_ACCESS_KEY_ID="$AWS_ACCESS_KEY_ID"
  export AWS_SECRET_ACCESS_KEY="$AWS_SECRET_ACCESS_KEY"
  if [[ -n "$AWS_SESSION_TOKEN" ]]; then
    export AWS_SESSION_TOKEN="$AWS_SESSION_TOKEN"
  fi

  if aws sts get-caller-identity >/dev/null 2>&1; then
    echo "Using AWS credentials from tfvars."
  else
    echo "Credentials in tfvars are invalid, fallback to environment/AWS profile ..."
    if [[ -n "$ORIG_AWS_ACCESS_KEY_ID" ]]; then
      export AWS_ACCESS_KEY_ID="$ORIG_AWS_ACCESS_KEY_ID"
    else
      unset AWS_ACCESS_KEY_ID
    fi

    if [[ -n "$ORIG_AWS_SECRET_ACCESS_KEY" ]]; then
      export AWS_SECRET_ACCESS_KEY="$ORIG_AWS_SECRET_ACCESS_KEY"
    else
      unset AWS_SECRET_ACCESS_KEY
    fi

    if [[ -n "$ORIG_AWS_SESSION_TOKEN" ]]; then
      export AWS_SESSION_TOKEN="$ORIG_AWS_SESSION_TOKEN"
    else
      unset AWS_SESSION_TOKEN
    fi

    if ! aws sts get-caller-identity >/dev/null 2>&1; then
      echo "No usable AWS credentials found." >&2
      echo "Please fill valid aws_access_key/aws_secret_key in $TFVARS_FILE or configure AWS_PROFILE." >&2
      exit 1
    fi
  fi
else
  echo "tfvars credentials are empty, trying environment/AWS profile ..."
  if ! aws sts get-caller-identity >/dev/null 2>&1; then
    echo "No usable AWS credentials found." >&2
    echo "Please fill aws_access_key/aws_secret_key in $TFVARS_FILE or set AWS_PROFILE/AWS_ACCESS_KEY_ID/AWS_SECRET_ACCESS_KEY." >&2
    exit 1
  fi
fi

echo "Using tfvars: $TFVARS_FILE"
echo "Running terraform init ..."
terraform -chdir="$TF_DIR" init

echo "Running terraform apply ..."
if [[ "$AUTO_APPROVE" == "true" ]]; then
  terraform -chdir="$TF_DIR" apply -var-file="$TFVARS_FILE" -auto-approve
else
  terraform -chdir="$TF_DIR" apply -var-file="$TFVARS_FILE"
fi

echo "Provision completed."
