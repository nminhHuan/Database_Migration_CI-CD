# Hướng Dẫn Lưu Bằng Chứng (`docs/bang-chung/`)

Mọi ảnh chụp màn hình AWS Console hoặc output AWS CloudShell/CLI cho Tuần 1–4 được lưu tại thư mục này (hoặc chia theo thư mục con `tuan-1/`, `tuan-2/`, `tuan-3/`, `tuan-4/`).

## Quy chuẩn bắt buộc

1. Hiển thị rõ **AWS Account ID** (hoặc 4 số cuối nếu cần che bớt phần đầu), **Region `us-east-1`** và **thời gian thực hiện** (đồng hồ hệ thống hoặc `date -Iseconds`).
2. **TUYỆT ĐỐI KHÔNG** để lộ `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`, mật khẩu DB hay giá trị bên trong Secrets Manager (`Retrieve secret value`).

## Checklist Tuần 1

- [x] [01-caller-identity-labrole.png](01-caller-identity-labrole.png) — `aws sts get-caller-identity`, `LabRole`, `LabInstanceProfile`
- [x] [02-vpc-security-groups.jpg](02-vpc-security-groups.jpg) — Default VPC, `db-migration-cicd-ec2-sg` và `db-migration-cicd-rds-sg` (chỉ mở TCP `5432` từ `ec2-sg`)
- [x] [03a-s3-versioning.jpg](03a-s3-versioning.jpg) · [03b-s3-block-public-access.jpg](03b-s3-block-public-access.jpg) — S3 bucket bật Versioning, Block Public Access, SSE-S3 và Tags
- [x] [04-secrets-manager.png](04-secrets-manager.png) — Danh sách `db-migration-cicd/dev/db` và `db-migration-cicd/prod/db` (chỉ metadata, không mở mật khẩu)
- [x] [05-resource-tags.png](05-resource-tags.png) — Các tài nguyên gắn đủ tag `Project=db-migration-cicd`, `Owner=NguyenMinhHuan-24110220`
