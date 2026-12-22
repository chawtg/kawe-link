---
title: TASK-01: Create the solution skeleton
labels: task,priority: must,role: developer
milestone:
---
## Goal

Set up a .NET 10 modular monolith with light Clean Architecture, so that business rules can be tested without a database or web server.

## Acceptance criteria

- [ ] The solution builds on .NET 10 (LTS) with separate Domain, Application, Infrastructure and Web projects.
- [ ] The Domain project has no dependency on EF Core or ASP.NET Core.
- [ ] The web app is served by the same ASP.NET Core application, so there is one thing to deploy.
- [ ] xUnit unit and integration test projects exist, each with one passing test.
- [ ] HTTPS only is enforced, and no secrets are in the repository.
- [ ] Errors return consistent Problem Details responses without stack traces.

## Definition of done

Acceptance criteria pass, tests are green, and the change is reviewed, deployed and documented.
