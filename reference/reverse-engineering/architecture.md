# Reverse Engineering - TriageDesk (existing system)

**Phase**: INCEPTION
**Project type**: Brownfield

## Business overview

TriageDesk is a serverless support-ticket API. Today it supports creating a ticket and
retrieving a ticket by id. Tickets are stored exactly as submitted.

## Architecture (as deployed)

```
Client --> API Gateway (HTTP API) --> AWS Lambda (TriageDeskTicketsFunction) --> Amazon DynamoDB (TriageDeskTickets)
```

- **API Gateway (HTTP API)** `TriageDeskApi`: routes `POST /tickets` and
  `GET /tickets/{id}` to the function through a single AWS_PROXY integration. No
  authorizer: both routes are open.
- **AWS Lambda `TriageDeskTicketsFunction`** (Python 3.12, handler `index.handler`,
  128 MB, 10 s timeout). Source is in the workspace at `triagedesk/index.py`; the
  application-level infrastructure is at `triagedesk/template.yaml`.
- **Amazon DynamoDB `TriageDeskTickets`**: partition key `ticketId` (String), on-demand
  billing. Schemaless, so new attributes need no table change.
- **Execution role `TriageDeskExecutionRole`**: CloudWatch Logs delivery and
  `GetItem` / `PutItem` / `UpdateItem` / `Query` on the table.
- The function runs in a dedicated VPC with no internet gateway and no NAT. It reaches
  DynamoDB through a **gateway** VPC endpoint. That networking is owned by the platform
  team and is deliberately not declared in `triagedesk/template.yaml`.

## Ticket data model (current)

`ticketId` (partition key), `subject`, `description`, `severity`, `customerTier`,
`category`, `status`, `createdAt`.

Nothing is validated. A missing field falls back to a default: `severity` to `low`,
`customerTier` to `free`, `category` to `general`, `description` to empty.

## Notes on the current behaviour

- `status` is written once, as the literal `"open"`, when the ticket is created. **No code
  path ever changes it.** There are only two routes, create and fetch; nothing updates a
  ticket. Every stored ticket therefore reads `open` indefinitely.
- There is nothing on a ticket describing progress through the support process, and
  nothing describing when it is expected to be resolved.
- `GET /tickets/{id}` returns the stored item as-is, so any attribute added to a ticket is
  returned to the caller with no further change.
