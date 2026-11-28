# 1. Bloque de Configuración de Terraform
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# 2. Proveedor (Provider)
provider "azurerm" {
  features {}
}

# 3. Grupo de Recursos
resource "azurerm_resource_group" "techustart_rg" {
  name     = "rg-techustart-dev"
  location = var.azure_region
}

# 4. Red Básica (VNet, Subnet y Public IP)
resource "azurerm_virtual_network" "techustart_vnet" {
  name                = "vnet-techustart-dev"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.techustart_rg.location
  resource_group_name = azurerm_resource_group.techustart_rg.name
}

resource "azurerm_subnet" "techustart_subnet" {
  name                 = "snet-techustart-web"
  resource_group_name  = azurerm_resource_group.techustart_rg.name
  virtual_network_name = azurerm_virtual_network.techustart_vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "techustart_pip" {
  name                = "pip-techustart-vm"
  location            = azurerm_resource_group.techustart_rg.location
  resource_group_name = azurerm_resource_group.techustart_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# 5. Grupo de Seguridad de Red (NSG) - Solo puerto 80 HTTP entrante
resource "azurerm_network_security_group" "techustart_nsg" {
  name                = "nsg-techustart-http"
  location            = azurerm_resource_group.techustart_rg.location
  resource_group_name = azurerm_resource_group.techustart_rg.name

  security_rule {
    name                       = "Allow-HTTP-Inbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# 6. Interfaz de Red (NIC) + Asociación al NSG
resource "azurerm_network_interface" "techustart_nic" {
  name                = "nic-techustart-vm"
  location            = azurerm_resource_group.techustart_rg.location
  resource_group_name = azurerm_resource_group.techustart_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.techustart_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.techustart_pip.id
  }
}

resource "azurerm_network_interface_security_group_association" "techustart_nic_nsg" {
  network_interface_id      = azurerm_network_interface.techustart_nic.id
  network_security_group_id = azurerm_network_security_group.techustart_nsg.id
}

# 7. Máquina Virtual Linux (Ubuntu Server + SSH + custom_data en Base64)
resource "azurerm_linux_virtual_machine" "techustart_vm" {
  name                = "vm-techustart-dev"
  location            = azurerm_resource_group.techustart_rg.location
  resource_group_name = azurerm_resource_group.techustart_rg.name
  size                = var.tamano_vm
  admin_username      = var.admin_username

  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  network_interface_ids = [
    azurerm_network_interface.techustart_nic.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  custom_data = base64encode(<<-EOF
    #!/bin/bash
    set -e
    apt-get update -y
    apt-get install -y apache2
    systemctl enable apache2
    systemctl start apache2
  EOF
  )
}

# 8. Output de la IP Pública
output "public_ip_address" {
  description = "Dirección IP pública asignada a la VM de TechUStart."
  value       = azurerm_public_ip.techustart_pip.ip_address
}
