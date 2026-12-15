resource "aws_db_subnet_group" "main" {
  name       = "lms-db-subnet-group"
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]
}

resource "aws_db_parameter_group" "main" {
  name   = "lms-mysql84"
  family = "mysql8.4"

  parameter {
    name  = "sql_mode"
    value = "NO_ENGINE_SUBSTITUTION"
  }
}

resource "aws_db_instance" "main" {
  identifier             = "lms-db"
  engine                 = "mysql"
  engine_version         = "8.4"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = "lms"
  username               = "admin"
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.main.name
  parameter_group_name   = aws_db_parameter_group.main.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  skip_final_snapshot    = true
}