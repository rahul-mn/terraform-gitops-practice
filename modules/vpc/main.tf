data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "the-foundation" {
  cidr_block = "192.168.0.0/16"
}

resource "aws_subnet" "the-foundation-public-subnets" {
  count          = 2
  vpc_id = aws_vpc.the-foundation.id
  cidr_block = "192.168.${ count.index }.0/24"
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  
  tags = {
    enviroment = var.environment
    name = "public-subnet-${count.index + 1}"
  }
}

resource "aws_subnet" "the-foundation-private-subnets" {
  count          = 2
  vpc_id = aws_vpc.the-foundation.id
  cidr_block = "192.168.${ count.index + 2 }.0/24"
  
  tags = {
    enviroment = var.environment
    name = "private-subnet-${count.index + 1}"
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.the-foundation.id
  tags   = { Name = "public-subnet-igw" }
}

resource "aws_route_table" "the-foundation-rt" {
  vpc_id = aws_vpc.the-foundation.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
}

resource "aws_route_table_association" "public_assoc" {
  count          = 2
  subnet_id      = aws_subnet.the-foundation-private-subnets[count.index].id
  route_table_id = aws_route_table.the-foundation-rt.id
}

resource "aws_db_subnet_group" "rds_private_group" {
  name       = "main-db-subnet-group"
  subnet_ids = aws_subnet.the-foundation-private-subnets[*].id

  tags = { Name = "RDS Private Subnet Group" }
}
