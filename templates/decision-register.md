# Inception decision register - TriageDesk ticket status capability

The decisions this capability turns on, and how hard each one would be to undo.

**The test:** if we are wrong about this, how hard would it be to change course?

- **One-way door** - irreversible or expensive to reverse. Deliberate on it. Gather more
  data first.
- **Two-way door** - reversible. Decide quickly and adjust later if you were wrong.

Two probes for deciding which is which:

1. **Who outside this codebase would have to change?**
2. **What would already be depending on the answer by the time we found out we were wrong?**

Who drafted a decision does not decide its door type. Kiro writing a decision does not
make it one-way, and a decision a person made is not automatically two-way.

---

## How to use this file

This is the TriageDesk team's decision record for the ticket status capability, written the
last time the team worked it through.

In Task 5 you read it against the artifacts your own run produced and check whether it still
describes them. Kiro reaches slightly different conclusions on different runs, so some rows
match your artifacts exactly and some do not. **Where a row does not match what Kiro
produced for you, that difference is the interesting part** - note it, and be ready to say
what Kiro did instead.

---

## The two calls the team made before Kiro proposed anything

The TriageDesk team settled both of these before any design work started, which is what
lets you tell a decision the team made apart from a default the AI supplied. Their position
on row A is in the lab instructions at Task 1.4, and on row B at Task 2.3.

| Call | What Kiro proposed | Same as the team's call? |
|---|---|---|
| A. Does the capability reuse the existing `status` field, or introduce a separate customer-facing status? | | |
| B. Who may read a ticket's status, and how is that enforced? | | |

---

## Decisions

Only decisions that shape the capability itself are listed here - what a customer can see,
read or call, and what has been committed to them. Decisions about how the work was run
(story format, how many units, component naming) are left out, because reversing those
costs the team a conversation and nobody outside it ever notices.

| # | Decision | Context | Door | Why |
|---|---|---|---|---|
| 1 | Reading a ticket's status requires the customer to be signed in, through the sign-in the business already uses. | Ticket creation is unauthenticated today, so this adds an authentication requirement the service does not currently have. | **One-way** | This commits the service to a security requirement it does not have today. |
| 2 | A customer may read only the tickets they raised. Anyone else is refused. | Authorization is decided by matching the signed-in customer against the ticket's creator. | **One-way** | Customers and our own support scripts will have built expectations on this. |
| 3 | Internal states are never shown. `triage_internal`, `pending_vendor` and `escalated_l3` all appear to the customer as a single "In progress". | Rule 1 of what the team knows. The customer-facing vocabulary becomes a published contract. | **One-way** | Customers and our own support scripts will have built expectations on this. |
| 4 | Only the highest severity carries a committed resolution time. Everything else gets a target range rather than a timestamp. | Rule 3 of what the team knows. Severity alone decides this; customer tier does not enter into it. | **One-way** | A commitment we published and then withdrew is a broken promise to a customer, not a configuration change. |
| 5 | The status response never names the assigned agent and never carries an internal note. | Rule 5 of what the team knows. The event history shows status changes only. | **One-way** | This commits the service to a privacy boundary customers and auditors come to rely on. |
| 6 | Status is read from a new, separate route rather than added to the existing ticket response. | Keeps the customer-facing concern separate from the internal fetch that already exists. | **One-way** | A customer's client application would have to change to follow us. |
| 7 | The response distinguishes a committed resolution time from a target range as two different shapes. | A client has to be able to tell a promise from an estimate without parsing prose. | **One-way** | A customer's client application would have to change to follow us. |
| 8 | The three AI-DLC extensions - security, resiliency and property-based testing - are all left disabled for this capability. | Declined at the Requirements Analysis opt-in, to keep the first pass incremental. | **Two-way** | Reversing this only changes files our own team owns. |

**Count: 7 one-way doors, 1 two-way.**

Nearly every decision that shapes what a customer can see or call turns out to be a one-way
door, and the two families they fall into are **security** - who may read status, and how
that is enforced - and **contract** - what the response is called and what it contains.
Both are promises to people outside the team, which is why they are expensive. Security and
other non-functional questions are worth treating as one-way-door signals on sight.

---

## The one the team would fight hardest about

**Decision:** Decision 1 - requiring a customer to be signed in before they can read a
ticket's status.

**What it would cost:** The service would have to gain authentication after customers were
already using the feature. Ticket creation is unauthenticated today, so this is not a change
to how status is read; it is a new requirement on the whole service. Retrofitting it once
customers depend on the open path means a data migration and a notice to customers.

**What the one-way doors had in common:** They were all promises to somebody outside the
team.

---

## Unit boundary rationale

Loose coupling and high cohesion are the conditions; **parallel execution is what they buy
you** - separate teams building separate units at the same time without waiting on each
other.

The three units below are the ones Kiro produced last time. In Task 4 you compare these against the
units Kiro clustered for you, which may be grouped or named differently.

| Unit | Loosely coupled because | Cohesive because |
|---|---|---|
| The access unit - signing in, and proving the ticket is yours | It does not need any other unit finished before it can be built. It is the foundation the other two wait on. | Every story in it is about the same thing the customer is trying to do: get safely to their own ticket. |
| The status unit - current state, and what was committed | Once access exists it does not wait on history, and it only touches data the history unit does not write. | Every story in it reads the same data, the ticket's current state and what was committed, and the stories inside it depend on each other rather than on anything outside. |
| The history unit - the ticket's event timeline | Once access exists nothing in it waits on the status unit, and it reaches the other units through an agreed response shape rather than their internals. | It is a single concern that can be added or dropped without touching the other two. |

---

## Time from intent to approved hand-off

How long it took to turn one paragraph of business intent into work a team could build.

**Started** (the time you noted at the beginning of Task 2):

**Approved** (the time you approved the hand-off in Task 6):

**Elapsed:**
