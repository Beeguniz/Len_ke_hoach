output "vm_public_ips" {
  description = "Public IP của các máy ảo"
  value       = { for k, v in azurerm_public_ip.pip : k => v.ip_address }
}
