# 1. Create a DB Subnet Group (Required for RDS in a VPC)
# This tells AWS which subnets the database is allowed to live in.
resource "aws_db_subnet_group" "database_subnets" {
  name       = "main-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id # Uses the private subnets created earlier

  tags = { Name = "My DB Subnet Group" }
}

# 2. Security Group for the Database
# This restricts traffic so ONLY resources inside your VPC can connect.
resource "aws_security_group" "rds_sg" {
  name        = "rds-security-group"
  description = "Allow PostgreSQL traffic from within VPC"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.main.cidr_block] # Restricted to VPC CIDR only
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "rds-sg" }
}

module "vpc" {
  source = "../vpc"
  project_name = the_foundation
  environment = dev



}

# 3. Deploy the PostgreSQL RDS Instance
resource "aws_db_instance" "postgres" {
  identifier           = "foundation-postgres-db"
  instance_class       = "db.t3.micro"
  allocated_storage    = 10
  
  engine = var.replicate_source_db == null ? "postgres" : null
  db_name = var.replicate_source_db == null ? var.db_name : null
  username = var.replicate_source_db == null ? var.db_username : null
  password = var.replicate_source_db == null ? var.db_password : null
  
  # Network & Security

  db_subnet_group_name = module.vpc.db_subnet_group_name
  publicly_accessible    = false # Ensures no public IP is assigned
  skip_final_snapshot    = true  # Set to false for production
}

