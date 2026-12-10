#!/usr/bin/env bash
# ==============================================================================
# Week 1 Foundation Setup Script (AWS Academy Learner Lab - us-east-1)
# Project : db-migration-cicd
# Owner   : NguyenMinhHuan-24110220
# Mục đích:
#   1. Xác minh danh tính AWS & kiểm tra LabRole / LabInstanceProfile (KHÔNG tạo IAM mới)
#   2. Kiểm tra Default VPC & Subnets tại us-east-1
#   3. Tạo 2 Security Groups tách biệt: ec2-sg và rds-sg (5432 chỉ từ ec2-sg)
#   4. Tạo S3 Artifact Bucket (Versioning + Encryption + Block Public Access + Tags)
#   5. Tạo khung Secrets Manager cho dev & prod (mật khẩu sinh ngẫu nhiên tại runtime)
# ==============================================================================
set -euo pipefail

export AWS_DEFAULT_REGION="us-east-1"
REGION="us-east-1"
PROJECT_TAG="db-migration-cicd"
OWNER_TAG="NguyenMinhHuan-24110220"

# Tùy chọn: truyền CIDR IP của bạn nếu muốn mở cổng SSH/HTTP test từ máy cá nhân, ví dụ:
#   ADMIN_CIDR="203.0.113.10/32" bash scripts/aws/week1_foundation.sh
ADMIN_CIDR="${ADMIN_CIDR:-}"

TMP_DIR="$(mktemp -d)"
chmod 700 "${TMP_DIR}"
cleanup() {
  rm -rf "${TMP_DIR}"
}
trap cleanup EXIT

log() {
  printf '[%s] %s\n' "$(date -u '+%Y-%m-%d %H:%M:%S UTC')" "$*"
}

log "=== 1. Kiem tra AWS Caller Identity & Region ==="
ACCOUNT_ID="$(aws sts get-caller-identity --region "${REGION}" --query 'Account' --output text)"
CALLER_ARN="$(aws sts get-caller-identity --region "${REGION}" --query 'Arn' --output text)"
log "Account ID : ${ACCOUNT_ID}"
log "Caller ARN : ${CALLER_ARN}"
log "Region     : ${REGION}"

log "=== 2. Xac minh IAM LabRole & LabInstanceProfile (Khong tao IAM moi) ==="
LAB_ROLE_ARN="$(aws iam get-role --role-name LabRole --query 'Role.Arn' --output text)"
LAB_PROFILE_ARN="$(aws iam get-instance-profile --instance-profile-name LabInstanceProfile --query 'InstanceProfile.Arn' --output text)"
log "LabRole Arn           : ${LAB_ROLE_ARN}"
log "LabInstanceProfile Arn: ${LAB_PROFILE_ARN}"

log "=== 3. Kiem tra Default VPC & Subnets tai ${REGION} ==="
VPC_ID="$(aws ec2 describe-vpcs \
  --region "${REGION}" \
  --filters "Name=isDefault,Values=true" \
  --query 'Vpcs[0].VpcId' \
  --output text)"

if [[ -z "${VPC_ID}" || "${VPC_ID}" == "None" ]]; then
  echo "ERROR: Khong tim thay Default VPC trong ${REGION}." >&2
  exit 1
fi
log "Default VPC ID: ${VPC_ID}"

aws ec2 describe-subnets \
  --region "${REGION}" \
  --filters "Name=vpc-id,Values=${VPC_ID}" \
  --query 'Subnets[*].[SubnetId,AvailabilityZone,CidrBlock,MapPublicIpOnLaunch]' \
  --output table

ensure_sg() {
  local sg_name="$1"
  local sg_desc="$2"
  local env_tag="$3"
  local sg_id

  sg_id="$(aws ec2 describe-security-groups \
    --region "${REGION}" \
    --filters "Name=vpc-id,Values=${VPC_ID}" "Name=group-name,Values=${sg_name}" \
    --query 'SecurityGroups[0].GroupId' \
    --output text)"

  if [[ -z "${sg_id}" || "${sg_id}" == "None" ]]; then
    sg_id="$(aws ec2 create-security-group \
      --region "${REGION}" \
      --group-name "${sg_name}" \
      --description "${sg_desc}" \
      --vpc-id "${VPC_ID}" \
      --tag-specifications "ResourceType=security-group,Tags=[{Key=Name,Value=${sg_name}},{Key=Project,Value=${PROJECT_TAG}},{Key=Owner,Value=${OWNER_TAG}},{Key=Environment,Value=${env_tag}}]" \
      --query 'GroupId' \
      --output text)"
    log "Created Security Group ${sg_name}: ${sg_id}" >&2
  else
    aws ec2 create-tags \
      --region "${REGION}" \
      --resources "${sg_id}" \
      --tags "Key=Name,Value=${sg_name}" "Key=Project,Value=${PROJECT_TAG}" "Key=Owner,Value=${OWNER_TAG}" "Key=Environment,Value=${env_tag}"
    log "Security Group ${sg_name} da ton tai: ${sg_id}" >&2
  fi

  printf '%s' "${sg_id}"
}

log "=== 4. Tao & cau hinh Security Groups (EC2-SG & RDS-SG) ==="
EC2_SG_ID="$(ensure_sg "${PROJECT_TAG}-ec2-sg" "EC2 app & Liquibase runner SG" "shared")"
RDS_SG_ID="$(ensure_sg "${PROJECT_TAG}-rds-sg" "RDS PostgreSQL isolated SG (only from EC2 SG)" "shared")"

if [[ -n "${ADMIN_CIDR}" ]]; then
  aws ec2 authorize-security-group-ingress \
    --region "${REGION}" \
    --group-id "${EC2_SG_ID}" \
    --protocol tcp --port 22 --cidr "${ADMIN_CIDR}" 2>/dev/null || true
  aws ec2 authorize-security-group-ingress \
    --region "${REGION}" \
    --group-id "${EC2_SG_ID}" \
    --protocol tcp --port 5000 --cidr "${ADMIN_CIDR}" 2>/dev/null || true
  log "Da mo cong 22 & 5000 tren ${EC2_SG_ID} cho ADMIN_CIDR=${ADMIN_CIDR}"
else
  log "ADMIN_CIDR khong duoc dat: giu EC2-SG o trang thai dong inbound (co the them IP/32 sau khi test EC2)."
fi

# Chi cho phep EC2-SG ket noi toi PostgreSQL port 5432 tren RDS-SG (KHONG mo 0.0.0.0/0)
aws ec2 authorize-security-group-ingress \
  --region "${REGION}" \
  --group-id "${RDS_SG_ID}" \
  --protocol tcp \
  --port 5432 \
  --source-group "${EC2_SG_ID}" 2>/dev/null || true
log "Da cau hinh ${RDS_SG_ID}: chi cho phep TCP 5432 tu ${EC2_SG_ID}"

log "=== 5. Tao S3 Artifact Bucket cho CodeDeploy Bundles ==="
BUCKET_NAME="${PROJECT_TAG}-artifacts-${ACCOUNT_ID}-${REGION}"

if aws s3api head-bucket --bucket "${BUCKET_NAME}" 2>/dev/null; then
  log "S3 Bucket da ton tai: ${BUCKET_NAME}"
else
  aws s3api create-bucket \
    --bucket "${BUCKET_NAME}" \
    --region "${REGION}"
  log "Created S3 Bucket: ${BUCKET_NAME}"
fi

aws s3api put-public-access-block \
  --bucket "${BUCKET_NAME}" \
  --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

aws s3api put-bucket-versioning \
  --bucket "${BUCKET_NAME}" \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
  --bucket "${BUCKET_NAME}" \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

aws s3api put-bucket-tagging \
  --bucket "${BUCKET_NAME}" \
  --tagging "TagSet=[{Key=Project,Value=${PROJECT_TAG}},{Key=Owner,Value=${OWNER_TAG}},{Key=Environment,Value=shared}]"

log "Da bat PublicAccessBlock, Versioning, AES256 Encryption & Tags cho ${BUCKET_NAME}"

ensure_db_secret() {
  local env_name="$1"
  local secret_name="${PROJECT_TAG}/${env_name}/db"
  local secret_file="${TMP_DIR}/${env_name}_secret.json"
  local rand_pw

  if aws secretsmanager describe-secret --region "${REGION}" --secret-id "${secret_name}" >/dev/null 2>&1; then
    log "Secret da ton tai: ${secret_name} (giu nguyen gia tri hien tai)"
    aws secretsmanager tag-resource \
      --region "${REGION}" \
      --secret-id "${secret_name}" \
      --tags "Key=Project,Value=${PROJECT_TAG}" "Key=Owner,Value=${OWNER_TAG}" "Key=Environment,Value=${env_name}"
    return 0
  fi

  # Sinh mat khau ngau nhien qua AWS Secrets Manager (khong bao gio hardcode trong code)
  rand_pw="$(aws secretsmanager get-random-password \
    --region "${REGION}" \
    --password-length 24 \
    --exclude-punctuation \
    --output text)"

  umask 077
  cat > "${secret_file}" <<EOF
{
  "engine": "postgres",
  "host": "PENDING_RDS_${env_name^^}_ENDPOINT",
  "port": 5432,
  "dbname": "appdb_${env_name}",
  "username": "dbadmin_${env_name}",
  "password": "${rand_pw}"
}
EOF
  chmod 600 "${secret_file}"

  aws secretsmanager create-secret \
    --region "${REGION}" \
    --name "${secret_name}" \
    --description "PostgreSQL credentials for ${PROJECT_TAG} (${env_name})" \
    --secret-string "file://${secret_file}" \
    --tags "Key=Project,Value=${PROJECT_TAG}" "Key=Owner,Value=${OWNER_TAG}" "Key=Environment,Value=${env_name}" >/dev/null

  rm -f "${secret_file}"
  log "Created Secret ${secret_name} (host se duoc cap nhat khi tao RDS o Tuan 2)"
}

log "=== 6. Khoi tao Secrets Manager cho dev & prod ==="
ensure_db_secret "dev"
ensure_db_secret "prod"

log "=== HOAN TAT NEN TANG TUAN 1 ==="
log "Tong hop tai nguyen:"
log "  Account ID : ${ACCOUNT_ID}"
log "  Region     : ${REGION}"
log "  Default VPC: ${VPC_ID}"
log "  EC2 SG     : ${EC2_SG_ID}"
log "  RDS SG     : ${RDS_SG_ID}"
log "  S3 Bucket  : ${BUCKET_NAME}"
log "  Secrets    : ${PROJECT_TAG}/dev/db , ${PROJECT_TAG}/prod/db"
