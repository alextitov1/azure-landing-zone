output "servers" {
  description = "VM names, host names, public and private IP addresses, and resource IDs."
  value = {
    for name, server in module.server : name => {
      name               = server.name
      computer_name      = local.config.servers[name].computer_name
      public_ip_address  = one(values(server.public_ips)).ip_address
      private_ip_address = one(values(server.network_interfaces)).private_ip_address
      resource_id        = server.resource_id
    }
  }
}
