resource "aws_autoscaling_group" "project1-asg" {
  name                      = "project1-asg"
  max_size                  = 2
  min_size                  = 1
  desired_capacity           = 2
  health_check_type         = "EC2"
  vpc_zone_identifier       = [aws_subnet.project1-private1.id, aws_subnet.project1-private2.id]

  launch_template {
    id      = aws_launch_template.project1-launch-template.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.project1-target-grp.arn]

  tag {
    key                 = "Name"
    value               = "app-instance"
    propagate_at_launch = true
  }
}
resource "aws_autoscaling_policy" "cpu_policy" {
  name                   = "cpu-scale-policy"
  autoscaling_group_name = aws_autoscaling_group.project1-asg.name
  policy_type            = "TargetTrackingScaling"
  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 60.0
  }
}
