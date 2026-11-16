
# ☁️ Google Cloud + Terraform + Atlantis

![Animated Project Header](https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=22&pause=1000&color=4285F4&center=true&vCenter=true&width=800&lines=Infrastructure+as+Code+on+Google+Cloud;Terraform+%7C+GCS+Remote+State+%7C+Atlantis;GitHub+Pull+Request+Automation+Lab)

![Google Cloud](https://img.shields.io/badge/Cloud-Google%20Cloud-4285F4?logo=googlecloud&logoColor=white)
![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?logo=terraform&logoColor=white)
![Atlantis](https://img.shields.io/badge/Automation-Atlantis-1F6FEB?logo=github&logoColor=white)
![GitHub](https://img.shields.io/badge/SCM-GitHub-181717?logo=github&logoColor=white)
![Ubuntu](https://img.shields.io/badge/OS-Ubuntu%20%7C%20WSL2-E95420?logo=ubuntu&logoColor=white)

A hands-on DevOps lab for provisioning Google Cloud infrastructure with Terraform and preparing pull-request-based infrastructure automation with Atlantis.

---

## 📌 Project Status

| Workstream | Status |
|---|---|
| GCP project and CLI authentication | ✅ Completed |
| Original Terraform GCS backend | ✅ Configured and verified |
| Demo Cloud Storage bucket | ✅ Deployed |
| Separate Atlantis Terraform state | ✅ Created |
| Atlantis service account and IAM | ✅ Configured for this lab |
| Atlantis VPC, subnet, firewall and VM | ✅ Provisioned |
| Atlantis service on systemd | ✅ Running and endpoint checked |
| ngrok tunnel and GitHub webhook endpoint | ✅ Endpoint reached; HTTP 200 observed |
| Real GitHub PR autoplan and PR comment | 🟡 Testing pending |
| Atlantis apply workflow | ⏳ Not tested; requires review and approval |

> **Important:** A successful webhook ping proves that GitHub can reach the endpoint. It does not prove that a real pull request has triggered a Terraform plan. The PR autoplan test is still pending.

---

## 📚 Table of Contents

- [Project Overview](#-project-overview)
- [Architecture](#-architecture)
- [Technologies](#-technologies)
- [Google Cloud Environment](#-google-cloud-environment)
- [Repository Structure](#-repository-structure)
- [Phase 1: GCP and Terraform](#-phase-1-gcp-and-terraform)
- [Phase 2: Atlantis Infrastructure](#-phase-2-atlantis-infrastructure)
- [Real Pull Request Testing](#-next-validation-real-pull-request-test)
- [Security Checklist](#-security-checklist)
- [Cost and Cleanup](#-cost-and-cleanup-notes)
- [What This Project Demonstrates](#-what-this-project-demonstrates)
- [Useful Documentation](#-useful-documentation)

---

## 🧭 Project Overview

This project demonstrates how to provision Google Cloud infrastructure using Terraform and prepare pull-request-based infrastructure automation using Atlantis.

The project is divided into two independent Terraform environments with separate remote state configurations.

### 1. Original Terraform Project

- Provisions a Google Cloud Storage demo bucket.
- Uses a dedicated GCS remote backend.
- Manages its own Terraform state.

### 2. Atlantis Infrastructure

- Provisions a dedicated VPC.
- Creates a subnet and firewall rule.
- Deploys a Compute Engine VM.
- Installs and runs Atlantis.
- Integrates GitHub webhooks using ngrok.
- Uses a separate GCS backend for Terraform state.

The separation keeps the original Terraform state independent from the Atlantis infrastructure state.

---

## 🏗️ Architecture

### 1. Original Terraform Deployment

```mermaid
flowchart TD
    A[Developer] --> B[VS Code / WSL2]
    B --> C[Terraform CLI]

    C --> D[Google Provider]
    C --> E[GCS Remote Backend]

    E --> F[(terraform.tfstate)]

    D --> G[Google Cloud]
    G --> H[Demo Storage Bucket]
```

### 2. Atlantis Pull Request Workflow

```mermaid
flowchart TD
    A[Developer Changes Terraform Code]
    A --> B[Git Feature Branch]

    B --> C[Push to GitHub]
    C --> D[Open Pull Request]

    D --> E[GitHub Webhook]
    E --> F[ngrok HTTPS Tunnel]

    F --> G[Atlantis Server on GCP VM]

    G --> H[Read atlantis.yaml]
    H --> I[Terraform Init and Plan]

    I --> J[Plan Result on Pull Request]

    J --> K{Reviewer Approval}

    K -->|Approved and explicitly requested| L[Atlantis Apply]
    K -->|Not Approved| M[No Infrastructure Change]
```

> **Safety:** Pull requests should trigger a plan, not an automatic apply. Review the plan before any apply command is requested.

---

## 🧰 Technologies

| Technology | Purpose |
|---|---|
| Google Cloud Platform | Hosts the infrastructure |
| Terraform | Infrastructure as Code |
| Google Cloud CLI | Authentication and GCP management |
| Google Cloud Storage | Terraform remote state |
| Atlantis | Pull request automation |
| Git | Version control |
| GitHub | Repository and pull requests |
| ngrok | HTTPS tunnel for webhooks |
| Ubuntu on WSL2 | Local development environment |
| VS Code | Code editor |

---

## 🌍 Google Cloud Environment

| Setting | Value |
|---|---|
| GCP Project ID | `project-3a0d2ee4-dd28-4423-ad1` |
| Region | `asia-south1` |
| Zone | `asia-south1-a` |
| GitHub Repository | `shivamrajsr07/Terraform-Demo-Work` |
| Repository Visibility | Private |

---

## 🗂️ Repository Structure

```text
terraform-deploy-demo/
│
├── main.tf
├── backend.tf
├── variables.tf
├── outputs.tf
├── .terraform.lock.hcl
├── .gitignore
├── README.md
├── atlantis.yaml
│
└── atlantis/
    ├── backend.tf
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    ├── .terraform.lock.hcl
    │
    └── modules/
        ├── compute/
        │   ├── main.tf
        │   ├── variables.tf
        │   └── outputs.tf
        │
        └── vpc/
            ├── main.tf
            ├── variables.tf
            └── outputs.tf
```

### Directory Explanation

- Root Terraform files manage the original demo bucket.
- `atlantis/` is a separate Terraform root module.
- `modules/compute/` contains Compute Engine VM configuration.
- `modules/vpc/` contains VPC, subnet and firewall configuration.
- `.terraform/`, state files, saved plans and credentials must not be committed.
- Commit `.terraform.lock.hcl` files to keep provider selections consistent.

---

# ☁️ Phase 1: GCP and Terraform

## 1. Configure Google Cloud CLI

Run these commands in your local PowerShell or WSL terminal, depending on where the tools are installed.

```bash
gcloud init

gcloud auth login

gcloud auth application-default login

gcloud config get-value project
```

### Authentication Difference

| Command | Purpose |
|---|---|
| `gcloud auth login` | Authenticates Google Cloud CLI |
| `gcloud auth application-default login` | Configures ADC for applications such as Terraform |

Never share access tokens or credential files.

## 2. Enable Required APIs

Run:

```bash
gcloud services enable \
  compute.googleapis.com \
  iam.googleapis.com \
  storage.googleapis.com \
  serviceusage.googleapis.com
```

## 3. Original Remote State Backend

The original backend bucket is:

```text
terraform-state-shivam-demo-2026-unique
```

The state object is stored at:

```text
gs://terraform-state-shivam-demo-2026-unique/terraform/state/default.tfstate
```

### backend.tf

```hcl
terraform {
  backend "gcs" {
    bucket = "terraform-state-shivam-demo-2026-unique"
    prefix = "terraform/state"
  }
}
```

> The backend bucket must exist before running `terraform init`.

## 4. Google Provider

The root configuration uses the Google provider.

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

## 5. Demo Storage Bucket

The original Terraform configuration creates:

```text
shivam-terraform-demo-unique-2026
```

The bucket configuration includes:

- Uniform bucket-level access.
- Object versioning.

## 6. Terraform Command Workflow

Run Terraform commands from the relevant Terraform root directory.

### Standard Workflow

```bash
terraform fmt
terraform init
terraform validate
terraform plan
```

After reviewing the plan:

```bash
terraform apply
```

### Useful Terraform Commands

| Command | Purpose |
|---|---|
| `terraform fmt` | Formats Terraform files |
| `terraform init` | Initializes providers and backend |
| `terraform validate` | Checks configuration |
| `terraform plan` | Previews infrastructure changes |
| `terraform apply` | Applies reviewed changes |
| `terraform output` | Displays outputs |
| `terraform state list` | Lists tracked resources |

### Working with the Atlantis Root

```bash
cd atlantis

terraform fmt

terraform init

terraform validate

terraform plan
```

Remember that the repository root and `atlantis/` are separate Terraform environments.

---

# 🤖 Phase 2: Atlantis Infrastructure

## 1. Dedicated Atlantis State Bucket

Atlantis uses a separate backend bucket:

```text
atlantis-terraform-state-796196176957
```

The backend configuration is located in:

`atlantis/backend.tf`

```hcl
terraform {
  backend "gcs" {
    bucket = "atlantis-terraform-state-796196176957"
    prefix = "terraform/state"
  }
}
```

> Do not reuse or delete the original backend bucket. Each Terraform root module must continue using its own intended state.

## 2. Atlantis Service Account

A dedicated service account was created:

```text
atlantis-sa@project-3a0d2ee4-dd28-4423-ad1.iam.gserviceaccount.com
```

### IAM Roles

For this learning environment, it was granted:

```text
roles/compute.instanceAdmin.v1
roles/compute.networkAdmin
roles/storage.objectAdmin
```

The Storage Object Admin role is scoped to the dedicated Atlantis state bucket.

### Authentication

- The service account is attached to the Atlantis VM.
- The VM uses its attached identity through Google's metadata server and ADC.
- No service-account JSON key was created for the VM.

> These are lab permissions. For production, review and reduce permissions to the minimum required.

## 3. Network and VM Configuration

| Resource | Configuration |
|---|---|
| VPC | `atlantis-vpc` |
| Subnet | `atlantis-subnet` |
| Subnet CIDR | `10.0.1.0/24` |
| Region | `asia-south1` |
| IAP SSH Firewall | `atlantis-allow-iap-ssh` |
| IAP Source Range | `35.235.240.0/20` |
| VM | `atlantis-demo-vm` |
| Machine Type | `e2-medium` |
| Operating System | Debian 12 |
| Zone | `asia-south1-a` |
| Boot Disk | 20 GB pd-balanced |
| Internal IP at Setup | `10.0.1.2` |

The VM was provisioned with the Atlantis service account attached.

## 4. Connect to the VM Using IAP

Run from your local WSL terminal:

```bash
gcloud compute ssh atlantis-demo-vm \
  --zone=asia-south1-a \
  --project=project-3a0d2ee4-dd28-4423-ad1 \
  --tunnel-through-iap
```

IAP allows SSH access through Google's Identity-Aware Proxy.

The firewall rule permits TCP port 22 from the IAP forwarding range.

## 5. Atlantis Service

Atlantis version `0.49.0` was installed on the VM and configured as a systemd service.

### Check Atlantis Status

```bash
sudo systemctl status atlantis --no-pager
```

### Check Atlantis Logs

```bash
sudo journalctl -u atlantis -n 50 --no-pager
```

### Restart Atlantis

```bash
sudo systemctl restart atlantis
```

### Stop Atlantis

```bash
sudo systemctl stop atlantis
```

The service runs as a dedicated Linux user named `atlantis`.

Its environment file contains GitHub credentials and the webhook secret.

> Keep those values private and out of Git.

## 6. GitHub Webhook and ngrok

For this lab, ngrok exposes the Atlantis listener on port `4141` through an HTTPS URL.

### Start ngrok on the VM

```bash
ngrok http 4141
```

The GitHub webhook payload URL must use the currently active ngrok hostname and end in:

```text
/events
```

Example:

```text
https://YOUR-CURRENT-NGROK-HOST/events
```

The free ngrok hostname can change when the tunnel restarts.

Update the GitHub webhook URL whenever that happens.

### ngrok Inspection Dashboard

```text
http://127.0.0.1:4040
```

The dashboard can help inspect incoming webhook requests.

## 7. Atlantis Project Configuration

The repository-level `atlantis.yaml` is configured to use the `atlantis/` Terraform root.

### atlantis.yaml

```yaml
version: 3

projects:
  - name: gcp-infrastructure
    dir: atlantis
    workspace: default
    autoplan:
      enabled: true
      when_modified:
        - "*.tf"
        - "*.tf.json"
        - "modules/**/*.tf"
        - "modules/**/*.tf.json"
        - ".terraform.lock.hcl"
        - "../atlantis.yaml"
```

These patterns are relative to `atlantis/`. Changes to its root configuration, shared modules, provider lock file, or root Atlantis project configuration trigger the `gcp-infrastructure` project in the `default` workspace. Documentation-only changes do not trigger a plan.

## Pull Request Automation

The repository has two independent Terraform roots: `./` manages the demo bucket and its state, while `atlantis/` manages the Atlantis VM and network with a different GCS state bucket. Shared VPC and compute code is kept once in `atlantis/modules/`; the Atlantis root calls it with local sources such as `./modules/vpc`. Module outputs are passed into the compute module as inputs, and root variables supply project, region, zone, and naming settings. Root outputs expose selected resource values.

When a pull request is opened, updated with new commits, or reopened, `.github/workflows/terraform-checks.yml` runs if Terraform configuration, a Terraform lock file, the Atlantis project config, or the workflow itself changed. It checks formatting, initializes each root with its backend disabled, and validates each root. Provider plugins must be downloadable from the Terraform Registry; this static check does not authenticate to GCP or access either remote state. The job has read-only repository permission and never runs a plan or apply.

Separately, GitHub sends pull request events to the Atlantis webhook endpoint configured by the repository maintainer. Atlantis reads `atlantis.yaml` and automatically plans `gcp-infrastructure` when matching files change. Atlantis is authoritative for remote-state plans. Plans are reviewed in the PR; apply remains a deliberate operator action gated by the existing approval requirements. A GitHub Actions success does not replace the Atlantis plan or its review.

### Developer workflow

1. Start from the latest default branch and create a feature branch:

   ```bash
   git switch main
   git pull --ff-only
   git switch -c feature/describe-your-change
   ```

2. Edit Terraform under the appropriate root. Shared Atlantis infrastructure belongs in `atlantis/modules/` and should be wired through the root module block in `atlantis/main.tf`.
3. Format and commit the change, then push the branch:

   ```bash
   terraform fmt -recursive
   git add README.md main.tf variables.tf outputs.tf backend.tf .terraform.lock.hcl atlantis atlantis.yaml .github/workflows/terraform-checks.yml
   git commit -m "Describe the infrastructure change"
   git push -u origin feature/describe-your-change
   ```

4. Open a pull request. GitHub Actions validates relevant Terraform changes; Atlantis should post an automatic plan for changes affecting its configured project.
5. Review the validation result and Atlantis plan. Resolve failures and request the required reviewer approval.
6. After the PR is approved, mergeable, and undiverged, an authorized operator can request Atlantis Apply according to repository policy. Never use GitHub Actions to apply infrastructure.

### Troubleshooting

- **An Atlantis plan is locked by another PR:** Inspect Atlantis output to identify the owning PR. Open that PR and decide whether its plan is still needed. Only when it is stale, use the supported Atlantis unlock command on the owning PR (for example, comment `atlantis unlock` there), confirm the lock is released, then request a fresh plan on the waiting PR. Do not unlock another active PR's plan without authorization.
- **Apply says approval is missing:** Keep the approval policy in place. Ask an authorized reviewer to approve the PR, then ensure it is mergeable and undiverged before the authorized operator retries Apply.
- **No Atlantis plan appears:** Check GitHub's webhook delivery for the PR event and response status, verify the configured HTTPS URL ends in `/events`, and check the Atlantis service logs. For a temporary ngrok endpoint, confirm GitHub has the current hostname. Webhook delivery, endpoint reachability, and Atlantis server settings must be fixed in GitHub or on the server; a repository commit cannot repair them.
- **GitHub reports an API or token permission error:** Have the repository maintainer check Atlantis' GitHub credentials and required repository access on the server. Do not put tokens in Terraform, workflow files, or logs.
- **Terraform init fails:** The GitHub check disables the backend, so it does not need GCP credentials or the GCS buckets. It still needs network access to download the Google provider. A local backend-enabled init separately requires access to that root's existing backend bucket and appropriate GCP identity.
- **A local module source cannot be found:** Run Terraform from its root (`atlantis/` for the Atlantis project), confirm the source is relative to that root, and check that the module directory is committed. The configured shared sources are `./modules/vpc` and `./modules/compute`.
- **GitHub Actions formatting or validation fails:** Open the failed job and read the named command and directory. Run `terraform fmt -check -recursive`, then run `terraform init -backend=false` and `terraform validate` in the failing root. Correct the configuration and push another commit.

The repository configuration does not change GitHub branch protection, webhook secrets or delivery, Atlantis server allowlists/credentials/approval policy, or GCP IAM. Maintainers must verify those external settings independently.

---

## 🧪 Next Validation: Real Pull Request Test

The next step is to prove the complete GitHub-to-Atlantis workflow with a harmless Terraform output change.

### Add a Test Output

Add this code to:

`atlantis/outputs.tf`

```hcl
output "atlantis_vm_zone_test" {
  description = "Test output used to verify Atlantis automatic planning"
  value       = var.zone
}
```

### Testing Steps

1. Create a feature branch from the latest `main`.
2. Add the output to `atlantis/outputs.tf`.
3. Run `terraform fmt` and `terraform validate` from `atlantis/`.
4. Commit and push the feature branch.
5. Open a pull request against `main`.
6. Check the GitHub webhook delivery.
7. Check Atlantis logs.
8. Check the pull-request conversation for an Atlantis comment.
9. Confirm that the plan is posted and review it.

### Expected Result

```text
Developer
    |
    v
Feature Branch
    |
    v
GitHub Pull Request
    |
    v
GitHub Webhook
    |
    v
Atlantis Server
    |
    v
Terraform Plan
    |
    v
Plan Comment on GitHub PR
```

> Do not run `atlantis apply` for this initial test.

The current project status remains PR autoplan testing pending until a real PR produces a plan result.

The apply workflow remains untested until deliberately tested after review and approval.

---

## 🔐 Security Checklist

- [ ] Keep GitHub tokens and webhook secrets out of the repository.
- [ ] Never commit ADC credentials or service-account private keys.
- [ ] Never commit Terraform state files or saved plan files.
- [ ] Keep `.terraform.lock.hcl` committed.
- [ ] Use a repository allowlist for Atlantis.
- [ ] Review IAM permissions and prefer least privilege.
- [ ] Review every Terraform plan before applying changes.
- [ ] Do not expose the Atlantis endpoint publicly without appropriate security controls.

---

## 💰 Cost and Cleanup Notes

The Atlantis lab can incur charges from:

- Compute Engine VM runtime.
- Persistent disk storage.
- External IPv4 address usage.
- Cloud Storage capacity and operations.
- Network traffic and related services.

### Stop the Atlantis VM

When it is not needed:

```bash
gcloud compute instances stop atlantis-demo-vm \
  --zone=asia-south1-a \
  --project=project-3a0d2ee4-dd28-4423-ad1
```

### Start the Atlantis VM

```bash
gcloud compute instances start atlantis-demo-vm \
  --zone=asia-south1-a \
  --project=project-3a0d2ee4-dd28-4423-ad1
```

Stopping a VM does not delete its persistent disk or GCS state bucket. Those resources can still incur charges.

After restarting, check:

1. VM status.
2. Atlantis systemd service.
3. ngrok tunnel.
4. Current GitHub webhook URL.

> **Important:** Never delete a Terraform state bucket as a quick cost-saving step. First understand which infrastructure state it manages and plan a safe migration or teardown.

---

## 🎯 What This Project Demonstrates

- Google Cloud CLI setup and ADC authentication.
- Terraform providers, resources, variables and outputs.
- GCS remote state and separate Terraform state environments.
- IAM roles and service-account-based authentication.
- VPC, subnet, firewall and Compute Engine concepts.
- Atlantis server installation and systemd management.
- GitHub webhook integration and pull-request automation design.
- Terraform plan review and controlled apply practices.
- Cloud resource cost and security awareness.

---

## 📚 Useful Documentation

| Technology | Documentation |
|---|---|
| Google Cloud | https://cloud.google.com/docs |
| Terraform | https://developer.hashicorp.com/terraform/docs |
| Google Provider | https://registry.terraform.io/providers/hashicorp/google/latest/docs |
| Atlantis | https://www.runatlantis.io/docs/ |
| GitHub Webhooks | https://docs.github.com/en/webhooks |

---

## ☁️ Project Created With

**Google Cloud · Terraform · Atlantis · GitHub**

A practical hands-on DevOps and Infrastructure as Code learning project.
