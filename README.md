# KaweLink

KaweLink is a door-to-door parcel delivery system for Auckland. Customers get an
instant quote, then book and pay. A coordinator dispatches the job, a driver
records proof of delivery, and anyone can track a parcel by tracking number.

It is a modular monolith in C# on .NET 10 with a React and TypeScript front end
and SQL Server. The goal is that every merge to `main` runs the tests and deploys
automatically to Azure.

I am building it with a focus on production habits: business rules written as
tests first, secure role-based access, email updates that are retried if sending
fails, and a clean GitHub workflow of issues, pull requests, CI checks and tagged
releases.

**Status:** Setting up the repository. Nothing is deployed yet.


## Roadmap
Progress is tracked in this repository's milestones and project board.

| Release | Focus |
| --- | --- |
| v0.1.0 | Skeleton, database, CI/CD, health check |
| v0.2.0 | Pricing engine and public quote |
| v0.3.0 | Sign in, booking and payment |
| v0.4.0 | Driver invites, dispatch, proof of delivery |
| v0.5.0 | Tracking, cancellation, failed delivery, return |
| v0.6.0 | Email outbox, rate editing, accessibility |
| v1.0.0 | Go-live |

## Planned stack
.NET 10 (ASP.NET Core) · React and TypeScript · SQL Server · EF Core ·
ASP.NET Core Identity · xUnit · Testcontainers · Playwright ·
GitHub Actions · Azure free tier