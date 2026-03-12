provider "aws" {
  region = "us-east-1" 
}

terraform {
  backend "s3" {
    bucket  = "terraformstate-vd2img"
    key     = "infra/prod/vd2img_processor/app/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}

# 1. Cluster ECS
resource "aws_ecs_cluster" "video_cluster" {
  name = "video-processing-cluster"
}

# 2. Definição da Task (Blueprint do Container)
resource "aws_ecs_task_definition" "video_task" {
  family                   = "video-worker"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"  # 0.5 vCPU
  memory                   = "1024" # 1GB RAM
  execution_role_arn       = data.aws_iam_role.lab_role.arn
  task_role_arn            = data.aws_iam_role.lab_role.arn

  container_definitions = jsonencode([{
    name  = "video-processor"
    image = var.dh_image,
    environment = [
      { name = "SQS_QUEUE_URL", value = var.sqs_queue_url },
      { name = "S3_BUCKET", value = var.s3_bucket },
      { name = "POSTGRES_URL", value = var.postgres_url },
      { name = "SNS_TOPIC_ARN", value = var.sns_topic_arn },
      { name = "AWS_ACCESS_KEY_ID", value = "ASIA5JI55OGCQXJX5UNQ" },
      { name = "AWS_SECRET_ACCESS_KEY", value = "zkVPzhHBxQFsOLCxqUgQAmGILjrVPj5/ceUXA856" },
      { name = "AWS_SESSION_TOKEN", value = "IQoJb3JpZ2luX2VjEJ///////////wEaCXVzLXdlc3QtMiJGMEQCIHuiXA6oqLxa/NpXnttx9QKXAbP8MjhAPES3pXoqzr4iAiAh69wvfVGN3JXzEtv+utNTuEwC5/0iKyK98XEETeWhWCq3AghoEAAaDDkxMzI4MDE2ODMyNSIMOUanvRnkwqDdUGJsKpQCLLQjbl/jNtVBUAW59r03nGIj+1G91OGD5shaGl/IzbVpaKAtKwbRQ+uZSd3uUhkc35cHIq8/ABSQa3FVYmCchox5kmg8tTGDSP8x2O2SZbiaikXXtTEtsg7FASWrtrNjtlmcvWMdOXBZ4dAmcUWX5eAVTCAzNc8duXQFBmnOscvvRrlWvjWVL3iLZHXoCK4G8HhDbGWJAPuJp6TGaGBPiBfrsla/GKLwZH6S646SBC5NdxY/IjodBKT3wMbaRPcd8njtrI2QfkPVom9QFy4+DKjJ/0Sq5Rvzr5PArJJytoCzf6cjjpqz4U2mVuQu6T4G4q5jiT6rtpN66noZvW04zipOOGKCmoZPYv70w5N7+z/I4qoPMJjXx80GOp4BNC7Ik8bRDUK+Z4ozF/P7momqg0uo0TiJtqG/ep2VviHOkEDwwU69R+LqlfS1jNm9tsopJdhO5RXxeB/80Vpp6NngiKzOUicPK5TgY3HFraYsydPZYQT/IxE6fBxZdDGOtHIeL2S7y4WSJ/il1RtuORWRhizPX2yP9Pxhd58X7aPhih3MTWrJVhHqlgHi3G9oPc4zPZjACxUOa4r66EM=" },

      { name = "DB_CLUSTER_ARN", value = "arn:aws:rds:us-east-1:913280168325:db:terraform-20260307211128196700000001" },
      { name = "DB_SECRET_ARN", value = "arn:aws:secretsmanager:us-east-1:913280168325:secret:vd2img/prod/uploader-AEZQg9" },
      { name = "DB_NAME", value = "vd2img_uploader" }
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/video-worker"
        "awslogs-region"        = "us-east-1"
        "awslogs-stream-prefix" = "ecs",
        "awslogs-create-group"  = "true"
      }
    }
  }])
}

# 3. ECS Service (Mantém o worker rodando e reagindo aos eventos)
resource "aws_ecs_service" "video_service" {
  name            = "video-service"
  cluster         = aws_ecs_cluster.video_cluster.id
  task_definition = aws_ecs_task_definition.video_task.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = data.aws_subnets.default.ids
    assign_public_ip = true
    security_groups  = [aws_security_group.worker_sg.id]
  }
}

#Auto scaling baseado na fila SQS
resource "aws_appautoscaling_target" "ecs_target" {
  max_capacity       = 5
  min_capacity       = 1
  resource_id        = "service/${aws_ecs_cluster.video_cluster.name}/${aws_ecs_service.video_service.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "ecs_policy_sqs" {
  name               = "sqs-target-tracking-policy"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs_target.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs_target.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value       = 10.0 # Tenta manter no máximo 10 mensagens por worker
    scale_in_cooldown  = 300
    scale_out_cooldown = 60

    customized_metric_specification {
      metric_name = "ApproximateNumberOfMessagesVisible"
      namespace   = "AWS/SQS"
      statistic   = "Average"
      unit        = "Count"

      dimensions {
        name  = "QueueName"
        value = var.sqs_queue_name
      }
    }
  }
}

# Security Group para o Worker
resource "aws_security_group" "worker_sg" {
  name        = "video-worker-sg"
  description = "Permite saida para S3, SQS e RDS"
  vpc_id      = data.aws_vpc.default.id
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }
  egress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}