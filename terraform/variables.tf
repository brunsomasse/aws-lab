variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "eu-north-1"
}

variable "prefix" {
  description = "Resource naming and SSM path prefix"
  type        = string
  default     = "umb-tf"
}

variable "environment" {
  description = "Deployment environment tag"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public web tier subnet"
  type        = string
  default     = "10.20.1.0/24"
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private RDS subnets across two AZs"
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24"]
}

variable "ec2_instance_type" {
  description = "EC2 instance type for the web and API host"
  type        = string
  default     = "t3.micro"
}

variable "db_instance_class" {
  description = "RDS MySQL instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "db_name" {
  description = "Application MySQL database name"
  type        = string
  default     = "abslab_app"
}

variable "db_app_username" {
  description = "Least-privilege runtime database username"
  type        = string
  default     = "abslab_user"
}

variable "db_admin_username" {
  description = "RDS master admin username for DDL migrations"
  type        = string
  default     = "admin"
}

variable "ssh_cidr" {
  description = "CIDR block authorized for SSH access on port 22"
  type        = string
  default     = "127.0.0.1/32"
}
