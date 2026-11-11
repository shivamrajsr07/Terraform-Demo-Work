# Google Cloud + Terraform Infrastructure Project

**Author:** Shivam Raj  
**Cloud Provider:** Google Cloud Platform (GCP)  
**Infrastructure as Code:** Terraform  
**Language:** HashiCorp Configuration Language (HCL)  
**Development Environment:** Windows, PowerShell and VS Code  
**Project Status:** Phase 1 Completed

---

## 1. Project Overview

This project demonstrates how to provision and manage Google Cloud infrastructure using Terraform.

The main objectives are:

- Understand Google Cloud Platform fundamentals.
- Configure Google Cloud CLI.
- Authenticate Terraform with Google Cloud.
- Understand IAM and service accounts.
- Create Google Cloud Storage buckets.
- Configure Terraform remote state using GCS.
- Organize Terraform code into separate configuration files.
- Deploy infrastructure using Terraform.
- Verify deployed resources through Google Cloud Console.
- Understand infrastructure management and billing precautions.

## 2. Technologies Used

| Technology | Purpose |
|---|---|
| Google Cloud Platform | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| Google Cloud CLI | Manage GCP using commands |
| Cloud Storage | Object storage and remote Terraform state |
| VS Code | Code editor |
| PowerShell | Execute commands |
| Git | Version control |

## 3. Google Cloud Project Configuration

The following GCP project was configured:

| Configuration | Value |
|---|---|
| Project ID | `project-3a0d2ee4-dd28-4423-ad1` |
| Google account | `shivammtikett@gmail.com` |
| Default region | `asia-south1` |
| Region location | Mumbai, India |

### Step 1: Initialize Google Cloud CLI

Open PowerShell and execute:

```powershell
gcloud init
```

This command:

1. Starts Google Cloud CLI initialization.
2. Authenticates the Google account.
3. Allows project selection.
4. Configures the default project.
5. Saves CLI configuration.

Verify the selected project:

```powershell
gcloud config get-value project
```

Expected output:

```text
project-3a0d2ee4-dd28-4423-ad1
```

### Step 2: Authenticate Google Cloud CLI

```powershell
gcloud auth login
```

This authenticates the Google Cloud CLI.

### Step 3: Configure Application Default Credentials

Terraform uses Application Default Credentials (ADC) to authenticate with Google Cloud.

Execute:

```powershell
gcloud auth application-default login
```

A browser window opens.

1. Select the Google account.
2. Grant the requested permissions.
3. Wait for successful authentication.

Verify ADC:

```powershell
gcloud auth application-default print-access-token
```

If an access token is returned, ADC is available. Never share or commit this token.

Check the local ADC file:

```powershell
Test-Path "$env:APPDATA\gcloud\application_default_credentials.json"
```

Expected result:

```text
True
```

**Important distinction:**

- `gcloud auth login` authenticates the Google Cloud CLI.
- `gcloud auth application-default login` configures credentials for applications such as Terraform.

### Step 4: Enable Google Cloud APIs

APIs allow Terraform to communicate with Google Cloud services.

Command:

```powershell
gcloud services enable compute.googleapis.com iam.googleapis.com storage.googleapis.com serviceusage.googleapis.com
```

APIs included:

| API | Purpose |
|---|---|
| Compute Engine API | Virtual machines |
| IAM API | Identity and access management |
| Cloud Storage API | Storage buckets |
| Service Usage API | Manage service activation |

API activation requires suitable project permissions.

## 4. IAM and Service Accounts

IAM stands for Identity and Access Management.

It controls:

- Who can access cloud resources.
- What resources they can access.
- Which operations they can perform.

Important concepts:

**Principal:** A user account or service account.

**Role:** A collection of permissions.

**Permission:** An individual operation that can be performed.

A service account is an identity used by applications and automated workloads.

For example, Jenkins can use a service account to deploy infrastructure without using a developer's personal login.

**Note:** Our local Terraform setup currently uses ADC with the Google user identity. Roles assigned to a service account do not automatically apply to the user identity.

## 5. Install and Verify Terraform

Verify Terraform installation:

```powershell
terraform version
```

Verify Google Cloud CLI:

```powershell
gcloud version
```

## 6. Create the Terraform Project

Create the project directory:

```powershell
mkdir terraform-deploy-demo
```

Navigate into it:

```powershell
cd terraform-deploy-demo
```

Open VS Code:

```powershell
code .
```

Create the following files:

```powershell
New-Item main.tf -ItemType File
New-Item backend.tf -ItemType File
New-Item variables.tf -ItemType File
New-Item outputs.tf -ItemType File
New-Item .gitignore -ItemType File
```

The project structure:

```text
terraform-deploy-demo/
│
├── main.tf
├── backend.tf
├── variables.tf
├── outputs.tf
├── .gitignore
└── .terraform.lock.hcl
```

`.terraform.lock.hcl` is generated by Terraform during initialization.

It records the selected provider versions and checksums.

Commit this lock file to Git.

## 7. Terraform Backend Configuration

### What is a Terraform backend?

A backend determines where Terraform stores its state.

Terraform's default local backend stores state in a local file called:

```text
terraform.tfstate
```

For this project, we configured a remote backend using Google Cloud Storage.

Benefits:

- Centralized state storage.
- Shared infrastructure state.
- Reduced dependence on one local machine.
- Object versioning for recovery.
- State locking support.

### Step 1: Create the GCS backend bucket

Our backend bucket:

```text
terraform-state-shivam-demo-2026-unique
```

Create it:

```powershell
gcloud storage buckets create gs://terraform-state-shivam-demo-2026-unique --location=asia-south1 --uniform-bucket-level-access
```

Enable versioning:

```powershell
gcloud storage buckets update gs://terraform-state-shivam-demo-2026-unique --versioning
```

Verify:

```powershell
gcloud storage buckets describe gs://terraform-state-shivam-demo-2026-unique
```

### Step 2: Configure backend.tf

The backend configuration is stored separately in `backend.tf`.

```hcl
terraform {
  backend "gcs" {
    bucket = "terraform-state-shivam-demo-2026-unique"
    prefix = "terraform/state"
  }
}
```

Explanation:

| Configuration | Meaning |
|---|---|
| `backend "gcs"` | Use Google Cloud Storage |
| `bucket` | Existing GCS bucket |
| `prefix` | State object path |

The bucket must exist before Terraform initializes the remote backend.

### Step 3: Understand the state file location

The remote state object is stored at:

```text
gs://terraform-state-shivam-demo-2026-unique/terraform/state/default.tfstate
```

Verify:

```powershell
gcloud storage ls gs://terraform-state-shivam-demo-2026-unique/terraform/state/
```

Expected object:

```text
default.tfstate
```

The state file tracks the infrastructure managed by Terraform.

Never manually edit or delete this object.

## 8. Configure the Google Provider

The Google provider allows Terraform to communicate with Google Cloud APIs.

Our provider configuration is in `main.tf`.

```hcl
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
```

Explanation:

- `required_providers`: Specifies the required provider.
- `source`: Provider maintained by HashiCorp.
- `version`: Provider version constraint.
- `provider "google"`: Configures Google Cloud.
- `project`: Target GCP project.
- `region`: Default deployment region.

The `~> 7.0` constraint allows compatible Google provider 7.x versions.

## 9. Configure variables.tf

Variables make Terraform configurations reusable and easier to maintain.

Our `variables.tf`:

```hcl
variable "project_id" {
  description = "Google Cloud project ID"
  type        = string
  default     = "project-3a0d2ee4-dd28-4423-ad1"
}

variable "region" {
  description = "Google Cloud deployment region"
  type        = string
  default     = "asia-south1"
}

variable "bucket_name" {
  description = "Name of the demo storage bucket"
  type        = string
  default     = "shivam-terraform-demo-unique-2026"
}

variable "bucket_location" {
  description = "Location of the demo storage bucket"
  type        = string
  default     = "ASIA-SOUTH1"
}
```

Benefits:

- Avoid repeated hardcoded values.
- Make configuration reusable.
- Simplify environment-specific configuration.
- Improve maintainability.

Example:

```hcl
project = var.project_id
region  = var.region
```

Terraform reads the values from `variables.tf`.

**Important:** Terraform backend configuration cannot directly reference ordinary input variables. Therefore, the backend bucket and prefix remain literal values in `backend.tf`.

## 10. Create a Google Cloud Storage Bucket

We created a demo storage bucket using Terraform.

Add this resource to `main.tf`:

```hcl
resource "google_storage_bucket" "demo" {
  name          = var.bucket_name
  location      = var.bucket_location
  force_destroy = false

  uniform_bucket_level_access = true

  versioning {
    enabled = true
  }
}
```

### Explanation

| Configuration | Purpose |
|---|---|
| `google_storage_bucket` | GCS resource type |
| `demo` | Terraform resource identifier |
| `name` | Actual bucket name |
| `location` | Bucket location |
| `force_destroy` | Prevent automatic deletion of non-empty bucket |
| `uniform_bucket_level_access` | Consistent bucket-level access |
| `versioning` | Retain previous object versions |

Bucket names must be globally unique.

The demo bucket is different from the backend bucket.

## 11. Configure outputs.tf

Outputs display useful information after Terraform deployment.

Our `outputs.tf`:

```hcl
output "bucket_name" {
  value = google_storage_bucket.demo.name
}

output "bucket_url" {
  value = google_storage_bucket.demo.url
}
```

These outputs provide:

- The deployed bucket name.
- The Cloud Storage URI.

## 12. Configure .gitignore

We don't want to commit generated Terraform data, credentials or local configuration files.

Recommended `.gitignore`:

```gitignore
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
*.tfplan
*.tfplan.*
crash.log
crash.*.log
override.tf
override.tf.json
*_override.tf
*_override.tf.json
.terraformrc
terraform.rc
```

Never commit:

- Service account private keys.
- ADC credentials.
- Terraform state files.
- Access tokens.
- Sensitive variable files.

Do not ignore `.terraform.lock.hcl`; it should be committed.

## 13. Terraform Workflow

We executed the following Terraform commands.

### Step 1: Format configuration

```powershell
terraform fmt
```

Formats Terraform files.

### Step 2: Initialize Terraform

```powershell
terraform init
```

Initializes:

- Terraform working directory.
- Google provider.
- Remote GCS backend.

Successful output:

```text
Successfully configured the backend "gcs"!
Terraform has been successfully initialized!
```

### Step 3: Validate configuration

```powershell
terraform validate
```

Successful output:

```text
Success! The configuration is valid.
```

### Step 4: Generate execution plan

```powershell
terraform plan
```

Terraform compares the configuration and state to determine the proposed infrastructure changes.

Our successful plan showed:

```text
Plan: 1 to add, 0 to change, 0 to destroy.
```

Meaning:

- One resource would be created.
- No existing resources would be modified.
- No resources would be destroyed.

### Step 5: Apply infrastructure

```powershell
terraform apply
```

After reviewing the plan, we confirmed the operation.

Terraform created the demo storage bucket.

### Step 6: Display outputs

```powershell
terraform output
```

Verified outputs:

```text
bucket_name = "shivam-terraform-demo-unique-2026"
bucket_url  = "gs://shivam-terraform-demo-unique-2026"
```

### Step 7: Verify remote state

```powershell
gcloud storage ls gs://terraform-state-shivam-demo-2026-unique/terraform/state/
```

Verified:

```text
gs://terraform-state-shivam-demo-2026-unique/terraform/state/default.tfstate
```

This confirms that the Terraform state object exists in GCS.

## 14. Final Project Architecture

```text
                  DEVELOPER
                      |
                      v
                    VS CODE
                      |
                      v
                   TERRAFORM
                      |
              +-------+-------+
              |               |
              v               v
          backend.tf        main.tf
              |               |
              v               v
        GCS BACKEND       GOOGLE CLOUD
              |               |
              v               v
       default.tfstate   DEMO BUCKET
```

### Current Google Cloud resources

| Resource | Name | Status |
|---|---|---|
| GCS backend bucket | terraform-state-shivam-demo-2026-unique | Created |
| Terraform state object | terraform/state/default.tfstate | Verified |
| Demo storage bucket | shivam-terraform-demo-unique-2026 | Deployed |
| Compute Engine VM | None | Not created |
| Custom VPC | None | Not created |
| GKE cluster | None | Not created |

## 15. Verify Resources Through Google Cloud Console

We can also inspect resources directly through the GCP web interface.

### Cloud Storage

Open:

https://console.cloud.google.com/storage/browser

Find the backend bucket:

```text
terraform-state-shivam-demo-2026-unique
```

Navigate to:

```text
terraform/
    state/
        default.tfstate
```

You can inspect the state object details.

Also verify the demo bucket:

```text
shivam-terraform-demo-unique-2026
```

### Compute Engine

Open:

https://console.cloud.google.com/compute/instances

Check the VM instances list.

Our previous verification showed:

```text
Listed 0 items.
```

No Compute Engine instances were found.

## 16. Billing and Cost Management

Cloud resources can incur charges even when we are not actively working.

Current setup:

- No Compute Engine VMs were found.
- Two Cloud Storage buckets exist.
- The backend bucket contains Terraform state.
- Storage usage and object versioning can generate charges.
- Enabling APIs alone does not mean every service is generating charges.

Billing dashboard:

https://console.cloud.google.com/billing

Cost recommendations:

1. Avoid creating unnecessary VMs.
2. Stop or delete unused compute resources.
3. Avoid creating GKE clusters without checking pricing.
4. Keep track of Cloud Storage usage.
5. Review billing reports regularly.
6. Configure budget alerts.

**Important:** Closing VS Code or PowerShell does not stop cloud resources.

Do not delete the remote backend bucket while you still need the Terraform project state.

## 17. Useful Commands Reference

| Command | Purpose |
|---|---|
| `gcloud init` | Initialize Google Cloud CLI |
| `gcloud auth login` | Authenticate CLI |
| `gcloud auth application-default login` | Configure ADC |
| `gcloud config get-value project` | Check current project |
| `gcloud auth list` | List CLI accounts |
| `gcloud services list --enabled` | List enabled APIs |
| `gcloud compute instances list` | List VMs |
| `gcloud storage buckets list` | List buckets |
| `gcloud storage ls gs://BUCKET_NAME/PATH/` | List bucket objects |
| `terraform fmt` | Format configuration |
| `terraform init` | Initialize Terraform |
| `terraform validate` | Validate configuration |
| `terraform plan` | Preview infrastructure changes |
| `terraform apply` | Apply infrastructure changes |
| `terraform output` | Display outputs |
| `terraform state list` | List resources tracked in state |
| `terraform destroy` | Destroy Terraform-managed resources |

## 18. Future Learning Roadmap

The following components are planned but have not yet been deployed.

| Phase | Topic | Status |
|---|---|---|
| 1 | GCP setup and authentication | Completed |
| 2 | Terraform and GCS remote backend | Completed |
| 3 | GCS bucket using Terraform | Completed |
| 4 | Variables and outputs | Configured |
| 5 | VPC and subnets | Pending |
| 6 | Compute Engine VM | Pending |
| 7 | Docker | Pending |
| 8 | Kubernetes fundamentals | Pending |
| 9 | GKE cluster | Pending |
| 10 | CI/CD pipelines | Pending |
| 11 | Monitoring and logging | Pending |
| 12 | End-to-end DevOps project | Pending |

---

## 19. Final Learning Outcome

Through this project, I have learned how to:

- Configure Google Cloud CLI.
- Authenticate Terraform using ADC.
- Understand Google Cloud IAM fundamentals.
- Enable Google Cloud APIs.
- Create Cloud Storage buckets.
- Configure Terraform remote state using GCS.
- Separate Terraform configurations into multiple files.
- Use variables and outputs.
- Initialize, validate, plan and apply Terraform configurations.
- Verify infrastructure through Google Cloud Console.
- Inspect remote Terraform state.
- Understand cloud resource billing considerations.

**Next objective:** Build a complete GCP infrastructure environment using Terraform, including VPC, subnets, Compute Engine VMs, Docker and GKE.

---

**Project maintained by Shivam Raj**  
Learning Infrastructure as Code and Cloud DevOps with Google Cloud and Terraform.
