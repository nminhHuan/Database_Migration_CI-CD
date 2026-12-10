#!/usr/bin/env bash
# ==============================================================================
# Kiểm tra quyền Learner Lab & đối chiếu tài nguyên Tuần 1 (Read-only)
# Project : db-migration-cicd
# Region  : us-east-1
# ==============================================================================
set -u

region="us-east-1"
project="db-migration-cicd"
bucket="${1:-}"

if ! command -v aws >/dev/null 2>&1; then
  printf '%s\n' 'Cần AWS CLI (hoặc AWS CloudShell) và phiên Learner Lab đang hoạt động.' >&2
  exit 1
fi

export AWS_PAGER=""
printf 'Thời gian : %s\nRegion    : %s\n' "$(date -Iseconds)" "$region"
account="$(aws sts get-caller-identity --region "$region" --query Account --output text)" || exit 1
printf 'Account ID: %s\n' "$account"

if [[ -z "$bucket" ]]; then
  bucket="${project}-artifacts-${account}-${region}"
fi

failed=0
check() {
  printf '\n--- %s ---\n' "$1"
  shift
  if ! aws --region "$region" "$@"; then
    failed=1
    printf '%s\n' 'Không đọc được kết quả. Xem lỗi của thao tác ở trên.' >&2
  fi
}

check 'LabRole (Arn & Trust Policy)' iam get-role --role-name LabRole \
  --query 'Role.{Name:RoleName,Arn:Arn,Trust:AssumeRolePolicyDocument}'
check 'LabInstanceProfile' iam get-instance-profile --instance-profile-name LabInstanceProfile \
  --query 'InstanceProfile.{Name:InstanceProfileName,Roles:Roles[].RoleName}'

check 'Default VPC' ec2 describe-vpcs --filters 'Name=isDefault,Values=true' \
  --query 'Vpcs[*].{VpcId:VpcId,Cidr:CidrBlock,IsDefault:IsDefault}'
check 'Security Groups dự án' ec2 describe-security-groups \
  --filters "Name=tag:Project,Values=$project" \
  --query 'SecurityGroups[*].{GroupId:GroupId,GroupName:GroupName,Ingress:IpPermissions,Tags:Tags}'

check 'Secrets Manager (chỉ metadata, không đọc mật khẩu)' secretsmanager list-secrets \
  --filters "Key=tag-key,Values=Project" "Key=tag-value,Values=$project" \
  --query 'SecretList[*].{Name:Name,ARN:ARN,LastChanged:LastChangedDate}'

check 'RDS PostgreSQL (quyền đọc Tuần 2)' rds describe-db-instances \
  --query 'DBInstances[*].{Id:DBInstanceIdentifier,Engine:Engine,Class:DBInstanceClass,Status:DBInstanceStatus}'
check 'CodeDeploy Applications (quyền đọc Tuần 2)' deploy list-applications \
  --query 'applications'
check 'CloudFormation Stacks (quyền đọc Tuần 3)' cloudformation list-stacks \
  --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE \
  --query 'StackSummaries[*].{Name:StackName,Status:StackStatus}'

if aws s3api head-bucket --bucket "$bucket" 2>/dev/null; then
  check "S3 Block Public Access ($bucket)" s3api get-public-access-block --bucket "$bucket"
  check "S3 Versioning ($bucket)" s3api get-bucket-versioning --bucket "$bucket"
  check "S3 Mã hóa ($bucket)" s3api get-bucket-encryption --bucket "$bucket"
  check "S3 Tags ($bucket)" s3api get-bucket-tagging --bucket "$bucket"
else
  printf '\n[Chú ý] Chưa tìm thấy S3 bucket: %s\n' "$bucket" >&2
  failed=1
fi

printf '\n%s\n' 'Hoàn tất kiểm tra read-only Tuần 1. Ghi nhận kết quả vào docs/baseline-tuan-1.md.'
exit "$failed"
