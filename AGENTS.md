# AGENTS.md — Nguyên Tắc & Quy Chuẩn Đầy Đủ Dự Án Database Migration CI/CD

> **CỔNG KIỂM TRA BẮT BUỘC TRƯỚC KHI LÀM VIỆC:**
> 1. Mọi AI agent (ở mọi phiên chat, subagent, hoặc công cụ lập trình) khi vào workspace này **BẮT BUỘC phải đọc đầy đủ toàn bộ file `AGENTS.md` này TRƯỚC KHI** lên kế hoạch, thiết kế kiến trúc, viết/sửa mã nguồn, chạy thử nghiệm, hay soạn tài liệu báo cáo.
> 2. **LUẬT CẤM SUY DIỄN:** **Cái gì không biết thì phải hỏi người dùng, tuyệt đối không tự suy diễn và tự làm khi không biết.**
> 3. File `AGENTS.md` này chứa toàn bộ quy tắc, ràng buộc AWS Learner Lab và yêu cầu đề tài, là nguồn quy chiếu duy nhất và cao nhất của dự án.

---

## 1. Quy Tắc Tối Thượng: Không Biết Phải Hỏi — Cấm Tự Suy Diễn & Tự Làm

Mọi agent làm việc trong workspace phải tuân thủ tuyệt đối nguyên tắc sau:

1. **Không tự suy diễn khi thiếu thông tin:** Nếu gặp bất kỳ yêu cầu, ngữ cảnh, ràng buộc, thông số hạ tầng AWS thực tế (Region đang dùng, Account ID, VPC/Subnet ID, trạng thái tài nguyên đã tạo hay chưa), lựa chọn công nghệ (RDS engine, ngôn ngữ app mẫu, công cụ IaC, cơ chế trigger CI/CD), thông tin cá nhân (`Owner` tag, MSSV, tên trường) hoặc kịch bản kiểm thử nào **chưa được nêu rõ trong `AGENTS.md` hoặc trong yêu cầu hiện tại của người dùng**, agent **KHÔNG ĐƯỢC tự đoán ý rồi tự ý làm**.
2. **Phải dừng lại và hỏi rõ người dùng:** Khi không biết, không chắc chắn, hoặc có nhiều phương án khác nhau cần quyết định (đặc biệt với các phần cấu hình/công nghệ chưa chốt ở Mục `7.1` hoặc các phần báo cáo/minh chứng ở Tuần 4), agent phải **hỏi thẳng người dùng để xác nhận** trước khi viết code, tạo script, sinh IaC hay sửa tài liệu.
3. **Cách hỏi rõ ràng, có trách nhiệm:** Khi hỏi, nêu ngắn gọn:
   - Điểm nào chưa rõ / chưa có trong `AGENTS.md`;
   - Điểm nào có thể mâu thuẫn với ràng buộc AWS Learner Lab hoặc phạm vi đề tài (nếu có);
   - Câu hỏi cụ thể (hoặc các phương án để người dùng chọn) — tuyệt đối không âm thầm chọn bừa một phương án và thực thi trước khi được xác nhận.
4. **Trung thực học thuật & kết quả kiểm chứng:**
   - Không bịa đặt Account ID, ARN, URL, trạng thái deployment CodeDeploy, output `liquibase`, chi phí AWS hay ảnh chụp minh chứng khi chưa chạy thực tế. Chưa kiểm tra hoặc chưa biết thì phải nói rõ là chưa kiểm tra / chưa biết.
   - Ghi nhận minh bạch phần nào có AI hỗ trợ tạo/debug; mọi đoạn code/cấu hình do AI tạo ra phải đi kèm **giải thích ngắn gọn cơ chế hoạt động** để sinh viên nắm chắc phục vụ buổi vấn đáp với giảng viên.

---

## 2. Thông Tin Đề Tài, Sinh Viên Thực Hiện & Môi Trường AWS Academy

### 2.1. Thông tin đề tài (phải giữ chính xác 100%)
- **Môn học:** Cloud Computing đợt 2 – HK1 2026–2027
- **Giảng viên hướng dẫn (GVHD):** **Huỳnh Xuân Phụng**
- **Nhóm đề tài:** DevOps & IaC
- **Tên đề tài:** **CI/CD for Database Changes with Liquibase and CodeDeploy Hooks**
- **Sinh viên thực hiện (Solo):** **Nguyễn Minh Huân** — `24110220` — Thời lượng **4 tuần** (tối thiểu **8 giờ/tuần**, có weekly worklog).
- **Tag `Owner` chuẩn cho AWS:** `NguyenMinhHuan-24110220` *(chỉ thay đổi nếu người dùng yêu cầu định dạng khác)*.

> Không tự ý thêm, bớt hoặc thay đổi tên đề tài, tên GVHD hay tự bịa họ tên/MSSV sinh viên nếu chưa có xác nhận trực tiếp từ người dùng.

### 2.2. Các khóa học AWS Academy được cung cấp
Sinh viên được cấp 5 khóa học/lab sau trên AWS Academy:
1. **AWS Academy Learner Lab** (`ALLv2EN-US-LTI13-197937`) — *Môi trường thực thi chính để triển khai thực tế toàn bộ tài nguyên dự án.*
2. **AWS Academy Cloud Foundations** (`ACFv2EN-LTI13-196942`) — *Tham chiếu nền tảng VPC, IAM, EC2, RDS, S3, Security.*
3. **AWS Academy Cloud Developing** (`ACDv2EN-LTI13-197933`) — *Tham chiếu phát triển ứng dụng, AWS SDK, Secrets Manager, CI/CD.*
4. **AWS Academy Lab Project - Cloud Web Application Builder** (`ALPCWABv1en-US-LTI13-19...`) — *Tham chiếu mô hình triển khai ứng dụng web trên AWS.*
5. **AWS Academy Lab Project - Microservices and CI/CD Pipeline Builder** (`ALPMCPBv1en-US-LTI13-19...`) — *Tham chiếu thiết kế CI/CD pipeline trên AWS.*

---

## 3. Phát Biểu Bài Toán, Mục Đích & Trọng Tâm Kỹ Thuật

### 3.1. Phát biểu bài toán
- **Vấn đề thực tế:** Khi triển khai ứng dụng có cơ sở dữ liệu, việc cập nhật schema thủ công trên từng môi trường dễ gây sai lệch cấu trúc giữa `dev` và `prod`, thiếu lịch sử thay đổi, khó quay lui khi gặp lỗi, và dễ dẫn đến tình trạng ứng dụng mới khởi động trên schema cũ (hoặc schema lỗi).
- **Định hướng hệ thống:** Đưa các thay đổi schema cơ sở dữ liệu (database changes) vào quy trình **CI/CD** tự động với khả năng **kiểm thử (testing)** và **quay lui (rollback)** thông qua **Liquibase** kết hợp **AWS CodeDeploy Hooks**.

### 3.2. Sản phẩm dự kiến (Phase 1 – 4 tuần)
1. **Liquibase changelog** quản lý phiên bản schema có kiểm thử và cơ chế rollback rõ ràng.
2. Hai môi trường **Dev** và **Prod** tách biệt trên **Amazon RDS**.
3. **CodeDeploy hook** thực thi database migration **trước khi** khởi động/triển khai ứng dụng trên EC2.
4. **Rollback testing** (kiểm thử quay lui cả chủ động bằng Liquibase và khi hook deployment gặp lỗi).

### 3.3. Trọng tâm kỹ thuật bắt buộc
1. **Liquibase & CodeDeploy Hooks là trung tâm bắt buộc:**
   - Mọi thay đổi schema DB bắt buộc đi qua Liquibase changelog (quản lý trạng thái qua `DATABASECHANGELOG` / `DATABASECHANGELOGLOCK`), không sửa tay trực tiếp trên RDS.
   - CodeDeploy hook phải kiểm soát chặt thứ tự thực thi: chạy migration trước `ApplicationStart`, bảo mật thông tin kết nối qua **Secrets Manager**, và chặn ứng dụng khởi động nếu migration thất bại.
2. **Ứng dụng mẫu & IaC đóng vai trò phương tiện kiểm chứng và tự động hóa:**
   - Ứng dụng mẫu trên EC2 giữ mức **tinh gọn**, đủ để chứng minh app kết nối RDS và đọc/ghi đúng bảng/cột trước và sau migration/rollback.
   - **Cấm** over-engineering nghiệp vụ ứng dụng hoặc hạ tầng phức tạp vượt quá sức vận hành của 1 sinh viên trong 4 tuần.

---

## 4. Phạm Vi Thực Hiện, Ràng Buộc AWS Learner Lab & Định Hướng Mở Rộng

### 4.1. Trong phạm vi (In-Scope — Phase 1, 4 tuần)
- Triển khai thực tế 100% trên **AWS Academy Learner Lab** (không giả định có tài khoản AWS thương mại toàn quyền).
- Sử dụng đầy đủ **5 dịch vụ bắt buộc** theo đề tài:
  - **Amazon RDS** (tách biệt môi trường `dev` và `prod`)
  - **AWS CodeDeploy** (Application + Deployment Groups cho `dev` và `prod`)
  - **Amazon EC2** (chạy CodeDeploy Agent, Liquibase CLI và ứng dụng mẫu)
  - **GitHub / CodeCommit** *(ưu tiên **GitHub** vì AWS Learner Lab thường hạn chế quyền tạo mới repository trên CodeCommit)*
  - **AWS Secrets Manager** (lưu thông tin kết nối DB cho `dev` và `prod`)
- Các dịch vụ hỗ trợ cần thiết: **Amazon S3** (lưu deployment revision bundle), **Amazon VPC / Security Groups**, **Amazon CloudWatch** (Logs & monitoring ở Tuần 3).
- Thiết kế vừa sức **1 sinh viên (solo)**, dễ hiểu, dễ bảo trì và dễ giải trình khi vấn đáp.

### 4.2. Ràng buộc cứng của AWS Learner Lab (KHÔNG ĐƯỢC VI PHẠM)
Trước khi sinh bất kỳ CLI command, IaC template hay hướng dẫn nào, AI phải tự kiểm tra các ràng buộc sau:
1. **Region:**
   - **CHỈ** sử dụng `us-east-1` hoặc `us-west-2`. Cấm hardcode các region khác.
2. **IAM (Cấm tạo Role/User mới):**
   - **TUYỆT ĐỐI KHÔNG** tạo IAM User, IAM Group, IAM Role, hoặc Instance Profile mới trong IaC, script hay hướng dẫn.
   - Mọi service role (ví dụ CodeDeploy Service Role) **bắt buộc dùng `LabRole`**.
   - Mọi EC2 instance **bắt buộc gắn `LabInstanceProfile`**.
   - Không lưu `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN` trong repository. Lưu ý khi dùng GitHub Actions với Learner Lab rằng session credentials có thời hạn theo phiên lab.
3. **Giới hạn Compute & Storage (Tối ưu chi phí):**
   - **EC2:** Chỉ dùng từ `nano` đến `large` (ưu tiên `t2.micro` hoặc `t3.micro`). Tối đa **9 instances** và **32 vCPU** chạy đồng thời mỗi region.
   - **EBS:** Tổng dung lượng **≤ 100 GB**, chỉ dùng `gp2` hoặc `gp3` (ưu tiên `gp3` dung lượng nhỏ hợp lý).
   - **RDS:** Dùng instance nhỏ (`db.t3.micro` hoặc `db.t4g.micro`), **Single-AZ**, tắt các tính năng tốn phí không cần thiết trong Phase 1 (Multi-AZ, Performance Insights trả phí, NAT Gateway nếu không bắt buộc).
   - Mọi hướng dẫn triển khai phải nhắc **Stop/Delete tài nguyên sau mỗi phiên làm việc** (và lưu ý RDS tự start lại sau 7 ngày stop).
4. **Tagging bắt buộc:**
   - **MỌI** tài nguyên AWS được tạo (VPC/Subnet/Security Group nếu tự tạo, EC2, RDS, S3, Secrets Manager, CodeDeploy, CloudWatch...) **phải gắn tag**:
     - `Project`: tên thống nhất của dự án *(cần hỏi người dùng xác nhận tên cụ thể, ví dụ `db-migration-cicd`)*
     - `Owner`: `NguyenMinhHuan-24110220`
     - Khuyến nghị thêm `Environment`: `dev` | `prod` | `shared`.

### 4.3. Ngoài phạm vi Phase 1 & Định hướng Special Topic (Phase 2, Phase 3, Research)
- **KHÔNG** tự ý triển khai trong Phase 1 các tính năng vượt phạm vi (ví dụ EKS/Kubernetes, Multi-Region, Multi-AZ RDS đắt đỏ, phức tạp hóa hệ thống).
- Nếu yêu cầu của người dùng trong phiên chat mâu thuẫn với phạm vi đề tài hoặc ràng buộc Learner Lab, agent phải **chỉ rõ điểm mâu thuẫn và hỏi xác nhận** trước khi thực hiện.
- **Định hướng mở rộng (Large-scale Special Topic — Database DevOps):** Kiến trúc, mã nguồn và IaC của Phase 1 phải đủ sạch, modular và giữ đúng ràng buộc Learner Lab để tái sử dụng cho:
  - **Phase 2:** Data & migration performance testing.
  - **Phase 3:** Detecting schema drift between environments.
  - **Research:** Zero-downtime migration strategies (ví dụ Expand-Contract pattern; khi làm phần nghiên cứu cần có research question, experimental method, measurements trên AWS và so sánh với phương án thay thế).

---

## 5. Yêu Cầu Chức Năng & Kỹ Thuật Bắt Buộc

Mọi thiết kế hạ tầng, script và pipeline phải đáp ứng đủ **8 yêu cầu cốt lõi** sau:

1. **Quản lý schema qua Liquibase:** Định nghĩa các changeset có `id`, `author` rõ ràng, bất biến sau khi đã áp dụng (immutable changesets; thay đổi mới phải tạo changeset mới).
2. **Rollback-ready:** Mỗi changeset **bắt buộc có định nghĩa `rollback`** tường minh (hoặc dùng cú pháp auto-rollback đã kiểm chứng) kèm chiến lược gắn `tag` trước/sau migration để phục vụ rollback testing.
3. **Tách biệt môi trường Dev & Prod trên RDS:** Cấu hình tách biệt rõ ràng cho `dev` và `prod`, kiểm soát luồng triển khai chạy qua `dev` trước khi lên `prod`.
4. **Bảo mật Zero Hardcoded Secrets:** Cấm tuyệt đối hardcode DB username, password, JDBC URL có mật khẩu hoặc AWS keys trong source code, `liquibase.properties`, `appspec.yml`, script shell hay IaC. Script trên EC2 phải đọc từ **AWS Secrets Manager** qua `LabInstanceProfile` tại runtime, bảo vệ file tạm (`chmod 600`) và xóa ngay bằng `trap`. Security Group của RDS chỉ cho phép truy cập từ Security Group của EC2, **không** mở `0.0.0.0/0`.
5. **CodeDeploy Lifecycle Hook chạy trước App:** Trong `appspec.yml`, script Liquibase migration phải chạy ở hook trước `ApplicationStart` (ví dụ `BeforeInstall` hoặc `AfterInstall`). Script dùng `set -euo pipefail`; nếu migration lỗi (exit code ≠ 0), hook phải fail ngay lập tức để ngăn ứng dụng mới khởi chạy trên schema hỏng.
6. **Kiểm chứng ứng dụng & ValidateService:** Khởi chạy ứng dụng mẫu trên EC2 và kiểm tra endpoint/healthcheck tương tác đúng với schema DB mới sau migration.
7. **Rollback Testing đầy đủ:** Thực hiện và ghi nhận bằng chứng kiểm thử cho cả 2 tình huống: (a) rollback chủ động bằng Liquibase về tag/version trước, và (b) giả lập migration lỗi khiến CodeDeploy hook thất bại và kích hoạt rollback theo cấu hình Deployment Group.
8. **Monitoring, IaC & Quản trị chi phí (Tuần 3–4):** Đẩy log CodeDeploy, Liquibase và app lên **CloudWatch Logs**; đóng gói hạ tầng bằng IaC tương thích `LabRole`; dọn dẹp tài nguyên và thống kê chi phí cuối đợt.


## 6. Quy Chuẩn Dữ Liệu & Hành Vi Từng Khâu (Contracts)

> **Lưu ý:** Sơ đồ kiến trúc và luồng CI/CD chi tiết sẽ được thiết kế ở **Tuần 1** (lưu trong `docs/`) sau khi người dùng xác nhận các lựa chọn kỹ thuật ở Mục `7.1`.

1. **Nguồn & Liquibase Changelog:**
   - *Đầu vào:* các file changelog + source app + `appspec.yml` + hook scripts.
   - *Đầu ra bắt buộc:* changelog sạch, không chứa secret, mọi changeset đều có cơ chế `rollback` hợp lệ.
2. **Đóng gói Artifact & Trigger Deployment:**
   - *Đầu vào:* mã nguồn từ GitHub.
   - *Xử lý:* kiểm tra cấu trúc gói, đóng gói revision và kích hoạt CodeDeploy bằng `LabRole` theo cơ chế CI/CD đã được người dùng xác nhận.
   - *Đầu ra bắt buộc:* deployment revision hoàn chỉnh chứa `appspec.yml` ở gốc bundle.
3. **Pre-Start Migration Hook (EC2):**
   - *Đầu vào:* tên/ARN secret theo môi trường (`dev`/`prod`), đường dẫn master changelog.
   - *Xử lý:* dùng AWS CLI thông qua `LabInstanceProfile` lấy secret từ Secrets Manager -> gắn tag Liquibase trước khi migrate -> chạy `liquibase update` tới RDS tương ứng -> dọn sạch biến/file nhạy cảm qua `trap`.
   - *Đầu ra bắt buộc:* log thực thi đẩy về CloudWatch; exit code `0` nếu thành công, khác `0` nếu thất bại (ngăn `ApplicationStart`).
4. **Application Start & Validation:**
   - *Đầu vào:* app mới + schema DB đã cập nhật.
   - *Xử lý:* khởi động app -> gọi endpoint kiểm tra kết nối và truy vấn bảng mới trên RDS.
   - *Đầu ra bắt buộc:* app chạy ổn định, `ValidateService` trả về `0`.
5. **Rollback & Verification:**
   - *Xử lý:* kiểm thử quay lui chủ động (`liquibase rollback` về tag cũ) và rollback tự động khi CodeDeploy hook fail.
   - *Đầu ra bắt buộc:* bảng `DATABASECHANGELOG` trên RDS khớp trạng thái trước migration và app không rơi vào trạng thái lỗi schema.

---

## 7. Công Cụ, Cấu Trúc Repo & Kế Hoạch 4 Tuần

### 7.1. Lựa chọn kỹ thuật cần xác nhận (CHƯA ĐƯỢC TỰ Ý CHỌN KHI CHƯA HỎI)
Các tham số sau **chưa được chốt trong `AGENTS.md`** — trước khi tạo file cấu hình, mã nguồn app, changelog hay IaC, AI **BẮT BUỘC phải hỏi người dùng xác nhận**:
- **Region AWS Learner Lab:** `us-east-1` hay `us-west-2`?
- **Tên tag `Project`:** Dùng `db-migration-cicd` hay tên khác?
- **Database Engine trên RDS:** `PostgreSQL` hay `MySQL`?
- **Ngôn ngữ / Framework ứng dụng mẫu trên EC2:** `Python`, `Node.js` hay `Java`?
- **Công cụ IaC (Tuần 3):** `CloudFormation` hay `Terraform`?
- **Cơ chế trigger CI/CD từ GitHub:** `GitHub Actions` hay trigger thủ công/script từ CLI lên S3 + CodeDeploy?

### 7.2. Cấu trúc thư mục chuẩn của repository
Giữ cấu trúc repository sạch sẽ, modular (dễ tái sử dụng cho Phase 2–3):
- `app/` — Mã nguồn ứng dụng mẫu nhẹ trên EC2.
- `liquibase/` — Master changelog, thư mục `changelogs/`, file cấu hình mẫu (không chứa secrets).
- `scripts/` — CodeDeploy lifecycle hook scripts (`application_stop.sh`, `before_install.sh`, `run_migration.sh`, `start_app.sh`, `validate_service.sh`, `rollback_test.sh`...).
- `appspec.yml` — Đặc tả deployment của CodeDeploy tại root (hoặc vị trí gốc bundle).
- `infra/` — IaC templates (CloudFormation/Terraform) và hướng dẫn thiết lập hạ tầng.
- `.github/workflows/` — GitHub Actions pipelines (nếu dùng GitHub Actions).
- `docs/` — Kiến trúc, sơ đồ, weekly worklog, tài liệu báo cáo, ghi chú phục vụ vấn đáp.
- `evidence/` — Ảnh chụp minh chứng & log kiểm thử (che/không commit secrets thật).

### 7.3. Lộ trình 4 tuần & Yêu cầu minh chứng
- **Tuần 1 (≥ 8h):** Nghiên cứu dịch vụ, thiết kế kiến trúc, vẽ sơ đồ, dựng nền tảng (VPC, SG, S3, kiểm tra `LabRole`/`LabInstanceProfile`, Secrets Manager), gắn tags `Project`/`Owner`.
- **Tuần 2 (≥ 8h):** Triển khai lõi trên AWS (RDS Dev/Prod, EC2 + CodeDeploy Agent, Liquibase, CodeDeploy hooks) và test từng thành phần.
- **Tuần 3 (≥ 8h):** Tích hợp end-to-end CI/CD, bảo mật, CloudWatch monitoring và IaC.
- **Tuần 4 (≥ 8h):** Kiểm thử tổng thể (bao gồm rollback testing), tối ưu chi phí, cleanup tài nguyên, tổng hợp evidence, hoàn thiện báo cáo, worklog và video demo (≤ 10 phút).
- **Yêu cầu Evidence & Báo cáo:**
  - Ảnh chụp AWS Console / CLI phải thấy rõ **Account ID, Region và thời gian**.
  - Source code / templates đầy đủ trên Git, báo cáo + sơ đồ kiến trúc, weekly worklog (≥ 8h/tuần), báo cáo chi phí cuối đợt, video demo ≤ 10 phút.
  - Ghi rõ phần nào có sử dụng AI hỗ trợ; sinh viên phải hiểu và giải trình được mọi cấu hình/dòng code tại buổi vấn đáp.

---

## 8. Checklist Bắt Buộc Trước Khi Bắt Đầu Bất Kỳ Tác Vụ Nào

Trước khi phản hồi chi tiết, lập kế hoạch hoặc tạo/chỉnh sửa bất kỳ file nào, mọi agent phải kiểm tra đủ 6 bước sau:

1. **Đã đọc** đầy đủ toàn bộ `AGENTS.md` chưa?
2. **Có điểm nào chưa rõ / chưa biết / thiếu quyết định từ người dùng** (Mục `7.1`, thông số AWS Learner Lab thực tế, trạng thái tài nguyên hiện tại...) không? Nếu có -> **dừng lại và hỏi người dùng**, tuyệt đối không tự suy diễn rồi tự làm.
3. **Đã xác định** tác vụ hiện tại thuộc **Tuần mấy** (1–4) và khâu nào trong pipeline (`Changelog`, `RDS`, `Secrets Manager`, `S3/GitHub`, `CodeDeploy Hook`, `EC2 App`, `CloudWatch`, `IaC`, `Rollback Test`, `Docs/Evidence`) chưa?
4. **Đã kiểm tra** giải pháp có tuân thủ 100% ràng buộc AWS Learner Lab (`us-east-1`/`us-west-2`, chỉ dùng `LabRole`/`LabInstanceProfile`, không tạo IAM mới, EC2 `nano`–`large`, EBS ≤ 100 GB, RDS Single-AZ nhỏ, tagging `Project`/`Owner`, nhắc stop/cleanup) chưa?
5. **Đã kiểm tra** giải pháp có đảm bảo **Zero Hardcoded Secrets**, Liquibase có `rollback` + `tag`, và CodeDeploy hook chạy migration **trước** `ApplicationStart` (kèm `set -euo pipefail`) chưa?
6. **Đã chuẩn bị** giải thích ngắn gọn phục vụ vấn đáp (nếu sinh code/cấu hình) và đảm bảo mọi kết quả, chi phí, trạng thái AWS nêu ra đều trung thực với những gì đã kiểm chứng thực tế chưa?
