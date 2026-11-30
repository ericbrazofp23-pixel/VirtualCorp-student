# VirtualCorp - Actividad 3

Delegacion: 05

## Automatizacion con Ansible

Se han creado los roles start_vm y stop_vm para controlar
los cuatro routers MikroTik mediante VirtualBox.

Los playbooks de inicio y apagado se han probado dos veces.
La segunda ejecucion termino con changed=0 y failed=0.

## VPN WireGuard

Servidor: mikrotik0
Interfaz: wg-vcorp
Red VPN: 10.5.10.0/24
Servidor: 10.5.10.1/24
Cliente: 10.5.10.2/32
Puerto: UDP 51820
Endpoint de laboratorio: 127.0.0.1:51820

Redes autorizadas:
- 10.5.10.0/24
- 10.5.0.192/27

La configuracion utiliza un tunel dividido.

## Pruebas realizadas

- Conexion Ansible a MikroTik0: correcta.
- Creacion automatica de interfaz, IP y peer: correcta.
- Idempotencia de WireGuard: changed=0.
- Idempotencia del firewall: changed=0.
- Reenvio UDP de VirtualBox: correcto.
- Handshake WireGuard: correcto.
- Ping a 10.5.10.1: 4/4 respuestas.
- Ping a 10.5.0.193: 4/4 respuestas.
- Internet fuera del tunel VPN: correcto.
- Bloqueo SSH al router por VPN: correcto, 3 paquetes bloqueados.

## Pruebas pendientes

- websrv no responde en 10.5.0.197 porque tiene una IP
  automatica 169.254.x.x en lugar de la IP de la DMZ.
- Acceso real a un equipo de la DMZ no validado.
- Persistencia tras reiniciar mikrotik0 no comprobada.
- Bloqueo efectivo de redes internas no autorizadas pendiente
  de una prueba de trafico a traves del tunel.

## Seguridad

Las claves privadas y los archivos de configuracion del
cliente se almacenan en artifacts/vpn, excluido de Git.
No se incluyen contrasenas ni claves privadas en el repositorio.
