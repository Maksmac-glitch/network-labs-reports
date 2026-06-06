# Лабораторная работа №4  

University: ITMO University Faculty: FICT Course: Introduction in routing Year: 2026 Group: K3320 Author: makarov maksim vyacheslavovich 412999 Lab: Lab4

## Базовая коммутация и туннелирование на P4

### Цель работы

Цель лабораторной работы — познакомиться с языком P4 и выполнить два задания из P4 tutorials:

- Basic Forwarding;
- Basic Tunneling.

Работа выполнялась в Vagrant VM. Внутри VM используется Mininet, P4-компилятор `p4c` и программный коммутатор BMv2 `simple_switch`.

### Схема стенда

Файл схемы: [`diagrams/lab4.drawio`](../diagrams/lab4.drawio)

```text
Vagrant VM
  └── Mininet
       ├── h1
       ├── h2
       ├── h3
       └── P4 switches: s1, s2, ...
```

Ноды отдельно не запускались: их создаёт Mininet при выполнении `sudo make run`.

### Проверка окружения

![P4 tools versions](../assets/lab4/p4-tools-versions.png)

```text
p4c 1.2.4.2
simple_switch 1.15.0
Mininet 2.3.1b4
```

## Часть 1. Basic Forwarding

### Изменения в `basic.p4`

Файл с исправленным кодом: [`configs/lab4/basic.p4`](../configs/lab4/basic.p4)

Главное действие пересылки:

![Basic P4 forwarding code](../assets/lab4/basic-p4-forwarding-code.png)

В `ipv4_forward` реализована логика обычной IPv4-переадресации:

```p4
standard_metadata.egress_spec = port;
hdr.ethernet.srcAddr = hdr.ethernet.dstAddr;
hdr.ethernet.dstAddr = dstAddr;
hdr.ipv4.ttl = hdr.ipv4.ttl - 1;
```

Эта логика:

- выбирает выходной порт;
- переписывает MAC-адрес назначения;
- обновляет MAC-адрес источника;
- уменьшает TTL.

Таблица `ipv4_lpm` принимает решение на основе IPv4-адреса назначения. Если запись найдена, применяется действие `ipv4_forward`, иначе пакет отбрасывается.

### Runtime-конфиг

![Basic runtime s1](../assets/lab4/basic-runtime-s1.png)

Runtime JSON заполняет таблицу `MyIngress.ipv4_lpm` конкретными правилами. Например, если пакет идёт к `10.0.2.2`, применяется `MyIngress.ipv4_forward`, задаётся MAC `08:00:00:00:02:22` и порт `2`.

### Скопированный вывод проверки

```text
$ cd ~/tutorials/exercises/basic
$ sudo make run

mininet> nodes
available nodes are:
h1 h2 h3 h4 s1 s2 s3 s4

mininet> net
h1 h1-eth0:s1-eth1
h2 h2-eth0:s1-eth2
h3 h3-eth0:s1-eth3
h4 h4-eth0:s1-eth4

mininet> h1 ping -c 3 h2
3 packets transmitted, 3 received, 0% packet loss

mininet> h1 ping -c 3 h3
3 packets transmitted, 3 received, 0% packet loss

mininet> pingall
*** Ping: testing ping reachability
h1 -> h2 h3 h4
h2 -> h1 h3 h4
h3 -> h1 h2 h4
h4 -> h1 h2 h3
*** Results: 0% dropped
```

### Вывод по Basic Forwarding

В первой части была реализована базовая IPv4-переадресация через таблицу `ipv4_lpm`. Проверка `pingall` показала 0% потерь, значит P4-коммутаторы корректно пересылают IPv4-пакеты.

## Часть 2. Basic Tunneling

### Изменения в `basic_tunnel.p4`

Файл с исправленным кодом: [`configs/lab4/basic_tunnel.p4`](../configs/lab4/basic_tunnel.p4)

#### Пользовательский tunnel-заголовок

![Tunnel header](../assets/lab4/tunnel-header.png)

В программу добавлен заголовок `myTunnel_t`:

```p4
header myTunnel_t {
    bit<16> proto_id;
    bit<16> dst_id;
}
```

`proto_id` указывает, какой протокол находится внутри туннеля, а `dst_id` используется для выбора направления пересылки.

#### Parser

![Tunnel parser](../assets/lab4/tunnel-parser.png)

Parser сначала разбирает Ethernet. Если EtherType равен `TYPE_MYTUNNEL`, он дополнительно извлекает `myTunnel`. Если внутри туннеля находится IPv4, затем разбирается IPv4-заголовок.

#### Действие и таблица туннелирования

![Tunnel action and table](../assets/lab4/tunnel-action-table.png)

Действие `myTunnel_forward` задаёт выходной порт:

```p4
action myTunnel_forward(egressSpec_t port) {
    standard_metadata.egress_spec = port;
}
```

Таблица `myTunnel_exact` принимает решение по полю `hdr.myTunnel.dst_id`:

```p4
table myTunnel_exact {
    key = {
        hdr.myTunnel.dst_id: exact;
    }
    actions = {
        myTunnel_forward;
        drop;
    }
}
```

То есть в Basic Forwarding пересылка шла по IPv4-адресу, а в Basic Tunneling — по пользовательскому `dst_id` внутри tunnel-заголовка.

### Runtime-конфиг

![Tunnel runtime s1](../assets/lab4/tunnel-runtime-s1.png)

Runtime JSON содержит как обычные IPv4-правила, так и правила для `MyIngress.myTunnel_exact`, где `dst_id` связывается с выходным портом.

### Технические правки совместимости

Кроме P4-логики, были выполнены технические правки для запуска свежего репозитория `p4lang/tutorials` на старой VM:

1. `.txtpb` был заменён на `.txt`, потому что установленный `p4c` генерировал `p4info.txt`, а свежие скрипты ожидали `p4info.txtpb`.
2. В `helper.py` был убран параметр `allow_unknown_field=True`, потому что установленная версия `protobuf` его не поддерживала.

Эти изменения не меняют P4-логику, а только исправляют совместимость скриптов запуска.

### Скопированный вывод проверки

```text
$ cd ~/tutorials/exercises/basic_tunnel
$ sudo make run

mininet> nodes
available nodes are:
h1 h2 h3 s1 s2 s3

mininet> net
h1 h1-eth0:s1-eth1
h2 h2-eth0:s2-eth1
h3 h3-eth0:s3-eth1

mininet> pingall
*** Ping: testing ping reachability
h1 -> h2 h3
h2 -> h1 h3
h3 -> h1 h2
*** Results: 0% dropped (6/6 received)

mininet> h2 python3 receive.py &
mininet> h1 python3 send.py 10.0.2.2 "hello through p4 tunnel"

Sending on interface eth0 to IP addr 10.0.2.2
###[ Ethernet ]###
  dst = ff:ff:ff:ff:ff:ff
  src = 08:00:00:00:01:11
  type = IPv4
###[ IP ]###
  src = 10.0.1.1
  dst = 10.0.2.2
###[ Raw ]###
  load = b'hello through p4 tunnel'
```

### Вывод по Basic Tunneling

Во второй части была реализована обработка пользовательского tunnel-заголовка. Передача происходила между виртуальными хостами `h1` и `h2` внутри Mininet. Получение строки `hello through p4 tunnel` на принимающей стороне подтверждает работу туннелирования.

## Общий вывод

В лабораторной работе были выполнены два задания по P4. В Basic Forwarding реализована обычная IPv4-переадресация через таблицу `ipv4_lpm`. В Basic Tunneling добавлена обработка пользовательского tunnel-заголовка и пересылка по `dst_id`. Работоспособность подтверждается успешными ping-проверками и получением сообщения через `send.py/receive.py`.
