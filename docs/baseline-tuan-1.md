# Baseline Tuần 1

- **Dự án:** `db-migration-cicd` — **Owner:** `NguyenMinhHuan-24110220`
- **Đề tài:** CI/CD for Database Changes with Liquibase and CodeDeploy Hooks (GVHD: Huỳnh Xuân Phụng)
- **Region:** `us-east-1` (N. Virginia)
- **Trạng thái thực thi:** _[Chờ chạy `learner/dung-nen-tang-tuan-1.sh` và `learner/kiem-tra-tuan-1.sh` trên AWS CloudShell — điền Account ID (4 số cuối) và thời gian kiểm tra thực tế sau khi chạy]_

## 1. Tài nguyên nền tảng Tuần 1 (Điền theo kết quả thực tế)

| Tài nguyên | Tên / ID thực tế | Cấu hình đã xác minh |
|---|---|---|
| Default VPC (`us-east-1`) | _[Chờ điền `vpc-...`]_ | Default VPC của Learner Lab, danh sách Subnets ở các AZ |
| Security Group EC2 | `db-migration-cicd-ec2-sg` / _[`sg-...`]_ | Tag `Project=db-migration-cicd`, `Owner=NguyenMinhHuan-24110220`, `Environment=shared` |
| Security Group RDS | `db-migration-cicd-rds-sg` / _[`sg-...`]_ | Inbound chỉ cho TCP `5432` từ `ec2-sg` (không có `0.0.0.0/0`) |
| S3 Artifact Bucket | `db-migration-cicd-artifacts-<ACCOUNT>-us-east-1` | Block Public Access (4 cờ), Versioning Enabled, SSE-S3 (`AES256`) |
| Secret Dev | `db-migration-cicd/dev/db` | Mật khẩu sinh ngẫu nhiên tại runtime; `host` tạm `PENDING_RDS_DEV_ENDPOINT` |
| Secret Prod | `db-migration-cicd/prod/db` | Mật khẩu sinh ngẫu nhiên tại runtime; `host` tạm `PENDING_RDS_PROD_ENDPOINT` |

## 2. Kiểm tra quyền AWS Learner Lab

> Chạy [learner/kiem-tra-tuan-1.sh](../learner/kiem-tra-tuan-1.sh) trong CloudShell và ghi lại kết quả thực tế vào bảng dưới đây.

| Hạng mục | Quyền cần thiết | Kết quả kiểm tra thực tế |
|---|---|---|
| `LabRole` & `LabInstanceProfile` | Đọc & gắn cho CodeDeploy / EC2 (không tạo IAM mới) | _[Chờ chạy kiểm tra]_ |
| VPC, Security Groups, EC2 | Tạo & gắn `LabInstanceProfile`, tags chuẩn | _[Chờ chạy kiểm tra]_ |
| Amazon S3 | Tạo bucket private, bật Versioning & SSE-S3 | _[Chờ chạy kiểm tra]_ |
| AWS Secrets Manager | Tạo secret & gọi `GetSecretValue` từ EC2 | _[Chờ chạy kiểm tra]_ |
| AWS CodeDeploy | Tạo Application & Deployment Groups dùng `LabRole` | _[Chờ chạy kiểm tra]_ |
| Amazon RDS PostgreSQL | Tạo `db.t3.micro` Single-AZ trong Tuần 2 | _[Chờ chạy kiểm tra]_ |
| AWS CloudFormation | Validate & triển khai stack IaC ở Tuần 3 | _[Chờ chạy kiểm tra]_ |

## 3. Bằng chứng AWS Tuần 1

Lưu ảnh chụp vào [docs/bang-chung/](bang-chung/README.md) (hiển thị rõ Account ID, `us-east-1` và thời gian; không lộ credentials/mật khẩu):

- [ ] `bang-chung/01-caller-identity-labrole.png` — Output `aws sts get-caller-identity`, `LabRole`, `LabInstanceProfile`
- [ ] `bang-chung/02-vpc-security-groups.png` — Default VPC, `ec2-sg` và rule TCP `5432` trên `rds-sg`
- [ ] `bang-chung/03-s3-artifact-bucket.png` — S3 bucket bật Versioning, Block Public Access & Tags
- [ ] `bang-chung/04-secrets-manager.png` — Danh sách 2 secrets `dev/db` & `prod/db` (chỉ metadata, không mở secret value)
- [ ] `bang-chung/05-resource-tags.png` — Tổng hợp tài nguyên gắn đủ tag `Project` & `Owner`

## 4. Dự toán chi phí tham chiếu (Region `us-east-1`)

### 4.1. Chi phí riêng Tuần 1 (chỉ nền tảng VPC/SG, S3, Secrets Manager)
- **Default VPC & Security Groups:** **$0.00**
- **S3 Standard** (bucket trống / artifact nhỏ < 10 MB): **~$0.00**
- **AWS Secrets Manager** (2 secrets × $0.40/secret/tháng, tính theo giờ): **~$0.03/ngày** (khoảng **~$0.19** cho 7 ngày)
- **Tổng dự kiến Tuần 1:** **< $0.25 / tuần** (chưa bật EC2 hay RDS).

### 4.2. Dự toán khi chạy đầy đủ kiến trúc ở Tuần 2–4 (tham chiếu On-Demand `us-east-1`, trước credit)

> Giả định kiểm soát chi phí Learner Lab: dừng EC2 & RDS sau mỗi phiên (ước tính **8 giờ chạy/tuần** cho 2 EC2 `t3.micro` + 2 RDS `db.t3.micro` Single-AZ, tổng 80 GiB EBS/RDS `gp3` giữ lại trong 7 ngày).

| Thành phần | Công thức tham chiếu (`us-east-1`) | Ước tính / tuần (USD) |
|---|---|---:|
| 2 × EC2 `t3.micro` (Linux) | 2 × 8 giờ × $0.0104/giờ | ~$0.17 |
| 2 × EBS `gp3` (20 GiB/máy) | 40 GiB × $0.08/GiB-tháng × 7/30 | ~$0.75 |
| 2 × RDS PostgreSQL `db.t3.micro` Single-AZ | 2 × 8 giờ × ~$0.017/giờ | ~$0.27 |
| 2 × RDS Storage `gp3` (20 GiB/DB) | 40 GiB × $0.115/GiB-tháng × 7/30 | ~$1.07 |
| 2 × Secrets Manager (`dev/db`, `prod/db`) | 2 × $0.40/tháng × 7/30 | ~$0.19 |
| S3 + CloudWatch Logs mức nhẹ | < 1 GB | ~$0.05 |
| **Tổng dự toán tuần full-stack** | *(khi dừng EC2/RDS đúng giờ)* | **~$2.50 / tuần** |

> Lưu ý: RDS sau khi **Stop** sẽ **tự động khởi động lại sau 7 ngày**, nên cần kiểm tra định kỳ hoặc xóa tạm nếu không dùng dài ngày (Tuần 3 có CloudFormation để dựng lại nhanh).

[AWS Pricing Calculator](https://calculator.aws/) · [RDS PostgreSQL Pricing](https://aws.amazon.com/rds/postgresql/pricing/) · [EC2 Pricing](https://aws.amazon.com/ec2/pricing/on-demand/) · [Secrets Manager Pricing](https://aws.amazon.com/secrets-manager/pricing/)
