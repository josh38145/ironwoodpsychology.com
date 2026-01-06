# Terraform Infrastructure

This directory contains the Terraform configuration for deploying the Ironwood Psychology website infrastructure on AWS.

## Prerequisites

Before running Terraform, ensure you have the following installed and configured:

### Required Software
- **Terraform** >= 1.12.2 ([Download here](https://www.terraform.io/downloads))
- **AWS CLI** >= 2.0 ([Installation guide](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html))
- **Git** (for version control)

### AWS Account Setup
1. **AWS Account** with appropriate permissions
2. **AWS CLI configured** with your credentials:
   ```bash
   aws configure
   ```
   Or use environment variables:
   ```bash
   export AWS_ACCESS_KEY_ID="your-access-key"
   export AWS_SECRET_ACCESS_KEY="your-secret-key"
   export AWS_DEFAULT_REGION="us-east-2"
   ```

### Required AWS Permissions
Your AWS user/role needs permissions for:
- S3 (bucket creation, policy management)
- CloudFront (distribution creation and management)
- ACM (certificate creation and validation)
- Route53 (DNS management - if using Route53)

## Bootstrap Process

⚠️ **Important**: This infrastructure uses remote state storage in S3, but requires a bootstrap process since the S3 bucket for state storage is created by Terraform itself.

### Step 1: Initial Local Bootstrap

1. **Clone the repository**:
   ```bash
   git clone https://github.com/samueljmello/ironwoodpsychology.com.git
   cd ironwoodpsychology.com/infrastructure/terraform
   ```

2. **Comment out the S3 backend configuration** in `main.tf`:
   ```hcl
   terraform {
     required_providers {
       aws = {
         source  = "hashicorp/aws"
         version = "~> 6.5.0"
       }
     }
     # backend "s3" {}  # Comment this out for initial bootstrap
     required_version = ">= 1.12.2"
   }
   ```

3. **Initialize Terraform with local state**:
   ```bash
   terraform init
   ```

4. **Plan and apply the infrastructure**:
   ```bash
   terraform plan
   terraform apply
   ```

   This will create:
   - `ironwoodpsychology.com` S3 bucket (main site)
   - `www.ironwoodpsychology.com` S3 bucket (redirect)
   - `ironwoodpsychology-storage` S3 bucket (for state storage)
   - CloudFront distribution
   - ACM certificate

### Step 2: Migrate State to S3

1. **Uncomment the S3 backend** in `main.tf`:
   ```hcl
   terraform {
     required_providers {
       aws = {
         source  = "hashicorp/aws"
         version = "~> 6.5.0"
       }
     }
     backend "s3" {}  # Uncomment this
     required_version = ">= 1.12.2"
   }
   ```

2. **Create the backend configuration file** (`backend.hcl`):
   ```bash
   cat > backend.hcl << 'EOF'
   bucket         = "ironwoodpsychology-storage"
   key            = "terraform-state/terraform.tfstate"
   region         = "us-east-2"
   encrypt        = true
   dynamodb_table = "terraform-locks"  # Optional: for state locking
   EOF
   ```

3. **Reinitialize with S3 backend**:
   ```bash
   terraform init -backend-config=backend.hcl
   ```

   When prompted, type `yes` to migrate your existing state to S3.

4. **Verify the migration**:
   ```bash
   terraform plan
   ```
   Should show "No changes" if migration was successful.

5. **Clean up local state** (optional):
   ```bash
   rm terraform.tfstate*
   ```

### Step 3: Create State Locking (Optional but Recommended)

For team environments, add DynamoDB table for state locking:

```bash
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
  --region us-east-2
```

## File Structure

```
infrastructure/terraform/
├── main.tf              # Main Terraform configuration
└── README.md           # This file
```

## Configuration

### Variables

- `aws_region`: AWS region for deployment (default: "us-east-2")

### Custom Variables (Optional)

Create a `terraform.tfvars` file for custom values:
```hcl
aws_region = "us-west-2"  # Change region if needed
```

## Common Operations

### Planning Changes
```bash
terraform plan
```

### Applying Changes
```bash
terraform apply
```

### Viewing Current State
```bash
terraform show
```

### Destroying Infrastructure
```bash
terraform destroy
```
⚠️ **Warning**: This will destroy all resources. Use with caution!

## GitHub Actions Integration

This project includes a GitHub Actions workflow for Terraform operations:

1. **Go to Actions tab** in GitHub
2. **Select "Terraform Infrastructure"**
3. **Choose action**: `plan`, `apply`, or `destroy`
4. **Run workflow**

The workflow uses the same AWS credentials configured in GitHub Secrets.

## Troubleshooting

### Common Issues

1. **"Backend configuration changed"**:
   ```bash
   terraform init -reconfigure
   ```

2. **State file conflicts**:
   ```bash
   terraform force-unlock <lock-id>
   ```

3. **AWS credentials not working**:
   ```bash
   aws sts get-caller-identity  # Verify AWS access
   ```

### State File Location

After bootstrap, your state file will be stored at:
```
s3://ironwoodpsychology-storage/terraform-state/terraform.tfstate
```

## Security Notes

- Never commit `terraform.tfvars` files containing sensitive data
- State files contain sensitive information - ensure S3 bucket is properly secured
- Use IAM roles with least privilege access
- Enable S3 bucket versioning and encryption for state storage

## Support

For issues or questions:
- Check the [Terraform documentation](https://www.terraform.io/docs)
- Review AWS service documentation
- Check GitHub Issues in this repository
