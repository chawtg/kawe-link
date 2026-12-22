---
title: TASK-02: Set up the database
labels: task,priority: must,role: developer
milestone:
---
## Goal

Connect the application to SQL Server with EF Core, so that later stories can add their tables through migrations.

## Acceptance criteria

- [ ] The app connects to SQL Server locally and to Azure SQL when deployed.
- [ ] EF Core is used directly, with no generic repository.
- [ ] The connection string comes from configuration, not from the code or repository.
- [ ] An initial migration creates the database from empty.
- [ ] An integration test applies the migrations using Testcontainers.

## Definition of done

Acceptance criteria pass, tests are green, and the change is reviewed, deployed and documented.
