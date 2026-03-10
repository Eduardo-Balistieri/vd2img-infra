provider "aws" {
  region = "us-east-1" 
}

terraform {
  backend "s3" {
    bucket  = "terraformstate-vd2img"
    key     = "infra/prod/vd2img_auth/app/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}

resource "aws_ecs_cluster" "main" {
  name = "ecs_cluster_vd2img_auth"
}

resource "aws_ecs_task_definition" "vd2img_auth_app" {
  family                   = "vd2img_auth"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "1024"
  memory                   = "2048"
  execution_role_arn       = data.aws_iam_role.lab_role.arn

  container_definitions = jsonencode([
    {
      name      = "vd2img_auth_container"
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
        { name = "JWT_SECRET",   value = var.jwt_secret },
      ]
      # Configuração de logs
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/vd2img_auth"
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
  name               = "alb-vd2img-auth"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = data.aws_subnets.default.ids # Usa as subnets default [cite: 5, 7]
}

resource "aws_lb_target_group" "main" {
  name        = "tg-vd2img-auth"
  port        = 3000 # Porta do container [cite: 3]
  protocol    = "HTTP"
  vpc_id      = data.aws_vpc.default.id
  target_type = "ip" # Obrigatório para Fargate 

  health_check {
    path                = "/" # Ajuste para seu endpoint de health check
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
  name            = "ecs_service_vd2img_auth"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.vd2img_auth_app.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  # Vincula o serviço ao Target Group do Load Balancer
  load_balancer {
    target_group_arn = aws_lb_target_group.main.arn
    container_name   = "vd2img_auth_container" # Deve ser igual ao nome no container_definitions [cite: 3]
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
  name   = "sg_alb_vd2img_auth"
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
  name   = "sg_vd2img_auth"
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