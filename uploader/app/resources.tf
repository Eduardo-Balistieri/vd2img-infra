provider "aws" {
  region = "us-east-1" 
}

terraform {
  backend "s3" {
    bucket  = "terraformstate-vd2img"
    key     = "infra/prod/vd2img_uploader/app/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}

resource "aws_ecs_cluster" "main" {
  name = "ecs_cluster_vd2img_uploader"
}

resource "aws_ecs_task_definition" "vd2img_uploader_app" {
  family                   = "vd2img_uploader"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "1024"
  memory                   = "2048"
  execution_role_arn       = data.aws_iam_role.lab_role.arn

  container_definitions = jsonencode([
    {
      name      = "vd2img_uploader_container"
      image     = var.dh_image
      essential = true
      portMappings = [
        {
          containerPort = 3000
          hostPort      = 3000
        }
      ]
      environment = [
        { name = "POSTGRES_URL", value = var.postgres_url },
        { name = "AWS_REGION", value = var.aws_region },
        { name = "AWS_ACCESS_KEY_ID", value = var.aws_access_key_id },
        { name = "AWS_SECRET_ACCESS_KEY", value = var.aws_secret_access_key },
        { name = "AWS_SESSION_TOKEN", value = var.aws_session_token },
        { name = "S3_BUCKET_NAME", value = var.s3_bucket_name },
        { name = "SQS_QUEUE_URL", value = var.sqs_queue_url },
        { name = "AUTH_SERVICE_URL", value = var.auth_service_url } ,
        { name = "AUTH_VALIDATE_ENDPOINT", value = var.auth_validate_endpoint },
        { name = "NODE_TLS_REJECT_UNAUTHORIZED", value = "0" }
      ]
      # Configuração de logs
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/vd2img_uploader"
          "awslogs-region"        = "us-east-1" 
          "awslogs-stream-prefix" = "ecs"
          "awslogs-create-group"  = "true"
        }
      }
    }
  ])
}

# --- Load Balancer Resources ---

resource "aws_lb" "main" {
  name               = "alb-vd2img-uploader"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = data.aws_subnets.default.ids
}

resource "aws_lb_target_group" "main" {
  name        = "tg-vd2img-uploader"
  port        = 3000 # Porta do container
  protocol    = "HTTP"
  vpc_id      = data.aws_vpc.default.id
  target_type = "ip" # Obrigatório para Fargate 

  health_check {
    path                = "/health" # Ajuste para seu endpoint de health check
    port                = 3000
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }
}

# --- ECS Service (Atualizado) ---

resource "aws_ecs_service" "main" {
  name            = "ecs_service_vd2img_uploader"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.vd2img_uploader_app.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  # Vincula o serviço ao Target Group do Load Balancer
  load_balancer {
    target_group_arn = aws_lb_target_group.main.arn
    container_name   = "vd2img_uploader_container" # Deve ser igual ao nome no container_definitions
    container_port   = 3000
  }

  network_configuration {
    subnets          = data.aws_subnets.default.ids
    assign_public_ip = true # Mantido como true para baixar a imagem do Docker Hub no Lab 
    security_groups  = [aws_security_group.ecs_sg.id]
  }

  depends_on = [aws_lb_listener.http]
}

# SG para o Load Balancer (Aberto para a Internet)
resource "aws_security_group" "alb_sg" {
  name   = "sg_alb_vd2img_uploader"
  vpc_id = data.aws_vpc.default.id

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

# SG para o ECS (Aceita tráfego apenas do SG do ALB)
resource "aws_security_group" "ecs_sg" {
  name   = "sg_vd2img_uploader"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id] # Segurança: Apenas tráfego do ALB
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}