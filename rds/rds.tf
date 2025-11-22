resource "aws_security_group" "rds_sg" {
  name        = "rds-mysql-sg"
  description = "Allow MySQL only from backend instance"
  vpc_id      = var.vpc_id  # from network module

  ingress {
    description     = "MySQL from backend"
    from_port       = 3306        # MySQL port
    to_port         = 3306       # MySQL port
    protocol        = "tcp"
    security_groups = [var.backend_sg] # from network module put in backend_sg as any instance in backend sg can access rds at mysql port 3306
  }

  egress {
    from_port   = 0     # all ports
    to_port     = 0     # all ports
    protocol    = "-1" # all protocols
    cidr_blocks = ["0.0.0.0/0"]
  }
}
resource "aws_db_subnet_group" "mysql_subnet_group" {
  name       = "mysql-subnet-group"
  subnet_ids = var.private_subnets  # from network module

  tags = {
    Name = "mysql-subnet-group"
  }
}

resource "aws_db_instance" "mysql" {
  identifier              = "my-mysql-db"       # RDS instance identifier
  engine                  = "mysql"             # database engine
  engine_version          = "8.0"               # MySQL version
  instance_class          = "db.t4g.micro"      # RDS instance class
  allocated_storage       = 20                  # in GB
  storage_type            = "gp3"               # General Purpose SSD

  username = "admin"        # master username of the database
  password = "Admin12345!"  # master password of the database

  db_subnet_group_name   = aws_db_subnet_group.mysql_subnet_group.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]

  publicly_accessible    = false   # Private RDS
  skip_final_snapshot    = true    # to avoid manual intervention during destroy
  deletion_protection = false       # to allow destroy

  tags = {
    Name = "mysql-private-db"
  }
}

