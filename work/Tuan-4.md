# Tuần 4 — Kiểm thử tổng thể, Rollback Testing, Chi phí & Hoàn thiện bài nộp

## Mục tiêu

Chạy kiểm thử End-to-End có thể lặp lại từ GitHub đến RDS, thực hiện đầy đủ **2 kịch bản Rollback Testing**, thống kê và tối ưu chi phí cuối đợt, dọn dẹp sạch tài nguyên AWS Academy Learner Lab, hoàn thiện báo cáo tổng kết và quay video demo **≤ 10 phút**.

**Trạng thái:** kế hoạch, chưa triển khai thực tế. Chỉ cập nhật worklog và bằng chứng khi có kết quả chạy thật.

## Kịch bản kiểm tra tổng thể & Rollback Testing

Thực hiện trên AWS Learner Lab (`us-east-1`), ghi lại đầy đủ **Account ID, Region, thời gian, Git Commit SHA, S3 key/version, CodeDeploy Deployment ID** và log thực tế:

1. **Happy Path E2E (`dev` → `prod`):**
   - Push changeset hợp lệ mới (ví dụ thêm cột hoặc bảng mới kèm block `rollback` tường minh) lên GitHub.
   - GitHub Actions đóng gói và đẩy qua S3 → CodeDeploy triển khai lên `dev-dg` → hook `AfterInstall` chạy `liquibase tag` + `liquibase update` → `ApplicationStart` → `ValidateService` trả HTTP `200`.
   - Phê duyệt triển khai tiếp lên `prod-dg` với cùng revision; xác minh `DATABASECHANGELOG` và endpoint app trên cả `dev` và `prod`.

2. **Rollback Test #1 — Rollback chủ động bằng Liquibase:**
   - Từ trạng thái đã áp dụng changeset mới trên môi trường kiểm thử, thực thi `liquibase rollback --tag=<tag-truoc-migration>`.
   - Xác minh bảng/cột vừa thêm đã được hoàn tác sạch và bảng `DATABASECHANGELOG` trên RDS quay về đúng trạng thái trước migration.

3. **Rollback Test #2 — Rollback bị động khi CodeDeploy Hook thất bại:**
   - Đưa vào một changeset cố tình lỗi có kiểm soát (chỉ chạy trên `dev-dg`, không áp dụng lỗi lên `prod-dg`).
   - Xác nhận hook `AfterInstall` (`run_migration.sh` với `set -euo pipefail`) thoát với mã lỗi ≠ `0`, **chặn `ApplicationStart`** để app không khởi động trên schema hỏng, và kích hoạt **Auto Rollback** của CodeDeploy về revision thành công trước đó.
   - Lưu cả Deployment ID thất bại, log lỗi ở `AfterInstall`, Deployment ID của lần Auto Rollback và xác minh app bản cũ vẫn hoạt động bình thường.

## Tối ưu chi phí & Cleanup tài nguyên cuối đợt

1. Trước khi xóa tài nguyên, hoàn tất thu thập ảnh chụp, CloudWatch logs và xuất số liệu chi phí thực tế cuối đợt trên AWS Learner Lab.
2. Cleanup theo đúng thứ tự, đối chiếu tag `Project=db-migration-cicd` & `Owner=NguyenMinhHuan-24110220`:
   - Xóa CloudFormation stacks (hoặc xóa thủ công từng phần: CodeDeploy Deployment Groups & Application → EC2 Instances & EBS volumes → RDS PostgreSQL `dev`/`prod` tắt final snapshot nếu chỉ là dữ liệu test → CloudWatch Log Groups → Secrets Manager secrets với `--force-delete-without-recovery` → S3 objects/versions & Bucket → Security Groups tự tạo).
3. Chụp ảnh xác nhận danh sách tài nguyên sau cleanup để đảm bảo không còn EC2/RDS/EBS phát sinh phí.

## Checklist nộp bài & Chuẩn bị vấn đáp

- [ ] Source code đầy đủ trên GitHub: `app/`, `liquibase/`, `scripts/`, `appspec.yml`, `.github/workflows/`, `infra/`, không lộ bất kỳ secret/key nào.
- [ ] Bằng chứng thực tế đầy đủ (`docs/bang-chung/`): hiện rõ Account ID, `us-east-1`, thời gian cho Happy Path, Rollback #1, Rollback #2, CloudWatch Logs, CloudFormation, Cost & Cleanup.
- [ ] Báo cáo tổng kết + sơ đồ kiến trúc + bảng thống kê chi phí cuối đợt + phần ghi rõ những hạng mục có AI hỗ trợ.
- [ ] Đủ 4 weekly worklogs (`work/Tuan-1.md`..`Tuan-4.md`), mỗi tuần tối thiểu **8 giờ**.
- [ ] Video demo **≤ 10 phút** (kiến trúc ngắn, luồng CI/CD thành công, 2 kịch bản rollback, CloudWatch/IaC, cleanup & chi phí).
- [ ] Sinh viên nắm vững giải trình vấn đáp: vai trò `LabRole`/`LabInstanceProfile`, thứ tự lifecycle hooks trong `appspec.yml`, cơ chế đọc Secrets Manager (`chmod 600` + `trap`), `DATABASECHANGELOG`/`DATABASECHANGELOGLOCK` và 2 cơ chế rollback.

## Worklog Tuần 4

| Ngày (UTC+7) | Sinh viên | Công việc đã làm | Giờ thực tế | Commit / Bằng chứng |
|---|---|---|---:|---|
| | Nguyễn Minh Huân | | | |

## Tài liệu AWS & Liquibase chính thức

- [AWS CodeDeploy Redeploy & Rollback](https://docs.aws.amazon.com/codedeploy/latest/userguide/deployments-rollback-and-redeploy.html)
- [Liquibase `rollback` Command](https://docs.liquibase.com/commands/rollback/rollback.html)
