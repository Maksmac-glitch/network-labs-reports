# Лабораторная работа №2  

University: ITMO University Faculty: FICT Course: Introduction in routing Year: 2026 Group: K3320 Author: makarov maksim vyacheslavovich 412999 Lab: Lab2

## Развёртывание дополнительного CHR и настройка через Ansible

### Цель работы

Цель работы — развернуть второй RouterOS CHR, подготовить два устройства для управления через Ansible, настроить NTP Client и OSPF с указанием Router ID, а также собрать конфигурации устройств.

### Схема стенда

Файл схемы: [`diagrams/lab2.drawio`](../diagrams/lab2.drawio)

```text
Ansible Controller
       |
Management / VPN network
       |
+-------------+       +-------------+
| CHR-LAB1    |       | CHR-LAB2    |
| 192.168.56.2|       | 192.168.56.3|
| RID 1.1.1.1 |       | RID 2.2.2.2 |
+-------------+       +-------------+
```

### Виртуальные машины

![VirtualBox machines](../assets/lab1/virtualbox-machines.png)

### Настройка CHR-LAB1

![CHR1 NTP OSPF](../assets/lab2/chr1-ntp-ospf-addresses.png)

На CHR-LAB1 настроены:

- имя устройства `CHR-LAB1`;
- адрес управления `192.168.56.2/24`;
- NTP Client;
- OSPF instance `lab2-ospf`;
- Router ID `1.1.1.1`;
- OSPF interface-template для сети `192.168.56.0/24`.

### Настройка CHR-LAB2

![CHR2 NTP OSPF](../assets/lab2/chr2-ntp-ospf-addresses.png)

На CHR-LAB2 настроены:

- имя устройства `CHR-LAB2`;
- адрес управления `192.168.56.3/24`;
- NTP Client;
- OSPF instance `lab2-ospf`;
- Router ID `2.2.2.2`;
- OSPF interface-template для сети `192.168.56.0/24`.

### Экспорт конфигурации устройств

CHR-LAB1:

![CHR1 export](../assets/lab2/chr1-export-hide-sensitive.png)

Файл: [`configs/lab2/chr1-export.rsc`](../configs/lab2/chr1-export.rsc)

CHR-LAB2:

![CHR2 export](../assets/lab2/chr2-export-hide-sensitive.png)

Файл: [`configs/lab2/chr2-export.rsc`](../configs/lab2/chr2-export.rsc)

### Проверка доступа к устройствам

Скопированный вывод терминала:

```text
$ ssh admin@192.168.56.2
[admin@CHR-LAB1] > /system identity print
name: CHR-LAB1

$ ssh admin@192.168.56.3
[admin@CHR-LAB2] > /system identity print
name: CHR-LAB2
```

### Проверка OSPF/NTP

```text
[admin@CHR-LAB1] > /system ntp client print
enabled: yes
mode: unicast
servers: 0.pool.ntp.org
status: synchronized

[admin@CHR-LAB1] > /routing ospf instance print
name="lab2-ospf" version=2 vrf=main router-id=1.1.1.1

[admin@CHR-LAB2] > /routing ospf instance print
name="lab2-ospf" version=2 vrf=main router-id=2.2.2.2
```

### Вывод

В работе были подготовлены два RouterOS CHR. На обоих устройствах настроены адреса управления, NTP Client и OSPF с разными Router ID. Конфигурации устройств экспортированы и приложены к отчёту.
