variable "db_password" {
  description = "Mot de passe"
  type        = string
  ephemeral   = true
}

resource "aws_ssm_parameter" "db_password" {
  name             = "/medilab/${var.environment}/db_password"
  type             = "SecureString"
  value_wo         = var.db_password
  value_wo_version = 1

}