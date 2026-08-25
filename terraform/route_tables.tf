resource "aws_route_table" "web_public" {
  vpc_id = aws_vpc.web.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = data.aws_internet_gateway.web.id
  }

  route {
    cidr_block                = "10.1.0.0/16"
    vpc_peering_connection_id = aws_vpc_peering_connection.web_to_data.id
  }

  tags = {
    Name = "nimbus-web-public-rt"
  }
}

resource "aws_route_table" "app_private" {
  vpc_id = aws_vpc.data.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = "YOUR_NAT_GATEWAY_ID"
  }

  route {
    cidr_block                = "10.0.0.0/16"
    vpc_peering_connection_id = aws_vpc_peering_connection.web_to_data.id
  }

  tags = {
    Name = "nimbus-app-private-rt"
  }
}

resource "aws_route_table" "nat_public" {
  vpc_id = aws_vpc.data.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "nimbus-nat-public-rt"
  }
}
