# Actividad 3 - Ansible y VPN WireGuard

## Infraestructura

En esta actividad utilicé Ansible para automatizar
el arranque y apagado de los cuatro routers MikroTik.

También configuré una VPN WireGuard en mikrotik0
para acceder remotamente a las redes autorizadas.

Datos de la VPN:
- Router VPN: mikrotik0
- Red: 10.5.10.0/24
- Servidor: 10.5.10.1
- Cliente: 10.5.10.2
- Puerto: UDP 51820

## Ansible

Ansible permite configurar equipos automáticamente
mediante archivos YAML llamados playbooks.

Inventario: contiene los equipos que administra Ansible.
Playbook: contiene las tareas que se ejecutan.
Rol: agrupa tareas relacionadas.
Variable: valor que puedo cambiar sin modificar las tareas.
Idempotencia: repetir una configuración sin crear duplicados.

## Comandos de Ansible

Entrar en el directorio:

    cd ~/VirtualCorp-student/automation/ansible

Mostrar el inventario:

    ansible-inventory -i inventories/lab.yml --graph

Comprobar sintaxis:

    ansible-playbook -i inventories/lab.yml \
      playbooks/configure_wireguard.yml --syntax-check

Arrancar los routers:

    ansible-playbook -i inventories/lab.yml \
      playbooks/start_routers.yml

Apagar los routers:

    ansible-playbook -i inventories/lab.yml \
      playbooks/stop_routers.yml

Configurar WireGuard:

    ansible-playbook -i inventories/lab.yml \
      playbooks/configure_wireguard.yml

## Activar y desactivar la VPN desde Ubuntu

Ver configuraciones WireGuard instaladas:

    sudo ls /etc/wireguard/

Ver túneles activos:

    sudo wg show

Activar la VPN:

    sudo wg-quick up NOMBRE_TUNEL

Desactivar la VPN:

    sudo wg-quick down NOMBRE_TUNEL

NOMBRE_TUNEL es el nombre del archivo .conf
sin la extensión.

Por ejemplo, si existe vcorp-client.conf:

    sudo wg-quick up vcorp-client

    sudo wg-quick down vcorp-client

Estos dos últimos comandos son ejemplos.
Tengo que utilizar el nombre real del túnel.

## Comandos WireGuard dentro de MikroTik

Entrar desde Ubuntu a mikrotik0:

    ssh -i ~/.ssh/vcorp_sysadmin \
      -p 2200 sysadmin@127.0.0.1

Ver interfaces WireGuard:

    /interface wireguard print

Ver detalles de WireGuard:

    /interface wireguard print detail

Ver clientes VPN autorizados:

    /interface wireguard peers print detail

Ver direcciones IP:

    /ip address print

Ver reglas del firewall:

    /ip firewall filter print

Ver reglas NAT:

    /ip firewall nat print

## Modificar WireGuard en MikroTik

Ver los identificadores de las interfaces:

    /interface wireguard print

Cambiar el puerto de una interfaz existente:

    /interface wireguard set numbers=ID \
      listen-port=51821

Desactivar una interfaz WireGuard:

    /interface wireguard disable numbers=ID

Activar una interfaz WireGuard:

    /interface wireguard enable numbers=ID

Ver los peers:

    /interface wireguard peers print

Desactivar un peer:

    /interface wireguard peers disable numbers=ID

Activar un peer:

    /interface wireguard peers enable numbers=ID

Cambiar las IP permitidas de un peer:

    /interface wireguard peers set numbers=ID \
      allowed-address=10.5.10.2/32

Los cambios de puerto requieren actualizar también
la configuración del cliente y el reenvío UDP.

Los cambios hechos directamente en MikroTik deben
incorporarse a Ansible para conservar la configuración
cuando vuelva a ejecutar el playbook.

## Modificar la VPN desde Ansible

Archivo de variables:

    automation/ansible/group_vars/all/wireguard.yml

Editar desde la raíz del proyecto:

    nano automation/ansible/group_vars/all/wireguard.yml

En este archivo se encuentran los parámetros
utilizados para configurar WireGuard.

Después de modificar las variables puedo volver
a ejecutar el playbook de configuración.

## Firewall de la VPN

Ver las reglas:

    /ip firewall filter print

Ver detalles:

    /ip firewall filter print detail

Desactivar una regla:

    /ip firewall filter disable numbers=ID

Activar una regla:

    /ip firewall filter enable numbers=ID

La cadena input controla el tráfico destinado
al propio router.

La cadena forward controla el tráfico que pasa
por el router hacia otras redes.

En VirtualCorp el cliente VPN solamente debe
acceder a las redes autorizadas.

## Comprobar la conexión VPN

Desde Ubuntu:

    sudo wg show

Comprobar la IP del servidor VPN:

    ping -c 4 10.5.10.1

Consultar la ruta hacia un servidor:

    ip route get 10.5.0.133

Consultar las interfaces de red:

    ip -br address

Dentro de MikroTik:

    /interface wireguard peers print detail

El handshake indica que los dos extremos
han conseguido comunicarse.

Tener handshake no garantiza que todas las redes
sean accesibles: también influyen las rutas
y las reglas del firewall.

## Teoría

VPN:
Conexión privada y cifrada a través de otra red.

WireGuard:
Tecnología utilizada para crear la VPN.

Túnel VPN:
Conexión lógica por la que viajan los datos cifrados.

Clave privada:
Clave secreta que no se debe compartir.

Clave pública:
Clave que se intercambia para identificar
a los extremos de la VPN.

Peer:
Dispositivo autorizado para conectarse
a una interfaz WireGuard.

AllowedIPs:
Define las direcciones asociadas a un peer
y participa en la selección del tráfico del túnel.

Endpoint:
Dirección y puerto utilizados para llegar
al otro extremo de la VPN.

UDP:
Protocolo de transporte utilizado por WireGuard.

SSH:
Permite administrar un equipo mediante
una terminal remota cifrada.

## Archivos importantes

automation/ansible/inventories/lab.yml

automation/ansible/playbooks/start_routers.yml

automation/ansible/playbooks/stop_routers.yml

automation/ansible/playbooks/configure_wireguard.yml

automation/ansible/roles/start_vm/

automation/ansible/roles/stop_vm/

automation/ansible/roles/wireguard_server/

automation/ansible/roles/wireguard_client/

automation/ansible/group_vars/all/wireguard.yml

