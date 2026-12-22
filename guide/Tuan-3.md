# Hướng dẫn thực hành Tuần 3 — CI/CD End-to-End, CloudWatch Logs & CloudFormation

Tài liệu này hướng dẫn các bước chạy thực tế Tuần 3 trên **AWS Academy Learner Lab (`us-east-1`)** và **GitHub Actions**.

---

## Phần A — Kiểm thử CloudFormation Templates (`infra/`)

Trong **AWS CloudShell (`us-east-1`)**, clone repo và kiểm tra cú pháp 3 template:

```bash
rm -rf /tmp/db-cicd && git clone https://github.com/nminhHuan/Database_Migration_CI-CD.git /tmp/db-cicd
cd /tmp/db-cicd

aws cloudformation validate-template --no-cli-pager --region us-east-1 --template-body file://infra/01-network-sg.yaml
aws cloudformation validate-template --no-cli-pager --region us-east-1 --template-body file://infra/02-storage-secrets.yaml
aws cloudformation validate-template --no-cli-pager --region us-east-1 --template-body file://infra/03-compute-db-codedeploy.yaml
```

*(Chụp ảnh kết quả `validate-template` lưu vào `docs/bang-chung/10-cfn-validate.png`.)*

---

## Phần B — Start hạ tầng & Cài CloudWatch Agent trên EC2 (`dev` & `prod`)

1. Start lại 2 RDS và 2 EC2 trong CloudShell:

```bash
aws rds start-db-instance --no-cli-pager --region us-east-1 --db-instance-identifier db-migration-cicd-dev-db
aws rds start-db-instance --no-cli-pager --region us-east-1 --db-instance-identifier db-migration-cicd-prod-db
aws ec2 start-instances --no-cli-pager --region us-east-1 --instance-ids i-0175e8b7f6f8ef916 i-0cca84bac4de9d490
```

2. Kết nối vào từng EC2 (EC2 Instance Connect hoặc SSH) và cài **Amazon CloudWatch Agent** để đẩy 3 nguồn log về CloudWatch Logs:

```bash
sudo dnf install -y amazon-cloudwatch-agent

sudo tee /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json >/dev/null <<'EOF'
{
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/aws/codedeploy-agent/codedeploy-agent.log",
            "log_group_name": "/db-migration-cicd/codedeploy-agent",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/db-migration-app.log",
            "log_group_name": "/db-migration-cicd/flask-app",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  }
}
EOF

sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 -s -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
sudo systemctl status amazon-cloudwatch-agent --no-pager
```

---

## Phần C — Cấu hình GitHub Secrets & Chạy End-to-End (`dev -> prod`)

1. Mở **AWS Learner Lab -> AWS Details -> Show** để lấy `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN` của phiên lab hiện tại.
2. Vào **GitHub Repo -> Settings -> Secrets and variables -> Actions**, cập nhật 3 secrets trên.
3. Vào tab **Actions -> CI/CD Database Migration & App Deploy -> Run workflow** (hoặc `git push` lên `main`).
4. Xác nhận cả 3 jobs (`validate`, `deploy-dev`, `deploy-prod`) đều **xanh**, kiểm tra log trên **CloudWatch -> Log groups**.
5. Chụp ảnh minh chứng lưu vào `docs/bang-chung/` (`11-github-actions-e2e.png`, `12-cloudwatch-logs.png`, `13-codedeploy-prod-succeeded.png`).

---

## Phần D — Stop tài nguyên cuối buổi

```bash
aws ec2 stop-instances --no-cli-pager --region us-east-1 --instance-ids i-0175e8b7f6f8ef916 i-0cca84bac4de9d490
aws rds stop-db-instance --no-cli-pager --region us-east-1 --db-instance-identifier db-migration-cicd-dev-db
aws rds stop-db-instance --no-cli-pager --region us-east-1 --db-instance-identifier db-migration-cicd-prod-db
```
