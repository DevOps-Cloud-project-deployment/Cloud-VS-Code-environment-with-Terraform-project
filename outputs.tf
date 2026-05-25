# Output the Elastic IP
output "ec2_public_ip" {
  description = "Public IP address of VS Code server"
  value       = aws_eip.dev.public_ip
}

# Output the VS Code URL
output "vscode_url" {
  description = "URL to access VS Code Server"
  value       = "http://${aws_eip.dev.public_ip}:8080"
}

# Output the SSH command
output "ssh_command" {
  description = "SSH command to connect to EC2 instance"
  value       = "ssh -i dev-key.pem ec2-user@${aws_eip.dev.public_ip}"
}

# Output the default VS Code password
output "vscode_password" {
  description = "Default password for VS Code (change after first login)"
  value       = "changeme123"
  sensitive   = true
}

# Output S3 bucket names
output "code_backup_bucket" {
  description = "Name of the S3 bucket for code backups"
  value       = aws_s3_bucket.code_backup.bucket
}

# Output IAM user name
output "developer_username" {
  description = "IAM username for developer access"
  value       = aws_iam_user.developer.name
}

# Output IAM access keys (sensitive)
output "developer_access_key_id" {
  description = "AWS Access Key ID for developer"
  value       = aws_iam_access_key.developer.id
  sensitive   = true
}

output "developer_secret_access_key" {
  description = "AWS Secret Access Key for developer"
  value       = aws_iam_access_key.developer.secret
  sensitive   = true
}

# Summary output
output "deployment_summary" {
  description = "Summary of all resources deployed"
  value = <<-EOT
╔══════════════════════════════════════════════════════════════════╗
║     🌐 CLOUD VS CODE ENVIRONMENT - DEPLOYMENT SUMMARY 🌐         ║
╚══════════════════════════════════════════════════════════════════╝

📍 VS CODE SERVER:
   URL: http://${aws_eip.dev.public_ip}:8080
   Password: changeme123

🖥️  SSH ACCESS:
   Command: ssh -i dev-key.pem ec2-user@${aws_eip.dev.public_ip}

💾 S3 BACKUP BUCKET:
   Name: ${aws_s3_bucket.code_backup.bucket}

👤 IAM USER:
   Username: ${aws_iam_user.developer.name}
   Access Key: ${aws_iam_access_key.developer.id}
   Secret Key: (saved in terraform output)

╔══════════════════════════════════════════════════════════════════╗
║  NEXT STEPS:                                                     ║
║  1. Save the secret access key somewhere safe                    ║
║  2. Wait 2-3 minutes for VS Code to install                      ║
║  3. Open browser to the URL above                                ║
║  4. Login with password: changeme123                            ║
║  5. Change password in VS Code settings                          ║
╚══════════════════════════════════════════════════════════════════╝
EOT
}