# FreeleX

## Overview

**FreeleX** is a decentralized freelancing management system built on the Stacks blockchain. It facilitates transparent project management between employers and freelancers, handling project creation, milestone tracking, and payment releases through a trustless smart contract framework.

FreeleX eliminates intermediaries by enforcing fair collaboration through automated milestone verification, escrow-based payments, and project completion tracking.

## Key Features

* **Project Creation:** Employers can create structured projects with budgets and defined milestone counts.
* **Freelancer Assignment:** Employers directly assign freelancers to projects without third-party interference.
* **Milestone Submissions:** Freelancers can submit deliverables for specific milestones, ensuring clear work tracking.
* **Approval Workflow:** Employers can approve submitted milestones before payments are released.
* **Escrow-Linked Payments:** Payment release functions ensure that only approved milestones are compensated.
* **Project Completion Verification:** A project can only be marked as completed when all milestones have been approved and paid.
* **Transparency:** All actions—project creation, milestone submission, approval, and completion—are immutably recorded on-chain.

## Core Components

### 1. **Data Structures**

* **Projects Map:**
  Tracks all projects, including employer, freelancer, budget, title, milestone progress, and completion status.
* **Milestone Details Map:**
  Stores the description and approval/payment status of each milestone.

### 2. **Functions**

* `create-project`: Allows employers to initialize new freelance projects with structured milestones.
* `assign-freelancer`: Links a registered freelancer to a project, enabling milestone submission rights.
* `submit-milestone`: Lets freelancers submit work for milestone review.
* `approve-milestone`: Allows employers to verify and approve completed work.
* `release-payment`: Simulates milestone payment release after approval.
* `complete-project`: Finalizes a project after all milestones are approved and completed.
* `get-project-details` and `get-milestone-details`: Read-only endpoints to query on-chain project and milestone data.

### 3. **Error Handling**

FreeleX uses structured error codes for clear validation:

* `err-unauthorized` – Unauthorized action attempt.
* `err-project-not-found` – Invalid or missing project ID.
* `err-milestone-not-found` – Nonexistent milestone reference.
* `err-invalid-freelancer` – Invalid freelancer submission.
* `err-milestone-already-approved` / `err-milestone-already-paid` – Prevents redundant approvals or payments.
* `err-project-already-completed` – Prevents modification of completed projects.

## Workflow Summary

1. **Employer creates project** → sets title, description, budget, and milestones.
2. **Freelancer assignment** → links an eligible freelancer to the project.
3. **Milestone submission** → freelancer submits deliverables.
4. **Employer approval** → verifies milestone completion.
5. **Payment release** → milestone funds are marked as paid.
6. **Project completion** → triggered only after all milestones are fulfilled.

## Governance and Security

* Only authorized employers can create, modify, or complete their projects.
* Freelancers can only act within assigned projects.
* All state changes are deterministic and recorded permanently on-chain.

**FreeleX** provides a fully decentralized, trustless framework for freelance collaboration—ensuring fairness, accountability, and transparency for all parties.
