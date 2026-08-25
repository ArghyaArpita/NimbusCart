resource "aws_instance" "web" {
  ami           = "ami-06259b63260eddc13"
  instance_type = "t3.micro"

  subnet_id              = aws_subnet.nat_public.id
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = "YOUR_KEY_PAIR_NAME"

  tags = {
    Name = "nimbuscart-web"
  }
}

resource "aws_instance" "app" {
  ami           = "ami-06259b63260eddc13"
  instance_type = "t3.micro"

  subnet_id              = aws_subnet.app_private.id
  vpc_security_group_ids = [aws_security_group.app.id]
  key_name               = "YOUR_KEY_PAIR_NAME"

  tags = {
    Name = "nimbuscart-app"
  }
}
