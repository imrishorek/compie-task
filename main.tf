module "vpc" {
  source      = "./modules/vpc"
  cidr_block  = "10.0.0.0/16"
  name        = "compie-vpc"
  region      = var.aws_region
  public_subnet_cidr_blocks  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidr_blocks = ["10.0.3.0/24", "10.0.4.0/24"]
  db_subnet_cidr_blocks      = ["10.0.5.0/24", "10.0.6.0/24"]
  availability_zones         = ["il-central-1a", "il-central-1b"]
  tags = {
    Environment = "compie"
  }
}

module "ec2" {
  source = "./modules/ec2"
  name               = "compie-ec2"
  instance_ami       = "ami-0472f52fca1703301"
  instance_type      = "t2.micro"
  associate_public_ip = true
  instance_count     = 1
  key_name           = "compie-key"
  security_group_ids = [module.vpc.ec2_sg_id]  
  public_subnet_ids  = module.vpc.public_subnet_ids  
  private_subnet_ids = module.vpc.private_subnet_ids  
  tags = {
    Environment = "compie"
  }
}

# ALB Module
module "alb" {
  source = "./modules/alb"
  alb_name                = "compie-alb"
  subnet_ids              = module.vpc.public_subnet_ids
  security_group_ids      = [module.vpc.alb_sg_id]
  target_group_name       = "compie-target-group"
  target_group_port       = 80
  listener_port           = 80
  vpc_id                  = module.vpc.vpc_id
  internal                = false
  enable_deletion_protection = false
}

# ASG Module
module "asg" {
  source          = "./modules/asg"
  asg_name        = "compie-asg"
  ami_id          = "ami-0472f52fca1703301" # Replace with a valid AMI ID
  instance_type   = "t2.micro"
  subnet_ids      = module.vpc.public_subnet_ids
  min_size        = 2
  max_size        = 2
  desired_capacity = 2
  tags            = {
    Environment = "compie"
  }
}

# CloudFront Module
module "cloudfront" {
  source = "./modules/cloudfront"
  s3_bucket_domain_name = "compie-bucket.s3.amazonaws.com"
  origin_id             = "my-origin-id"
  origin_access_identity = "origin-access-identity/cloudfront/E3EXAMPLE"
  enabled               = true
  is_ipv6_enabled       = true
}

# DynamoDB Module
module "dynamodb" {
  source          = "./modules/dynamodb"
  table_name      = "compie-dynamodb-table"
  hash_key        = "id"
  range_key       = "timestamp"
  billing_mode    = "PAY_PER_REQUEST"
  stream_enabled  = false
  tags            = {
    Environment = "compie"
  }
}

# SNS Topic and Subscriptions
resource "aws_sns_topic" "scale_alert_topic" {
  name = "scale_alerts_topic"
}

resource "aws_sns_topic_subscription" "admin_sms_subscription" {
  count    = length(var.admin_phone_numbers)
  topic_arn = aws_sns_topic.scale_alert_topic.arn
  protocol  = "sms"
  endpoint  = element(var.admin_phone_numbers, count.index)  
}

# CloudWatch Alarms
resource "aws_cloudwatch_metric_alarm" "cpu_alarm_high" {
  alarm_name                = "high_cpu_utilization"
  comparison_operator       = "GreaterThanThreshold"
  evaluation_periods        = 2
  metric_name               = "CPUUtilization"
  namespace                 = "AWS/EC2"
  period                    = 60
  statistic                 = "Average"
  threshold                 = 80  
  alarm_description         = "This metric monitors high CPU utilization"
  
  alarm_actions = [aws_sns_topic.scale_alert_topic.arn]
}

resource "aws_cloudwatch_metric_alarm" "scale_out_alarm" {
  alarm_name                = "scale_out_event"
  comparison_operator       = "GreaterThanThreshold"
  evaluation_periods        = 1
  metric_name               = "GroupInServiceInstances"
  namespace                 = "AWS/AutoScaling"
  period                    = 60
  statistic                 = "Sum"
  threshold                 = 1  
  alarm_description         = "This alarm triggers when a scale-out event occurs"
  
  alarm_actions = [aws_sns_topic.scale_alert_topic.arn]
}
