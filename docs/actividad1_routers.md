# Actividad 1 - Routers MikroTik

## Infraestructura

Mi delegación es la 05 y utiliza la red 10.5.0.0/16.

He desplegado cuatro routers MikroTik:
- mikrotik0: salida a Internet y conexión con los demás routers.
- mikrotik1: red general de planta baja.
- mikrotik2: plantas 1 y 2.
- mikrotik3: planta 3, dirección y red privada.

## Comandos desde Ubuntu

Ver las máquinas:
    VBoxManage list vms

Ver las máquinas encendidas:
    VBoxManage list runningvms

Arrancar un router:
    VBoxManage startvm mikrotik0 --type gui

Arrancar sin ventana:
    VBoxManage startvm mikrotik0 --type headless

Consultar una máquina:
    VBoxManage showvminfo mikrotik0

Apagar ordenadamente:
    VBoxManage controlvm mikrotik0 acpipowerbutton

Desplegar los routers:
    make deploy-routers

Entrar por SSH a mikrotik0:
    ssh -i ~/.ssh/vcorp_sysadmin -p 2200 sysadmin@127.0.0.1

## Comandos dentro de MikroTik

Ver interfaces:
    /interface print

Ver direcciones IP:
    /ip address print

Ver rutas:
    /ip route print

Ver reglas del firewall:
    /ip firewall filter print

Ver NAT:
    /ip firewall nat print

Ver configuración completa:
    /export

Comprobar otro router:
    /ping 10.5.0.226

Comprobar Internet:
    /ping 8.8.8.8

## Modificar direcciones IP

Ver identificadores:
    /ip address print detail

Añadir una IP:
    /ip address add address=10.5.1.10/24 interface=ether4

Cambiar una IP existente:
    /ip address set numbers=ID address=NUEVA_IP/PREFIJO

Eliminar una IP:
    /ip address remove numbers=ID

## Modificar rutas

Añadir una ruta:
    /ip route add dst-address=RED/PREFIJO gateway=IP_GATEWAY

Ver las rutas:
    /ip route print detail

Eliminar una ruta:
    /ip route remove numbers=ID

## Modificar firewall

Ver reglas:
    /ip firewall filter print

Desactivar una regla:
    /ip firewall filter disable numbers=ID

Activar una regla:
    /ip firewall filter enable numbers=ID

Eliminar una regla:
    /ip firewall filter remove numbers=ID

## Modificar NAT

Ver NAT:
    /ip firewall nat print

Añadir NAT de salida:
    /ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade

Eliminar una regla NAT:
    /ip firewall nat remove numbers=ID

## Direccionamiento

Router0:
    10.5.0.225/30
    10.5.0.193/27

Router1:
    10.5.0.226/30
    10.5.0.229/30
    10.5.0.1/25

Router2:
    10.5.0.230/30
    10.5.0.233/30
    10.5.1.1/24
    10.5.2.1/24

Router3:
    10.5.0.234/30
    10.5.3.1/25
    10.5.0.129/26
    10.5.3.129/25

## Teoría

Router: conecta redes diferentes.

Gateway: dirección del router para salir de una red.

NAT: traduce direcciones IP para permitir la salida a Internet.

Firewall: permite o bloquea conexiones.

RIP: protocolo de enrutamiento dinámico.

SSH: permite administrar equipos remotamente de forma cifrada.

Los enlaces /30 tienen dos direcciones IP utilizables.

Los comandos con ID, NUEVA_IP o IP_GATEWAY necesitan
sustituir esos valores antes de ejecutarlos.

Los cambios manuales deben reflejarse también en
los scripts para que se conserven al redesplegar.
