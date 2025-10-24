# n8n AWS Deployment Guide

This guide will help you deploy n8n on AWS with minimal cost (free tier eligible).

## Architecture

- **Compute**: EC2 t3.micro (free tier eligible)
- **Storage**: 30GB EBS volume (free tier eligible)
- **Network**: VPC, Public Subnet, Internet Gateway, Elastic IP
- **Database**: SQLite (embedded, no extra cost)
- **Cost**: FREE for 12 months (AWS free tier), then ~$10-12/month

## Prerequisites

1. **AWS Account** with free tier available
2. **Terraform** installed (v1.0+)
3. **AWS CLI** configured with credentials
4. **SSH Key Pair** for EC2 access

## Step 1: AWS Setup

### Create IAM User (if you don't have one)

1. Go to AWS Console → IAM → Users → Create User
2. Name it `n8n-deployer`
3. Attach these policies:
   - `AmazonEC2FullAccess`
   - `AmazonVPCFullAccess`
4. Create access key → Download credentials

### Configure AWS CLI

```bash
aws configure
# Enter your Access Key ID
# Enter your Secret Access Key
# Default region: us-east-1
# Default output format: json
```

## Step 2: Generate Required Keys

### SSH Key Pair

```bash
# Generate SSH key
ssh-keygen -t ed25519 -f ~/.ssh/n8n-key -C "n8n-ec2"

# Display public key (you'll need this)
cat ~/.ssh/n8n-key.pub
```

### n8n Encryption Key

```bash
# Generate encryption key
openssl rand -hex 32
```

## Step 3: Configure Terraform Variables

```bash
cd terraform

# Copy example file
cp terraform.tfvars.example terraform.tfvars

# Edit with your values
nano terraform.tfvars
```

Update `terraform.tfvars` with:
- Your SSH public key (from `cat ~/.ssh/n8n-key.pub`)
- Your n8n encryption key (from `openssl rand -hex 32`)
- AWS region (default: us-east-1)

## Step 4: Deploy Infrastructure

```bash
cd terraform

# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Deploy (will take 3-5 minutes)
terraform apply
```

Type `yes` when prompted.

## Step 5: Access n8n

After deployment completes, Terraform will output:

```
n8n_url = "http://XXX.XXX.XXX.XXX:5678"
ssh_command = "ssh -i ~/.ssh/n8n-key ec2-user@XXX.XXX.XXX.XXX"
```

1. Wait 2-3 minutes for n8n to fully start
2. Open the `n8n_url` in your browser
3. Create your admin account

**Note**: The deployment uses HTTP (not HTTPS) to minimize costs. Secure cookies are disabled (`N8N_SECURE_COOKIE=false`) to allow access via HTTP. For production use with sensitive data, consider setting up a domain with SSL/TLS.

## Management Commands

### Check n8n Status

```bash
ssh -i ~/.ssh/n8n-key ec2-user@YOUR_IP
docker ps
docker logs n8n-n8n-1
```

### Restart n8n

```bash
ssh -i ~/.ssh/n8n-key ec2-user@YOUR_IP
cd /opt/n8n
sudo docker-compose restart
```

### View Logs

```bash
ssh -i ~/.ssh/n8n-key ec2-user@YOUR_IP
cd /opt/n8n
sudo docker-compose logs -f
```

### Backup Data

```bash
# From your local machine
scp -i ~/.ssh/n8n-key -r ec2-user@YOUR_IP:/opt/n8n/data ./n8n-backup-$(date +%Y%m%d)
```

## Updating n8n

```bash
ssh -i ~/.ssh/n8n-key ec2-user@YOUR_IP
cd /opt/n8n
sudo docker-compose pull
sudo docker-compose up -d
```

## Destroy Infrastructure

When you're done and want to delete everything:

```bash
cd terraform
terraform destroy
```

Type `yes` when prompted. This will:
- Delete the EC2 instance
- Release the Elastic IP
- Delete the VPC and all networking components
- Stop all charges

## Troubleshooting

### Can't connect to n8n

1. Check instance is running: `aws ec2 describe-instances`
2. Check security group allows port 5678
3. SSH into instance and check Docker: `docker ps`

### n8n not starting

```bash
ssh -i ~/.ssh/n8n-key ec2-user@YOUR_IP
sudo docker logs n8n-n8n-1
```

### SSH connection refused

- Ensure your IP hasn't changed (security group allows all IPs by default)
- Check key permissions: `chmod 600 ~/.ssh/n8n-key`

## Cost Optimization Tips

- Stop the instance when not in use (you'll keep the EIP and data)
- Use AWS Free Tier calculator to monitor usage
- Set up billing alerts in AWS Console

## Security Recommendations

For production use, consider:
- Setting up a domain with Route53
- Adding SSL/TLS with Let's Encrypt
- Restricting SSH access to your IP in security group
- Using AWS Secrets Manager for credentials
- Setting up CloudWatch monitoring
