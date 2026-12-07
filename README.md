# Project 05: Infrastructure as Code (Terraform + LocalStack) & Ansible

A zero-cloud-cost **Infrastructure as Code (IaC) & Configuration Management** project. Combines **modular Terraform** against **LocalStack** (AWS VPC, S3, IAM, SQS + DLQ, DynamoDB, Lambda, EC2) with **Terraform-provisioned Ubuntu nodes** dynamically wired into idempotent **Ansible** roles for host setup and Nginx delivery.

---

## System Architecture

```mermaid
flowchart TB
    Engineer([DevOps Engineer]) -->|terraform apply| TF_AWS[Terraform Stack 1\nterraform/aws-localstack]
    Engineer -->|terraform apply| TF_DOC[Terraform Stack 2\nterraform/docker-infra]

    subgraph LocalStack ["LocalStack Container (:4566)"]
        VPC[VPC + Public/Private Subnets\nIGW + Security Group]
        S3[S3 Bucket\nVersioning + AES256 + Manifest]
        SQS[SQS Queue + DLQ] -->|Event Source Mapping| LAM[Python 3.11 Lambda\nprocessor.py]
        LAM -->|PutItem| DDB[(DynamoDB Table\nevents)]
        EC2[Simulated EC2 Instance]
        VPC --- EC2
    end

    TF_AWS -->|AWS Provider v5| LocalStack

    subgraph DockerNodes ["Docker Compute Nodes (bridge network)"]
        W1[web-01 Ubuntu 24.04\nSSH :2221 • HTTP :8081]
        W2[web-02 Ubuntu 24.04\nSSH :2222 • HTTP :8082]
    end

    TF_DOC -->|Docker Provider| DockerNodes
    TF_DOC -->|Generates ED25519 Key & Inventory| INV[ansible/inventory/hosts.ini]
    INV -->|SSH + sudo| ANS[Ansible Playbook\nsite.yml & verify.yml]
    ANS -->|Roles: common + nginx_web| DockerNodes

```

---

## Key IaC & Automation Highlights

* **Modular AWS Infrastructure (`terraform/aws-localstack`):**
* **`modules/vpc`:** VPC (`10.10.0.0/16` in `dev`, `10.20.0.0/16` in `prod`), 2 public + 2 private subnets across 2 AZs, Internet Gateway, public route table, and a stateful web Security Group.
* **`modules/s3_storage`:** Versioned S3 bucket with AES-256 encryption, public access blocks, and a Terraform-rendered `config/deployment-manifest.json`.
* **`modules/serverless_compute`:** SQS queue + Dead-Letter Queue (`maxReceiveCount = 3`), least-privilege IAM execution role, Python 3.11 Lambda (`app/lambda/processor.py`) via SQS event source mapping, `PAY_PER_REQUEST` DynamoDB table, and an EC2 instance in the public subnet.


* **Terraform-to-Ansible Bridge (`terraform/docker-infra`):** Generates an ephemeral ED25519 keypair (`hashicorp/tls`), builds an Ubuntu 24.04 SSH target image, launches `web-01` and `web-02` on an isolated bridge network, and renders `ansible/inventory/hosts.ini` from `hosts.ini.tftpl`.
* **Idempotent Ansible Roles (`ansible/`):**
* **`common`:** Installs `curl`, `vim`, `htop`, `jq`, and `net-tools`, creates the `deploy` user, and prepares `/opt/devops-app`.
* **`nginx_web`:** Installs Nginx, removes the default site, templates a virtual host with security headers and `/health` JSON endpoint, renders `index.html.j2`, validates config (`nginx -t`), and reloads via handlers.



---

## Project Structure

```text
05-iac-terraform-localstack/
├── app/lambda/processor.py                # Python Lambda writing SQS events to DynamoDB
├── docker/ansible-target/                 # Ubuntu 24.04 SSH target image + key injection
├── terraform/
│   ├── aws-localstack/                    # dev/prod .tfvars + vpc, s3_storage, serverless_compute modules
│   └── docker-infra/                      # Docker nodes, TLS keypair, hosts.ini.tftpl
├── ansible/
│   ├── ansible.cfg
│   ├── inventory/hosts.ini.example
│   ├── playbooks/{site,verify}.yml
│   └── roles/{common,nginx_web}/
├── scripts/
│   ├── verify-localstack.sh               # Checks AWS resources & Lambda -> DynamoDB flow
│   └── run-e2e.sh                         # End-to-end provision, configure, verify & destroy
├── docker-compose.yml
├── .env.example
└── README.md

```

---

## Quick Start

Requires `docker`, `terraform`, `ansible`, and `aws` CLI.

```bash
git clone https://github.com/auladwd/devops-portfolio-projects.git
cd devops-portfolio-projects/05-iac-terraform-localstack
cp .env.example .env
chmod +x scripts/verify-localstack.sh scripts/run-e2e.sh

```

### One-Command Run

```bash
./scripts/run-e2e.sh

```

### Step-by-Step Execution

1. Start LocalStack:
```bash
docker compose up -d
curl -s http://localhost:4566/_localstack/health

```


2. Provision simulated AWS resources (`dev` or `prod` `.tfvars`):
```bash
terraform -chdir=terraform/aws-localstack init
terraform -chdir=terraform/aws-localstack plan -var-file="environments/dev.tfvars"
terraform -chdir=terraform/aws-localstack apply -auto-approve -var-file="environments/dev.tfvars"
./scripts/verify-localstack.sh

```


3. Provision compute nodes and generate Ansible inventory:
```bash
terraform -chdir=terraform/docker-infra init
terraform -chdir=terraform/docker-infra apply -auto-approve

```


4. Configure and verify nodes with Ansible (copying the key to `/tmp` avoids `/mnt/*` permission rejections):
```bash
cp ansible/.ssh/id_ed25519 /tmp/iac_ansible_id_ed25519 && chmod 600 /tmp/iac_ansible_id_ed25519
ansible-playbook -i ansible/inventory/hosts.ini --private-key /tmp/iac_ansible_id_ed25519 ansible/playbooks/site.yml
ansible-playbook -i ansible/inventory/hosts.ini --private-key /tmp/iac_ansible_id_ed25519 ansible/playbooks/verify.yml

```


5. Verify HTTP endpoints:
```bash
curl http://localhost:8081/health
curl http://localhost:8082/health

```



---

## Cleanup

```bash
./scripts/run-e2e.sh --destroy

```

Or tear down stacks individually:

```bash
terraform -chdir=terraform/docker-infra destroy -auto-approve
terraform -chdir=terraform/aws-localstack destroy -auto-approve -var-file="environments/dev.tfvars"
docker compose down -v

```

---

## CV / Resume Summary

* *Automated AWS infrastructure provisioning (VPC, S3, IAM, SQS/DLQ, Lambda, DynamoDB, EC2) using modular Terraform validated locally against LocalStack across multi-environment `.tfvars` files.*
* *Bridged Terraform (Docker and TLS providers) with idempotent Ansible roles to provision SSH-accessible Ubuntu nodes, generate dynamic inventory, harden base packages, and deploy Nginx.*