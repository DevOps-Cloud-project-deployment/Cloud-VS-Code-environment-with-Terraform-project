# Random suffix for unique bucket names
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# S3 bucket for code backups
resource "aws_s3_bucket" "code_backup" {
  bucket = "vscode-code-backup-${random_id.bucket_suffix.hex}"
  
  tags = {
    Name        = "vscode-code-backup"
    Environment = "development"
    Project     = "cloud-vscode"
  }
}

# Enable versioning on code backup bucket
resource "aws_s3_bucket_versioning" "code_backup" {
  bucket = aws_s3_bucket.code_backup.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Enable encryption on code backup bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "code_backup" {
  bucket = aws_s3_bucket.code_backup.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block public access on code backup bucket
resource "aws_s3_bucket_public_access_block" "code_backup" {
  bucket = aws_s3_bucket.code_backup.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}