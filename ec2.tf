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





