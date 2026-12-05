# Snipe-IT on AWS ECS Fargate

## Project Overview

This project involves deploying [Snipe-IT](https://snipe-it.org/), an open-source IT asset management application, on AWS using Docker, Amazon ECS Fargate and Terraform.

Having worked with IT asset management in IT support, I wanted to understand how an application like Snipe-IT operates behind the scenes, from containerisation and application storage to the cloud infrastructure supporting it.

The infrastructure is designed around modular Terraform configuration, network separation, persistent storage and managed AWS services.

### Project Objectives

- Containerise Snipe-IT using Docker and deploy it through Amazon ECS Fargate.
- Provision AWS infrastructure using reusable Terraform modules.
- Separate public-facing resources from private application and data resources.
- Configure persistent storage using Amazon EFS and Amazon RDS.
- Secure application access using HTTPS and AWS Certificate Manager.
- Use Cloudflare for DNS management and ACM DNS validation.

## Architecture

The infrastructure is deployed across two Availability Zones, using public and private subnets to separate internet-facing resources from application and data services.

### Architecture Diagram

<!-- TODO: Add the final architecture diagram here. -->

The diagram should illustrate:

- Cloudflare DNS pointing to the Application Load Balancer.
- ACM certificate attached to the ALB HTTPS listener.
- An internet-facing ALB deployed in public subnets.
- ECS Fargate tasks deployed in private subnets.
- Amazon RDS deployed across the intended Availability Zones.
- Amazon EFS with mount targets in both private subnets.
- Internet Gateway and NAT Gateway routing.
- Security group boundaries and traffic flow.

The diagram will be updated to reflect the final deployed infrastructure.

## AWS Architecture and Design Decisions

### Amazon VPC and Networking

A custom VPC provides network isolation for the application infrastructure.

The network consists of:
- Two public subnets across separate Availability Zones.
- Two private subnets across separate Availability Zones.
- An Internet Gateway for internet connectivity to public subnets.
- A NAT Gateway to allow resources in private subnets to initiate outbound internet connections.
- Route tables controlling traffic between the subnets and external networks.

The Application Load Balancer is deployed in the public subnets, while ECS tasks and data services are kept within the private network.

### Amazon ECS Fargate

Amazon ECS manages the containerised application, while Fargate provides the underlying compute without requiring EC2 container instances to be provisioned or maintained.

Fargate was chosen to reduce the operational overhead associated with managing container hosts, allowing the focus to remain on the application and its supporting infrastructure.

ECS tasks run in private subnets and receive application traffic through the Application Load Balancer.

### Application Load Balancer

The internet-facing Application Load Balancer provides the entry point for incoming application traffic.

It:
- Receives incoming HTTPS requests.
- Terminates TLS using an ACM-managed certificate.
- Forwards requests to the ECS target group.
- Uses health checks to determine whether registered targets are healthy.

### Amazon RDS

Amazon RDS provides managed relational database storage for Snipe-IT.

Application records and other structured data are stored independently of the container lifecycle, ensuring that replacing an ECS task does not mean losing the application's database.

### Amazon EFS

Amazon EFS provides persistent shared file storage for the application.

EFS mount targets are configured in both private subnets, allowing resources in the respective Availability Zones to access the shared file system.

This means application files can persist independently of individual ECS task lifecycles.

### Availability Zone Design

Selected resources are distributed across two Availability Zones to improve infrastructure resilience.

This does not mean that the entire application stack is duplicated in each Availability Zone. Resources are deployed according to their individual service configurations and availability requirements.

## Application Traffic Flow

1. A user accesses the application through the custom domain.
2. Cloudflare DNS resolves the domain to the Application Load Balancer.
3. The ALB receives the HTTPS request and terminates TLS using the ACM certificate.
4. The ALB forwards the request to a healthy ECS task through its target group.
5. The Snipe-IT application communicates with Amazon RDS and accesses persistent files through Amazon EFS.

## Terraform Infrastructure as Code

Terraform is used to provision and manage the AWS infrastructure.

The configuration follows a modular structure, separating infrastructure components into reusable child modules.

The root configuration orchestrates these modules and passes the required inputs through variables, while module outputs expose resource attributes to other parts of the infrastructure.

This approach helps reduce duplicated configuration and makes the infrastructure easier to maintain.

### Environment Separation

Development and production environments use separate root configurations, allowing each environment to be managed independently.

### Remote State Management

Terraform state is stored remotely in an Amazon S3 backend.

The backend uses S3 lock files to prevent concurrent Terraform operations from modifying the same state simultaneously.

S3 versioning is also used to retain previous state versions, providing a recovery mechanism if the state needs to be restored.

## Docker and Containerisation

Snipe-IT is packaged into a Docker image using a multi-stage Dockerfile.

The build process separates dependency installation and compilation from the final runtime image.

The Dockerfile:
- Installs the required PHP extensions.
- Installs application dependencies using Composer.
- Copies the required compiled extensions into the final image.
- Configures Apache to serve the application's `public` directory.
- Configures the required runtime directory permissions.
- Runs the application using a non-root container user.

A `.dockerignore` file excludes unnecessary files from the Docker build context, while `.gitignore` prevents specified local files from being committed to the repository.

Images are tagged using Git commit SHA values to help identify the version being deployed.

## Amazon ECR and Deployment

Amazon Elastic Container Registry (ECR) stores the built Docker images.

The deployment process involves:
1. Building the Docker image.
2. Tagging the image.
3. Pushing the image to the ECR repository.
4. Referencing the image URI in the ECS task definition.
5. Deploying the task definition through the ECS service.

ECR provides a central location for storing and retrieving the container images used by ECS.

## Cloudflare DNS and AWS Certificate Manager

Cloudflare manages the DNS records for the application's custom domain.

The domain resolves to the Application Load Balancer, keeping DNS management separate from the AWS compute infrastructure.

AWS Certificate Manager provides the TLS certificate used by the ALB.

DNS validation is configured through Terraform:
1. ACM generates the DNS validation record details.
2. Terraform creates the required DNS records through the Cloudflare provider.
3. ACM checks the DNS records to verify domain ownership.
4. Once validated, the certificate can be attached to the ALB HTTPS listener.

## Deployment Evidence

The following screenshots demonstrate the deployed infrastructure and application.

### ECS Service

<!-- TODO: Add screenshot showing the ECS service and running tasks. -->

### Live Application

<!-- TODO: Add screenshot showing Snipe-IT running through the custom domain over HTTPS. -->

### Supporting AWS Infrastructure

<!-- TODO: Add relevant screenshots of the ALB, RDS and EFS configuration. -->

## Reproducing the Setup

The following outlines the process for deploying the infrastructure and application.

### Prerequisites

Before starting, ensure you have:

- An AWS account with the required permissions.
- Terraform installed.
- Docker installed.
- A Cloudflare account and a domain managed through Cloudflare.
- AWS credentials configured locally.
- Cloudflare API credentials with the permissions required to manage DNS records.

### 1. Clone the Repository

```bash
git clone https://github.com/confibrahim/snipe-it-ecs.git
cd snipe-it-ecs
```

### 2. Configure the Environment

Navigate to the relevant environment directory and configure the required Terraform variables.

Ensure that the AWS provider and Cloudflare provider have the necessary credentials available.

Do not commit credentials, secrets or environment-specific sensitive values to the repository.

### 3. Initialise Terraform

From the relevant environment directory, initialise Terraform:

```bash
terraform init
```

### 4. Review the Infrastructure Plan

Review the proposed infrastructure changes before applying them:

```bash
terraform plan
```

### 5. Provision the Infrastructure

Apply the Terraform configuration:

```bash
terraform apply
```

Review the proposed changes and confirm the operation.

### 6. Build and Push the Docker Image

Build the Snipe-IT Docker image, tag it for the ECR repository and push it to Amazon ECR.

The image URI must then be referenced by the ECS task definition.

### 7. Deploy and Verify the Application

Deploy the required ECS task definition and verify that the ECS service has healthy running tasks.

Once the DNS record and ACM certificate are configured, access the application through the custom domain using HTTPS.

**Note:** The exact variable values, credentials and environment-specific configuration must be supplied by whoever reproduces the deployment. Refer to the Terraform configuration for the required inputs.

## Technology Stack

| Area | Technologies |
|---|---|
| Cloud | AWS |
| Containerisation | Docker |
| Container Orchestration | Amazon ECS Fargate |
| Container Registry | Amazon ECR |
| Infrastructure as Code | Terraform |
| Networking | Amazon VPC, Subnets, Internet Gateway, NAT Gateway |
| Load Balancing | Application Load Balancer |
| Database | Amazon RDS |
| Persistent Storage | Amazon EFS |
| DNS | Cloudflare |
| TLS | AWS Certificate Manager |
| State Management | Amazon S3 |

## Project Status

This is an ongoing infrastructure project focused on deploying and managing Snipe-IT on AWS using containerisation and Infrastructure as Code.

The repository documents the architecture, implementation and deployment process as the project develops.
