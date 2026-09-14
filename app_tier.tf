# =====================================================================
# APP TIER
# EC2 instances in the private subnets, only reachable from the web
# tier's security group. Kept simple (a fixed pair of instances rather
# than an ASG) since the point here is demonstrating tier isolation,
# not re-proving Auto Scaling (already shown in the web tier).
# =====================================================================

resource "aws_instance" "app_a" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.private_a.id
  vpc_security_group_ids = [aws_security_group.app.id]

  tags = {
    Name = "app-tier-instance-a"
  }
}

resource "aws_instance" "app_b" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.private_b.id
  vpc_security_group_ids = [aws_security_group.app.id]

  tags = {
    Name = "app-tier-instance-b"
  }
}
