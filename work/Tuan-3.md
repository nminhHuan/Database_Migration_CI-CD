# Tuần 3 — Tích hợp CI/CD End-to-End, Bảo mật, CloudWatch & IaC

## Mục tiêu

Tự động hóa quy trình đẩy thay đổi schema từ **GitHub → GitHub Actions → S3 → CodeDeploy** (`dev` trước rồi mới tới `prod`), tập trung hóa giám sát bằng **Amazon CloudWatch Logs**, rà soát bảo mật pipeline/mạng và đóng gói toàn bộ hạ tầng dưới dạng **AWS CloudFormation (IaC)** tương thích `LabRole`.

**Trạng thái:** kế hoạch, chưa triển khai thực tế. Chỉ cập nhật worklog và bằng chứng khi có kết quả chạy thật.

## Công việc và cách thực hiện

1. **Tích hợp GitHub Actions CI/CD (`.github/workflows/`)**
   - Viết workflow tự động khi push lên nhánh làm việc:
     1. Kiểm tra cú pháp YAML (`appspec.yml`, Liquibase changelogs) và kiểm tra không có hardcode secret.
     2. Đóng gói revision `.zip` (đảm bảo `appspec.yml` nằm đúng tại gốc bundle).
     3. Upload `.zip` lên S3 artifact bucket (`db-migration-cicd-artifacts-...`).
     4. Gọi `aws deploy create-deployment` lên `db-migration-cicd-dev-dg` và chờ kết quả (`aws deploy wait deployment-successful`); chỉ cho phép triển khai tiếp lên `prod-dg` sau khi `dev` thành công (qua job gate / manual approval).
   - **Xử lý credentials Learner Lab:** Lưu temporary credentials (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`) trong **GitHub Repository Secrets** và cập nhật đầu mỗi phiên lab (~4 giờ/phiên), tuyệt đối không commit key vào repo.

2. **Giám sát tập trung với Amazon CloudWatch Logs**
   - Cài đặt và cấu hình **CloudWatch Agent** trên EC2 `dev` & `prod` (dùng `LabInstanceProfile`) để thu thập:
     - Log của CodeDeploy Agent (`/var/log/aws/codedeploy-agent/codedeploy-agent.log`)
     - Log thực thi migration của `run_migration.sh` (Liquibase stdout/stderr)
     - Log ứng dụng Flask (`/var/log/db-app/app.log`)
   - Xác minh log streams xuất hiện real-time trên CloudWatch Console và không in lộ thông tin secret.

3. **Đóng gói hạ tầng bằng AWS CloudFormation (`infra/`)**
   - Viết CloudFormation templates dạng modular để tái sử dụng cho Phase 2–3:
     - Network/Security Groups (`ec2-sg`, `rds-sg`)
     - S3 Artifact Bucket + Secrets Manager placeholders
     - RDS PostgreSQL (`dev`/`prod`) + EC2 (`dev`/`prod`) + CodeDeploy Application & Deployment Groups
   - **Ràng buộc bắt buộc:** Không khai báo `AWS::IAM::User`, `AWS::IAM::Role`, `AWS::IAM::InstanceProfile` trong template; tham số hóa dùng `LabRole` và `LabInstanceProfile` có sẵn, gắn đủ tags `Project`, `Owner`, `Environment`.
   - Kiểm thử template bằng `aws cloudformation validate-template` (và kiểm thử tạo/cập nhật stack trong `us-east-1`).

4. **Rà soát bảo mật & kiểm soát chi phí**
   - Rà soát Security Groups (`rds-sg` chỉ mở `5432` cho `ec2-sg`), kiểm tra S3 Block Public Access, kiểm tra Git history không chứa credentials.
   - Stop EC2 & RDS sau mỗi phiên lab.

## Đầu ra và tiêu chí hoàn thành

- [ ] GitHub Actions workflow chạy thành công từ `git push` → S3 → CodeDeploy `dev` → `prod`.
- [ ] CloudWatch Logs hiển thị đủ log CodeDeploy, Liquibase và Flask app (không lộ secret).
- [ ] Bộ CloudFormation templates trong `infra/` pass `validate-template`, tương thích `LabRole` và tái tạo được hạ tầng chuẩn tag.
- [ ] Worklog Tuần 3 đạt tối thiểu **8 giờ** thực tế và lưu ảnh bằng chứng vào `docs/bang-chung/`.

## Worklog Tuần 3

| Ngày (UTC+7) | Sinh viên | Công việc đã làm | Giờ thực tế | Commit / Bằng chứng |
|---|---|---|---:|---|
| | Nguyễn Minh Huân | | | |

## Tài liệu AWS chính thức

- [AWS CloudFormation User Guide](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/Welcome.html)
- [Amazon CloudWatch Agent Configuration](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/Install-CloudWatch-Agent.html)
- [Configure GitHub Actions for AWS](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/configuring-openid-connect-in-amazon-web-services)
