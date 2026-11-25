resource "aws_ssm_parameter" "message_acceuil" {
  name  = "/medilab/${var.environment}/message_acceuil"
  type  = "String"
  value = "Bienvenue sur Medilab"
}