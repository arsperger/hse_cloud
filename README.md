# HSE - Yandex Cloud Terraform Project

This repository contains Terraform configurations for provisioning infrastructure in Yandex Cloud.

## Project Structure

```
ycloud/
├── modules/                 # Reusable Terraform modules
│   └── vm/                  # VM module with network infrastructure
├── environments/            # Environment-specific configurations
│   └── prod/                # Production environment
└── README.md
```

## Usage

### Production Environment

To deploy the production environment:

1. Navigate to the prod environment directory:
   ```
   cd environments/prod
   ```

2. Copy the example vars file and customize it:
   ```
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your cloud_id, folder_id, and ssh_keys
   ```

3. Initialize Terraform:
   ```
   terraform init
   ```

4. Deploy the infrastructure:
   ```
   terraform apply
   ```

5. Access the nginx server at the URL shown in the outputs:
   ```
   terraform output nginx_url
   ```

## Modules

### VM Module

The VM module provisions:
- A virtual machine with the specified parameters
- A VPC network and subnet
- Security group with rules for SSH, ICMP, and HTTP
- Configures cloud-init to install nginx automatically on first boot

## Adding New Environments

To add a new environment (like dev or staging):

1. Copy the prod directory to a new environment directory:
   ```
   cp -r environments/prod environments/dev
   ```

2. Modify the variables in the new environment to match your requirements.

## Outputs

- `nat_ip` will contain the public address you can SSH to.

If you want me to: generate a module, attach a static reserved IP, or add a startup script/cloud-init, say which option and I'll update the config.
