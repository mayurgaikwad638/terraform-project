#alb, sg and target grp setup

resource "aws_security_group" "alb-sg" {
  name   = "project1-alg-sg"
  vpc_id = aws_vpc.project1-terraform-vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]

  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_lb" "project1-alb" {
  name               = "project1-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb-sg.id]

  subnets = [
    aws_subnet.project1-public1.id,
    aws_subnet.project1-public2.id
  ]
}

resource "aws_lb_target_group" "project1-target-grp" {
  name        = "project1-target-grp"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.project1-terraform-vpc.id
  target_type = "instance"

  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 2
    matcher             = "200"
  }
}

resource "aws_lb_listener" "project1_listener" {
  load_balancer_arn = aws_lb.project1-alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.project1-target-grp.arn
  }
}