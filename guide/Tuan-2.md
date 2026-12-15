# Hướng dẫn thực hành Tuần 2 — Triển khai lõi trên AWS Learner Lab

Tài liệu này hướng dẫn từng bước để bạn triển khai Tuần 2 trên **AWS Academy Learner Lab (`us-east-1`)**, khớp với bộ code `app/`, `liquibase/`, `scripts/` và `appspec.yml` trong repo.

> **Lưu ý chi phí:** RDS và EC2 tính phí theo giờ chạy. Hãy hoàn thành phần code trong repo trước, khi bật Lab lên thì chạy liền mạch và **Stop cả EC2 + RDS** ngay khi xong buổi làm việc.

---

## Phần A — Dựng 2 RDS PostgreSQL (`dev` & `prod`) + Cập nhật Secrets Manager

Mở **AWS CloudShell** tại region `us-east-1` (nơi đã có `db-migration-cicd-rds-sg` và 2 secrets từ Tuần 1).

### 1. Lấy mật khẩu hiện tại từ Secrets Manager (hoặc đặt mật khẩu mới nếu muốn)

Kiểm tra nhanh secret `dev` và `prod` đang có:

```bash
aws secretsmanager get-secret-value --region us-east-1 --secret-id db-migration-cicd/dev/db --query SecretString --output text
aws secretsmanager get-secret-value --region us-east-1 --secret-id db-migration-cicd/prod/db --query SecretString --output text
```

### 2. Tạo 2 RDS PostgreSQL (`db.t3.micro`, Single-AZ, `20 GiB gp3`)

Lấy `RDS_SG_ID` từ Tuần 1 (hoặc dùng đúng ID `sg-0ba3fcf18c7851220` trong `docs/baseline-tuan-1.md`):

```bash
RDS_SG_ID=$(aws ec2 describe-security-groups \
  --region us-east-1 \
  --filters "Name=group-name,Values=db-migration-cicd-rds-sg" \
  --query "SecurityGroups[0].GroupId" --output text)
echo "RDS_SG_ID=$RDS_SG_ID"
```

Tạo RDS `dev` và `prod` (thay `<DEV_PASS>` và `<PROD_PASS>` bằng mật khẩu khớp với Secrets Manager của bạn):

```bash
aws rds create-db-instance \
  --region us-east-1 \
  --db-instance-identifier db-migration-cicd-dev-db \
  --db-instance-class db.t3.micro \
  --engine postgres \
  --master-username dbadmin \
  --master-user-password "<DEV_PASS>" \
  --allocated-storage 20 \
  --storage-type gp3 \
  --db-name appdb \
  --vpc-security-group-ids "$RDS_SG_ID" \
  --no-multi-az \
  --no-publicly-accessible \
  --backup-retention-period 1 \
  --tags Key=Project,Value=db-migration-cicd Key=Owner,Value=NguyenMinhHuan-24110220 Key=Environment,Value=dev

aws rds create-db-instance \
  --region us-east-1 \
  --db-instance-identifier db-migration-cicd-prod-db \
  --db-instance-class db.t3.micro \
  --engine postgres \
  --master-username dbadmin \
  --master-user-password "<PROD_PASS>" \
  --allocated-storage 20 \
  --storage-type gp3 \
  --db-name appdb \
  --vpc-security-group-ids "$RDS_SG_ID" \
  --no-multi-az \
  --no-publicly-accessible \
  --backup-retention-period 1 \
  --tags Key=Project,Value=db-migration-cicd Key=Owner,Value=NguyenMinhHuan-24110220 Key=Environment,Value=prod
```

Chờ khoảng 5–8 phút để RDS chuyển sang trạng thái `available`, rồi lấy endpoint thật:

```bash
DEV_ENDPOINT=$(aws rds describe-db-instances --region us-east-1 --db-instance-identifier db-migration-cicd-dev-db --query "DBInstances[0].Endpoint.Address" --output text)
PROD_ENDPOINT=$(aws rds describe-db-instances --region us-east-1 --db-instance-identifier db-migration-cicd-prod-db --query "DBInstances[0].Endpoint.Address" --output text)
echo "DEV=$DEV_ENDPOINT"
echo "PROD=$PROD_ENDPOINT"
```

### 3. Cập nhật endpoint thật vào Secrets Manager

```bash
aws secretsmanager update-secret \
  --region us-east-1 \
  --secret-id db-migration-cicd/dev/db \
  --secret-string "{\"username\":\"dbadmin\",\"password\":\"<DEV_PASS>\",\"host\":\"${DEV_ENDPOINT}\",\"port\":5432,\"dbname\":\"appdb\"}"

aws secretsmanager update-secret \
  --region us-east-1 \
  --secret-id db-migration-cicd/prod/db \
  --secret-string "{\"username\":\"dbadmin\",\"password\":\"<PROD_PASS>\",\"host\":\"${PROD_ENDPOINT}\",\"port\":5432,\"dbname\":\"appdb\"}"
```

---

## Phần B — Dựng 2 EC2 (`dev` & `prod`) và cài môi trường

1. Tạo 2 EC2 `t3.micro` (Amazon Linux 2023, EBS `20 GiB gp3`), gắn:
   - IAM Instance Profile: **`LabInstanceProfile`**
   - Security Group: **`db-migration-cicd-ec2-sg`**
   - Tags: `Project=db-migration-cicd`, `Owner=NguyenMinhHuan-24110220`, `Environment=dev` (hoặc `prod`).
2. SSH/Session Manager vào từng EC2 và cài các gói bắt buộc:
   - **CodeDeploy Agent** (`codedeploy-agent` phải ở trạng thái `active`)
   - **Java 17 (Amazon Corretto)** (`java -version`)
   - **Liquibase CLI** + **PostgreSQL JDBC Driver** đặt tại `/opt/liquibase/lib/postgresql.jar`
   - **Python 3, pip3, jq**

---

## Phần C — Tạo CodeDeploy Application & Deployment Groups

1. Tạo Application `db-migration-cicd-app` (Compute platform: `EC2/On-Premises`).
2. Tạo 2 Deployment Groups dùng Service Role **`LabRole`**:
   - `db-migration-cicd-dev-dg` (tag EC2: `Project=db-migration-cicd` và `Environment=dev`, bật **Automatic Rollback**).
   - `db-migration-cicd-prod-dg` (tag EC2: `Project=db-migration-cicd` và `Environment=prod`, bật **Automatic Rollback**).

---

## Phần D — Đóng gói bundle & Test Deploy lên `dev`

1. Đóng gói các thư mục `app/`, `liquibase/`, `scripts/` và file `appspec.yml` thành file `.zip`, upload lên S3 bucket `db-migration-cicd-artifacts-975050232778-us-east-1`.
2. Tạo deployment trên `db-migration-cicd-dev-dg`.
3. Xác nhận:
   - Hook `AfterInstall` (`scripts/run_migration.sh`) chạy thành công **trước** `ApplicationStart`.
   - `ValidateService` (`scripts/validate_service.sh`) trả về HTTP `200` cho `/health` và `/items`.
   - Chụp ảnh minh chứng (thấy rõ Account ID, Region `us-east-1`, thời gian) lưu vào `docs/bang-chung/`.

---

## Phần E — Dọn dẹp cuối buổi

```bash
aws rds stop-db-instance --region us-east-1 --db-instance-identifier db-migration-cicd-dev-db
aws rds stop-db-instance --region us-east-1 --db-instance-identifier db-migration-cicd-prod-db
```

Và Stop cả 2 EC2 trên AWS Console (lưu ý RDS sẽ tự start lại sau 7 ngày stop).
