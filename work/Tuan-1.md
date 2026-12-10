# Tuần 1 — Nghiên cứu dịch vụ, thiết kế kiến trúc và dựng nền tảng

## Mục tiêu

Chốt được kiến trúc có thể triển khai trong AWS Academy Learner Lab tại **`us-east-1`**, vẽ sơ đồ kiến trúc và luồng hook/rollback, xác nhận quyền `LabRole` / `LabInstanceProfile` và dựng nền tảng ban đầu (Default VPC, `ec2-sg`, `rds-sg`, S3 artifact bucket, AWS Secrets Manager cho `dev`/`prod`) với đầy đủ tags.

**Thông tin đề tài:**
- **Đề tài:** CI/CD for Database Changes with Liquibase and CodeDeploy Hooks (Nhóm: DevOps & IaC)
- **GVHD:** Huỳnh Xuân Phụng
- **Sinh viên thực hiện (Solo):** Nguyễn Minh Huân — `24110220`
- **Tag chuẩn:** `Project=db-migration-cicd`, `Owner=NguyenMinhHuan-24110220`, `Environment=dev|prod|shared`

## Kiến trúc dự kiến

```text
Git push (GitHub)
  → GitHub Actions (validate bundle + đóng gói .zip + upload S3)
  → AWS CodeDeploy (Service Role: LabRole, Application: EC2/On-Premises)
      ├─ Deployment Group: dev-dg  (EC2 tag Environment=dev)
      └─ Deployment Group: prod-dg (EC2 tag Environment=prod, chạy sau khi dev đạt)
  → EC2 Hook AfterInstall (run_migration.sh, set -euo pipefail)
      ├─ Lấy secret từ AWS Secrets Manager qua LabInstanceProfile (chmod 600 + trap)
      └─ Chạy liquibase tag + liquibase update tới RDS PostgreSQL (dev hoặc prod)
  → Thành công (exit 0) -> ApplicationStart (Flask app) -> ValidateService (HTTP 200)
  → Thất bại (exit != 0) -> CHẶN ApplicationStart -> CodeDeploy FAILED & Auto Rollback

Hỗ trợ & Giám sát (Tuần 3): CloudWatch Logs (CodeDeploy + Liquibase + App) & CloudFormation (infra/)
```

## Công việc và cách thực hiện

1. **Nghiên cứu đề tài và xác nhận giới hạn AWS Learner Lab**
   - Chỉ dùng **`us-east-1`**; ghi Account ID và thời gian phiên Lab khi bắt đầu thực hành.
   - Kiểm tra `LabRole` và `LabInstanceProfile` có sẵn; **tuyệt đối không** tạo IAM user, role hoặc instance profile mới.
   - Chốt công nghệ phù hợp quy mô solo 4 tuần: **Amazon RDS PostgreSQL** (`db.t3.micro`, Single-AZ), **Python (Flask)** trên **EC2 `t3.micro`**, **Liquibase CLI**, **GitHub Actions → S3 → CodeDeploy**, **Default VPC + 2 Security Groups**, **CloudFormation** (Tuần 3).

2. **Thiết kế và vẽ sơ đồ kiến trúc**
   - Hoàn thiện sơ đồ tổng thể AWS và sơ đồ tuần tự CodeDeploy Pre-Start Hook + Rollback lưu trong [docs/kien-truc.md](../docs/kien-truc.md).
   - Thiết kế cô lập mạng cho DB: `rds-sg` chỉ mở TCP `5432` từ nguồn là `ec2-sg`, không mở `0.0.0.0/0`, đặt RDS `PubliclyAccessible=false`.

3. **Dựng nền tảng trên AWS (`us-east-1`)**
   - Chạy [learner/dung-nen-tang-tuan-1.sh](../learner/dung-nen-tang-tuan-1.sh) trên AWS CloudShell để dựng tự động (idempotent) và gắn đủ tags `Project`, `Owner`, `Environment`.
   - Chạy [learner/kiem-tra-tuan-1.sh](../learner/kiem-tra-tuan-1.sh) để xác minh quyền đọc các dịch vụ (`rds`, `deploy`, `secretsmanager`, `cloudformation`, `ec2`, `s3`) và đối chiếu tài nguyên đã tạo.

4. **Ghi nhận baseline và bằng chứng Tuần 1**
   - Điền kết quả thực tế vào [docs/baseline-tuan-1.md](../docs/baseline-tuan-1.md).
   - Chụp ảnh Console/CLI lưu vào [docs/bang-chung/](../docs/bang-chung/README.md) (thấy rõ Account ID, `us-east-1`, thời gian; tuyệt đối không chụp lộ mật khẩu hoặc session credentials).

## Đầu ra và tiêu chí hoàn thành

- [x] Chốt lựa chọn kỹ thuật, cấu trúc repo theo chuẩn và sơ đồ kiến trúc + luồng hook/rollback trong [docs/kien-truc.md](../docs/kien-truc.md).
- [x] Có script dựng nền tảng [learner/dung-nen-tang-tuan-1.sh](../learner/dung-nen-tang-tuan-1.sh) và script kiểm tra [learner/kiem-tra-tuan-1.sh](../learner/kiem-tra-tuan-1.sh).
- [x] Chạy thực tế trên AWS Learner Lab (`us-east-1`), điền [docs/baseline-tuan-1.md](../docs/baseline-tuan-1.md) và lưu 6 ảnh bằng chứng trong `docs/bang-chung/`.
- [ ] Hoàn tất Worklog Tuần 1 ghi rõ công việc và số giờ thực tế (tối thiểu **8 giờ** trong tuần).

## Worklog Tuần 1

> **Lưu ý trung thực học thuật:** Chỉ điền ngày (UTC+7), số giờ thực tế và link minh chứng/commit sau khi trực tiếp thực hành và kiểm chứng trên AWS Academy Learner Lab.

| Ngày (UTC+7) | Sinh viên | Công việc đã làm | Giờ thực tế | Minh chứng / Commit |
|---|---|---|---:|---|
| _[Tự điền]_ | Nguyễn Minh Huân | Đọc đề, phân tích yêu cầu đề tài, giới hạn AWS Learner Lab và chốt stack kỹ thuật (`us-east-1`, RDS PostgreSQL, Flask, CloudFormation, GitHub Actions) | _[Tự điền]_ | [docs/kien-truc.md](../docs/kien-truc.md) |
| _[Tự điền]_ | Nguyễn Minh Huân | Thiết kế kiến trúc nền tảng Tuần 1, luồng CodeDeploy Pre-Start Hook (`AfterInstall`) & cơ chế Rollback | _[Tự điền]_ | [docs/kien-truc-tuan-1.drawio.png](../docs/kien-truc-tuan-1.drawio.png) · [docs/codedeploy-hook-rollback.drawio.png](../docs/codedeploy-hook-rollback.drawio.png) · [Link Draw.io](https://drive.google.com/drive/folders/1RTwpcS7xS6agBeY0gl56IOnM-9o_rSFI?usp=sharing) |
| _[Tự điền]_ | Nguyễn Minh Huân | Chuẩn bị cấu trúc repo, viết script dựng nền tảng & script kiểm tra quyền Lab | _[Tự điền]_ | [dung-nen-tang-tuan-1.sh](../learner/dung-nen-tang-tuan-1.sh) · [kiem-tra-tuan-1.sh](../learner/kiem-tra-tuan-1.sh) |
| _[Tự điền]_ | Nguyễn Minh Huân | Chạy script trên AWS CloudShell (`us-east-1`), kiểm tra `LabRole`/`LabInstanceProfile`, Default VPC, SG, S3, Secrets Manager, chụp ảnh minh chứng & cập nhật baseline | _[Tự điền]_ | [docs/baseline-tuan-1.md](../docs/baseline-tuan-1.md) · `docs/bang-chung/` |
| | **Tổng Tuần 1** | **Mục tiêu tối thiểu: ≥ 8,00 giờ** | _[Tự điền]_ | |

### Phần có AI hỗ trợ (Tuần 1)
- Hỗ trợ hệ thống hóa tài liệu nghiên cứu dịch vụ, vẽ 2 sơ đồ kiến trúc/tuần tự và viết script tự động hóa `learner/dung-nen-tang-tuan-1.sh`, `learner/kiem-tra-tuan-1.sh`. Sinh viên trực tiếp rà soát, chạy trên AWS Academy Learner Lab, chụp ảnh kiểm chứng và giải trình tại buổi vấn đáp.

### Kế hoạch Tuần 2
1. Tạo 2 RDS PostgreSQL (`dev` và `prod`) và cập nhật endpoint thật vào Secrets Manager.
2. Tạo 2 EC2 (`dev` và `prod`) gắn `LabInstanceProfile`, cài CodeDeploy Agent, JRE, Liquibase CLI, JDBC driver và Python Flask.
3. Viết Liquibase changelogs, app mẫu Flask, `appspec.yml` và hook scripts (`AfterInstall` chạy migration trước `ApplicationStart`).
4. Tạo CodeDeploy Application & Deployment Groups (`dev-dg`, `prod-dg`) dùng `LabRole` và test triển khai lên `dev`. Xem chi tiết tại [work/Tuan-2.md](Tuan-2.md).

## Tài liệu AWS & Liquibase chính thức

- [AWS CodeDeploy User Guide — EC2/On-Premises Deployments](https://docs.aws.amazon.com/codedeploy/latest/userguide/deployment-steps-server.html)
- [AWS Secrets Manager — Retrieve Secrets](https://docs.aws.amazon.com/secretsmanager/latest/userguide/retrieving-secrets.html)
- [Liquibase Getting Started with PostgreSQL](https://docs.liquibase.com/start/tutorials/postgresql.html)
