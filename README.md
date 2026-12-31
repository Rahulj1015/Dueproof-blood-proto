# DueProof — Blood Prototype

## Problem

Indian shopkeepers and coaching classes often track customer or student dues
across notebooks and disconnected tools. Without reliable, local reminders,
payments can be missed or customers may receive unnecessary follow-ups after
they have already paid.

DueProof is an offline-first prototype for managing due records and generating
a predictable reminder queue without requiring a backend service or internet
connection.

## What this prototype demonstrates

- A core `Due` record containing the party name, phone number, amount, paid
  amount, due date, and payment status.
- Four-stage reminder scheduling for each unpaid due:
  1. One week before
  2. One day before
  3. One hour before
  4. On the due date
- Immediate `mark_paid(id)` behavior that changes the due to `Paid` and cancels
  every pending reminder for that due.
- Hindi, Marathi, and English payment acknowledgement messages.
- Realistic Indian sample data, including overdue, due-today, and paid entries.

## Project structure

```text
.
├── README.md
└── dueproof_core/
    ├── AGENTS.md
    ├── package.blood
    └── main.blood
```

The core engine and Blood tests are in
[`dueproof_core/main.blood`](/workspaces/Dueproof-blood-proto/dueproof_core/main.blood).

The complete Android application is in
[`dueproof_app/`](/workspaces/Dueproof-blood-proto/dueproof_app). It includes
SQLite storage, local reminders, ML Kit bill OCR, WhatsApp sharing, local
backup/restore, PDF sharing, and Google Play Billing integration.

## Run

From the `dueproof_core` package directory:

```bash
blood check
blood test
blood run
```

`blood check` verifies the Blood source. `blood test` runs the prototype tests,
and `blood run` starts the demo reminder queue and early-payment cancellation
scenario.