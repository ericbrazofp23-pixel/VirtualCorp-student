# Actividad 2 - Infraestructura VirtualCorp

## Infraestructura

En esta actividad desplegué las máquinas virtuales de
la delegación 05 utilizando VirtualBox y Proxmox.

Utilicé Debian 13 para las máquinas y creé plantillas
para generar clones enlazados.

Los clones enlazados comparten el disco base de la
plantilla y solo guardan sus propios cambios.

## Comandos de VirtualBox

Ver todas las máquinas:
    VBoxManage list vms

Ver máquinas encendidas:
    VBoxManage list runningvms

Arrancar la máquina de la planta 2:
    VBoxManage startvm dev3 --type gui

Arrancar la impresora de la planta 2:
    VBoxManage startvm printer2 --type gui

Arrancar un equipo de dirección:
    VBoxManage startvm direccio1 --type gui

Arrancar sin abrir ventana:
    VBoxManage startvm dev3 --type headless

Consultar información:
    VBoxManage showvminfo dev3

Apagar una máquina:
    VBoxManage controlvm dev3 acpipowerbutton

## Modificar máquinas virtuales

Primero tengo que apagar la máquina.

Cambiar RAM de dev3 a 3 GB:
    VBoxManage modifyvm dev3 --memory 3072

Cambiar CPU a 2 núcleos:
    VBoxManage modifyvm dev3 --cpus 2

Cambiar memoria de vídeo:
    VBoxManage modifyvm dev3 --vram 64

Cambiar el adaptador 1 a NAT:
    VBoxManage modifyvm dev3 --nic1 nat

Cambiar el adaptador 1 a una red interna:
    VBoxManage modifyvm dev3 --nic1 intnet
    VBoxManage modifyvm dev3 --intnet1 pl2

Hay que comprobar la red correcta antes de modificar
los adaptadores para no perder la conectividad.

## Despliegue automático

Desde la raíz del proyecto:

    make download-isos
    make create_templates
    make deploy_equipment

Consultar objetivos:
    make help

Inventario de equipos:
    configs/equipment.conf

Editar inventario:
    nano configs/equipment.conf

Si cambio RAM, CPU o red de una máquina en el inventario,
el cambio se aplica cuando el script correspondiente
vuelve a configurar o desplegar el equipo.

## Proxmox

Máquina: pve01
IP: 10.5.0.133
Web: https://10.5.0.133:8006

Acceder por SSH:
    ssh root@10.5.0.133

Los comandos siguientes se ejecutan dentro de Proxmox.

Mostrar contenedores:
    pct list

Arrancar DHCP:
    pct start 201

Arrancar DNS:
    pct start 202

Apagar un contenedor:
    pct shutdown 201

Entrar en DHCP:
    pct enter 201

Entrar en DNS:
    pct enter 202

Consultar configuración:
    pct config 201

## Modificar recursos de contenedores

Modificar RAM del contenedor 201 a 1024 MB:
    pct set 201 --memory 1024

Modificar CPU:
    pct set 201 --cores 2

Estas órdenes cambian recursos en Proxmox.
Como los contenedores DHCP y DNS están gestionados
con Terraform, los cambios permanentes deben hacerse
en los archivos Terraform para evitar diferencias.

## Redes

Planta baja general: 10.5.0.0/25
Privada: 10.5.0.128/26
DMZ: 10.5.0.192/27
Planta 1: 10.5.1.0/24
Planta 2: 10.5.2.0/24
Planta 3: 10.5.3.0/25
Dirección: 10.5.3.128/25

## Teoría

VirtualBox: permite crear máquinas virtuales.

Proxmox: permite gestionar máquinas virtuales y
contenedores desde un servidor.

Plantilla: máquina base preparada para crear copias.

Clon enlazado: comparte el disco de la plantilla y
almacena sus propios cambios.

LXC: contenedor Linux que comparte el kernel del host.

Virtualización anidada: ejecutar virtualización dentro
de otra máquina virtual.

