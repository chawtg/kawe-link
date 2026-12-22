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

**Status:** Repository setup is complete (project, issues, template, milestones).
            Working in progress on v0.1.0 (Skeleton, database, CI/CD, health check)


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
| Area | Technology |
| --- | --- |
| Back end | .NET 10 (LTS), ASP.NET Core |
| Architecture | Modular monolith, light Clean Architecture |
| Front end | React and TypeScript |
| Database | SQL Server (Azure SQL), EF Core |
| Auth | ASP.NET Core Identity, secure cookies |
| Email | HTTP API provider behind `IEmailSender`, outbox |
| Payments | Simulator behind `IPaymentGateway` |
| Unit tests | xUnit |
| Integration tests | WebApplicationFactory, Testcontainers |
| End-to-end tests | Playwright |
| CI/CD | GitHub Actions, OIDC login to Azure |
| Hosting | Azure App Service F1, free Azure SQL offer |
| Repo hygiene | Dependabot, CodeQL, secret scanning |