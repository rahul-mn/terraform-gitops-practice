output "db_subnet_group_name" {
  value       = aws_db_subnet_group.rds_private_group.name
  description = "The name of the RDS subnet group"
}