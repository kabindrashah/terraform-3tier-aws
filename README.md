\# 3-Tier AWS Architecture as Code (Terraform + LocalStack)



A rebuild of a previously console-built 3-tier AWS architecture, this time

fully defined as Infrastructure as Code with Terraform, and developed

against LocalStack (a local AWS emulator) to avoid cloud costs during

development.



\## What this demonstrates



\- Infrastructure as Code with Terraform: networking, compute, and load

&#x20; balancing defined declaratively instead of clicked together in the

&#x20; AWS Console.

\- A real `plan` -> `apply` workflow: every change is previewed before

&#x20; it happens.

\- Local development against LocalStack, a common industry pattern for

&#x20; testing infrastructure code without incurring cloud costs or requiring

&#x20; a funded AWS account.

\- Debugging real infrastructure-as-code issues, including a LocalStack

&#x20; Community edition limitation around Auto Scaling Group / Target Group

&#x20; integration (documented in `web\_tier.tf`).



\## Architecture



\- \*\*VPC\*\*: 2 public subnets + 2 private subnets across 2 Availability

&#x20; Zones, with an Internet Gateway and public route table.

\- \*\*Web tier\*\*: Application Load Balancer + Auto Scaling Group (2-4

&#x20; instances) running Nginx via a Launch Template.

\- \*(App tier and database tier: in progress)\*



\## Tech stack



Terraform, AWS provider, LocalStack, tflocal



\## Run it yourself



```bash

localstack start -d

tflocal init

tflocal plan

tflocal apply

```



\## What I learned building this



\- How to structure Terraform code across multiple files (provider,

&#x20; networking, security groups, compute) for readability.

\- How to diagnose whether a failure is in your code or in the

&#x20; underlying platform — in this case, a LocalStack Community edition

&#x20; gap in ASG/ALB integration, resolved by removing the problematic

&#x20; attachment and documenting the limitation rather than fighting it

&#x20; indefinitely.

\- The value of a clean environment reset (`localstack stop` / `start`)

&#x20; when a local dev tool's internal state gets into a bad condition.



\## What's next



\- App tier (private EC2 instances)

\- Database tier (RDS, Multi-AZ)

\- Full `terraform destroy` lifecycle demo

