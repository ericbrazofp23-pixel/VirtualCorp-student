# VirtualCorp 05 - Terraform y Kea DHCP

Terraform 1.17.3
Proveedor bpg/proxmox 0.112.0

## Infraestructura

Proxmox: pve01 - 10.5.0.133
Contenedor: dhcp01 - ID 201
IP: 10.5.0.136/26
Gateway: 10.5.0.129
Bridge: vmbr0
Sistema: Debian 13
CPU: 1
RAM: 512 MB
Disco: 6 GB

## DHCP

Kea DHCPv4 2.6.3.
Siete subredes configuradas.
Siete reservas por MAC definidas.
DNS anunciado: 10.5.0.137.

## Automatizacion

Terraform crea el contenedor.
Ansible configura Kea y los relays RouterOS.
El Makefile incluye el target deploy_dhcp.

## Seguridad

Los tokens y los archivos tfstate estan excluidos de Git.
Las claves privadas SSH no se publican.

## Validaciones pendientes

- Aplicar los relays de MikroTik2.
- Comprobar leases reales y reservas con clientes.
- Verificar idempotencia completa de los relays.
- Comprobar el despliegue completo con make deploy_dhcp.

## Estado final de las pruebas

- Terraform creo correctamente dhcp01 (ID 201).
- Kea DHCP 2.6.3 esta activo y su configuracion es valida.
- Siete subredes y siete reservas por MAC configuradas.
- MikroTik0: dos relays creados.
- MikroTik1: comando de creacion ejecutado sin errores, pendiente de verificar.
- MikroTik3: dos relays creados.
- MikroTik2: dos relays pendientes por problemas de acceso SSH.
- Pruebas reales de asignacion DHCP pendientes.
- El modo promiscuo de Proxmox funciona en la sesion actual;
  falta confirmar su persistencia tras reiniciar.
