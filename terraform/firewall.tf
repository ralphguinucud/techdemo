resource "azurerm_public_ip" "firewall" {
  name                = "pip-fw-aks"
  location            = azurerm_resource_group.aks.location
  resource_group_name = azurerm_resource_group.aks.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_public_ip" "firewall_mgmt" {
  name                = "pip-fw-mgmt-aks"
  location            = azurerm_resource_group.aks.location
  resource_group_name = azurerm_resource_group.aks.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_firewall" "aks" {
  name                = var.firewall_name
  location            = azurerm_resource_group.aks.location
  resource_group_name = azurerm_resource_group.aks.name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Basic"
  tags                = var.tags

  ip_configuration {
    name                 = "fw-ip-config"
    subnet_id            = azurerm_subnet.firewall.id
    public_ip_address_id = azurerm_public_ip.firewall.id
  }

  management_ip_configuration {
    name                 = "fw-mgmt-ip-config"
    subnet_id            = azurerm_subnet.firewall_mgmt.id
    public_ip_address_id = azurerm_public_ip.firewall_mgmt.id
  }
}

resource "azurerm_firewall_network_rule_collection" "aks_network_rules" {
  name                = "aks-network-rules"
  azure_firewall_name = azurerm_firewall.aks.name
  resource_group_name = azurerm_resource_group.aks.name
  priority            = 100
  action              = "Allow"

  # REQUIRED DNS 
  rule {
    name                  = "allow-dns"
    source_addresses      = [var.aks_subnet_cidr]
    destination_ports     = ["53"]
    destination_addresses = ["*"]
    protocols             = ["UDP", "TCP"]
  }

  # REQUIRED NTP
  rule {
    name                  = "allow-ntp"
    source_addresses      = [var.aks_subnet_cidr]
    destination_ports     = ["123"]
    destination_addresses = ["*"]
    protocols             = ["UDP"]
  }

 
  rule {
    name                  = "allow-tunnel-udp"
    source_addresses      = [var.aks_subnet_cidr]
    destination_ports     = ["1194"]
    destination_addresses = ["AzureCloud.${replace(var.location, " ", "")}"]
    protocols             = ["UDP"]
  }


  rule {
    name                  = "allow-tunnel-tcp"
    source_addresses      = [var.aks_subnet_cidr]
    destination_ports     = ["9000"]
    destination_addresses = ["AzureCloud.${replace(var.location, " ", "")}"]
    protocols             = ["TCP"]
  }


  rule {
    name                  = "allow-api-server"
    source_addresses      = [var.aks_subnet_cidr]
    destination_ports     = ["443"]
    destination_addresses = ["AzureCloud.${replace(var.location, " ", "")}"]
    protocols             = ["TCP"]
  }
}


# Required AKS FQDNs
resource "azurerm_firewall_application_rule_collection" "aks_required" {
  name                = "aks-required-fqdns"
  azure_firewall_name = azurerm_firewall.aks.name
  resource_group_name = azurerm_resource_group.aks.name
  priority            = 200
  action              = "Allow"


  rule {
    name = "aks-api-server"
    source_addresses = [var.aks_subnet_cidr]
    target_fqdns     = ["*.hcp.${replace(lower(var.location), " ", "")}.azmk8s.io"]
    protocol {
      port = "443"
      type = "Https"
    }
  }


  rule {
    name = "mcr"
    source_addresses = [var.aks_subnet_cidr]
    target_fqdns = [
      "mcr.microsoft.com",
      "*.data.mcr.microsoft.com",
      "mcr-0001.mcr-msedge.net"
    ]
    protocol {
      port = "443"
      type = "Https"
    }
  }


  rule {
    name = "azure-management"
    source_addresses = [var.aks_subnet_cidr]
    target_fqdns     = ["management.azure.com"]
    protocol {
      port = "443"
      type = "Https"
    }
  }

  rule {
    name = "aad-auth"
    source_addresses = [var.aks_subnet_cidr]
    target_fqdns     = ["login.microsoftonline.com"]
    protocol {
      port = "443"
      type = "Https"
    }
  }

  rule {
    name = "packages-microsoft"
    source_addresses = [var.aks_subnet_cidr]
    target_fqdns     = ["packages.microsoft.com"]
    protocol {
      port = "443"
      type = "Https"
    }
  }

  rule {
    name = "aks-binaries"
    source_addresses = [var.aks_subnet_cidr]
    target_fqdns = [
      "acs-mirror.azureedge.net",
      "packages.aks.azure.com"
    ]
    protocol {
      port = "443"
      type = "Https"
    }
  }
}

resource "azurerm_firewall_application_rule_collection" "aks_optional" {
  name                = "aks-optional-fqdns"
  azure_firewall_name = azurerm_firewall.aks.name
  resource_group_name = azurerm_resource_group.aks.name
  priority            = 300
  action              = "Allow"

  rule {
    name = "ubuntu-security-updates"
    source_addresses = [var.aks_subnet_cidr]
    target_fqdns = [
      "security.ubuntu.com",
      "azure.archive.ubuntu.com",
      "changelogs.ubuntu.com"
    ]
    protocol {
      port = "80"
      type = "Http"
    }
  }

  rule {
    name = "ubuntu-snapshots"
    source_addresses = [var.aks_subnet_cidr]
    target_fqdns     = ["snapshot.ubuntu.com"]
    protocol {
      port = "443"
      type = "Https"
    }
  }
}
