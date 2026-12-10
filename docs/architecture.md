# Kiến Trúc Hệ Thống & Nghiên Cứu Dịch Vụ (Tuần 1)

> **Thông tin dự án**
> - **Đề tài:** CI/CD for Database Changes with Liquibase and CodeDeploy Hooks
> - **Môn học:** Cloud Computing đợt 2 – HK1 2026–2027 (GVHD: Huỳnh Xuân Phụng)
> - **Sinh viên thực hiện:** Nguyễn Minh Huân (`24110220`)
> - **Môi trường triển khai:** AWS Academy Learner Lab (`us-east-1`)
> - **Minh bạch hỗ trợ AI:** Tài liệu thiết kế và khung cấu hình mẫu có sự hỗ trợ tổng hợp và chuẩn hóa từ AI; toàn bộ tài nguyên thực tế phải được triển khai, kiểm chứng và giải trình trực tiếp trên AWS Academy Learner Lab.

---

## 1. Cấu Hình Kỹ Thuật Đã Chốt Cho Phase 1

| Hạng mục | Lựa chọn | Lý do lựa chọn & Tương thích Learner Lab |
|---|---|---|
| **AWS Region** | `us-east-1` | Thuộc 2 region được phép (`us-east-1`, `us-west-2`), tương thích đầy đủ dịch vụ Lab. |
| **Tag chuẩn** | `Project=db-migration-cicd`, `Owner=NguyenMinhHuan-24110220`, `Environment=dev\|prod\|shared` | Tuân thủ quy định tagging quản trị chi phí và phân tách môi trường. |
| **Database Engine** | **Amazon RDS PostgreSQL** (`db.t3.micro` / `db.t4g.micro`, Single-AZ) | Hỗ trợ **Transactional DDL** rất tốt — khi 1 câu lệnh DDL trong changeset lỗi, PostgreSQL tự rollback toàn bộ transaction của changeset đó, hạn chế nửa vời schema. |
| **Ứng dụng mẫu EC2** | **Python (Flask)** trên `t3.micro` / `t2.micro` | Nhẹ, tiêu thụ ít RAM (< 150 MB), không cần bước compile nặng trên EC2 nhỏ, dễ chứng minh kết nối RDS & healthcheck. |
| **Schema Migration** | **Liquibase CLI** | Quản lý version schema qua `DATABASECHANGELOG` & khóa đồng thời `DATABASECHANGELOGLOCK`, hỗ trợ `tag` và `rollback` tường minh. |
| **CI/CD Pipeline** | **GitHub + GitHub Actions → Amazon S3 → AWS CodeDeploy** | Learner Lab hạn chế tạo mới CodeCommit repo; GitHub Actions đóng gói artifact bundle (`appspec.yml`, `liquibase/`, `app/`, `scripts/`) lên S3 rồi kích hoạt CodeDeploy. |
| **Mạng (VPC)** | **Default VPC** + 2 Security Groups (`db-migration-cicd-ec2-sg`, `db-migration-cicd-rds-sg`) | Không phát sinh chi phí NAT Gateway; cô lập RDS bằng SG-to-SG reference (chỉ cho phép `ec2-sg` vào cổng `5432`). |
| **IaC (Tuần 3)** | **AWS CloudFormation** | Native AWS, sử dụng trực tiếp `LabRole` qua AWS CLI mà không cần cài thêm tool quản lý state ngoài. |

---

## 2. Nghiên Cứu Các Dịch Vụ Sử Dụng

### 2.1. Năm dịch vụ bắt buộc theo đề tài
1. **GitHub & GitHub Actions (Source & CI Orchestrator):**
   - Lưu trữ source code ứng dụng, Liquibase changelogs, `appspec.yml`, hook scripts và CloudFormation templates.
   - GitHub Actions chạy kiểm tra cấu trúc (validate YAML/changelog), đóng gói file `.zip` chứa `appspec.yml` ở thư mục gốc, upload lên S3 và gọi `aws deploy create-deployment`.
   - *Lưu ý Learner Lab:* Do Learner Lab cấp temporary session credentials (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`) theo từng phiên ~4 giờ, không được commit vào repo mà lưu trong **GitHub Repository Secrets** và cập nhật khi chạy phiên lab mới.
2. **AWS Secrets Manager (Quản lý thông tin nhạy cảm):**
   - Lưu thông tin kết nối DB cho `dev` (`db-migration-cicd/dev/db`) và `prod` (`db-migration-cicd/prod/db`) dưới dạng JSON (`host`, `port`, `dbname`, `username`, `password`).
   - EC2 đọc secret trực tiếp tại runtime thông qua IAM Instance Profile **`LabInstanceProfile`** — **Zero Hardcoded Secrets** trong Git, `liquibase.properties`, `appspec.yml` hay shell script.
3. **Amazon EC2 + CodeDeploy Agent (Runtime & Migration Executor):**
   - Chạy ứng dụng Python Flask và cài đặt sẵn **CodeDeploy Agent**, **Java Runtime (JRE)**, **Liquibase CLI** + **PostgreSQL JDBC Driver**, **AWS CLI**.
   - Gắn `LabInstanceProfile` để đọc bundle từ S3, đọc secret từ Secrets Manager và đẩy log lên CloudWatch Logs.
   - Kích thước đề xuất: `t3.micro` (2 vCPU, 1 GB RAM, EBS `gp3` 20 GB).
4. **AWS CodeDeploy (Deployment & Lifecycle Hook Orchestrator):**
   - Sử dụng **Application** (`db-migration-cicd-app`, compute platform `EC2/On-premises`) và 2 **Deployment Groups**: `dev-dg` và `prod-dg` (dùng **`LabRole`** làm Service Role).
   - Điều khiển thứ tự triển khai theo `appspec.yml`: dừng app cũ → cài đặt file mới → **chạy Liquibase migration trước khi app mới khởi động** → khởi động app → kiểm tra healthcheck (`ValidateService`).
   - Nếu hook migration trả về exit code khác `0`, CodeDeploy dừng deployment ngay lập tức và kích hoạt **Auto Rollback** (theo cấu hình Deployment Group) về revision thành công trước đó.
5. **Amazon RDS for PostgreSQL (Cơ sở dữ liệu Dev & Prod):**
   - Hai instance độc lập: `db-migration-cicd-dev-db` và `db-migration-cicd-prod-db` (`db.t3.micro`, Single-AZ, 20 GB `gp3`, `PubliclyAccessible=false`).
   - Lưu giữ bảng dữ liệu ứng dụng cùng 2 bảng metadata của Liquibase: `DATABASECHANGELOG` (lịch sử changeset đã chạy) và `DATABASECHANGELOGLOCK` (khóa chống chạy song song).

### 2.2. Các dịch vụ hỗ trợ (Nền tảng Tuần 1 & Monitoring Tuần 3)
- **Amazon S3:** Lưu trữ deployment revision bundle (`.zip`) với Versioning enabled và Server-Side Encryption (SSE-S3).
- **Amazon VPC & Security Groups:** Tận dụng Default VPC; tách biệt rõ `ec2-sg` (nhận HTTP/app port & SSH giới hạn theo IP hiện tại nếu cần debug) và `rds-sg` (chỉ nhận TCP `5432` từ `ec2-sg`).
- **IAM (`LabRole` & `LabInstanceProfile`):** Quy chuẩn cứng của Learner Lab; không tạo mới IAM User/Role/Policy.
- **Amazon CloudWatch Logs (Tuần 3):** Thu thập log từ CodeDeploy Agent, script migration và Flask app để theo dõi tập trung và làm minh chứng.

---

## 3. Sơ Đồ Kiến Trúc Tổng Thể (AWS Architecture)

```mermaid
flowchart TB
    Dev["Sinh viên / Developer"] -->|"git push (main / dev)"| GH["GitHub Repository"]
    GH -->|"Trigger workflow"| GHA["GitHub Actions CI"]
    GHA -->|"1. Đóng gói revision .zip + upload"| S3["Amazon S3 Artifact Bucket (Versioning)"]
    GHA -->|"2. aws deploy create-deployment (LabRole)"| CD["AWS CodeDeploy (dev-dg / prod-dg)"]

    subgraph VPC["Default VPC (us-east-1)"]
        subgraph PublicSubnet["Public Subnets (EC2)"]
            EC2Dev["EC2 Dev (t3.micro + LabInstanceProfile)<br/>CodeDeploy Agent + Liquibase + Flask App"]
            EC2Prod["EC2 Prod (t3.micro + LabInstanceProfile)<br/>CodeDeploy Agent + Liquibase + Flask App"]
        end

        subgraph DBSubnet["RDS Subnets (SG-isolated, No Public IP)"]
            RDSDev[("RDS PostgreSQL Dev<br/>db.t3.micro Single-AZ")]
            RDSProd[("RDS PostgreSQL Prod<br/>db.t3.micro Single-AZ")]
        end
    end

    SM["AWS Secrets Manager<br/>dev/db & prod/db"]
    CW["Amazon CloudWatch Logs<br/>(Tuần 3)"]

    CD -->|"Triển khai theo appspec.yml"| EC2Dev
    CD -->|"Triển khai theo appspec.yml"| EC2Prod
    EC2Dev -->|"Đọc bundle .zip"| S3
    EC2Prod -->|"Đọc bundle .zip"| S3
    EC2Dev -->|"GetSecretValue"| SM
    EC2Prod -->|"GetSecretValue"| SM
    EC2Dev -->|"TCP 5432 (ec2-sg -> rds-sg)"| RDSDev
    EC2Prod -->|"TCP 5432 (ec2-sg -> rds-sg)"| RDSProd
    EC2Dev -.->|"Đẩy logs"| CW
    EC2Prod -.->|"Đẩy logs"| CW
```

---

## 4. Luồng CI/CD & Cơ Chế CodeDeploy Hook Chặn Lỗi Schema

Đây là **trọng tâm kỹ thuật** của đề tài: đảm bảo schema mới được kiểm soát và cập nhật **trước** `ApplicationStart`, và ứng dụng **không bao giờ** khởi chạy trên một migration thất bại.

```mermaid
sequenceDiagram
    autonumber
    actor User as Sinh viên
    participant GH as GitHub + Actions
    participant S3 as Amazon S3
    participant CD as AWS CodeDeploy
    participant EC2 as EC2 (Agent + Liquibase + App)
    participant SM as Secrets Manager
    participant RDS as RDS PostgreSQL

    User->>GH: Push thay đổi (changelog + app)
    GH->>GH: Validate cấu trúc bundle & changelog
    GH->>S3: Upload revision bundle (.zip)
    GH->>CD: create-deployment (Deployment Group: dev-dg)
    CD->>EC2: Tải bundle mới về instance

    Note over CD,EC2: Giai đoạn 1 - Dừng app cũ
    CD->>EC2: Hook: ApplicationStop (dừng Flask service)

    Note over CD,EC2: Giai đoạn 2 - Cài đặt & Pre-Start Migration Hook
    CD->>EC2: Hook: BeforeInstall (chuẩn bị môi trường & quyền)
    CD->>EC2: Hook: AfterInstall -> run_migration.sh (set -euo pipefail)
    EC2->>SM: Lấy thông tin kết nối DB theo Environment
    SM-->>EC2: JSON {host, port, dbname, username, password}
    EC2->>EC2: Tạo file properties tạm (chmod 600 + trap xóa khi thoát)
    EC2->>RDS: liquibase tag (gắn mốc trước migration)
    EC2->>RDS: liquibase update (cập nhật schema + DATABASECHANGELOG)

    alt Migration thành công (exit code = 0)
        EC2-->>CD: Hook AfterInstall PASS
        Note over CD,EC2: Giai đoạn 3 - Khởi động & Kiểm chứng
        CD->>EC2: Hook: ApplicationStart (khởi động Flask app)
        CD->>EC2: Hook: ValidateService (curl /health & /items kiểm tra bảng mới)
        EC2->>RDS: Truy vấn bảng/cột mới
        RDS-->>EC2: Trả về dữ liệu hợp lệ (HTTP 200)
        EC2-->>CD: Deployment SUCCEEDED
    else Migration thất bại (exit code != 0)
        RDS-->>EC2: Lỗi SQL / Liquibase checksum / constraint
        EC2-->>CD: Hook AfterInstall FAIL (KHÔNG chạy ApplicationStart)
        CD->>CD: Đánh dấu Deployment FAILED & kích hoạt Auto-Rollback
    end
```

---

## 5. Chiến Lược Tách Biệt Môi Trường & Rollback

### 5.1. Ma trận tách biệt Dev và Prod

| Thành phần | Môi trường `dev` | Môi trường `prod` |
|---|---|---|
| **EC2 Instance** | Tag `Environment=dev` (`db-migration-cicd-ec2-dev`) | Tag `Environment=prod` (`db-migration-cicd-ec2-prod`) |
| **CodeDeploy Deployment Group** | `db-migration-cicd-dev-dg` (chạy trước khi push lên nhánh `dev` hoặc `main`) | `db-migration-cicd-prod-dg` (chỉ chạy sau khi `dev` pass và được phê duyệt/merge) |
| **Secrets Manager** | `db-migration-cicd/dev/db` | `db-migration-cicd/prod/db` |
| **RDS PostgreSQL** | `db-migration-cicd-dev-db` | `db-migration-cicd-prod-db` |
| **Mục tiêu** | Kiểm thử changelog mới, kiểm thử rollback trước | Phiên bản ổn định đã qua kiểm chứng ở `dev` |

### 5.2. Hai kịch bản Rollback Testing (Bắt buộc ở Tuần 4)
1. **Rollback chủ động bằng Liquibase (Application-level / DB Schema Rollback):**
   - Trước mỗi lần `liquibase update`, hook script gắn mốc `liquibase tag <tag-name>`.
   - Khi cần hoàn tác thay đổi schema vừa chạy, thực thi `liquibase rollback --tag=<tag-name>` (sử dụng block `rollback` được khai báo tường minh trong từng changeset) và kiểm chứng lại bảng `DATABASECHANGELOG` + schema trên RDS.
2. **Rollback bị động khi CodeDeploy Hook thất bại (Deployment-level Rollback):**
   - Đưa vào 1 changeset cố tình lỗi (ví dụ tạo constraint vi phạm dữ liệu hoặc cú pháp SQL sai ở môi trường test).
   - Hook `AfterInstall` chạy `run_migration.sh` với `set -euo pipefail`, nhận lỗi từ Liquibase → thoát với mã lỗi khác `0`.
   - `ApplicationStart` **bị chặn**; CodeDeploy ghi nhận lỗi tại lifecycle event `AfterInstall` và thực hiện **Auto Rollback** về revision ổn định trước đó.

---

## 6. Ràng Buộc Bảo Mật & Quản Trị Chi Phí AWS Learner Lab

- **IAM:** Chỉ dùng `LabRole` (cho CodeDeploy Service Role) và `LabInstanceProfile` (cho EC2). Không tạo IAM User/Role/Group mới.
- **Secrets:** Không lưu AWS keys, mật khẩu RDS hay JDBC string có mật khẩu trong repository. File tạm trên EC2 dùng `chmod 600` và dọn sạch bằng `trap ... EXIT`.
- **Network:** RDS đặt `PubliclyAccessible=false`, Security Group `rds-sg` chỉ mở cổng `5432` cho nguồn là `ec2-sg`.
- **Compute & EBS:** Chỉ dùng tối đa 2 EC2 `t3.micro` (tổng 4 vCPU ≪ giới hạn 32 vCPU, 2 instances ≪ 9 instances) và 2 RDS `db.t3.micro` Single-AZ; tổng EBS ~ 80 GB `gp3` (≤ giới hạn 100 GB).
- **Vận hành tiết kiệm:** Stop EC2 & RDS sau mỗi phiên lab (lưu ý RDS sẽ tự khởi động lại sau 7 ngày stop, nên cần kiểm tra định kỳ hoặc xóa tạm khi chưa dùng dài ngày; Tuần 3 đóng gói bằng CloudFormation giúp dựng lại nhanh).

---

## 7. Định Hướng Mở Rộng (Special Topic: Database DevOps)

Kiến trúc Phase 1 được module hóa để sẵn sàng tái sử dụng cho giai đoạn mở rộng:
- **Phase 2 (Data & Migration Performance Testing):** Mở rộng workflow để đo thời gian thực thi từng changeset trên tập dữ liệu giả lập lớn (kiểm tra table lock của `ALTER TABLE` trên PostgreSQL).
- **Phase 3 (Schema Drift Detection):** Dùng lệnh `liquibase diff` / `liquibase diff-changelog` định kỳ giữa `dev` và `prod` để phát hiện thay đổi thủ công ngoài pipeline và cảnh báo qua CloudWatch/SNS.
- **Research (Zero-Downtime Migration Strategies):** Áp dụng mẫu **Expand–Contract (Parallel Change)** trên Liquibase (thêm cột mới nullable → dual-write ở app → backfill dữ liệu → chuyển read sang cột mới → xóa cột cũ) và đo lường downtime / latency so sánh với migration khóa bảng trực tiếp.
