resource "random_password" "db_admin" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "random_password" "db_app" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "aws_db_subnet_group" "main" {
  name       = "${var.prefix}-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "${var.prefix}-db-subnet-group"
  }
}

resource "aws_db_instance" "mysql" {
  identifier              = "${var.prefix}-db-001"
  engine                  = "mysql"
  engine_version              = "8.4.13"
  allow_major_version_upgrade = true
  apply_immediately           = true
  instance_class          = var.db_instance_class
  allocated_storage       = 20
  storage_type            = "gp3"
  storage_encrypted       = true
  db_name                 = var.db_name
  username                = var.db_admin_username
  password                = random_password.db_admin.result
  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids  = [aws_security_group.rds.id]
  publicly_accessible     = false
  multi_az                = false
  backup_retention_period = 1
  skip_final_snapshot     = true

  tags = {
    Name = "${var.prefix}-db-001"
  }
}

resource "aws_ssm_parameter" "db_host" {
  name        = "/${var.prefix}/db/host"
  description = "Private RDS MySQL endpoint"
  type        = "String"
  value       = aws_db_instance.mysql.address
}

resource "aws_ssm_parameter" "db_name" {
  name        = "/${var.prefix}/db/name"
  description = "Application database schema name"
  type        = "String"
  value       = var.db_name
}

resource "aws_ssm_parameter" "db_user" {
  name        = "/${var.prefix}/db/user"
  description = "Least-privilege runtime MySQL user"
  type        = "String"
  value       = var.db_app_username
}

resource "aws_ssm_parameter" "db_password" {
  name        = "/${var.prefix}/db/password"
  description = "KMS-encrypted runtime MySQL user password"
  type        = "SecureString"
  value       = random_password.db_app.result
}

resource "aws_ssm_parameter" "db_admin_password" {
  name        = "/${var.prefix}/db/admin_password"
  description = "KMS-encrypted master admin password for initial DDL bootstrap"
  type        = "SecureString"
  value       = random_password.db_admin.result
}
