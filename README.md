# HSE Cloud Computing - Terraform Infrastructure

Infrastructure as Code project for deploying a complete web service on Yandex Cloud.

## Architecture

This project deploys:
- **FastAPI Web Application** - Python web service with database and storage integration
- **PostgreSQL Database** - Managed PostgreSQL 15 cluster
- **Object Storage (S3)** - Yandex Object Storage bucket
- **Service Account** - IAM service account with storage access
- **Network Infrastructure** - VPC subnet with security groups

## Project Structure

```
.
├── app/                      # FastAPI application
│   ├── main.py              # Application code
│   └── requirements.txt     # Python dependencies
├── modules/                  # Terraform modules
│   ├── network/             # Network configuration
│   ├── vm/                  # Virtual machine module
│   ├── service_account/     # IAM service account
│   ├── storage/             # S3 bucket
│   └── postgresql/          # PostgreSQL cluster
├── environments/
│   └── prod/                # Production environment
│       ├── main.tf          # Main configuration
│       ├── variables.tf     # Variable definitions
│       ├── outputs.tf       # Output values
│       ├── terraform.tfvars.example  # Example variables
│       └── terraform.tfvars # Actual values (gitignored)
└── README.md                # This file
```

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.2.0
- [Yandex Cloud CLI](https://cloud.yandex.ru/docs/cli/quickstart)
- Yandex Cloud account with configured:
  - Cloud ID
  - Folder ID
  - IAM token or service account key

## Quick Start

### 1. Configure Yandex Cloud

```bash
# Install and initialize YC CLI
curl -sSL https://storage.yandexcloud.net/yandexcloud-yc/install.sh | bash
yc init

# Get your Cloud and Folder IDs
yc config list

# Create IAM token (valid for 12 hours)
export YC_TOKEN=$(yc iam create-token)
```

### 2. Prepare Terraform Variables

```bash
cd environments/prod
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your actual values
```

Required variables:
- `cloud_id` - Your Yandex Cloud ID
- `folder_id` - Your folder ID
- `zone` - Availability zone (default: ru-central1-a)
- `db_user_password` - Secure password for PostgreSQL
- `ssh_keys` - Your SSH public key for VM access

### 3. Deploy Infrastructure

```bash
cd environments/prod

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply configuration
terraform apply
```

### 4. Access the Application

After deployment (wait 2-3 minutes for cloud-init to complete):

```bash
# Get the public IP
terraform output vm_public_ip

# Test the application
curl http://<PUBLIC_IP>
curl http://<PUBLIC_IP>/health
curl http://<PUBLIC_IP>/db/test
curl http://<PUBLIC_IP>/storage/test
```

## API Endpoints

- `GET /` - Welcome message
- `GET /health` - Health check
- `GET /db/test` - Test database connection
- `GET /storage/test` - Test S3 bucket access
- `POST /storage/upload-test` - Upload test file to S3

## Application Configuration

The FastAPI application is configured via environment variables (set by Terraform):

- `DB_HOST` - PostgreSQL host
- `DB_PORT` - PostgreSQL port (default: 6432)
- `DB_NAME` - Database name
- `DB_USER` - Database user
- `DB_PASSWORD` - Database password
- `S3_ENDPOINT` - S3 endpoint URL
- `S3_ACCESS_KEY` - S3 access key
- `S3_SECRET_KEY` - S3 secret key
- `S3_BUCKET` - S3 bucket name

## Resources Created

- 1x Compute Instance (2 vCPU, 2 GB RAM)
- 1x PostgreSQL Cluster (s2.micro, 10 GB)
- 1x Object Storage Bucket
- 1x Service Account with storage.admin role
- 1x VPC Subnet
- 1x Security Group

## Adding New Environments

To add a new environment (like dev or staging):

1. Copy the prod directory to a new environment directory:
   ```
   cp -r environments/prod environments/dev
   ```

2. Modify the variables in the new environment to match your requirements.
