# App tier: only reachable from the web tier (blast radius thinking —
# nothing on the internet can talk to the app tier directly).
resource "aws_security_group" "app" {
  name        = "app-tier-sg"
  description = "Allow traffic only from the web tier"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "From web tier only"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "app-tier-sg"
  }
}

# Database tier: only reachable from the app tier — the most locked-down
# layer, matching the original console-built project's design.
resource "aws_security_group" "database" {
  name        = "database-tier-sg"
  description = "Allow traffic only from the app tier"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "MySQL from app tier only"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "database-tier-sg"
  }
}
