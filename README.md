# KaweLink

KaweLink is a door-to-door parcel delivery system for Auckland. Customers get an instant quote, then book and pay. A coordinator dispatches the job, a driver records proof of delivery, and anyone can track a parcel by tracking number.

It is a modular monolith in C# on .NET 10 with a React and TypeScript front end and SQL Server. Every merge to main runs the tests and deploys automatically to Azure.

I focused on production habits: business rules written as tests first, secure role-based access, notifications that survive email failures, and a clean GitHub workflow of issues, pull requests, CI checks and tagged releases.