# private sg and ec2 

resource "aws_security_group" "private-sg" {
  name   = "project1-private-sg"
  vpc_id = aws_vpc.project1-terraform-vpc.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb-sg.id]
  }

  ingress {
  description = "Allow traffic from NAT instance"
  from_port   = 0
  to_port     = 65535
  protocol    = "tcp"
  security_groups = [aws_security_group.project1_nat_sg.id]
}

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = -1
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "private1" {
  ami                    = var.amiid_t3micro
  instance_type          = var.instance_type_t3micro
  subnet_id              = aws_subnet.project1-private1.id
  vpc_security_group_ids = [aws_security_group.private-sg.id]
  key_name               = "aws_login"

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y apache2
              systemctl enable apache2
              systemctl start apache2
              echo "<h1>This is Private Web Server 1 - $(hostname)</h1>" > /var/www/html/index.html
              EOF
}

resource "aws_instance" "private2" {
  ami                    = var.amiid_t3micro
  instance_type          = var.instance_type_t3micro
  subnet_id              = aws_subnet.project1-private2.id
  key_name               = "aws_login"
  vpc_security_group_ids = [aws_security_group.private-sg.id]

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y apache2
              systemctl enable apache2
              systemctl start apache2
              echo "<h1>This is Private Web Server 2 - $(hostname)</h1>" > /var/www/html/index.html
              EOF
}

resource "aws_lb_target_group_attachment" "tg_attach_1" {
  target_group_arn = aws_lb_target_group.project1-target-grp.arn
  target_id        = aws_instance.private1.id
  port             = 80
}

resource "aws_lb_target_group_attachment" "tg_attach_2" {
  target_group_arn = aws_lb_target_group.project1-target-grp.arn
  target_id        = aws_instance.private2.id
  port             = 80
}

