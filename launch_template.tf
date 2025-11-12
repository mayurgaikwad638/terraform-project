#launch template

resource "aws_launch_template" "project1-launch-template" {
  name_prefix   = "app-lt-"
  image_id      = var.amiid_t3micro
  instance_type = var.instance_type_t3micro

  key_name = "aws_login"

  vpc_security_group_ids = [aws_security_group.private-sg.id]

  user_data = base64encode(file("./userdata.sh"))


  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "app-instance"
    }
  }
}
