# Actividad 4 - DHCP con Kea

## Infraestructura

Servidor Proxmox: pve01 - 10.5.0.133
Contenedor DHCP: dhcp01
ID del contenedor: 201
IP del servidor DHCP: 10.5.0.136
Puerta de enlace: 10.5.0.129
DNS entregado: 10.5.0.137

He utilizado Terraform para crear el contenedor LXC
y Ansible para instalar y configurar Kea DHCP.

## Desplegar DHCP

Desde la raíz del proyecto:

    make deploy_dhcp

## Terraform

Entrar en el directorio:

    cd ~/VirtualCorp-student/infrastructure/terraform/proxmox

Inicializar:

    terraform init

Comprobar configuración:

    terraform validate

Ver los cambios previstos:

    terraform plan

Aplicar cambios:

    terraform apply

Ver los recursos administrados:

    terraform state list

## Administrar el contenedor

Entrar a Proxmox:

    ssh root@10.5.0.133

Los siguientes comandos se ejecutan dentro de Proxmox.

Ver contenedores:

    pct list

Arrancar DHCP:

    pct start 201

Apagar DHCP:

    pct shutdown 201

Entrar al contenedor DHCP:

    pct enter 201

Consultar recursos:

    pct config 201

## Comandos dentro de dhcp01

Ver el estado de Kea:

    systemctl status kea-dhcp4-server

Reiniciar Kea:

    systemctl restart kea-dhcp4-server

Activar Kea al arrancar:

    systemctl enable kea-dhcp4-server

Ver registros:

    journalctl -u kea-dhcp4-server -n 50

Ver las últimas concesiones:

    journalctl -u kea-dhcp4-server | grep DHCPACK

Comprobar sintaxis de Kea:

    kea-dhcp4 -t /etc/kea/kea-dhcp4.conf

Ver el archivo de configuración:

    cat /etc/kea/kea-dhcp4.conf

## Modificar DHCP

Las configuraciones permanentes se modifican
en los archivos Ansible del proyecto.

Archivo de redes:

    nano automation/ansible/group_vars/dhcp_networks.yml

Archivo de reservas:

    nano automation/ansible/group_vars/dhcp_reservations.yml

Archivo de relays:

    nano automation/ansible/group_vars/dhcp_relays.yml

Estos comandos nano se ejecutan desde la raíz
del proyecto en Ubuntu.

Después de cambiar la configuración:

    make deploy_dhcp

No es necesario editar manualmente Kea dentro del
contenedor si se utiliza el despliegue Ansible.

## DHCP Relay en MikroTik

Consultar relays:

    /ip dhcp-relay print detail

Activar relay:

    /ip dhcp-relay enable numbers=ID

Desactivar relay:

    /ip dhcp-relay disable numbers=ID

Cambiar el servidor de un relay:

    /ip dhcp-relay set numbers=ID dhcp-server=10.5.0.136

Cambiar su interfaz:

    /ip dhcp-relay set numbers=ID interface=ether4

El ID debe sustituirse por el identificador real.

## Redes DHCP

Planta baja: 10.5.0.0/25
Privada: 10.5.0.128/26
DMZ: 10.5.0.192/27
Planta 1: 10.5.1.0/24
Planta 2: 10.5.2.0/24
Planta 3: 10.5.3.0/25
Dirección: 10.5.3.128/25

## Reservas importantes

printer0: 10.5.0.65
printer1: 10.5.1.65
printer2: 10.5.2.65
printer3: 10.5.3.65

dhcp01: 10.5.0.136
dns01: 10.5.0.137

Una reserva DHCP relaciona la dirección MAC
del dispositivo con una IP concreta.

## Comprobar DHCP en un cliente Debian

Consultar direcciones:

    ip -br address

Consultar puerta de enlace:

    ip route

Consultar DNS:

    cat /etc/resolv.conf

Consultar la configuración de una interfaz:

    ip address show

## Teoría

DHCP:
Asigna automáticamente direcciones IP y otros
parámetros de red.

DORA:
Discover, Offer, Request y Acknowledgment.

Discover:
El cliente busca un servidor DHCP.

Offer:
El servidor ofrece una dirección IP.

Request:
El cliente solicita utilizar esa IP.

ACK:
El servidor confirma la concesión.

Pool:
Conjunto de direcciones que DHCP puede repartir.

Lease:
Concesión temporal de una dirección IP.

Reserva:
Asociación entre una MAC y una IP fija.

DHCP Relay:
Reenvía peticiones DHCP entre diferentes redes.

Kea:
Programa utilizado como servidor DHCP.

DHCP utiliza UDP 67 en el servidor
y UDP 68 en los clientes.

