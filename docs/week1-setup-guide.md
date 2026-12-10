# Hướng Dẫn Thực Hành Tuần 1 — Thiết Lập Nền Tảng AWS Learner Lab

> **Mục tiêu Tuần 1:** Kiểm tra quyền `LabRole`/`LabInstanceProfile`, khảo sát Default VPC, dựng Security Groups tách biệt, tạo S3 Artifact Bucket, khởi tạo khung Secrets Manager cho `dev`/`prod`, gắn đủ tags và lưu minh chứng vào `evidence/week1/`.

---

## Bước 0: Chuẩn bị phiên AWS Academy Learner Lab

1. Đăng nhập **AWS Academy** → khóa học **AWS Academy Learner Lab** (`ALLv2EN-US-LTI13-197937`).
2. Nhấn **Start Lab**, đợi chấm trạng thái chuyển sang **màu xanh lá** rồi nhấn **AWS** để mở AWS Management Console.
3. Kiểm tra góc trên bên phải Console đang chọn đúng Region **N. Virginia (`us-east-1`)**.
4. Mở **AWS CloudShell** (biểu tượng `>_` trên thanh điều hướng Console) — *khuyến nghị chạy trực tiếp trên CloudShell vì máy Windows hiện tại chưa cài AWS CLI và CloudShell tự nhận đúng session của Learner Lab.*

---

## Bước 1: Kiểm tra Account ID, Region và IAM (`LabRole` / `LabInstanceProfile`)

> **Quy tắc cứng:** Tuyệt đối **không** tạo IAM User, IAM Role hoặc Instance Profile mới trong Learner Lab.

Chạy các lệnh sau trong **AWS CloudShell**:

```bash
export AWS_DEFAULT_REGION=us-east-1

# 1. Xem Account ID & Caller ARN (chụp ảnh output này cho evidence!)
aws sts get-caller-identity

# 2. Kiểm tra LabRole (dùng cho CodeDeploy Service Role)
aws iam get-role --role-name LabRole --query 'Role.[RoleName,Arn]' --output table

# 3. Kiểm tra LabInstanceProfile (dùng gắn cho EC2)
aws iam get-instance-profile --instance-profile-name LabInstanceProfile --query 'InstanceProfile.[InstanceProfileName,Arn]' --output table
```

**Giải thích phục vụ vấn đáp:**
- `LabRole` đóng vai trò **Service Role** để AWS CodeDeploy có quyền truy vấn EC2 tags, đọc trạng thái instance và điều phối deployment.
- `LabInstanceProfile` gắn vào EC2 để **CodeDeploy Agent** đọc bundle từ S3 và script migration gọi `secretsmanager:GetSecretValue` mà **không cần lưu AWS Access Key lên EC2**.

---

## Bước 2: Chạy Script Dựng Nền Tảng Tuần 1 (Hoặc Làm Từng Bước Trên Console)

Bạn có thể tải/copy file [week1_foundation.sh](file:///d:/SPKT/2026-2027%20(3)/HK1/CLOUD/Database_Migration_CI-CD/scripts/aws/week1_foundation.sh) vào CloudShell (hoặc clone repo GitHub lên CloudShell sau khi push code) rồi chạy:

```bash
# Kiểm tra script trước khi chạy
chmod +x scripts/aws/week1_foundation.sh

# Chạy script dựng nền tảng (nếu muốn mở SSH/Flask test cho IP máy bạn ngay, truyền thêm ADMIN_CIDR)
# Ví dụ: ADMIN_CIDR="YOUR_PUBLIC_IP/32" ./scripts/aws/week1_foundation.sh
./scripts/aws/week1_foundation.sh
```

### Script thực hiện chính xác 5 việc sau (tự động gắn đủ tags `Project`, `Owner`, `Environment`):
1. **Tìm Default VPC & Subnets** tại `us-east-1`.
2. **Tạo 2 Security Groups:**
   - `db-migration-cicd-ec2-sg`: Security Group cho các EC2 chạy Flask app + Liquibase.
   - `db-migration-cicd-rds-sg`: Security Group cho RDS PostgreSQL, chỉ mở inbound **TCP `5432`** từ nguồn là **`db-migration-cicd-ec2-sg`** (tuyệt đối không mở `0.0.0.0/0`).
3. **Tạo S3 Artifact Bucket:** `db-migration-cicd-artifacts-<ACCOUNT_ID>-us-east-1`
   - Bật **Block All Public Access**
   - Bật **Bucket Versioning** (để truy vết mọi phiên bản deployment bundle)
   - Bật **Server-Side Encryption (AES-256)**
4. **Khởi tạo 2 Secrets trên AWS Secrets Manager:**
   - `db-migration-cicd/dev/db`
   - `db-migration-cicd/prod/db`
   - Mật khẩu được sinh ngẫu nhiên tại runtime qua `aws secretsmanager get-random-password` — **không có bất kỳ mật khẩu nào nằm trong mã nguồn**. Giá trị `host` tạm đặt là `PENDING_RDS_*_ENDPOINT` và sẽ cập nhật ngay khi tạo RDS ở Tuần 2.

---

## Bước 3: Kiểm Tra Lại Tài Nguyên & Tagging

Chạy lệnh kiểm tra nhanh trên CloudShell để đối chiếu toàn bộ tài nguyên đã gắn tag chuẩn:

```bash
# Kiểm tra Security Groups
aws ec2 describe-security-groups \
  --filters "Name=tag:Project,Values=db-migration-cicd" \
  --query 'SecurityGroups[*].[GroupName,GroupId,IpPermissions[0].FromPort,IpPermissions[0].UserIdGroupPairs[0].GroupId]' \
  --output table

# Kiểm tra S3 Bucket
aws s3 ls | grep db-migration-cicd

# Kiểm tra Secrets Manager (chỉ liệt kê metadata, không in password)
aws secretsmanager list-secrets \
  --filters Key=tag-key,Values=Project Key=tag-value,Values=db-migration-cicd \
  --query 'SecretList[*].[Name,ARN,LastChangedDate]' \
  --output table
```

---

## Bước 4: Lưu Minh Chứng Tuần 1 & Dọn Dẹp Cuối Phiên

1. Chụp các ảnh màn hình theo checklist trong [evidence/README.md](file:///d:/SPKT/2026-2027%20(3)/HK1/CLOUD/Database_Migration_CI-CD/evidence/README.md), đảm bảo thấy rõ **Account ID, Region (`us-east-1`) và thời gian**.
2. Cập nhật số giờ và kết quả thực hành vào [docs/worklog.md](file:///d:/SPKT/2026-2027%20(3)/HK1/CLOUD/Database_Migration_CI-CD/docs/worklog.md).
3. **Chi phí Tuần 1:**
   - Default VPC, Security Groups: **$0**.
   - S3 Bucket trống (chưa lưu revision lớn): **$0 / xấp xỉ $0**.
   - Secrets Manager: **$0.40 / secret / tháng** (tính theo giờ lưu trữ, xấp xỉ ~$0.01/ngày cho 2 secrets; nếu muốn tiết kiệm tuyệt đối giữa các tuần chưa dùng có thể giữ vì 2 secrets chỉ tốn vài cent, và xóa ở bước cleanup cuối đợt Tuần 4).
4. **Kết thúc buổi học:** Thoát CloudShell / đóng phiên Learner Lab (nhấn **End Lab** hoặc để lab tự hết giờ) sau khi kiểm tra không có EC2 hay RDS nào đang chạy phát sinh phí.
