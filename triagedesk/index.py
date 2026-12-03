import json
import os
import uuid
import datetime

_table = None


def _get_table():
    # boto3 is imported lazily so the handler can be unit-tested without boto3
    # installed. boto3 is always present in the Lambda runtime.
    global _table
    if _table is None:
        import boto3
        _table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])
    return _table


def _resp(code, body):
    return {
        "statusCode": code,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(body),
    }


def handler(event, context):
    route = event.get("routeKey", "")

    if route == "POST /tickets":
        data = json.loads(event.get("body") or "{}")
        item = {
            "ticketId": str(uuid.uuid4()),
            "subject": data.get("subject", ""),
            "description": data.get("description", ""),
            "severity": data.get("severity", "low"),
            "customerTier": data.get("customerTier", "free"),
            "category": data.get("category", "general"),
            "status": "open",
            "createdAt": datetime.datetime.utcnow().isoformat() + "Z",
        }
        # The service stores the ticket exactly as submitted.
        _get_table().put_item(Item=item)
        return _resp(201, item)

    if route == "GET /tickets/{id}":
        ticket_id = (event.get("pathParameters") or {}).get("id")
        result = _get_table().get_item(Key={"ticketId": ticket_id})
        item = result.get("Item")
        if not item:
            return _resp(404, {"message": "Ticket not found"})
        return _resp(200, item)

    return _resp(400, {"message": "Unsupported route"})
