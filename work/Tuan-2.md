# Tuần 2 — Triển khai lõi trên AWS và kiểm thử từng thành phần

## Mục tiêu

Dựng hoàn chỉnh các thành phần lõi trên AWS Academy Learner Lab (`us-east-1`): hai database **RDS PostgreSQL (`dev` & `prod`)**, hai máy **EC2 (`dev` & `prod`)** cài sẵn CodeDeploy Agent + Liquibase CLI + Flask app mẫu, **`appspec.yml` + hook scripts** đảm bảo chạy migration **trước** `ApplicationStart`, và kiểm thử triển khai thành công qua AWS CodeDeploy dùng `LabRole`.

**Trạng thái:** Đã hoàn thành triển khai lõi trên AWS Academy Learner Lab (`us-east-1`), Deployment ID `d-SPZJR16FN` (`Succeeded`).

## Công việc và cách thực hiện

1. **Tạo Amazon RDS PostgreSQL `dev` và `prod`**
   - Tạo 2 instance độc lập (`db-migration-cicd-dev-db` và `db-migration-cicd-prod-db`): engine PostgreSQL, `db.t3.micro`, Single-AZ, `20 GiB gp3`, `PubliclyAccessible=false`, gắn Security Group `db-migration-cicd-rds-sg`.
   - Gắn đầy đủ tags `Project=db-migration-cicd`, `Owner=NguyenMinhHuan-24110220`, `Environment=dev|prod`.
   - Cập nhật giá trị `host` thật (endpoint RDS) vào 2 secrets `db-migration-cicd/dev/db` và `db-migration-cicd/prod/db` trong AWS Secrets Manager.

2. **Tạo EC2 `dev` và `prod` + cài môi trường chạy**
   - Tạo 2 EC2 `t3.micro` (Amazon Linux 2023 hoặc Ubuntu), EBS `20 GiB gp3`, gắn **`LabInstanceProfile`** và `db-migration-cicd-ec2-sg`, gắn tags `Environment=dev` / `Environment=prod`.
   - Cài đặt trên cả 2 máy: **AWS CodeDeploy Agent**, **Java Runtime (JRE)**, **Liquibase CLI**, **PostgreSQL JDBC Driver**, **Python 3 + Flask + psycopg2/psycopg**, `jq`.
   - Xác nhận `systemctl is-active codedeploy-agent` trả về `active` và EC2 kết nối được tới RDS qua cổng `5432`.

3. **Tạo cấu trúc source có thể đóng gói**

   ```text
   app/                        # Flask app nhẹ (/health, /items đọc/ghi RDS)
   liquibase/
     db.changelog-master.yaml  # Master changelog
     changelogs/               # Các changesets bất biến (id, author, rollback tường minh)
   scripts/
     application_stop.sh       # Dừng Flask app cũ
     before_install.sh         # Chuẩn bị thư mục & quyền thực thi
     run_migration.sh          # Chạy ở AfterInstall: Secrets Manager -> liquibase tag -> update
     start_app.sh              # Khởi động Flask app
     validate_service.sh       # Gọi /health & /items xác nhận bảng mới hoạt động
   appspec.yml                 # Đặc tả CodeDeploy tại thư mục gốc bundle
   ```

   - **Bảo mật bắt buộc:** `run_migration.sh` dùng `set -euo pipefail`, lấy secret qua `aws secretsmanager get-secret-value` bằng `LabInstanceProfile`, tạo file properties tạm với `chmod 600` và xóa ngay qua `trap ... EXIT`; không in mật khẩu ra stdout/log.
   - Mọi changeset mới phải có block `rollback` tường minh và **không sửa lại** changeset đã chạy trên DB.

4. **Tạo CodeDeploy Application & Deployment Groups**
   - Tạo Application `db-migration-cicd-app` (Compute platform: `EC2/On-Premises`).
   - Tạo 2 Deployment Groups `db-migration-cicd-dev-dg` và `db-migration-cicd-prod-dg`, Service Role là **`LabRole`**, target EC2 bằng 2 tag group (`Project=db-migration-cicd` và `Environment=dev|prod`), bật **Automatic Rollback** khi deployment thất bại.

5. **Kiểm thử từng thành phần & quản trị chi phí cuối buổi**
   - Đóng gói thử bundle lên S3 và tạo deployment test lên `dev-dg`, đối chiếu thứ tự lifecycle events và bảng `DATABASECHANGELOG` trên RDS `dev`.
   - Cuối buổi làm việc: lưu log/ảnh chụp minh chứng rồi **Stop cả EC2 và RDS** (lưu ý RDS tự động start lại sau 7 ngày stop).

## Đầu ra và tiêu chí hoàn thành

- [x] 2 RDS PostgreSQL `dev` & `prod` tách biệt, `rds-sg` chỉ mở port `5432` cho `ec2-sg`; Secrets Manager có endpoint thật.
- [x] 2 EC2 `dev` & `prod` cài CodeDeploy Agent (`active`), Liquibase CLI, Flask app và gắn `LabInstanceProfile`.
- [x] Repo có `app/`, `liquibase/`, `scripts/`, `appspec.yml` hoàn chỉnh, không chứa hardcode secrets.
- [x] Có Deployment ID thực tế (`d-SPZJR16FN`) trên `dev-dg` thành công với hook `AfterInstall` chạy migration trước `ApplicationStart` và `ValidateService` trả về HTTP `200`.
- [x] Worklog Tuần 2 đạt tối thiểu **8 giờ** thực tế và lưu ảnh bằng chứng vào `docs/bang-chung/`.

## Worklog Tuần 2

| Ngày (UTC+7) | Sinh viên | Công việc đã làm | Giờ thực tế | Commit / Bằng chứng |
|---|---|---|---:|---|
| 15/12/2026 | Nguyễn Minh Huân | Đưa 2 file `.drawio` gốc vào `docs/`, cập nhật link trong `work/Tuan-1.md` theo nhận xét GVHD. | 0h15 | [work/Tuan-1.md](Tuan-1.md) · [docs/](../docs/) |
| 15/12/2026 | Nguyễn Minh Huân | Viết Flask app (`app/`), Liquibase changelogs (`liquibase/`), `appspec.yml` & hook scripts (`scripts/`), tạo `guide/Tuan-2.md`. | 2h30 | `d6b23d6` · [appspec.yml](../appspec.yml) · [guide/Tuan-2.md](../guide/Tuan-2.md) |
| 15/12/2026 | Nguyễn Minh Huân | Tạo 2 RDS PostgreSQL (`dev` & `prod`), cập nhật endpoint thật vào Secrets Manager, chụp minh chứng & Stop RDS. | 2h00 | `4179494` · [06-rds-dev-prod.png](../docs/bang-chung/06-rds-dev-prod.png) · [07-secrets-updated.png](../docs/bang-chung/07-secrets-updated.png) |
| 17/12/2026 | Nguyễn Minh Huân | Tạo 2 EC2 `t3.micro` (`dev` & `prod`) cài CodeDeploy Agent, Java 17, Liquibase CLI, JDBC, Python/Flask; tạo CodeDeploy App & Deployment Groups (`dev-dg`, `prod-dg`). | 1h45 | [08-ec2-dev-prod.png](../docs/bang-chung/08-ec2-dev-prod.png) |
| 17/12/2026 | Nguyễn Minh Huân | Đóng gói bundle lên S3, chạy deployment test `d-SPZJR16FN` lên `dev-dg` (`Succeeded`), chụp minh chứng, Stop EC2/RDS & hoàn thiện báo cáo Tuần 2. | 1h40 | `8a2b5d5` · [09-codedeploy-dev-succeeded.png](../docs/bang-chung/09-codedeploy-dev-succeeded.png) |
| | | **Tổng** | **8h10** | |

### 2. Kết quả đạt được

- Tạo thành công 2 RDS PostgreSQL độc lập (`db-migration-cicd-dev-db` và `db-migration-cicd-prod-db`, `db.t3.micro`, Single-AZ, `20 GiB gp3`) và cập nhật endpoint thật vào Secrets Manager (`db-migration-cicd/dev/db`, `db-migration-cicd/prod/db`).
- Tạo 2 EC2 `t3.micro` (`db-migration-cicd-dev-ec2` và `db-migration-cicd-prod-ec2`) gắn `LabInstanceProfile`, cài sẵn CodeDeploy Agent, Java 17, Liquibase CLI, PostgreSQL JDBC Driver và Python/Flask.
- Hoàn thiện bộ code triển khai gồm `app/` (Flask `/health`, `/items`), `liquibase/` (`db.changelog-master.yaml` và changeset `001-create-items-table.yaml` có `rollback` tường minh), `appspec.yml` và 5 hook scripts trong `scripts/` (không hardcode secrets).
- Tạo CodeDeploy Application `db-migration-cicd-app` và 2 Deployment Groups (`dev-dg`, `prod-dg`) dùng `LabRole`; chạy deployment `d-SPZJR16FN` lên `dev-dg` đạt **`Succeeded`** (`AfterInstall` chạy Liquibase trước `ApplicationStart` và `ValidateService` trả HTTP `200`).
- Lưu đủ 4 ảnh minh chứng Tuần 2 (`06-rds-dev-prod.png`..`09-codedeploy-dev-succeeded.png`) trong `docs/bang-chung/` và Stop toàn bộ EC2/RDS cuối buổi để tối ưu chi phí.

### 3. Phần có AI hỗ trợ (Tuần 2)

- **Công cụ AI:** Antigravity (Gemini).
- **Mức độ sử dụng:** Hỗ trợ viết khung code mẫu (`app/`, `liquibase/`, `scripts/`, `appspec.yml`), soạn hướng dẫn `guide/Tuan-2.md` và rà soát lệnh AWS CLI. Sinh viên trực tiếp chạy triển khai trên AWS Academy Learner Lab, kiểm chứng kết quả deployment (`d-SPZJR16FN`), chụp ảnh minh chứng và nắm vững cơ chế hoạt động từng hook để giải trình khi vấn đáp.

### Kế hoạch Tuần 3

1. Tích hợp GitHub Actions tự động đóng gói bundle lên S3 và kích hoạt CodeDeploy khi có thay đổi.
2. Cấu hình CloudWatch Logs thu thập log CodeDeploy, Liquibase và Flask app.
3. Đóng gói hạ tầng bằng CloudFormation (IaC) tương thích `LabRole`/`LabInstanceProfile`.
4. Kiểm thử luồng triển khai end-to-end từ GitHub qua `dev` lên `prod`. Xem chi tiết tại [work/Tuan-3.md](Tuan-3.md).

## Tài liệu AWS & Liquibase chính thức

- [AWS CodeDeploy AppSpec File Reference (EC2/On-Premises)](https://docs.aws.amazon.com/codedeploy/latest/userguide/reference-appspec-file.html)
- [Liquibase `DATABASECHANGELOG` & `DATABASECHANGELOGLOCK`](https://docs.liquibase.com/concepts/tracking-tables/tracking-tables.html)
