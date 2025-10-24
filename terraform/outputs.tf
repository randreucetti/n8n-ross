output "n8n_url" {
  description = "URL to access n8n"
  value       = "http://${aws_eip.n8n.public_ip}:5678"
}

output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh -i ~/.ssh/n8n-key ec2-user@${aws_eip.n8n.public_ip}"
}

output "public_ip" {
  description = "Public IP address of the n8n instance"
  value       = aws_eip.n8n.public_ip
}
