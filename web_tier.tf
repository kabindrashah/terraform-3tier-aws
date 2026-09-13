# =====================================================================
# WEB TIER
# An Application Load Balancer distributing traffic across an Auto
# Scaling Group of EC2 instances running Nginx. This mirrors the
# original console-built project, now fully defined in code.
# =====================================================================

resource "aws_lb" "web" {
  name               = "web-tier-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.web.id]
  subnets            = [aws_subnet.public_a.id, aws_subnet.public_b.id]

  tags = {
    Name = "web-tier-alb"
  }
}

resource "aws_lb_target_group" "web" {
  name     = "web-tier-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path                = "/"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    interval            = 15
    timeout             = 5
  }

  tags = {
    Name = "web-tier-tg"
  }
}

resource "aws_lb_listener" "web" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

# Launch Template: defines what each EC2 instance looks like when the
# Auto Scaling Group creates one. user_data installs and starts Nginx
# automatically on boot — no manual setup needed per instance.
resource "aws_launch_template" "web" {
  name_prefix   = "web-tier-"
  image_id      = "ami-0c101f26f147fa7fd" # placeholder AMI id, fine for LocalStack
  instance_type = "t2.micro"

  vpc_security_group_ids = [aws_security_group.web.id]

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum install -y nginx
    systemctl start nginx
    systemctl enable nginx
  EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "web-tier-instance"
    }
  }
}

resource "aws_autoscaling_group" "web" {
  name                = "web-tier-asg"
  vpc_zone_identifier = [aws_subnet.public_a.id, aws_subnet.public_b.id]

  min_size         = 2
  max_size         = 4
  desired_capacity = 2

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "web-tier-asg-instance"
    propagate_at_launch = true
  }

  depends_on = [aws_lb_listener.web]
}

# NOTE ON A KNOWN LOCALSTACK COMMUNITY EDITION LIMITATION:
# Attaching the ALB target group directly to the Auto Scaling Group
# (either inline via target_group_arns, or via a separate
# aws_autoscaling_attachment resource) consistently fails against
# LocalStack Community edition with a "TargetGroupNotFound" error,
# even though the target group itself is created successfully and
# visible in state. This appears to be a gap in LocalStack's free-tier
# Auto Scaling <-> ELB integration (more complete support exists in
# LocalStack Pro). The target group and listener are still fully
# defined and created below; on real AWS (or LocalStack Pro), simply
# adding a target_group_arns argument to the ASG above — or the
# aws_autoscaling_attachment resource — would complete the wiring.
