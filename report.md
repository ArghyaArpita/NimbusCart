# NimbusCart AWS Architecture Report

## 1. Why must the DB subnet group span multiple AZs even for a single-AZ RDS instance? What breaks if it doesn’t?

An RDS DB subnet group must contain subnets in at least two Availability Zones, even when the RDS instance itself is deployed as a single-AZ instance.

The reason is that the subnet group defines the networking options available to RDS, not necessarily the number of AZs in which the DB instance will run. AWS requires the DB subnet group to provide subnets across multiple AZs so that RDS has a valid network configuration if the database is later moved or configured for Multi-AZ deployment.

If the subnet group contains only one AZ, RDS will reject the DB subnet group or fail to create the DB instance because it does not meet the required subnet-group configuration.

The important distinction is:

* **DB subnet group:** Multiple AZs are required.
* **Single-AZ RDS instance:** The database runs in only one AZ.
* **Multi-AZ RDS:** RDS can use the additional AZ for standby and failover.

Therefore, having subnets in multiple AZs does **not** mean that a single-AZ RDS instance automatically runs in multiple AZs.

---

## 2. Contrast VPC Peering with a Transit Gateway for this use case. At what point would you recommend switching?

**VPC Peering** creates a direct network connection between two VPCs. It is simple and has relatively low overhead, making it appropriate when the architecture has only a small number of VPCs that need to communicate.

A **Transit Gateway (TGW)** acts as a central network hub. Instead of creating individual connections between every VPC, each VPC connects to the Transit Gateway.

### VPC Peering

```text
VPC-A <----> VPC-B
VPC-A <----> VPC-C
VPC-B <----> VPC-C
```

As the number of VPCs grows, the number of peering connections and routing relationships becomes difficult to manage.

### Transit Gateway

```text
             VPC-A
               |
VPC-B ---- Transit Gateway ---- VPC-C
               |
             VPC-D
```

For this assignment, **VPC Peering is sufficient** because the architecture has a limited number of VPCs and relatively simple connectivity requirements.

I would recommend switching to Transit Gateway when the environment grows to multiple VPCs or AWS accounts, requires centralized routing, or needs connectivity to on-premises networks and other shared services. At that point, TGW provides better scalability and centralized network management.

---

## 3. Your app tier has no public IP and no NAT route of its own beyond the shared NAT Gateway — how does `user_data` still authenticate to ECR and pull the image?

The app instances do not need public IP addresses because their outbound Internet traffic is routed through the **shared NAT Gateway**.

The network flow is approximately:

```text
App EC2
   |
Private Route Table
   |
NAT Gateway
   |
Internet Gateway
   |
AWS ECR
```

When the EC2 instance starts, its `user_data` script runs automatically.

First, the instance obtains its AWS permissions through its **IAM instance profile/role**. The role provides the permissions required to access ECR.

The instance can then authenticate Docker to ECR using the AWS CLI:

```bash
aws ecr get-login-password --region <region> |
docker login --username AWS --password-stdin <account>.dkr.ecr.<region>.amazonaws.com
```

The authentication request travels out through the private subnet's default route to the shared NAT Gateway. The NAT Gateway allows the private instance to make outbound connections without exposing the instance directly to the Internet.

After authentication, Docker pulls the image:

```bash
docker pull <account>.dkr.ecr.<region>.amazonaws.com/<repository>:<tag>
```

The response travels back through the NAT Gateway to the private EC2 instance.

Therefore, the app instance does **not** need a public IP. It needs:

1. An appropriate IAM role.
2. A private subnet route such as `0.0.0.0/0 → NAT Gateway`.
3. A working NAT Gateway and Internet Gateway path.
4. Security-group and NACL rules allowing the required traffic.
5. Docker and AWS CLI installed.

The NAT Gateway is shared, so multiple private subnets and instances can use the same outbound Internet path.

---

## 4. Security groups are stateful, NACLs are not. Give one concrete scenario where this distinction would bite you.

Consider an app EC2 instance communicating with the RDS database.

Suppose the app makes a connection:

```text
App EC2 → TCP 5432 → RDS
```

The **security group is stateful**. If the security group allows the outbound request from the app to RDS on port 5432, the response traffic is automatically allowed back through the security group. A separate rule for the response's ephemeral port is not required in the security group.

NACLs are **stateless**, however.

Suppose the NACL allows:

```text
Outbound:
App subnet → RDS subnet → TCP 5432
```

but accidentally blocks the **return traffic on the ephemeral port range**.

The connection can then fail even though the security groups are correctly configured.

The flow would look like:

```text
App
 |
 | TCP 5432
 ↓
RDS
 |
 | TCP ephemeral response port
 ↓
App
       X
   NACL blocks it
```

The important difference is:

* **Security Group:** Stateful. It automatically understands the state of an established connection.
* **NACL:** Stateless. Each packet is evaluated independently, so both directions must be explicitly permitted.

This is why incorrect NACL rules can cause connection failures even when the security groups appear to be correctly configured.

---

## 5. Why are `local-exec` provisioners discouraged in production Terraform, and why are they acceptable for the image-build step here?

Terraform is designed to manage **declarative infrastructure resources**. It tracks resources such as:

```text
aws_instance
aws_vpc
aws_subnet
aws_db_instance
```

Terraform knows the desired configuration and can compare it against its state.

A `local-exec` provisioner is different because it executes an arbitrary command on the machine running Terraform.

For example:

```hcl
provisioner "local-exec" {
  command = "docker build -t my-image ."
}
```

Terraform does not fully understand everything that happens inside that command.

It cannot inherently track:

* Which Docker layers were created.
* Whether an external command changed a file.
* Whether an image was modified manually afterward.
* Whether the command produced the exact expected result.
* The complete state of external systems affected by the command.

This creates problems with **idempotency, reproducibility, failure handling, and drift detection**.

For production environments, it is generally better to use dedicated systems such as CI/CD pipelines, Packer, AWS CodeBuild, or other image-building tools that explicitly manage the artifact lifecycle.

However, `local-exec` is acceptable in this assignment because its purpose is simply to automate the **image-build step** as part of a controlled Terraform workflow. The assignment demonstrates how Terraform can trigger the build rather than designing a production-grade image pipeline.

Therefore:

> `local-exec` is appropriate here as a simple bridge between Terraform and the Docker image-building process, but it should not be treated as Terraform actually managing the internal state of the Docker build.

---

## 6. Why does `backend.tf` deliberately not live in the same state it configures? What bootstrapping problem is being avoided?

The Terraform backend is responsible for determining **where Terraform's state is stored**.

For example, an S3 backend might look conceptually like:

```hcl
terraform {
  backend "s3" {
    bucket = "nimbuscart-terraform-state"
    key    = "terraform.tfstate"
    region = "..."
  }
}
```

The problem is that the S3 bucket used to store the Terraform state must **already exist before Terraform can use it as its backend**.

If Terraform tried to create the bucket using the same state that was supposed to be stored inside that bucket, it would create a circular dependency:

```text
Terraform needs state
       ↓
State must be stored in S3
       ↓
S3 bucket must exist
       ↓
Terraform must create S3 bucket
       ↓
Terraform needs state to create it
       ↓
Circular dependency
```

This is called the **backend bootstrapping problem**.

Therefore, the backend infrastructure is normally created separately first. Once the bucket exists, the main Terraform configuration can initialize and use that remote backend.

The process is:

```text
Bootstrap configuration
        ↓
Creates S3 state bucket
        ↓
Remote backend becomes available
        ↓
Main Terraform configuration
        ↓
Uses the remote backend
```

Keeping the backend/bootstrap configuration separate avoids the circular dependency and ensures that Terraform has somewhere to store its state **before** it starts managing the main infrastructure.
