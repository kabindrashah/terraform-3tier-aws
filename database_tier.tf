# =====================================================================
# DATABASE TIER
# RDS MySQL instance, Multi-AZ, placed in the private subnets and only
# reachable from the app tier — mirroring the original console-built
# project's database layer.
# =====================================================================

resource "aws_db_subnet_group" "main" {
  name       = "task-api-db-subnet-group"
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]

  tags = {
    Name = "task-api-db-subnet-group"
  }
}

resource "aws_db_instance" "main" {
  identifier             = "task-api-db"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = "taskapidb"
  username               = "admin"
  password               = "changeme123!" # placeholder for local dev only — use a secrets manager for real deployments
  multi_az               = true
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]
  skip_final_snapshot    = true

  tags = {
    Name = "task-api-db"
  }
}
