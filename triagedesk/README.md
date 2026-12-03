# TriageDesk (workspace copy)

This is the source for the **already-deployed** TriageDesk service. It is running right
now in your lab account.

In this lab TriageDesk is **read-only context**. You do not change it, build it, test it,
or deploy it. It is here so that Kiro can read a real service and describe it back to you
before either of you proposes anything new.

## Files

- `index.py` - the Lambda handler (`TriageDeskTicketsFunction`). It is named `index.py`
  because the function's handler is `index.handler`.
- `template.yaml` - the application-level infrastructure-as-code for the service.

## What the service does today

Two routes, one function, one table:

- `POST /tickets` - creates a ticket and stores it in DynamoDB exactly as submitted
- `GET /tickets/{id}` - fetches one ticket by id

A stored ticket carries `ticketId`, `subject`, `description`, `severity`, `customerTier`,
`category`, `status`, and `createdAt`. There is no validation: a missing field falls back
to a default (`severity` to `low`, `customerTier` to `free`, `category` to `general`).

## Look at the running service

The IDE has read access to your account, so you can confirm the service is real.

Find the API endpoint:

```
aws apigatewayv2 get-apis --query "Items[?Name=='TriageDeskApi'].ApiEndpoint" --output text
```

Create a ticket and read it back:

```
API=$(aws apigatewayv2 get-apis --query "Items[?Name=='TriageDeskApi'].ApiEndpoint" --output text)
TICKET_ID=$(curl -s -X POST "$API/tickets" -H "Content-Type: application/json" -d '{"subject":"Cannot log in","severity":"high","customerTier":"premium"}' | jq -r .ticketId)
curl -s "$API/tickets/$TICKET_ID" | jq
```

This is optional orientation. Nothing in the lab depends on you calling the API.
