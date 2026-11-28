variable "azure_region" {
  description = "Región de Azure donde se desplegarán los recursos."
  type        = string
  default     = "eastus"
}

variable "tamano_vm" {
  description = "Tamaño (SKU) de la máquina virtual Linux en Azure."
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Nombre de usuario administrador para acceso SSH."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "Clave pública SSH en formato OpenSSH (ej. ssh-ed25519 AAAA...)."
  type        = string
  default     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExampleKeyReplaceWithYourOwnPublicKey techustart-dev"
}
