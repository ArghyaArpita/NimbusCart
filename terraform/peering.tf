resource "aws_vpc_peering_connection" "web_to_data" {
  vpc_id      = aws_vpc.web.id
  peer_vpc_id = aws_vpc.data.id



  tags = {
    Name = "nimbus-web-data-peering"
  }
}
