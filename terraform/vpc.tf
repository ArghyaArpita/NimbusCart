resource "aws_vpc" "data" {
  cidr_block = "10.1.0.0/16"

  tags = {
    Name = "nimbus-data-vpc"
  }
}

resource "aws_vpc" "web" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "nimbus-web-vpc"
  }
}
