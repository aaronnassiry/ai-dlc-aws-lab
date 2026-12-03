# TriageDesk - Intent: customer-facing ticket status

This is the intent you hand to Kiro. It is written the way the course describes an
intent: an opening context, the capabilities it must deliver, and the outcome it is
measured by. Notice what is **not** here - no technology, no endpoints, no data model,
and no rules about how status should behave. Those are decisions, and decisions are what
Inception is for.

---

## Opening context

TriageDesk is our support-ticket service. Customers raise a ticket and our agents work
it, but once a ticket is submitted the customer hears nothing until an agent replies.

Support is now spending a significant part of every day answering two questions by hand:
*where is my ticket* and *when will it be resolved*. Those contacts add no value for the
customer and crowd out real support work.

We want customers to be able to answer both questions themselves.

## Capabilities

1. **See a ticket's current state.** A customer can find out where their ticket is in
   our process without contacting support.
2. **See when it should be resolved.** A customer can see the commitment we have made on
   their ticket.
3. **See what has happened so far.** A customer can see the meaningful events on their
   ticket, in order.
4. **Find their ticket.** A customer can get to the status of their own ticket, and only
   their own ticket.

## Outcome

Fewer "where is my ticket" contacts, and customers who can see progress without asking.

---

## What this intent does not settle

Kiro will ask you about these. They are yours to decide, not its.

- Who is allowed to see a ticket's status, and how we establish that.
- Which of our internal states a customer should ever be shown.
- What we commit to, and what happens to that commitment when a ticket changes.
- What the response is called and what it contains, once a customer's client depends on it.

Your team already knows the answers to some of these. Most of what it knows is written down
in `decisions.md`, next to this file. Some of it is not written down anywhere - the lab
guide lists everything the TriageDesk team knows, and part of your job is noticing the
difference.
