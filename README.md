# 3-Tier AWS Architecture as Code (Terraform + LocalStack)

A complete rebuild of a previously console-built 3-tier AWS architecture,
this time fully defined as Infrastructure as Code with Terraform, and
developed against LocalStack (a local AWS emulator) to avoid cloud costs
during development.

## What this demonstrates

- Infrastructure as Code with Terraform: networking, compute, load
  balancing, and a database, all defined declaratively instead of
  clicked together in the AWS Console.
- A real `plan` -> `apply` workflow: every change is previewed before
  it happens.
- Local development against LocalStack, a common industry pattern for
  testing infrastructure code without incurring cloud costs or requiring
  a funded AWS account.
- Debugging real infrastructure-as-code issues: a LocalStack Community
  edition limitation around Auto Scaling Group / Target Group
  integration, and a hardcoded-AMI failure fixed by switching to a
  dynamic `data "aws_ami"` lookup — the standard real-world pattern,
  since hardcoded AMI IDs are considered bad practice in production
  Terraform anyway.

## Architecture

```
                        Internet
                            |
                    Application Load
                     Balancer (public)
                            |
              ------------------------------
              |                            |
      Web tier EC2 (AZ-a)          Web tier EC2 (AZ-b)
       [Auto Scaling Group, 2-4 instances, Nginx]
                            |
              ------------------------------
              |                            |
     App tier EC2 (AZ-a)           App tier EC2 (AZ-b)
        [private subnets, only reachable from web tier]
                            |
                    RDS MySQL (Multi-AZ)
          [private subnets, only reachable from app tier]
```

- **VPC**: 2 public subnets + 2 private subnets across 2 Availability
  Zones, with an Internet Gateway and public route table.
- **Web tier**: Application Load Balancer + Auto Scaling Group (2-4
  instances) running Nginx via a Launch Template.
- **App tier**: 2 EC2 instances in private subnets, security group only
  allows traffic from the web tier.
- **Database tier**: RDS MySQL, Multi-AZ, security group only allows
  traffic from the app tier.

## Tech stack

Terraform, AWS provider, LocalStack, tflocal

## Run it yourself

```bash
localstack start -d
tflocal init

# The database password is not stored in the code. Set it first:
#   Windows (Command Prompt):  set TF_VAR_db_password=ChooseYourOwnLocalValue
#   Mac/Linux:                 export TF_VAR_db_password=ChooseYourOwnLocalValue

tflocal plan
tflocal apply
```

Note: LocalStack now requires a free account and an auth token (Hobby plan, non-commercial use).

## What I learned building this

- How to structure Terraform code across multiple files (provider,
  networking, security groups per tier, compute, database) for
  readability and separation of concerns.
- How to diagnose whether a failure is in your code or in the
  underlying platform — a LocalStack Community edition gap in ASG/ALB
  integration, resolved by removing the problematic attachment and
  documenting the limitation rather than fighting it indefinitely.
- Why hardcoded AMI IDs are fragile, and how to replace them with a
  dynamic `data "aws_ami"` lookup instead.
- The value of a clean environment reset (`localstack stop` / `start`)
  when a local dev tool's internal state gets into a bad condition.
- Designing tier isolation with security groups: each tier can only be
  reached by the tier directly above it, minimizing blast radius.