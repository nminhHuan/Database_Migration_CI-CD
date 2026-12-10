# Weekly Worklog — Database Migration CI/CD (4 Tuần)

- **Đề tài:** CI/CD for Database Changes with Liquibase and CodeDeploy Hooks
- **GVHD:** Huỳnh Xuân Phụng
- **Sinh viên thực hiện (Solo):** Nguyễn Minh Huân (`24110220`)
- **Yêu cầu tối thiểu:** ≥ 8 giờ / tuần, ghi rõ công việc, thời lượng, minh chứng và phần có AI hỗ trợ.

> **Lưu ý trung thực học thuật:** Chỉ điền số giờ thực tế vào cột **Giờ thực tế** sau khi bạn trực tiếp nghiên cứu, cấu hình và kiểm chứng trên AWS Academy Learner Lab.

---

## Tuần 1 — Nghiên Cứu Dịch Vụ, Thiết Kế Kiến Trúc & Nền Tảng AWS

| Ngày | Đầu việc chi tiết | Vai trò | Giờ dự kiến | Giờ thực tế | Trạng thái | Minh chứng / Ghi chú |
|---|---|---|---|---|---|---|
| Chưa điền | Nghiên cứu 5 dịch vụ cốt lõi (RDS PostgreSQL, CodeDeploy, EC2, GitHub Actions, Secrets Manager) & quy chuẩn `LabRole` | Solo DevOps | 2.5h | _[tự điền]_ | Đang làm | [architecture.md](architecture.md) |
| Chưa điền | Thiết kế kiến trúc tổng thể, luồng CI/CD & sơ đồ CodeDeploy Pre-Start Hook / Rollback | Solo DevOps | 2.0h | _[tự điền]_ | Đã tạo tài liệu | [architecture.md](architecture.md) |
| Chưa điền | Triển khai nền tảng trên AWS Learner Lab (`us-east-1`): kiểm tra `LabRole`/`LabInstanceProfile`, Default VPC, `ec2-sg`/`rds-sg`, S3 Bucket, Secrets Manager, Tagging | Solo DevOps | 2.5h | _[tự điền]_ | Chờ chạy trên AWS | [week1-setup-guide.md](week1-setup-guide.md), [week1_foundation.sh](../scripts/aws/week1_foundation.sh) |
| Chưa điền | Chụp ảnh màn hình minh chứng (Account ID, Region, time), kiểm tra chi phí Tuần 1 & cập nhật Git | Solo DevOps | 1.0h | _[tự điền]_ | Chờ hoàn tất | `evidence/week1/` |

- **Tổng giờ Tuần 1:** _[tự điền sau khi hoàn tất ≥ 8.0h]_
- **Phần có AI hỗ trợ (Tuần 1):** Hỗ trợ hệ thống hóa tài liệu nghiên cứu dịch vụ, vẽ sơ đồ Mermaid, viết script tự động hóa `scripts/aws/week1_foundation.sh` và checklist minh chứng. Sinh viên trực tiếp rà soát, chạy trên AWS Academy Learner Lab và chụp ảnh kiểm chứng.

---

## Tuần 2 — Triển Khai Lõi Trên AWS (RDS Dev/Prod, EC2, Liquibase, CodeDeploy Hooks)

- [ ] Tạo RDS PostgreSQL `dev` và `prod` (`db.t3.micro`, Single-AZ, `rds-sg`, không public) + cập nhật `host` trong Secrets Manager.
- [ ] Tạo EC2 `dev` và `prod` (`t3.micro`, `LabInstanceProfile`, `ec2-sg`), cài CodeDeploy Agent, JRE, Liquibase CLI, PostgreSQL JDBC, Python Flask.
- [ ] Viết Liquibase master changelog & changesets có `rollback` tường minh + `app/` mẫu + `appspec.yml` + hook scripts (`AfterInstall` chạy migration trước `ApplicationStart`).
- [ ] Tạo CodeDeploy Application & Deployment Groups (`dev-dg`, `prod-dg` dùng `LabRole`) và test deploy từng thành phần.
- **Tổng giờ Tuần 2:** _[≥ 8.0h — cập nhật ở Tuần 2]_

---

## Tuần 3 — Tích Hợp CI/CD End-to-End, Bảo Mật, CloudWatch & IaC (CloudFormation)

- [ ] Cấu hình GitHub Actions workflow đóng gói `.zip` → upload S3 → `create-deployment` (cho `dev` trước, rồi `prod`).
- [ ] Tích hợp CloudWatch Logs Agent trên EC2 để thu thập log CodeDeploy, Liquibase và Flask app.
- [ ] Đóng gói hạ tầng dưới dạng CloudFormation templates trong `infra/` tương thích `LabRole`.
- **Tổng giờ Tuần 3:** _[≥ 8.0h — cập nhật ở Tuần 3]_

---

## Tuần 4 — Kiểm Thử Tổng Thể, Rollback Testing, Chi Phí & Báo Cáo

- [ ] Thực hiện Rollback Test #1: chủ động `liquibase rollback --tag=...` và xác minh `DATABASECHANGELOG`.
- [ ] Thực hiện Rollback Test #2: giả lập migration lỗi khiến CodeDeploy hook fail, chặn `ApplicationStart` và kích hoạt Auto Rollback.
- [ ] Tối ưu chi phí, cleanup tài nguyên, xuất báo cáo chi phí cuối đợt.
- [ ] Hoàn thiện báo cáo cuối kỳ, worklog đầy đủ và quay video demo ≤ 10 phút.
- **Tổng giờ Tuần 4:** _[≥ 8.0h — cập nhật ở Tuần 4]_
