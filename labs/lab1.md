# Лабораторная работа №1  

University: ITMO University Faculty: FICT Course: Introduction in routing Year: 2026 Group: K3320 Author: makarov maksim vyacheslavovich 412999 Lab: Lab1

## Развёртывание WireGuard VPN для RouterOS CHR

### Цель работы

Целью лабораторной работы было развернуть виртуальный RouterOS CHR, настроить VPN-связь через WireGuard и проверить доступность устройства через созданный туннель.

### Схема стенда

Файл схемы: [`diagrams/lab1.drawio`](../diagrams/lab1.drawio)

```text
Windows PC
  └── VirtualBox
       └── CHR-LAB1
            ├── ether2: 192.168.56.2/24
            └── wg-lab3/wg-lab1: 10.10.10.2/24

Cloud VPS
  └── WireGuard Server: 10.10.10.1/24
```

### Используемые виртуальные машины

![VirtualBox machines](../assets/lab1/virtualbox-machines.png)

### Настройка сети VirtualBox

Для управления CHR использовался Host-only Adapter.

![VirtualBox host-only adapter](../assets/lab1/virtualbox-hostonly-network.png)

### Состояние CHR

На CHR был настроен адрес управления, WireGuard-интерфейс и маршрут к серверу.

![CHR WireGuard and addresses](../assets/lab1/chr1-wireguard-addresses.png)

### Сохранённый фрагмент конфигурации

Файл: [`configs/lab1/chr-wireguard-notes.rsc`](../configs/lab1/chr-wireguard-notes.rsc)

```routeros
/interface wireguard
add name=wg-lab3 mtu=1420 listen-port=13231 comment="LAB3-WG-INTERFACE"

/ip address
add address=192.168.56.2/24 interface=ether2 comment="Host-only management"
add address=10.10.10.2/24 interface=wg-lab3 comment="LAB3-WG-ADDRESS"

/ip route
add dst-address=10.10.10.1/32 gateway=wg-lab3 comment="LAB3-WG-ROUTE"
```

### Проверка связности

Скопированный вывод терминала во время выполнения работы:

```text
root@vps:~# wg show wg0
interface: wg0
  listening port: 51820

peer: <CHR-LAB1-public-key>
  endpoint: <client-endpoint>
  allowed ips: 10.10.10.2/32
  latest handshake: 18 seconds ago
  transfer: 4.37 KiB received, 2.70 KiB sent

root@vps:~# ping -c 5 10.10.10.2
64 bytes from 10.10.10.2: icmp_seq=1 ttl=64 time=...
64 bytes from 10.10.10.2: icmp_seq=2 ttl=64 time=...
64 bytes from 10.10.10.2: icmp_seq=3 ttl=64 time=...
64 bytes from 10.10.10.2: icmp_seq=4 ttl=64 time=...
64 bytes from 10.10.10.2: icmp_seq=5 ttl=64 time=...

--- 10.10.10.2 ping statistics ---
5 packets transmitted, 5 received, 0% packet loss
```

### Вывод

В результате был развёрнут RouterOS CHR, настроен WireGuard-интерфейс и проверена связность между CHR и сервером WireGuard. Несмотря на удаление облачной VPS после выполнения работы, сохранённые конфигурации и выводы подтверждают успешную настройку VPN-связи.
