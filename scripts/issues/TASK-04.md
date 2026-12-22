---
title: TASK-04: Add a health check and structured logging
labels: task,priority: must,role: developer
milestone:
---
## Goal

Expose the application's health and log requests consistently, so that failures can be detected and traced.

## Acceptance criteria

- [ ] A health check endpoint reports whether the app is running and can reach the database.
- [ ] An unreachable database is reported as unhealthy.
- [ ] Logs are structured and include a request ID.
- [ ] Personal data is kept out of logs.
- [ ] The deployed health check returns healthy.

## Definition of done

Acceptance criteria pass, tests are green, and the change is reviewed, deployed and documented.
