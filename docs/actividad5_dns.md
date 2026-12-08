# Actividad 5 - DNS central de VirtualCorp

## 1. Infraestructura

Delegacion: 05 - ericbrazofp23

El servidor dns01 se ha creado mediante Terraform en el
Proxmox pve01, compartiendo proveedor y estado con dhcp01.

- ID: 202
- Sistema: Debian 13
- CPU: 1 nucleo
- RAM: 512 MB
- Disco: 6 GB
- Red: privada, vmbr0
- IPv4: DHCP
- IP reservada: 10.5.0.137/26
- Gateway: 10.5.0.129
- MAC: 02:00:00:00:00:89

La MAC es local y unicast. El ultimo octeto 89 en
hexadecimal equivale a 137 en decimal.

Terraform genera el inventario proxmox_lxc.yml mediante
hashicorp/local y yamlencode. El archivo generado no
se versiona en Git.

## 2. Integracion con Kea

Kea utiliza los datos del inventario Terraform para crear
reservas de dhcp01 y dns01.

- dhcp01: 10.5.0.136, IP fija
- dns01: 10.5.0.137, reserva DHCP

Las reservas de los equipos VirtualBox se mantienen.
Los clientes reciben 10.5.0.137 como DNS por DHCP.

La IP de dns01 queda fuera del pool dinamico de su red.

## 3. Zonas DNS

BIND9 gestiona seis zonas autoritativas:

- ericbrazofp23.com
- ericbrazofp23.lan
- planta00.ericbrazofp23.lan
- planta01.ericbrazofp23.lan
- planta02.ericbrazofp23.lan
- planta03.ericbrazofp23.lan

Registros principales:

- websrv.ericbrazofp23.com: 10.5.0.197
- dhcp01.ericbrazofp23.lan: 10.5.0.136
- dns01.ericbrazofp23.lan: 10.5.0.137
- dbsrv.ericbrazofp23.lan: 10.5.0.134
- infosrv.ericbrazofp23.lan: 10.5.0.135
- printer.planta00.ericbrazofp23.lan: 10.5.0.65
- printer.planta01.ericbrazofp23.lan: 10.5.1.65
- printer.planta02.ericbrazofp23.lan: 10.5.2.65
- printer.planta03.ericbrazofp23.lan: 10.5.3.65

La red de direccion pertenece a la planta 03.
Sus equipos deberan publicarse en la zona de planta03
cuando se incorporen sus reservas y direcciones definitivas.

## 4. Seguridad

BIND9 escucha en 10.5.0.137 y localhost, puerto 53,
tanto UDP como TCP.

La recursion solo se permite a localhost y a las redes
10.5.0.0/16 y 10.5.10.0/24.

Las consultas externas se reenvian a 8.8.8.8.
Los clientes utilizan el DNS interno y no el reenviador.

Las transferencias de zona estan deshabilitadas.
Las zonas son de administracion interna, sin secundarios.
Si se incorporan secundarios, se deberan autorizar
sus transferencias de forma especifica.

El TTL es de 3600 segundos. El SOA utiliza:
- Refresh: 3600
- Retry: 900
- Expire: 604800
- Negative TTL: 3600

Se utiliza una sola instancia de BIND9 para las funciones
autoritativa y recursiva debido al tamano del laboratorio.
La recursion esta restringida mediante ACL.

Los archivos de zona pertenecen a root y al grupo bind,
con permisos 0644. Las configuraciones se validan
antes de recargar BIND9.

## 5. Pruebas realizadas

- Terraform plan sin cambios pendientes.
- Inventario Terraform generado y reconocido por Ansible.
- DHCP entrega 10.5.0.137 a la MAC reservada.
- BIND9 activo y habilitado.
- Seis zonas validadas mediante named-checkconf -z.
- SOA autoritativo y NS comprobados.
- Resolucion de servidores internos correcta.
- Resolucion de las cuatro impresoras correcta.
- Resolucion del servidor web de la DMZ correcta.
- Resolucion externa de example.com correcta.
- Consulta DNS por TCP correcta.
- Consulta desde dhcp01 al servidor DNS correcta.
- Reinicio de dns01 superado conservando DHCP y BIND9.
- Rol bind_dns idempotente: changed=0.
- make deploy_dns ejecutado correctamente sin cambios.

## 6. Pruebas pendientes

- Verificar consultas desde clientes de todos los segmentos.
- Comprobar el rechazo de recursion desde una red
  no autorizada mediante una prueba externa.
- Revisar la accesibilidad de UDP/TCP 53 entre segmentos.

## 7. Despliegue

Desde la raiz del proyecto:

make deploy_dns

El target ejecuta Terraform, actualiza las reservas
de Kea mediante Ansible y configura BIND9.

Los tokens, contrasenas, claves privadas y estado
de Terraform no se incluyen en el repositorio.

## 8. Prueba de seguridad adicional

Se ha realizado una consulta recursiva desde dhcp01 usando
temporalmente la IP de origen 10.6.0.2, fuera de las redes
autorizadas.

Consulta: example.com A
Servidor: 10.5.0.137
Resultado: REFUSED

BIND9 ha rechazado la recursion desde una IP no autorizada.
Las direcciones y rutas temporales se han eliminado al finalizar.

## 9. Pruebas de DNS desde los routers

Se han realizado consultas al servidor DNS 10.5.0.137
desde MikroTik0, MikroTik1 y MikroTik3.

Consulta: websrv.ericbrazofp23.com
Resultado en los tres routers: 10.5.0.197

Las tres consultas han funcionado correctamente.

Quedan pendientes las pruebas desde clientes de todos
los segmentos y la comprobacion desde MikroTik2.

## 10. Pruebas desde clientes

Resultados de resolución de websrv.ericbrazofp23.com:

- printer0 (planta 0): correcto, 10.5.0.197.
- printer3 (planta 3): correcto, 10.5.0.197.
- printer1 (planta 1): no verificado por timeout SSH.
- printer2 (planta 2): no verificado por timeout SSH.
- direccio1 (direccion): no verificado por timeout SSH.

Kea ha confirmado mediante DHCPACK la asignacion de:
- printer1: 10.5.1.65
- printer2: 10.5.2.65
- printer3: 10.5.3.65
- direccio1: 10.5.3.150

Las pruebas DNS pendientes no deben interpretarse como fallos
del servidor BIND9: no se pudo ejecutar la consulta en esos
clientes por problemas de acceso SSH.

## 11. Validacion final desde clientes

Se han completado las comprobaciones pendientes utilizando
las consolas de VirtualBox.

- printer1 (planta 1): DNS 10.5.0.137 y resolucion de
  websrv.ericbrazofp23.com a 10.5.0.197 correctas.
- printer2 (planta 2): DNS 10.5.0.137 y resolucion de
  websrv.ericbrazofp23.com a 10.5.0.197 correctas.
- direccio1 (direccion): DNS 10.5.0.137 y resolucion de
  websrv.ericbrazofp23.com a 10.5.0.197 correctas.

Estas pruebas completan las verificaciones que anteriormente
habian quedado pendientes por problemas de acceso SSH.
