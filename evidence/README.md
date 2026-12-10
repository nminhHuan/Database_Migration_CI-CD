# Evidence Directory (Minh Chứng Thực Tế Trên AWS)

Thư mục này lưu ảnh chụp màn hình và log thực thi từ **AWS Academy Learner Lab** cho từng tuần (Tuần 1 → Tuần 4).

## Quy Chuẩn Bắt Buộc Cho Mọi Ảnh Chụp Minh Chứng

1. Mọi ảnh chụp AWS Management Console hoặc AWS CLI / CloudShell **BẮT BUỘC hiển thị rõ**:
   - **AWS Account ID** (góc phải trên Console hoặc output `aws sts get-caller-identity`).
   - **Region:** `us-east-1`.
   - **Thời gian thực hiện** (đồng hồ hệ thống hoặc timestamp trong log/CLI).
2. **TUYỆT ĐỐI KHÔNG** để lộ `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`, mật khẩu DB, hoặc giá trị secret thật của Secrets Manager trong ảnh/log. Che mờ hoặc cắt bỏ trước khi commit.

## Checklist Minh Chứng Tuần 1

- [ ] `week1/01-caller-identity-and-labrole.png` — Xác nhận Account ID, `us-east-1`, `LabRole` và `LabInstanceProfile`.
- [ ] `week1/02-vpc-and-security-groups.png` — Default VPC, `ec2-sg` và `rds-sg` (chứng minh `rds-sg` chỉ mở port `5432` từ `ec2-sg`, không có `0.0.0.0/0`).
- [ ] `week1/03-s3-artifact-bucket.png` — S3 bucket lưu CodeDeploy bundle (bật Versioning, có tags `Project=db-migration-cicd`, `Owner=NguyenMinhHuan-24110220`).
- [ ] `week1/04-secrets-manager.png` — Hai secret `db-migration-cicd/dev/db` và `db-migration-cicd/prod/db` (chỉ chụp màn hình danh sách/metadata, không chụp giá trị password).
- [ ] `week1/05-resource-tags.png` — Tag Editor hoặc danh sách tài nguyên hiển thị đủ `Project`, `Owner`, `Environment`.
