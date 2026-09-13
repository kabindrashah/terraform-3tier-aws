# Security group for the web tier — allows HTTP traffic in from anywhere
# (since this is the public-facing layer), and the load balancer sits in
# front of the EC2 instances.

resource "aws_security_group" "web" {
  name        = "web-tier-sg"
  description = "Allow HTTP inbound, all outbound"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "web-tier-sg"
  }
}
