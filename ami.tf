# Instead of hardcoding an AMI ID (which can not exist, go stale, or
# differ between regions), we look one up dynamically. This is also
# the standard real-world Terraform pattern — hardcoded AMI IDs are
# considered a bad practice in production code.

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}
