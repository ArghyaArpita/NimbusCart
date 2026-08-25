resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.data.id

  tags = {
    Name = "nimus-gateway-igw"
  }
}

data "aws_internet_gateway" "web" {
  filter {
    name   = "attachment.vpc-id"
    values = [aws_vpc.web.id]
  }
}
