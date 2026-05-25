# Random suffix for unique naming
resource "random_id" "suffix" {
  byte_length = 4
}

# Generate SSH key pair
resource "tls_private_key" "dev" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Register public key with AWS
resource "aws_key_pair" "dev" {
  key_name   = "dev-key-${random_id.suffix.hex}"
  public_key = tls_private_key.dev.public_key_openssh
}

# Save private key locally
resource "local_file" "private_key" {
  content         = tls_private_key.dev.private_key_pem
  filename        = "${path.module}/dev-key.pem"
  file_permission = "0600"
}

# EC2 Instance with VS Code Server
resource "aws_instance" "dev" {
  ami                    =  "ami-0c101f26f147fa7fd"  # Amazon Linux 2 for us-east-1
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.dev_server.id]
  key_name               = aws_key_pair.dev.key_name

  user_data = <<-EOF
    #!/bin/bash
    # Update system
    yum update -y
    
    # Install code-server (VS Code in browser)
    curl -fsSL https://code-server.dev/install.sh | sh
    
    # Create config directory
    mkdir -p /home/ec2-user/.config/code-server
    
    # Configure code-server
    cat > /home/ec2-user/.config/code-server/config.yaml << EOL
    bind-addr: 0.0.0.0:8080
    auth: password
    password: changeme123
    cert: false
    EOL
    
    # Fix permissions
    chown -R ec2-user:ec2-user /home/ec2-user/.config
    
    # Start code-server as service
    systemctl enable --now code-server@ec2-user
    
    # Install Docker
    amazon-linux-extras install docker -y
    service docker start
    usermod -a -G docker ec2-user
    
    # Create workspace directory
    mkdir -p /home/ec2-user/workspace
    chown ec2-user:ec2-user /home/ec2-user/workspace
    
    echo "VS Code available at http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4):8080" > /home/ec2-user/setup-info.txt
  EOF

  tags = {
    Name        = "cloud-vscode-server"
    Environment = "development"
    Project     = "cloud-vscode"
  }
}

# Elastic IP for persistent access
resource "aws_eip" "dev" {
  instance = aws_instance.dev.id
  domain   = "vpc"

  tags = {
    Name = "cloud-vscode-eip"
  }
}