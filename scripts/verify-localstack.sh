#!/usr/bin/env bash
set -euo pipefail

ENDPOINT="${LOCALSTACK_ENDPOINT:-http://localhost:4566}"
export AWS_ACCESS_KEY_ID="${AWS_ACCESS_KEY_ID:-test}"
export AWS_SECRET_ACCESS_KEY="${AWS_SECRET_ACCESS_KEY:-test}"
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-us-east-1}"

PROJECT_NAME="${PROJECT_NAME:-devops-iac}"
ENVIRONMENT="${ENVIRONMENT:-dev}"
PREFIX="${PROJECT_NAME}-${ENVIRONMENT}"

AWS_CMD=(aws --endpoint-url="$ENDPOINT" --no-cli-pager)

echo "[1/6] Checking LocalStack health at $ENDPOINT..."
curl -sf "$ENDPOINT/_localstack/health" | jq . || curl -sf "$ENDPOINT/_localstack/health"
echo ""

echo "[2/6] Verifying VPC & simulated EC2..."
"${AWS_CMD[@]}" ec2 describe-vpcs --query 'Vpcs[*].{VpcId:VpcId,Cidr:CidrBlock}' --output table
"${AWS_CMD[@]}" ec2 describe-instances --query 'Reservations[*].Instances[*].{Id:InstanceId,Type:InstanceType,State:State.Name}' --output table

echo "[3/6] Verifying S3 bucket and manifest..."
"${AWS_CMD[@]}" s3 ls
"${AWS_CMD[@]}" s3 ls "s3://${PREFIX}-assets/config/"

echo "[4/6] Verifying SQS queues & DynamoDB table..."
"${AWS_CMD[@]}" sqs list-queues --output table
"${AWS_CMD[@]}" dynamodb list-tables --output table

echo "[5/6] Invoking Lambda function '${PREFIX}-event-processor'..."
RESPONSE_FILE="$(mktemp)"
trap 'rm -f "$RESPONSE_FILE"' EXIT

"${AWS_CMD[@]}" lambda invoke \
  --function-name "${PREFIX}-event-processor" \
  --cli-binary-format raw-in-base64-out \
  --payload '{"event_id":"smoke-test-001","source":"verify-script","message":"hello localstack"}' \
  "$RESPONSE_FILE"
cat "$RESPONSE_FILE"
echo ""

echo "[6/6] Scanning DynamoDB table '${PREFIX}-events'..."
"${AWS_CMD[@]}" dynamodb scan --table-name "${PREFIX}-events" --output table

echo "LocalStack verification completed successfully."
