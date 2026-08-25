resource "aws_subnet" "web_public" {
  vpc_id     = aws_vpc.web.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "nimbus-web-public-subnet"
  }
}

resource "aws_subnet" "app_private" {
  vpc_id     = aws_vpc.data.id
  cidr_block = "10.1.1.0/24"

  tags = {
    Name = "nimbus-app-private-subnet"
  }
}

resource "aws_subnet" "db_private" {
  vpc_id     = aws_vpc.data.id
  cidr_block = "10.1.4.0/24"

  tags = {
    Name = "nimbus-db-private-subnet-2"
  }
}

resource "aws_subnet" "nat_public" {
  vpc_id     = aws_vpc.data.id
  cidr_block = "10.1.3.0/24"

  tags = {
    Name = "nimbus-nat-public-subnet"
  }
}
resource "aws_subnet" "db_private_2" {
  vpc_id     = aws_vpc.data.id
  cidr_block = "10.1.2.0/24"

  availability_zone = "ap-southeast-2b"

  tags = {
    Name = "nimbus-db-private-subnet"
  }
}
