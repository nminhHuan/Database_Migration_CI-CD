# Hướng dẫn Tuần 1 — Thiết kế kiến trúc và dựng nền tảng

Làm theo thứ tự dưới đây trên **AWS Academy Learner Lab (`us-east-1`)** để kiểm tra quyền Lab (`LabRole` / `LabInstanceProfile`), dựng nền tảng mạng/bảo mật (`Default VPC`, `ec2-sg`, `rds-sg`), S3 artifact bucket, khung Secrets Manager cho `dev`/`prod`, gắn đủ tags và lưu baseline + bằng chứng. Kế hoạch gốc nằm trong [work/Tuan-1.md](../work/Tuan-1.md).

## 1. Khởi động Lab và kiểm tra quyền

1. Đăng nhập **AWS Academy** → khóa học **AWS Academy Learner Lab** → bấm **Start Lab** (chờ đèn chuyển **xanh**) → bấm **AWS** mở Management Console.
2. Kiểm tra góc trên phải Console đang chọn đúng Region **`us-east-1` (N. Virginia)**.
3. Mở **AWS CloudShell** (biểu tượng `>_` trên thanh điều hướng Console) — *khuyến nghị chạy trên CloudShell vì tự nhận phiên đăng nhập của Learner Lab.*
4. Kiểm tra `LabRole` (dùng làm Service Role cho CodeDeploy ở Tuần 2) và `LabInstanceProfile` (gắn cho EC2 ở Tuần 2). **Tuyệt đối không** tạo IAM user, role hoặc instance profile mới.

```bash
export AWS_DEFAULT_REGION=us-east-1
date -Iseconds
aws sts get-caller-identity --region us-east-1
aws iam get-role --role-name LabRole --query 'Role.{Name:RoleName,Arn:Arn}'
aws iam get-instance-profile --instance-profile-name LabInstanceProfile --query 'InstanceProfile.{Name:InstanceProfileName,Arn:Arn}'
```

## 2. Chạy script dựng nền tảng Tuần 1

Clone repo từ GitHub vào CloudShell và chạy [learner/dung-nen-tang-tuan-1.sh](../learner/dung-nen-tang-tuan-1.sh):

```bash
git clone https://github.com/nminhHuan/Database_Migration_CI-CD.git
cd Database_Migration_CI-CD
chmod +x learner/dung-nen-tang-tuan-1.sh learner/kiem-tra-tuan-1.sh
./learner/dung-nen-tang-tuan-1.sh
```

Script tự động thực hiện (idempotent, chạy lại an toàn):
- Tìm **Default VPC** và liệt kê **Subnets** tại `us-east-1`.
- Tạo 2 Security Groups:
  - `db-migration-cicd-ec2-sg`: cho các EC2 chạy Flask app + Liquibase ở Tuần 2.
  - `db-migration-cicd-rds-sg`: chỉ mở inbound **TCP `5432`** từ nguồn là **`db-migration-cicd-ec2-sg`** (không mở `0.0.0.0/0`).
- Tạo **S3 Artifact Bucket** `db-migration-cicd-artifacts-<ACCOUNT_ID>-us-east-1`, bật **Block All Public Access**, **Versioning**, **SSE-S3 (`AES256`)**.
- Tạo khung 2 secrets **`db-migration-cicd/dev/db`** và **`db-migration-cicd/prod/db`** với mật khẩu sinh ngẫu nhiên qua `aws secretsmanager get-random-password` (không hardcode mật khẩu; file tạm `chmod 600` và xóa bằng `trap`).
- Gắn đủ tags: `Project=db-migration-cicd`, `Owner=NguyenMinhHuan-24110220`, `Environment=shared|dev|prod`.

*(Tùy chọn: nếu muốn mở cổng `22` và `5000` trên `ec2-sg` cho IP máy bạn ngay, chạy `ADMIN_CIDR="<IP_CUA_BAN>/32" ./learner/dung-nen-tang-tuan-1.sh`.)*

## 3. Kiểm tra lại toàn bộ tài nguyên & quyền đọc dịch vụ

Chạy script kiểm tra read-only [learner/kiem-tra-tuan-1.sh](../learner/kiem-tra-tuan-1.sh) (truyền thêm tên S3 bucket vừa tạo nếu muốn kiểm tra chi tiết cấu hình bucket):

```bash
./learner/kiem-tra-tuan-1.sh "db-migration-cicd-artifacts-<ACCOUNT_ID>-us-east-1"
```

Script sẽ kiểm tra:
- Account ID & caller identity
- Trust policy của `LabRole` & `LabInstanceProfile`
- Default VPC, Security Groups (`ec2-sg`, `rds-sg`)
- Quyền đọc dịch vụ Tuần 2–3: `rds`, `deploy`, `secretsmanager`, `cloudformation`
- Cấu hình bảo mật & tags của S3 bucket

## 4. Lưu baseline, bằng chứng và đóng phiên Lab

1. Điền các ID thực tế (`VPC_ID`, `EC2_SG_ID`, `RDS_SG_ID`, `S3 Bucket`, kết quả quyền Lab) vào [docs/baseline-tuan-1.md](../docs/baseline-tuan-1.md).
2. Chụp đủ 5 ảnh minh chứng theo hướng dẫn trong [docs/bang-chung/README.md](../docs/bang-chung/README.md) — đảm bảo thấy **Account ID, Region `us-east-1`, thời gian** và **không chụp giá trị password trong Secrets Manager**.
3. Cập nhật ngày & số giờ thực tế (≥ 8 giờ) vào [work/Tuan-1.md](../work/Tuan-1.md#worklog-tuần-1).
4. **Kết thúc buổi học:** Kiểm tra không có EC2 hoặc RDS nào đang chạy, sau đó bấm **End Lab** trên trang AWS Academy Learner Lab.

## Checklist hoàn thành Tuần 1

- [x] Có sơ đồ kiến trúc & luồng hook/rollback trong [docs/kien-truc.md](../docs/kien-truc.md).
- [x] Có script dựng nền tảng và script kiểm tra quyền Lab trong `learner/`.
- [ ] Đã chạy trên AWS CloudShell (`us-east-1`), điền đủ [docs/baseline-tuan-1.md](../docs/baseline-tuan-1.md).
- [ ] Đã lưu 5 ảnh minh chứng trong `docs/bang-chung/` và cập nhật worklog ≥ 8 giờ trong [work/Tuan-1.md](../work/Tuan-1.md).
