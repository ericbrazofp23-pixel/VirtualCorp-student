# Actividad 5 - DNS con BIND9

## Infraestructura

En esta actividad he creado el servidor DNS de VirtualCorp.

Servidor Proxmox: pve01
IP Proxmox: 10.5.0.133

Contenedor DNS: dns01
ID: 202
IP DNS: 10.5.0.137
Gateway: 10.5.0.129

Utilicé Terraform para crear el contenedor LXC
y Ansible para instalar y configurar BIND9.

El servidor DHCP Kea entrega la dirección
10.5.0.137 como DNS a los clientes.

## Desplegar DNS

Desde la raíz del proyecto:

    make deploy_dns

Este comando aplica la infraestructura y
la configuración preparada con Terraform y Ansible.

## Administrar Proxmox y DNS

Entrar a Proxmox desde Ubuntu:

    ssh root@10.5.0.133

Los siguientes comandos se ejecutan en Proxmox.

Ver contenedores:

    pct list

Arrancar el DNS:

    pct start 202

Apagar el DNS:

    pct shutdown 202

Reiniciar el contenedor DNS:

    pct reboot 202

Entrar en la consola del DNS:

    pct enter 202

Ver su configuración:

    pct config 202

## Administrar BIND9

Los siguientes comandos se ejecutan dentro de dns01.

Ver el estado del DNS:

    systemctl status named

Arrancar BIND9:

    systemctl start named

Detener BIND9:

    systemctl stop named

Reiniciar BIND9:

    systemctl restart named

Recargar la configuración:

    systemctl reload named

Activar BIND9 al arrancar:

    systemctl enable named

Consultar registros:

    journalctl -u named -n 50

Ver puertos abiertos:

    ss -lntup

Comprobar configuración:

    named-checkconf

Comprobar configuración y zonas:

    named-checkconf -z

## Consultas DNS desde Ubuntu

Consultar el servidor web:

    dig @10.5.0.137 websrv.ericbrazofp23.com

Mostrar solamente su dirección IP:

    dig @10.5.0.137 websrv.ericbrazofp23.com +short

Consultar un servidor interno:

    dig @10.5.0.137 dbsrv.ericbrazofp23.lan

Consultar el servidor DNS:

    dig @10.5.0.137 dns01.ericbrazofp23.lan

Consultar un dominio externo:

    dig @10.5.0.137 example.com

Consultar los registros NS:

    dig @10.5.0.137 ericbrazofp23.com NS

Consultar el registro SOA:

    dig @10.5.0.137 ericbrazofp23.com SOA

Consultar mediante TCP:

    dig +tcp @10.5.0.137 websrv.ericbrazofp23.com

## Comprobar DNS desde un cliente

Ver el DNS configurado:

    cat /etc/resolv.conf

Resolver el servidor web:

    getent ahostsv4 websrv.ericbrazofp23.com

Consultar direcciones de red:

    ip -br address

Consultar la puerta de enlace:

    ip route

Los clientes utilizan el DNS 10.5.0.137.

El servidor web se resuelve a 10.5.0.197.

## Modificar zonas DNS

Los archivos de las zonas están en:

    automation/ansible/roles/bind_dns/files/

Listar los archivos desde Ubuntu:

    find automation/ansible/roles/bind_dns/files/ -type f

Para modificar un archivo DNS utilizo nano
con el nombre del archivo correspondiente:

    nano RUTA_DEL_ARCHIVO_DE_ZONA

La ruta debe sustituirse por el archivo real.

Después de modificar un registro A, compruebo
que la IP corresponde al equipo correcto.

También debo actualizar el número de serie SOA
cuando modifico manualmente una zona.

Para comprobar una zona dentro de dns01:

    named-checkzone NOMBRE_ZONA ARCHIVO_ZONA

Ejemplo de un registro A:

    websrv IN A 10.5.0.197

Ejemplo de un registro CNAME:

    www IN CNAME websrv.ericbrazofp23.com.

El punto final en un nombre DNS completo
evita que se añada el nombre de la zona.

Después de modificar los archivos del proyecto
aplico el despliegue desde Ubuntu:

    make deploy_dns

Esto permite que Ansible copie los cambios
y gestione la configuración de BIND9.

## Archivos de Ansible

Playbook DNS:

    automation/ansible/playbooks/configure_bind_dns.yml

Tareas de BIND9:

    automation/ansible/roles/bind_dns/tasks/main.yml

Handlers:

    automation/ansible/roles/bind_dns/handlers/main.yml

Archivos de zonas:

    automation/ansible/roles/bind_dns/files/

Variables del servidor:

    automation/ansible/inventories/host_vars/dns01.yml

Para editar las variables desde Ubuntu:

    nano automation/ansible/inventories/host_vars/dns01.yml

## Terraform

Archivos:

    infrastructure/terraform/proxmox/main.tf
    infrastructure/terraform/proxmox/dns.tf
    infrastructure/terraform/proxmox/inventory.tf
    infrastructure/terraform/proxmox/variables.tf

Entrar al directorio:

    cd ~/VirtualCorp-student/infrastructure/terraform/proxmox

Comprobar configuración:

    terraform validate

Consultar cambios:

    terraform plan

Aplicar cambios:

    terraform apply

Ver recursos:

    terraform state list

Para cambiar la memoria o CPU de dns01
modifico el recurso correspondiente en dns.tf
y después reviso terraform plan.

## Zonas DNS

Dominio principal:

    ericbrazofp23.com

Dominio interno:

    ericbrazofp23.lan

Zonas de las plantas:

    planta00.ericbrazofp23.lan
    planta01.ericbrazofp23.lan
    planta02.ericbrazofp23.lan
    planta03.ericbrazofp23.lan

## Registros DNS

A:
Relaciona un nombre con una dirección IPv4.

AAAA:
Relaciona un nombre con una dirección IPv6.

CNAME:
Crea un alias de otro nombre DNS.

NS:
Indica el servidor responsable de una zona.

SOA:
Contiene información administrativa de la zona.

MX:
Indica el servidor de correo.

PTR:
Relaciona una IP con un nombre en DNS inverso.

TXT:
Almacena información en formato texto.

## Seguridad DNS

BIND9 utiliza UDP 53 y TCP 53.

La recursión está limitada a las redes autorizadas.

Las transferencias de zona están desactivadas
para clientes no autorizados.

Para resolver nombres externos se utiliza
el reenviador 8.8.8.8.

Una consulta autoritativa se responde utilizando
los registros de las zonas que administra el servidor.

Una consulta recursiva permite buscar información
de otros dominios.

## Teoría

DNS:
Sistema que transforma nombres de dominio en IP.

BIND9:
Programa utilizado como servidor DNS.

Zona DNS:
Parte del espacio de nombres administrada
por un servidor DNS.

Servidor autoritativo:
Servidor que tiene los registros originales
de las zonas que administra.

Forwarder:
Servidor al que se reenvían consultas DNS.

Recursión:
Proceso de obtener una respuesta DNS consultando
otros servidores cuando es necesario.

TTL:
Tiempo durante el que una respuesta puede
mantenerse almacenada en caché.

SOA Serial:
Número de versión de una zona DNS.

Idempotencia:
Ejecutar nuevamente la configuración sin producir
cambios innecesarios si todo está actualizado.

## Relación con DHCP

Kea DHCP está en 10.5.0.136.

BIND9 DNS está en 10.5.0.137.

Kea entrega a los clientes la IP del servidor DNS.

Después los clientes consultan a BIND9 para
resolver los nombres de los equipos de VirtualCorp.

