# Create a VPC 
resource "aws_vpc" "main" {
    cidr_block = "10.0.0.0/16"
    tags = {
        Name = "main_vpc"
    }
}

# Create a subnet for backend instances
resource "aws_subnet" "subnet1" {
    vpc_id            = aws_vpc.main.id
    cidr_block        = "10.0.1.0/24"
    availability_zone = "eu-north-1a"
    tags = {
        Name = "subnet_1"
    }
}

# Create a subnet for frontend instances
resource "aws_subnet" "subnet2" {
    vpc_id            = aws_vpc.main.id
    cidr_block        = "10.0.2.0/24"
    availability_zone = "eu-north-1b"
    tags = {
        Name = "subnet_2"
    }
}

# Create 2 private subnet for RDS instances
resource "aws_subnet" "rds_private1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.3.0/24"
  availability_zone       = "eu-north-1a"
  map_public_ip_on_launch = false

  tags = {
    Name = "private-subnet-1"
  }
}

resource "aws_subnet" "rds_private2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.4.0/24"
  availability_zone       = "eu-north-1b"
  map_public_ip_on_launch = false

  tags = {
    Name = "private-subnet-2"
  }
}


# Create an Internet Gateway
resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.main.id
    tags = {
        Name = "main_igw"
    }
}

# Create a route table
resource "aws_route_table" "rt" {
    vpc_id = aws_vpc.main.id
    tags = {
        Name = "main_rt"
    }

    #I commented this out and created a separate resource for the route
    #route {
      #  cidr_block = "0.0.0.0/0"
     #   gateway_id = aws_internet_gateway.igw.id    
    #}
}

# Create a route to the Internet Gateway
resource "aws_route" "route" {
    route_table_id         = aws_route_table.rt.id
    destination_cidr_block = "0.0.0.0/0"
    gateway_id             = aws_internet_gateway.igw.id    
    depends_on = [aws_internet_gateway.igw]
}
# Associate the route table with the subnet
resource "aws_route_table_association" "a" {
    subnet_id      = aws_subnet.subnet1.id
    route_table_id = aws_route_table.rt.id
}
resource "aws_route_table_association" "b" {
    subnet_id      = aws_subnet.subnet2.id
    route_table_id = aws_route_table.rt.id
}

# Create a security group
resource "aws_security_group" "frontend_sg" {
    description = "Frontend Security Group"
    vpc_id = aws_vpc.main.id

    ingress {
        description = "Allow SSH"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

     ingress {
        description = "Allow HTTP traffic from internet"
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    
     ingress {
        description = "Frontend app port"
        from_port   = 3001
        to_port     = 3001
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
        Name = "frontend_sg"
    }

    depends_on = [aws_internet_gateway.igw]
}

resource "aws_security_group" "backend_sg" {
  description = "Backend Security Group"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "HTTP from Frontend"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.frontend_sg.id]
  }
  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  } 

  ingress {
    description     = "backeng port 8000"
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
        Name = "backend_sg"
    }
    depends_on = [aws_internet_gateway.igw]
}