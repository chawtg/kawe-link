# KaweLink: Requirements (Version 1.0)

**Door-to-door parcel delivery for Auckland: quote, book, pay, dispatch, deliver and track.**

| | |
| --- | --- |
| **Users** | Customer, Coordinator, Driver, Visitor |
| **Platform** | Responsive web app with mobile-friendly driver screens |
| **Stack** | .NET 10, ASP.NET Core, EF Core, SQL Server (Azure SQL), GitHub Actions, Azure |
| **Testing** | xUnit, WebApplicationFactory, Testcontainers, Playwright |
| **Delivery** | 15 user stories across 6 deployable increments |

## Engineering highlights

| Challenge | Approach |
| --- | --- |
| A failed email must not break or lose a status change | Notification outbox and background worker |
| A repeated request must not record a second payment | Idempotency key |
| Two coordinators may edit the same order | Row version (optimistic concurrency) |
| Customers and drivers must not see other people's data | Role-based access, returning 404 for other users' records |
| Business rules depend on Auckland time and holidays | Store UTC, apply rules in Pacific/Auckland |

## Contents

1. [Purpose and scope](#1-purpose-and-scope)
2. [Users and roles](#2-users-and-roles)
3. [Order workflow](#3-order-workflow)
4. [Business and pricing rules](#4-business-and-pricing-rules)
5. [User stories and acceptance criteria](#5-user-stories-and-acceptance-criteria)
6. [Quality requirements](#6-quality-requirements)
7. [Architecture and data model](#7-architecture-and-data-model)
8. [Testing, deployment and build plan](#8-testing-deployment-and-build-plan)

---

## 1. Purpose and scope

KaweLink is a door-to-door parcel delivery system for Auckland. Customers get an instant quote, then book and pay. A coordinator dispatches the job, a driver records proof of delivery, and anyone can track a parcel by tracking number.

### Goals

- Show customers the price before they create an account.
- Keep a traceable history of every parcel, including failed deliveries and returns.
- Let each role see and change only what it should.
- Demonstrate production habits: tested business rules, secure access, reliable notifications and automated deployment.

### Scope of version 1.0

| Area | In scope |
| --- | --- |
| Booking | Quote, booking, cancellation |
| Payment | Simulated payment, GST receipt, refunds |
| Delivery | Dispatch, driver job list, proof of delivery, failed delivery, return |
| Tracking and notifications | Public tracking, status history, email |
| Accounts and administration | Customer, coordinator and driver access; rate and holiday editing (Should) |
| Coverage | Mainland Auckland, with data-driven support for more cities |
| Platform | Web app, with mobile-friendly driver screens |
| Packaging | Customer's own packaging |

### Success criteria

A user can open the live site, book a parcel, dispatch it, deliver it and track it **in under 5 minutes** using demo accounts.

### Assumptions

- Payments are simulated, so no money changes hands.
- Prices are sample values in NZD.
- The demo uses fake data only.

## 2. Users and roles

| Role | Does | Account |
| --- | --- | --- |
| Customer | Quotes, books, pays, cancels, tracks | Self-registers |
| Coordinator | Manages drivers, assigns jobs, handles failed deliveries, edits rates | Seeded |
| Driver | Updates assigned jobs, records proof | Created by Coordinator |
| Visitor | Gets a quote, tracks by tracking number | None |

## 3. Order workflow

One path leads to Delivered, with defined exits. **Only the transitions listed below are allowed.**

| From | To | Trigger | By |
| --- | --- | --- | --- |
| (New) | Booked | Booking is created | Customer |
| Booked | Paid | Payment succeeds | Customer |
| Booked | Cancelled | Booking is cancelled | Customer |
| Booked | Expired | Unpaid after 30 minutes | System |
| Paid | Assigned | Driver is assigned | Coordinator |
| Paid | Cancelled | Cancelled with a full refund | Customer |
| Assigned | Assigned | Driver is reassigned before pickup | Coordinator |
| Assigned | Paid | Pickup fails, reason recorded | Driver |
| Assigned | Cancelled | Cancelled, refund less $5.00 | Customer |
| Assigned | Picked Up | Parcel is collected | Driver |
| Picked Up | Delivered | Proof of delivery recorded | Driver |
| Picked Up | Delivery Failed | Reason and fault recorded | Driver |
| Delivery Failed | Picked Up | Redelivery is arranged | Coordinator |
| Delivery Failed | Returned | Parcel is delivered back to the sender | Driver |

**Final statuses:** Delivered, Returned, Cancelled and Expired.

## 4. Business and pricing rules

Prices are sample values in NZD, including 15% GST.

| Size | Weight limit | Example box, L × W × H (cm) | Price |
| --- | --- | --- | --- |
| Small | Up to 5 kg | 35 × 25 × 25 | $8.00 |
| Medium | Over 5 kg, up to 15 kg | 50 × 40 × 35 | $12.00 |
| Large | Over 15 kg, up to 25 kg | 60 × 50 × 40 | $18.00 |

| Rule | Definition |
| --- | --- |
| Total | Size price, plus $6.00 for Same Day |
| Parcel fit | Within the size's weight limit, and fits in its example box |
| GST included | Total × 3 ÷ 23, rounded to cents |
| Same Day | Paid before 11:00 Auckland time on a business day, delivered that day |
| Next Business Day | Picked up on the chosen day, delivered the following business day |
| Business day | Not a weekend, national holiday or Auckland Anniversary Day |
| Unpaid booking | Expires after 30 minutes |
| Return to sender (customer fault) | Size price again |

A Same Day order not paid by 11:00 can't be paid. The customer is asked to rebook.

### Worked examples

| Size | Next Business Day total (GST) | Same Day total (GST) |
| --- | --- | --- |
| Small | $8.00 ($1.04) | $14.00 ($1.83) |
| Medium | $12.00 ($1.57) | $18.00 ($2.35) |
| Large | $18.00 ($2.35) | $24.00 ($3.13) |

## 5. User stories and acceptance criteria

All stories are **Must** unless marked **Should**.

| ID | Story | Area | Priority |
| --- | --- | --- | --- |
| US-01 | Register, sign in and recover access | Accounts | Must |
| US-02 | Role-based access | Accounts | Must |
| US-03 | Manage driver accounts | Accounts | Must |
| US-04 | Instant quote | Quote | Must |
| US-05 | Book a pickup | Booking | Must |
| US-06 | Pay for a booking | Payment | Must |
| US-07 | Cancel a booking | Booking | Must |
| US-08 | Assign orders to drivers | Dispatch | Must |
| US-09 | View and update today's jobs | Driver | Must |
| US-10 | Record proof of delivery | Driver | Must |
| US-11 | Record a failed delivery | Driver | Must |
| US-12 | Arrange redelivery or return | Dispatch | Must |
| US-13 | Track by tracking number | Tracking | Must |
| US-14 | Receive email updates | Notifications | Must |
| US-15 | Edit rates and holidays | Administration | Should |

### Accounts

#### US-01: Register, sign in and recover access

*As a customer, I want to register, sign in and recover access, so that I can manage my bookings.*

- Given a new email and a valid password, when I register, then my account is created with the Customer role.
- Given wrong credentials or a locked account, when I sign in, then I see only "Sign-in failed. Try again later or reset your password."
- Given 5 failed sign-ins, when I try again, then the account is locked for 15 minutes and I'm emailed a reset link.
- Given a password reset request, then the same confirmation is shown whether or not the email is registered.
- Given a valid reset link, when I set a new password, then the account is unlocked and old sessions end within 5 minutes.
- Given an expired or used reset link, then it is refused and I can request another.

#### US-02: Role-based access

*As the business, I want role-based access, so that people see only what they should.*

- Given a customer, when they request another customer's booking, then the API returns 404.
- Given a driver, when they open a job not assigned to them, then the API returns 404.
- Given a signed-out user, when they call a protected endpoint, then the API returns 401.
- Given a new installation with no coordinator, when the app starts, then one is created from configuration, with no password in the code.
- Given a coordinator already exists, when the app restarts, then no duplicate is created.

#### US-03: Manage driver accounts

*As a coordinator, I want to manage driver accounts and access, so that only current drivers can access jobs.*

- Given a driver's name, email and phone, when I create the account, then the driver is emailed an expiring link to set a password.
- Given an expired or used link, then it is refused, and I can resend the invite.
- Given a driver with open jobs, then deactivation is refused until those jobs are reassigned or completed.
- Given a deactivated driver, then they can't sign in or be assigned, any open session ends within 5 minutes, and history is kept.
- Given 5 failed sign-ins, then the driver's account is locked for 15 minutes and they're emailed a reset link.
- Given an active driver who forgot their password, when they set a new one through the reset link, then the account is unlocked and old sessions end within 5 minutes.
- Given a deactivated driver, when they request a reset, then they see the same confirmation as anyone, but no link is sent.

### Quote, booking and payment

#### US-04: Instant quote

*As a visitor, I want an instant quote, so that I know the price before signing up.*

- Before choosing, I see each size with its weight limit and example box: Small up to 5 kg (35 × 25 × 25 cm), Medium up to 15 kg (50 × 40 × 35 cm), Large up to 25 kg (60 × 50 × 40 cm).
- Given two served suburbs, a size and a service type, when I request a quote, then I see the price breakdown, total and GST.
- The form says: "Choose the box your parcel fits in and check its weight. Maximum 25 kg."
- A size and both suburbs are required, and the server repeats all validation.
- Given an unserved address, then I'm told it's outside the coverage area.

#### US-05: Book a pickup

*As a customer, I want to book a pickup, so that my parcel is collected from the door.*

- Given a quote, when I add sender, receiver, pickup date and instructions, then a Booked order with a unique tracking number is created.
- I must declare the parcel has no dangerous or prohibited goods, or the booking is refused.
- Given a weekend, holiday or past date, then it can't be chosen.
- The server recalculates the price and ignores any price sent by the browser.

#### US-06: Pay for a booking

*As a customer, I want to pay, so that my booking is confirmed.*

- Given a successful simulated payment, then the order becomes Paid and I get a GST receipt.
- Given a declined payment, then the order stays Booked and I can retry.
- Given the same payment request sent twice, then only one payment is recorded.

#### US-07: Cancel a booking

*As a customer, I want to cancel, so that I'm not charged for a delivery I don't need.*

- Given a Booked or Paid order, when I cancel, then any payment is fully refunded.
- Given an Assigned order, then the refund is the total less $5.00.
- Given a Picked Up or later order, then cancelling is refused.

### Dispatch and delivery

#### US-08: Assign orders to drivers

*As a coordinator, I want to assign paid orders to drivers, so that every parcel gets collected.*

- I can filter orders by status, pickup date and zone.
- When I assign a driver to a Paid order, it becomes Assigned and appears in that driver's jobs.
- I can reassign before pickup.
- Given two coordinator sessions assigning the same order, then the second is told it has changed.

#### US-09: View and update today's jobs

*As a driver, I want to see today's jobs and update them on my phone, so that I can work on the road.*

- Jobs show address, contact, instructions and status, usable at 360 px width.
- Only the next valid status actions are offered.
- Given a failed pickup, when I record a reason, then the order returns to Paid at no charge.

#### US-10: Record proof of delivery

*As a driver, I want to record proof of delivery, so that disputes can be resolved.*

- Delivered requires a recipient name, and also a photo where leaving at the door was authorised.
- At most one photo is allowed. It must be JPEG or PNG, up to 5 MB, and is stored privately.
- The time of delivery is set by the server.

#### US-11: Record a failed delivery

*As a driver, I want to record a failed delivery, so that the customer knows what happens next.*

- A reason is required, and the fault is recorded as customer or company.

#### US-12: Arrange redelivery or return

*As a coordinator, I want to arrange redelivery or return, so that no parcel is left unresolved.*

- Customer fault: redelivery is scheduled only after the $6.00 fee is paid.
- Company fault: redelivery is free, or the parcel is returned with a full refund.
- A return records the return fee and ends as Returned once delivered to the sender.

### Tracking and notifications

#### US-13: Track by tracking number

*As a visitor, I want to track by tracking number, so that I know where my parcel is.*

- I see the status timeline in Auckland time, without names, addresses, phone numbers or photos.
- Tracking numbers are random, and the endpoint is rate limited.

#### US-14: Receive email updates

*As a sender, I want email updates, so that I don't need to keep checking.*

- Emails are sent on Paid, Picked Up, Delivered and Delivery Failed.
- Given the email service is down, then the status still changes and the email is retried.

#### US-15 (Should): Edit rates and holidays

*As a coordinator, I want to edit rates and holidays, so that changes don't need a release.*

- A new rate has an effective date and doesn't change existing bookings.

## 6. Quality requirements

**Release bar:** no known open defects and every acceptance criterion passing.

| Area | Requirement |
| --- | --- |
| Correctness | Every pricing rule and status transition has unit tests, including boundaries |
| Security | HTTPS only, server-side validation, anti-forgery protection, no secrets in the repository |
| Privacy | Collect only what delivery needs, use fake data in the demo, keep personal data out of logs |
| Performance | Quote and tracking respond within 500 ms for 95% of requests once the app is warm |
| Reliability | Status change, history and notification record are saved in one transaction |
| Time and money | Store times in UTC, apply rules in Pacific/Auckland, use decimal for money |
| Usability | Keyboard accessible, labelled form fields, mobile-friendly driver screens |
| Observability | Structured logs with a request ID, health check endpoint, error alerts |
| Errors | Consistent Problem Details responses, no stack traces shown to users |

## 7. Architecture and data model

One deployable application: the web app is served by the same ASP.NET Core application, and email is sent in the background.

![KaweLink system architecture](architecture.svg)

### Architecture decisions

| Decision | Why | Rejected |
| --- | --- | --- |
| Modular monolith on .NET 10 (LTS) | Small scope, one developer, one transaction boundary | Microservices |
| Light Clean Architecture | Business rules testable without a database or web server | Logic in controllers |
| Plain application services | Easy to follow and debug | MediatR, full CQRS |
| EF Core used directly | DbContext already provides repository and unit of work | Generic repository |
| SQL Server (Azure SQL) | Common in the Microsoft stack, strong relational integrity | NoSQL |
| ASP.NET Core Identity with secure cookies | Same origin, no token stored in the browser | JWT in local storage |
| Notification outbox and background worker | Email failure can't break or lose a status change | Sending inside the request, message broker |
| Payment behind an interface | A real gateway can replace the simulator later | Real gateway in the MVP |
| Row version on orders | Stops two users overwriting each other | Last write wins |

### Data model

| Table | Holds |
| --- | --- |
| User | Identity, role, driver's city, active flag |
| City | Name, active flag |
| Suburb | Name, postcode, city, zone |
| Zone | Dispatch area within a city |
| Rate | Band (Local), size, price, effective date |
| Holiday | Date, city or national |
| Booking | Tracking number, contacts, addresses, parcel, price breakdown, status, driver, row version |
| StatusHistory | Booking, from, to, who, when, reason |
| Payment | Booking, type, amount, state, idempotency key |
| ProofOfDelivery | Recipient name, photo reference, time |
| Notification | Booking, type, state, attempts |

## 8. Testing, deployment and build plan

| Test level | Tool | Covers |
| --- | --- | --- |
| Unit | xUnit | Pricing, business days, status transitions (90% or more of Domain) |
| Integration | WebApplicationFactory, Testcontainers | API, database, authorisation |
| End to end | Playwright | Quote to delivery, one failed delivery |

**Pipeline:** GitHub Actions builds and tests every pull request. A merge to `main` applies database migrations and deploys to Azure.

### Build increments

Each increment ends deployed and tested.

| Increment | Delivers |
| --- | --- |
| 1 | Solution skeleton, database, CI/CD and health check |
| 2 | Pricing engine and public quote |
| 3 | Sign in, password reset by email, booking and payment |
| 4 | Driver invites, dispatch, driver jobs and proof of delivery |
| 5 | Tracking, cancellation, failed delivery and return |
| 6 | Email outbox, rate editing, accessibility and README |

### Definition of done

- Acceptance criteria pass and tests are green.
- The change is reviewed, deployed and documented.
- The README includes a diagram, decision notes, demo accounts and a live link.
