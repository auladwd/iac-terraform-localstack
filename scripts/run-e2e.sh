#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
AWS_TF_DIR="$PROJECT_ROOT/terraform/aws-localstack"
DOCKER_TF_DIR="$PROJECT_ROOT/terraform/docker-infra"
ANSIBLE_DIR="$PROJECT_ROOT/ansible"

if [[ "${1:-}" == "--destroy" ]]; then
  echo "[1/3] Destroying Docker compute infrastructure..."
  terraform -chdir="$DOCKER_TF_DIR" destroy -auto-approve || true

  echo "[2/3] Destroying LocalStack AWS infrastructure..."
  terraform -chdir="$AWS_TF_DIR" destroy -auto-approve || true

  echo "[3/3] Stopping LocalStack container & removing volumes..."
  docker compose -f "$PROJECT_ROOT/docker-compose.yml" down -v
  rm -f /tmp/iac_ansible_id_ed25519
  echo "Cleanup complete."
  exit 0
fi

echo "[1/6] Starting LocalStack..."
docker compose -f "$PROJECT_ROOT/docker-compose.yml" up -d
until curl -sf http://localhost:4566/_localstack/health >/dev/null 2>&1; do
  echo "Waiting for LocalStack gateway on :4566..."
  sleep 2
done

echo "[2/6] Provisioning AWS infrastructure on LocalStack via Terraform..."
terraform -chdir="$AWS_TF_DIR" init -input=false
terraform -chdir="$AWS_TF_DIR" apply -auto-approve -var-file="environments/dev.tfvars"

echo "[3/6] Verifying LocalStack AWS resources..."
"$SCRIPT_DIR/verify-localstack.sh"

echo "[4/6] Provisioning Docker target nodes & generating Ansible inventory..."
terraform -chdir="$DOCKER_TF_DIR" init -input=false
terraform -chdir="$DOCKER_TF_DIR" apply -auto-approve

echo "[5/6] Waiting for SSH daemon readiness & running Ansible playbooks..."
cp "$ANSIBLE_DIR/.ssh/id_ed25519" /tmp/iac_ansible_id_ed25519
chmod 600 /tmp/iac_ansible_id_ed25519
sleep 3

ANSIBLE_CONFIG="$ANSIBLE_DIR/ansible.cfg" ansible-playbook \
  -i "$ANSIBLE_DIR/inventory/hosts.ini" \
  --private-key /tmp/iac_ansible_id_ed25519 \
  "$ANSIBLE_DIR/playbooks/site.yml"

ANSIBLE_CONFIG="$ANSIBLE_DIR/ansible.cfg" ansible-playbook \
  -i "$ANSIBLE_DIR/inventory/hosts.ini" \
  --private-key /tmp/iac_ansible_id_ed25519 \
  "$ANSIBLE_DIR/playbooks/verify.yml"

echo "[6/6] Probing provisioned Nginx web nodes from host..."
curl -sf http://localhost:8081/health && echo ""
curl -sf http://localhost:8082/health && echo ""

echo "End-to-end IaC & Configuration Management run completed!"
