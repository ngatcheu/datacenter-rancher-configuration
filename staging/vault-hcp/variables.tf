variable "aws_tag_owner" {
  description = "OWNER TAG"
  type        = string
  default     = "jonathan.exposito@sacem.fr"
}



variable "aws_app_code" {
  description = "value"
  type        = string
  default     = "vault"
}

variable "aws_criticity" {
  description = "Niveau de criticité"
  type        = number
  default     = 1
}

variable "aws_note" {
  type        = string
  description = "n'importe quel commentaire pouvant aider à comprendre la fonction ou"
  default     = "sm pour le stockage de la clé d'administration de vault"
}

variable "aws_bu_name" {
  description = "value"
  type        = string
  default     = "TRAIN-PLT-USINE-LOGICIELLE"
}

variable "aws_tag_support" {
  description = "value"
  type        = string
  default     = "hermann.yemdjeu"
}

variable "aws_creator" {
  description = "value"
  type        = string
  default     = "jonathan.exposito@sacem.fr"
}

