#secret version test
resource "aws_ssm_parameter" "db_password" {
  name             = "/medilab/${var.environment}/db_password"
  type             = "SecureString"
  value_wo         = var.db_password
}