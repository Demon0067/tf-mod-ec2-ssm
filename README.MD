# tf-mod-ec2-ssm

## Overview

`tf-mod-ec2-ssm` is a Terraform module that provisions an AWS EC2 instance configured for secure access using **AWS Systems Manager (SSM) Session Manager**.

The module intentionally **does not allow SSH access**. Instead, administrators connect to the instance using the AWS CLI and SSM.

This approach improves security by eliminating inbound SSH access.

---

## Resources Created

This module provisions the following AWS resources:

* EC2 Instance (t3.micro – Free Tier eligible)
* IAM Role for SSM
* IAM Instance Profile
* IAM Policy Attachment (`AmazonSSMManagedInstanceCore`)
* Security Group (no SSH ingress)
* Root EBS Volume (minimal free-tier size)

---

## Security Design

The EC2 instance is configured with:

* **No inbound SSH**
* Access via **SSM Session Manager**
* IAM role granting SSM permissions

Connection method:

```text
AWS CLI
   │
   ▼
SSM Session Manager
   │
   ▼
EC2 Instance
```

---

## Inputs

| Name          | Description                                | Type   | Required               |
| ------------- | ------------------------------------------ | ------ | ---------------------- |
| vpc_id        | VPC where EC2 instance will be deployed    | string | yes                    |
| subnet_id     | Subnet where EC2 instance will be launched | string | yes                    |
| instance_type | EC2 instance type                          | string | no (default: t3.micro) |

Example:

```hcl
module "ec2" {
  source = "git::https://github.com/<your-username>/tf-mod-ec2-ssm.git"

  vpc_id    = module.vpc.vpc_id
  subnet_id = module.vpc.public_subnet_id
}
```

---

## Outputs

| Name        | Description                       |
| ----------- | --------------------------------- |
| instance_id | ID of the EC2 instance            |
| public_ip   | Public IP address of the instance |

---

## Example SSM Access

Once the instance is deployed, connect using:

```bash
aws ssm start-session --target <instance-id>
```

Verify access:

```bash
uname -a
```

---

## Repository Structure

```text
tf-mod-ec2-ssm
│
├── main.tf
├── variables.tf
├── outputs.tf
└── README.md
```

---

## Purpose in the Project

This module provides the compute layer for the project:

**Free-Tier EC2 Baseline with SSM (no SSH)**

It is consumed by the root environment repository:

```
env-dev-free-tier
```

which orchestrates the deployment using Terraform and Jenkins.
