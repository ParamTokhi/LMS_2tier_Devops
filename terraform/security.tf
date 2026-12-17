resource "aws_security_group" "app" {
  name        = "lms-app-sg"
  description = "Firewall for the app server"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Website"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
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
    Name = "lms-app-sg"
  }
}

resource "aws_security_group" "db" {
  name        = "lms-db-sg"
  description = "Firewall for the database"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "MySQL from the app server only"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  tags = {
    Name = "lms-db-sg"
  }
}