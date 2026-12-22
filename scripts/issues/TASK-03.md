---
title: TASK-03: Set up the CI/CD pipeline
labels: task,priority: must,role: developer
milestone:
---
## Goal

Build, test and deploy with GitHub Actions, so that every change is checked and releases are automated.

## Acceptance criteria

- [ ] Every pull request is built and tested.
- [ ] A failing build or test fails the check.
- [ ] A merge to main applies database migrations and deploys to Azure.
- [ ] Deployment credentials are stored as secrets, not in the repository.

## Definition of done

Acceptance criteria pass, tests are green, and the change is reviewed, deployed and documented.
