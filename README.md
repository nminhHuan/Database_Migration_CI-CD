# CI/CD for Database Changes with Liquibase and CodeDeploy Hooks

Dự án môn **Cloud Computing đợt 2 – HK1 2026–2027** (Nhóm đề tài: DevOps & IaC — GVHD: **Huỳnh Xuân Phụng**, SV thực hiện: **Nguyễn Minh Huân** `24110220`).

Hệ thống đưa các thay đổi schema cơ sở dữ liệu (**Amazon RDS PostgreSQL** `dev` & `prod`) vào quy trình **CI/CD** tự động qua **GitHub Actions → S3 → AWS CodeDeploy**, sử dụng **Liquibase** trong CodeDeploy lifecycle hook (`AfterInstall`) chạy **trước** `ApplicationStart`, lấy thông tin kết nối từ **AWS Secrets Manager** qua `LabInstanceProfile` (**Zero Hardcoded Secrets**) và hỗ trợ kiểm thử **Rollback** đầy đủ tại `us-east-1` trên AWS Academy Learner Lab.

## Cấu trúc & Tài liệu dự án

| Nội dung | Tệp |
|---|---|
| Kế hoạch & Worklog Tuần 1–4 | [work/Tuan-1.md](work/Tuan-1.md) · [Tuan-2.md](work/Tuan-2.md) · [Tuan-3.md](work/Tuan-3.md) · [Tuan-4.md](work/Tuan-4.md) |
| Hướng dẫn dựng nền tảng Tuần 1 trên AWS | [guide/Tuan-1.md](guide/Tuan-1.md) |
| Kiến trúc AWS, sơ đồ Pre-Start Hook & Rollback | [docs/kien-truc.md](docs/kien-truc.md) |
| Danh mục tài nguyên, kiểm tra quyền Lab & dự toán chi phí | [docs/baseline-tuan-1.md](docs/baseline-tuan-1.md) |
| Quy chuẩn ảnh chụp bằng chứng | [docs/bang-chung/README.md](docs/bang-chung/README.md) |
| Script dựng nền tảng Tuần 1 (CloudShell) | [learner/dung-nen-tang-tuan-1.sh](learner/dung-nen-tang-tuan-1.sh) |
| Script kiểm tra quyền & đối chiếu tài nguyên Tuần 1 | [learner/kiem-tra-tuan-1.sh](learner/kiem-tra-tuan-1.sh) |

## Công nghệ & Ràng buộc AWS Learner Lab

- **Region:** `us-east-1` | **Tags chuẩn:** `Project=db-migration-cicd`, `Owner=NguyenMinhHuan-24110220`, `Environment=dev|prod|shared`
- **IAM:** Chỉ dùng `LabRole` và `LabInstanceProfile` có sẵn (không tạo mới IAM user/role/instance profile)
- **Stack đã chốt:** Amazon RDS PostgreSQL (`db.t3.micro`, Single-AZ), Python Flask trên EC2 (`t3.micro`), Liquibase CLI, AWS Secrets Manager, GitHub Actions → S3 → CodeDeploy, Default VPC (`ec2-sg` / `rds-sg`), CloudWatch Logs & CloudFormation (Tuần 3)
