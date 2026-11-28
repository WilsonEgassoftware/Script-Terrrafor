# TechUStart - Despliegue Automatizado de Servidor Web en Azure con Terraform

Infraestructura como Código (IaC) desarrollada con **Terraform** para provisionar de manera segura y reproducible un servidor de desarrollo Linux (Ubuntu Server) con **Apache2** en **Microsoft Azure**.

## Estructura del Proyecto

- `variables.tf`: Definición de variables parametrizables (`azure_region`, `tamano_vm`, `admin_username`, `ssh_public_key`).
- `main.tf`: Configuración principal de Terraform, proveedor `azurerm (~> 4.0)`, red virtual, grupo de seguridad (puerto 80), interfaz de red, máquina virtual Linux con `custom_data` en Base64 y `output` de IP pública.
- `terraform.tfvars.example`: Plantilla de variables para personalizar el despliegue.
- `.gitignore`: Exclusión de estados locales (`.tfstate`), binarios de `.terraform/` y archivos sensibles.

## Requisitos Previos

1. [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.5.0`
2. [Azure CLI](https://learn.microsoft.com/es-es/cli/azure/install-azure-cli) autenticado (`az login`)
3. Par de claves SSH (`ssh-keygen -t ed25519`)

## Uso

```bash
# 1. Inicializar Terraform y descargar el proveedor azurerm ~> 4.0
terraform init

# 2. Validar sintaxis y configuración
terraform validate

# 3. Previsualizar el plan de ejecución
terraform plan

# 4. Desplegar infraestructura en Azure
terraform apply -auto-approve

# 5. Verificar IP pública desplegada
terraform output public_ip_address

# 6. Eliminar recursos al finalizar las pruebas
terraform destroy -auto-approve
```
