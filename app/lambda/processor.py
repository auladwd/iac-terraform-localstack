import json
import os
import uuid
from datetime import datetime, timezone

import boto3


def get_dynamodb_table():
    table_name = os.environ["DYNAMODB_TABLE"]
    endpoint_url = os.environ.get("AWS_ENDPOINT_URL")
    if not endpoint_url and os.environ.get("LOCALSTACK_HOSTNAME"):
        endpoint_url = f"http://{os.environ['LOCALSTACK_HOSTNAME']}:4566"

    kwargs = {"region_name": os.environ.get("AWS_REGION", "us-east-1")}
    if endpoint_url:
        kwargs["endpoint_url"] = endpoint_url

    dynamodb = boto3.resource("dynamodb", **kwargs)
    return dynamodb.Table(table_name)


def build_item(payload: dict, source: str) -> dict:
    return {
        "event_id": str(payload.get("event_id") or uuid.uuid4()),
        "source": source,
        "environment": os.environ.get("ENVIRONMENT", "dev"),
        "s3_bucket": os.environ.get("S3_BUCKET", ""),
        "payload": json.dumps(payload),
        "processed_at": datetime.now(timezone.utc).isoformat(),
    }


def handler(event, context):
    table = get_dynamodb_table()
    processed_ids = []

    if isinstance(event, dict) and "Records" in event:
        for record in event["Records"]:
            raw_body = record.get("body", "{}")
            try:
                body = json.loads(raw_body)
            except json.JSONDecodeError:
                body = {"raw_message": raw_body}

            item = build_item(body, source="sqs")
            table.put_item(Item=item)
            processed_ids.append(item["event_id"])
    else:
        payload = event if isinstance(event, dict) else {"raw_event": str(event)}
        item = build_item(payload, source="direct-invoke")
        table.put_item(Item=item)
        processed_ids.append(item["event_id"])

    response = {
        "statusCode": 200,
        "processed_count": len(processed_ids),
        "event_ids": processed_ids,
    }
    print(json.dumps(response))
    return response
