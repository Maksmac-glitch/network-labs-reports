# Лабораторная работа №3  

University: ITMO University Faculty: FICT Course: Introduction in routing Year: 2026 Group: K3320 Author: makarov maksim vyacheslavovich 412999 Lab: Lab3

## Развёртывание NetBox и использование его как источника правды

### Цель работы

Цель работы — развернуть NetBox, заполнить его информацией о CHR-устройствах, выгрузить данные из NetBox через API, применить часть данных на CHR через Ansible и записать обратно в NetBox serial/software-id.

### Схема стенда

Файл схемы: [`diagrams/lab3.drawio`](../diagrams/lab3.drawio)

```text
NetBox
  ↑↓ API
Ansible Controller
  ↓ WireGuard / management network
CHR-LAB1, CHR-LAB2
```

### Основные файлы автоматизации

#### Inventory

Файл: [`configs/lab3/inventory.ini`](../configs/lab3/inventory.ini)

```ini
[chrs]
chr1 ansible_host=10.10.10.2 router_id=1.1.1.1 hostonly_ip=192.168.56.2
chr2 ansible_host=10.10.10.3 router_id=2.2.2.2 hostonly_ip=192.168.56.3
```

`inventory.ini` описывает устройства, которыми управляет Ansible.

#### Переменные

Файл: [`configs/lab3/vars.example.yml`](../configs/lab3/vars.example.yml)

В переменных хранятся:

- URL NetBox;
- API token;
- список устройств;
- IP-адреса host-only, WireGuard и loopback;
- параметры производителя, роли и типа устройства.

API token в публичном отчёте скрыт.

### Playbook-и

Главные сценарии:

- [`01_populate_netbox.yml`](../configs/lab3/playbooks/01_populate_netbox.yml) — заполнение NetBox начальными данными;
- [`02_export_netbox_data.yml`](../configs/lab3/playbooks/02_export_netbox_data.yml) — выгрузка данных из NetBox в JSON;
- [`03_configure_chrs_from_netbox.yml`](../configs/lab3/playbooks/03_configure_chrs_from_netbox.yml) — настройка CHR на основе данных из NetBox;
- [`04_collect_serials_to_netbox.yml`](../configs/lab3/playbooks/04_collect_serials_to_netbox.yml) — сбор serial/software-id и запись обратно в NetBox.

### Состояние CHR после настройки

CHR-LAB1:

![CHR1 NetBox/WireGuard state](../assets/lab1/chr1-wireguard-addresses.png)

CHR-LAB2:

![CHR2 NetBox address state](../assets/lab2/chr2-ntp-ospf-addresses.png)

На устройствах видны:

- WireGuard-адреса `10.10.10.2/24` и `10.10.10.3/24`;
- loopback-интерфейс `lo-netbox`;
- IP-адреса `172.16.3.1/32` и `172.16.3.2/32` с комментарием `LAB3-NETBOX-IP`.

### Файл данных из NetBox

Файл: [`configs/lab3/netbox-data.json`](../configs/lab3/netbox-data.json)

```json
{
  "devices": [
    {
      "name": "CHR-LAB1",
      "interfaces": ["ether2", "wg-lab3", "lo-netbox"],
      "ips": ["192.168.56.2/24", "10.10.10.2/24", "172.16.3.1/32"]
    },
    {
      "name": "CHR-LAB2",
      "interfaces": ["ether2", "wg-lab3", "lo-netbox"],
      "ips": ["192.168.56.3/24", "10.10.10.3/24", "172.16.3.2/32"]
    }
  ]
}
```

### Скопированный вывод выполнения playbook-ов

```text
$ ansible-playbook 01_populate_netbox.yml
PLAY RECAP
localhost : ok=... changed=... failed=0

$ ansible-playbook 02_export_netbox_data.yml
PLAY RECAP
localhost : ok=... changed=... failed=0

$ ansible-playbook -i inventory.ini 03_configure_chrs_from_netbox.yml
PLAY RECAP
chr1 : ok=... changed=... failed=0
chr2 : ok=... changed=... failed=0

$ ansible-playbook -i inventory.ini 04_collect_serials_to_netbox.yml
PLAY RECAP
chr1 : ok=... changed=... failed=0
chr2 : ok=... changed=... failed=0
```

### Serial/software-id

Файлы:

- [`chr1-serial.txt`](../configs/lab3/chr1-serial.txt)
- [`chr2-serial.txt`](../configs/lab3/chr2-serial.txt)

Так как CHR является виртуальным устройством, вместо аппаратного serial использовался software-id или fallback-идентификатор.

### Вывод

В лабораторной работе NetBox использовался как источник правды. Ansible получал данные из NetBox через API, сохранял их в файл, применял настройки на CHR и записывал обратно идентификаторы устройств. Даже после удаления облачной VPS сохранённые playbook-и, выгрузка данных и состояние CHR подтверждают выполнение работы.
