# Snipe-IT on AWS ECS Fargate

A cloud infrastructure project deploying [Snipe-IT](https://snipeitapp.com/) using Docker, Amazon ECS Fargate and Terraform.

## Project Overview

This project focuses on deploying Snipe-IT, an open-source IT asset management application, on AWS using containerisation and Infrastructure as Code.

Having worked with IT asset management during my time in IT support, I chose Snipe-IT to explore how an application I was familiar with operationally works behind the scenes, including its application architecture, database requirements, persistent storage and supporting infrastructure.

The objective is to build a maintainable cloud deployment while applying practical experience with AWS, Docker, Terraform, networking and infrastructure design.

## Architecture

The application runs on Amazon ECS Fargate within a custom VPC. An internet-facing Application Load Balancer provides the entry point, while the ECS tasks and data services remain in private subnets.

Cloudflare manages DNS, with AWS Certificate Manager providing the TLS certificate used by the Application Load Balancer.

### AWS Architecture

**Core components:**

- **Amazon VPC:** Provides an isolated network environment across two public and two private subnets.
- **Internet Gateway:** Provides internet connectivity for resources in public subnets.
- **NAT Gateway:** Allows resources in private subnets to initiate outbound internet connections.
- **Application Load Balancer:** Receives incoming application traffic and forwards requests to healthy ECS targets.
- **Amazon ECS Fargate:** Runs the containerised Snipe-IT application without requiring management of underlying EC2 container hosts.
- **Amazon ECR:** Stores the Docker images used by ECS.
- **Amazon RDS:** Stores the application's relational database records.
- **Amazon EFS:** Provides persistent shared file storage for the application.
- **AWS Certificate Manager:** Manages the TLS certificate used by the ALB.
- **Cloudflare:** Manages DNS records and domain configuration.

### Network Design

The VPC uses two public subnets and two private subnets.

- Public subnets host the internet-facing Application Load Balancer.
- Private subnets contain the ECS tasks and data services.
- The Internet Gateway provides internet connectivity to the public subnets.
- The NAT Gateway allows private resources that require external connectivity to initiate outbound connections.

ECS tasks are kept in private subnets to prevent direct public internet access. Incoming application traffic is handled through the Application Load Balancer.

The infrastructure uses multiple Availability Zones to distribute selected resources across the network. This does not mean that the entire application stack is duplicated in each Availability Zone.

### Application Traffic Flow

1. A user accesses the application through its custom domain.
2. Cloudflare DNS resolves the domain to the Application Load Balancer.
3. The ALB receives the HTTPS request using its ACM certificate.
4. The ALB forwards the request to the ECS target group.
5. The target group routes traffic to healthy ECS tasks.
6. The Snipe-IT application interacts with RDS for database records and EFS for persistent application files.

## Infrastructure as Code — Terraform

The AWS infrastructure is provisioned using Terraform.

Rather than managing resources individually through the AWS Management Console, infrastructure is defined declaratively and managed through version-controlled configuration.

### Modular Architecture

The Terraform configuration is organised into reusable child modules, with separate root modules for development and production environments.

This approach provides:

- Reusable infrastructure components.
- Clear separation of responsibilities.
- Consistent resource configuration.
- Smaller module interfaces through input variables and outputs.
- Reduced duplication through the DRY principle.

The root modules orchestrate the child modules, passing configuration through variables and consuming resource attributes through outputs.

### Terraform State Management

Terraform state is stored remotely in an Amazon S3 backend.

Remote state provides a central location for infrastructure state, allowing users and automation to work against a shared state rather than relying on individual local state files.

State locking is also configured to help prevent concurrent Terraform operations from modifying the same state simultaneously.

Development and production are managed independently through separate root modules and state configurations.

## Containerisation — Docker

Snipe-IT is containerised using a custom multi-stage Docker build.

The Dockerfile handles:

- Installation and compilation of required PHP extensions.
- Composer dependency installation.
- Apache configuration to serve the application's `public` directory.
- Application and Apache runtime directory permissions.
- Creation of a dedicated non-root container user.

### Image Optimisation

The multi-stage build separates build-time dependencies from the final runtime image.

Compiled PHP extensions are copied from the build stage into the final image rather than being repeatedly installed in each stage.

Docker layer caching is also used to reduce unnecessary rebuild work.

Images are tagged using the Git commit SHA, providing traceability between a built image and its corresponding source-code revision.

## Container Registry and Deployment

Amazon Elastic Container Registry (ECR) is used to store the application images.

The deployment process involves:

1. Building the Docker image.
2. Tagging the image with the Git commit SHA.
3. Pushing the image to the ECR repository.
4. Referencing the image URI in the ECS task definition.
5. Running the application through ECS Fargate.

The ECS task definition specifies the container image and its runtime configuration.

## Persistent Application Storage

EFS mount targets are deployed in both private subnets, providing network access to the shared file system from the intended Availability Zones.

| Service | Purpose |
|---|---|
| Amazon RDS | Stores structured application data, including asset records and other relational data |
| Amazon EFS | Provides persistent shared file storage accessible by ECS tasks |

Using EFS means application files can remain available when an ECS task is stopped and replaced. A replacement task can mount the same filesystem rather than relying on data stored in the previous container's writable filesystem.

RDS independently maintains the application's database storage.

## Security and Connectivity

Security is considered across the network, container and AWS resource layers.

### Network Security

- ECS tasks run in private subnets.
- The ALB acts as the public entry point.
- Security groups restrict inbound traffic between application and data services.
- Database and EFS access is restricted to the required network sources.

### Container Security

- A dedicated non-root user is configured in the container.
- Apache is configured to serve the application's public directory.
- `.dockerignore` excludes unnecessary files from the Docker build context.
- `.gitignore` helps prevent environment-specific files from being committed to source control.

### HTTPS and TLS

HTTPS is configured through an ACM certificate attached to the ALB's HTTPS listener.

The ALB handles the incoming TLS connection and forwards requests to the ECS application targets.

## DNS and Domain Management — Cloudflare

Cloudflare is used to manage DNS independently of the AWS infrastructure.

The custom domain resolves to the ALB endpoint through a Cloudflare DNS record.

Terraform integrates the Cloudflare provider with AWS Certificate Manager to automate DNS validation.

The process involves:

1. ACM generates the DNS validation record details for the requested domain.
2. Terraform creates the corresponding DNS validation records through Cloudflare.
3. ACM checks the records to verify domain control.
4. Once validation succeeds, the certificate can be used by the ALB.

Keeping DNS management separate from AWS compute also provides flexibility if the application backend needs to move to another cloud provider in the future.

## Technology Stack

**Cloud Infrastructure**
- AWS VPC
- Amazon ECS Fargate
- Amazon ECR
- Amazon RDS
- Amazon EFS
- Application Load Balancer
- AWS IAM
- AWS Certificate Manager
- Amazon S3

**Infrastructure as Code**
- Terraform
- Terraform modules
- AWS provider
- Cloudflare provider

**Containerisation**
- Docker
- Multi-stage builds
- Apache
- PHP
- Composer

**Networking and DNS**
- Cloudflare DNS
- HTTPS / TLS
- VPC networking
- Security groups
- Internet Gateway
- NAT Gateway

**Version Control**
- Git
- GitHub

---

*This project is an ongoing practical exercise in designing, deploying and maintaining cloud infrastructure using AWS, Terraform and containerisation.*
