# Actividad 4 - Estado del despliegue DHCP

## Completado
- Contenedor LXC dhcp01 creado con Terraform.
- Terraform plan: sin cambios pendientes.
- Kea DHCP activo con siete redes.
- Reservas DHCP configuradas.
- Concesion DHCP de printer0 comprobada (10.5.0.65).
- Kea idempotente: changed=0.
- Siete relays DHCP configurados y habilitados.
- Ansible idempotente en MikroTik0 y MikroTik3.
- Codigo publicado en GitHub.

## Pendiente
- Resolver el acceso SSH automatizado a MikroTik1 y MikroTik2.
- Validar la idempotencia de estos dos routers.
- Conseguir que make deploy_dhcp finalice sin errores.

## Incidencia
La conexion SSH mediante Ansible a MikroTik1 y MikroTik2
falla por timeout, tanto con Paramiko como con pylibssh.
Los relays DHCP de ambos routers se han configurado
manualmente y estan habilitados.
