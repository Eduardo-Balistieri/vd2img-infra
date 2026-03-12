# vd2img-infra

Infraestrutura em **Terraform** para, gerenciando serviços de autenticação, processamento de vídeos e upload.

## Estrutura

O projeto é dividido em 3 módulos principais:

### `auth/`
Serviço de autenticação da plataforma
- **app**: ECS Cluster + Task Definitions para o serviço de auth
- **database**: RDS com migrations SQL

### `uploader/`
Serviço de upload e consulta de vídeos
- **app**: ECS Cluster + Task Definitions para gerenciar uploads
- **database**: RDS com migrations SQL
- **sqs**: Filas SQS para gerenciar uploads assíncronos

### `processor/`
Processador de vídeos assíncrono
- **app**: ECS Cluster + Task Definitions para processamento de vídeos
- **sns**: Tópicos SNS para notificações de processamento

## Tecnologias

- **Terraform**: Infrastructure as Code
- **AWS**: ECS, RDS, S3, SQS, SNS
- **Backend**: S3 (armazenamento de state com criptografia)
- **Região**: us-east-1
