# Kiến trúc CI/CD Database Migration (Liquibase + CodeDeploy Hooks)

Thiết kế sử dụng region `us-east-1` trên AWS Academy Learner Lab. Tuần 1 dựng nền tảng Default VPC, Security Groups (`ec2-sg`, `rds-sg`), S3 artifact bucket và khung AWS Secrets Manager cho `dev`/`prod`. Các thành phần RDS, EC2 + CodeDeploy Agent + Liquibase, GitHub Actions, CloudWatch và CloudFormation được triển khai tiếp ở Tuần 2–3.

## 1. Sơ đồ kiến trúc nền tảng Tuần 1 (Đã triển khai thực tế)

![Sơ đồ nền tảng Tuần 1](kien-truc-tuan-1.drawio.png)

## 2. Luồng CodeDeploy Pre-Start Hook & Cơ chế Rollback (Thiết kế Tuần 2–4)

![Luồng CodeDeploy Pre-Start Hook và Rollback](codedeploy-hook-rollback.drawio.png)

Cơ chế kiểm soát cốt lõi:

1. Mọi thay đổi schema đi qua **Liquibase changelog** (`id`, `author` bất biến sau khi áp dụng, bắt buộc có block `rollback` tường minh).
2. Trong `appspec.yml`, script `run_migration.sh` chạy tại hook **`AfterInstall`** (trước `ApplicationStart`) với `set -euo pipefail`.
3. Script lấy thông tin kết nối từ **AWS Secrets Manager** qua `LabInstanceProfile` tại runtime (`chmod 600` file tạm + `trap` xóa ngay khi thoát) → gắn `liquibase tag` → chạy `liquibase update` tới RDS PostgreSQL tương ứng (`dev` hoặc `prod`).
4. Nếu migration lỗi (`exit code != 0`), hook `AfterInstall` fail ngay lập tức, **chặn `ApplicationStart`** để ứng dụng không khởi động trên schema hỏng và kích hoạt **Auto Rollback** của CodeDeploy.

## 3. Ma trận kết nối mạng & Phân tách môi trường

| Nguồn | Đích | Giao thức / Cổng | Ghi chú bảo mật |
|---|---|---|---|
| GitHub Actions CI | Amazon S3 & AWS CodeDeploy | HTTPS (443) | Dùng temporary credentials trong GitHub Secrets theo phiên Lab |
| CodeDeploy (`LabRole`) | EC2 `dev` / `prod` | CodeDeploy Agent | Nhắm target theo tag `Project` + `Environment` |
| EC2 (`ec2-sg`, `LabInstanceProfile`) | S3 Artifact Bucket | HTTPS (443) | Đọc deployment revision `.zip` |
| EC2 (`ec2-sg`, `LabInstanceProfile`) | AWS Secrets Manager | HTTPS (443) | `GetSecretValue` cho `db-migration-cicd/dev/db` hoặc `prod/db` |
| EC2 (`ec2-sg`) | RDS PostgreSQL (`rds-sg`) | TCP `5432` | `rds-sg` chỉ nhận nguồn từ `ec2-sg`, **không** mở `0.0.0.0/0`, RDS `PubliclyAccessible=false` |

| Thành phần | Môi trường `dev` | Môi trường `prod` |
|---|---|---|
| **RDS PostgreSQL** | `db-migration-cicd-dev-db` (`db.t3.micro`, Single-AZ) | `db-migration-cicd-prod-db` (`db.t3.micro`, Single-AZ) |
| **EC2 Instance** | `db-migration-cicd-ec2-dev` (`Environment=dev`) | `db-migration-cicd-ec2-prod` (`Environment=prod`) |
| **CodeDeploy Group** | `db-migration-cicd-dev-dg` (chạy trước) | `db-migration-cicd-prod-dg` (chỉ chạy sau khi `dev` pass) |
| **Secrets Manager** | `db-migration-cicd/dev/db` | `db-migration-cicd/prod/db` |

## 4. Định hướng mở rộng (Special Topic: Database DevOps)

- **Phase 2:** Kiểm thử dữ liệu và hiệu năng migration (`ALTER TABLE`, lock thời gian dài) trên tập dữ liệu lớn.
- **Phase 3:** Phát hiện lệch schema giữa `dev` và `prod` (`liquibase diff` / cảnh báo drift).
- **Research:** Chiến lược zero-downtime migration (**Expand–Contract pattern**) kèm đo lường thực nghiệm trên AWS.

## Tài liệu tham khảo

- [Thư mục Draw.io sơ đồ kiến trúc](https://drive.google.com/drive/folders/1RTwpcS7xS6agBeY0gl56IOnM-9o_rSFI?usp=sharing)
- [AWS CodeDeploy AppSpec `hooks` cho EC2](https://docs.aws.amazon.com/codedeploy/latest/userguide/reference-appspec-file-structure-hooks.html)
- [Liquibase Rollback Workflows & `tag`](https://docs.liquibase.com/workflows/liquibase-community/rolling-back-changesets.html)
- [AWS Secrets Manager Best Practices](https://docs.aws.amazon.com/secretsmanager/latest/userguide/best-practices.html)
