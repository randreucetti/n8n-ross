# n8n-ross

Self-hosted n8n workflow automation on AWS.

## What is this?

This repository contains infrastructure-as-code to deploy [n8n](https://n8n.io/) (a workflow automation tool like Zapier) on your own AWS account.

## Cost

- **FREE** for 12 months (AWS Free Tier)
- **~$10-12/month** after free tier expires

## Quick Start

See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed setup instructions.

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your keys
terraform init
terraform apply
```

## What gets deployed?

- EC2 t3.micro instance running n8n in Docker
- VPC with public subnet
- Security groups for HTTP (5678) and SSH (22)
- Elastic IP for persistent access
- SQLite database (embedded)

## Access

After deployment, access n8n at: `http://YOUR_IP:5678`

## Management

```bash
# SSH into server
ssh -i ~/.ssh/n8n-key ec2-user@YOUR_IP

# View logs
cd /opt/n8n && sudo docker-compose logs -f

# Restart n8n
cd /opt/n8n && sudo docker-compose restart
```

## Cleanup

To delete everything and stop charges:

```bash
cd terraform
terraform destroy
```
