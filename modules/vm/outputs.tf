output "instance_id"   { value = yandex_compute_instance.vm.id }
output "instance_name" { value = yandex_compute_instance.vm.name }
output "nat_ip"        { value = yandex_compute_instance.vm.network_interface[0].nat_ip_address }
output "internal_ip"   { value = yandex_compute_instance.vm.network_interface[0].ip_address }