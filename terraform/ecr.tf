resource "aws_ecr_repository" "app" {
  name         = "lms-app"
  force_delete = true
}