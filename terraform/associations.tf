resource "aws_route_table_association" "web_public" {
  subnet_id      = aws_subnet.web_public.id
  route_table_id = aws_route_table.web_public.id
}

resource "aws_route_table_association" "app_private" {
  subnet_id      = aws_subnet.app_private.id
  route_table_id = aws_route_table.app_private.id
}

resource "aws_route_table_association" "nat_public" {
  subnet_id      = aws_subnet.nat_public.id
  route_table_id = aws_route_table.nat_public.id
}
