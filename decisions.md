# TriageDesk - decisions the team has already made

This is the team's standing position on how we build and how this capability must behave.
It exists so you do not have to re-answer settled questions during the run.

Kiro reads this file. When it asks you a clarifying question that this file already
answers, you point it here rather than typing the answer out. The lab guide tells you when.

---

## Business rules this capability must respect

These are not negotiable. They come from how support actually runs today.

1. **A customer may only ever see customer-safe states.** Our internal working states -
   `triage_internal`, `pending_vendor`, `escalated_l3` - must all appear to the customer as a
   single "In progress". A customer must never see an internal state name.

2. **Only our highest severity carries a committed resolution time.** That severity is
   `high`. Every other ticket shows a target *range*, never a timestamp, and the response
   must never present a range as though it were a commitment. Customer tier is not a factor -
   commitments follow severity alone, even though we store `customerTier`.

3. **Ticket status must never reveal the assigned agent's name or any internal note.**

---

## Scope

**In scope.** A customer reading the status of a ticket they raised: where it is, what we
have committed to, and the meaningful events on it.

**Out of scope.** Notifications or alerts when status changes - status is pull-only, the
customer checks it. Agent-facing views; agents and managers keep the internal tools they
already have. Any change to how tickets are created. How internal states get *written* is a
separate piece of work; this capability only reads them.

**Which tickets.** A customer's own tickets - those currently open, and those closed
recently enough to still matter to them.

---

## Non-functional position

- **Performance.** Same as the service today. We are not setting a latency or throughput
  target, because nobody has asked for one and an invented number becomes a constraint
  somebody has to meet.
- **Error behaviour.** Not found returns 404; a caller who is not allowed to see a ticket
  gets 403.
- **Quality bar.** Incremental delivery. Start simple and iterate towards production-grade
  rather than trying to land everything at once.
- **Extensions.** Decline the security, resiliency and property-based testing extensions for
  this piece of work. Their rules become blocking constraints re-checked at every stage,
  which is more process than this capability warrants.

---

## How we want the work framed

Our standing preferences, so nobody re-litigates method on every feature.

**User stories**

- One generic customer persona. We are not modelling tiers or segments.
- Feature-level granularity - one story per major capability, not one per interaction.
- Organised by the customer's journey, not by system capability.
- Classic form: *As a [persona], I want [capability], so that [benefit]*.
- A story statement names **no technology**. No endpoint, route, table, function or field
  name. Acceptance criteria are the opposite - they should be concrete and testable.
- Acceptance criteria at medium detail: clear behaviour, key scenarios, basic validation.
- No technical enabler stories. Stories describe what a customer gets.
- Edge cases and error scenarios belong in acceptance criteria, not in stories of their own.
- Dependencies between stories stated explicitly.

**Units of work**

- Decompose into **three units**: a foundation unit for access, one for the core status
  capability, one for event history. Keep any story-to-story dependency inside a single unit
  rather than crossing a boundary.
- Treat the foundation as its own completed deliverable that the others build on.
- Aim for balanced parallelism - optimise for low coupling **and** high cohesion rather than
  sacrificing one for the other.
- Shared logic goes in a common module used by multiple units, not duplicated.
- Each unit should be testable in isolation.
- Units are how we organise development. They are not deployment boundaries.
- Every unit carries acceptance criteria and risk notes - what is uncertain, and what could
  go wrong when it is built.

**Application design**

- Medium-grained components by functional area, named as nouns.
- The request handler orchestrates. No separate service layer.
- A single shared utilities module; helper functions for data access rather than a full
  repository layer.
- Components talk to each other by direct method call. It is one function.
- The handler centralises error handling.
- **Business rule detail is deferred to Functional Design**, in Construction. Application
  design says where rules live, not what their values are.

---

## What this file does not settle

Two decisions are deliberately left open, because they are the ones worth your judgment
rather than ours:

- Whether the capability reuses the existing `status` field or introduces a separate
  customer-facing one.
- Who is allowed to read a ticket's status, and how that is enforced.

The lab guide walks you through both before the run starts.
