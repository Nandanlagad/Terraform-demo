resource "aws_subnet" "subnet_1" {

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.subnet_1_cidr
  availability_zone       = var.az_1
  map_public_ip_on_launch = true

  tags = {
    Name        = var.subnet_1_name
    environment = "production"
    created_by  = "terraform"
    owner       = "Nandan"
  }
}
resource "aws_subnet" "subnet_2" {
  count                   = var.subnet_2_cidr != null ? 1 : 0
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.subnet_2_cidr
  availability_zone       = var.az_2
  map_public_ip_on_launch = false

  tags = {
    Name        = var.subnet_2_name
    environment = "production"
    created_by  = "terraform"
    owner       = "Nandan"
  }
}
resource "aws_subnet" "db_subnet" {

  count = var.db_subnet_cidr != null ? 1 : 0

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.db_subnet_cidr
  availability_zone       = var.db_subnet_az
  map_public_ip_on_launch = false

  tags = {
    Name        = var.db_subnet_name
    environment = "production"
    created_by  = "terraform"
    owner       = "Nandan"
  }
}
resource "aws_subnet" "app_subnet" {
  count                   = var.app_subnet_cidr != null ? 1 : 0
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.app_subnet_cidr
  availability_zone       = var.app_subnet_az
  map_public_ip_on_launch = true

  tags = {
    Name        = var.app_subnet_name
    environment = "production"
    created_by  = "terraform"
    owner       = "Nandan"
  }
}
resource "aws_vpc" "main" {

  cidr_block = var.vpc_cidr

  tags = {
    Name        = var.vpc_name
    Name        = var.vpc_name
    environment = "production"
    created_by  = "terraform"
    owner       = "Nandan"
  }
}

resource "aws_internet_gateway" "web_igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = var.igw_name
    Name        = var.igw_name
    environment = "production"
    created_by  = "terraform"
    owner       = "Nandan"
  }
}
resource "aws_route_table" "web_rt" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.web_igw.id

  }
  tags = {
    Name        = var.route_table_name
    Name        = var.route_table_name
    environment = "production"
    created_by  = "terraform"
    owner       = "Nandan"
  }
}
resource "aws_route_table_association" "rta_1" {
  subnet_id      = aws_subnet.subnet_1.id
  route_table_id = aws_route_table.web_rt.id
}

resource "aws_route_table_association" "rta_2" {
  subnet_id      = aws_subnet.subnet_2[0].id
  route_table_id = aws_route_table.web_rt.id
  count          = var.subnet_2_cidr != null ? 1 : 0
}

resource "aws_route_table" "private_rt" {
  count  = var.db_subnet_cidr != null ? 1 : 0
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = var.private_route_table_name
    environment = "production"
    created_by  = "terraform"
    owner       = "Nandan"
  }
}

resource "aws_route_table_association" "db_rta" {
  count          = var.db_subnet_cidr != null ? 1 : 0
  subnet_id      = aws_subnet.db_subnet[0].id
  route_table_id = aws_route_table.private_rt[0].id
}
resource "aws_route_table_association" "app_rta" {
  count          = var.app_subnet_cidr != null ? 1 : 0
  subnet_id      = aws_subnet.app_subnet[0].id
  route_table_id = aws_route_table.web_rt.id
}
resource "aws_security_group" "web_sg" {
  name        = var.security_group_name
  description = "Security group for web instance"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH from the permitted public IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["103.150.138.238/32"]
  }

  ingress {
    description = "Flask App"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = ["59.184.217.66/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = var.security_group_name
    environment = "production"
    created_by  = "terraform"
    owner       = "Nandan"
  }
}
resource "aws_security_group" "db_sg" {
  count       = var.db_subnet_cidr != null ? 1 : 0
  name        = var.db_security_group_name
  description = "Security group for db instance"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "MySQL from web instance"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = var.db_security_group_name
    environment = "production"
    created_by  = "terraform"
    owner       = "Nandan"
  }
}
