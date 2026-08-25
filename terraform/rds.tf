resource "aws_db_instance" "nimbuscart" {
  identifier = "nimbuscart-db"

  engine         = "postgres"
  engine_version = "18.3"

  instance_class    = "db.t4g.micro"
  allocated_storage = 20
  storage_type      = "gp2"

  username = "postgres"
  port     = 5432

  db_subnet_group_name = "nimbus-db-subnet-group"

  # Existing RDS is using the existing app security group
  vpc_security_group_ids = [aws_security_group.app.id]

  publicly_accessible = false
  multi_az            = false

  storage_encrypted = true

  kms_key_id = "YOUR_KMS_KEY_ARN"

  backup_retention_period = 1

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  performance_insights_enabled          = true
  performance_insights_retention_period = 7

  max_allocated_storage = 1000

  deletion_protection = false
  skip_final_snapshot = true
}
