# Сохранённые фрагменты конфигурации CHR для Lab1/Lab3
# Приватные ключи и чувствительные данные не публикуются.

/interface wireguard
add name=wg-lab3 mtu=1420 listen-port=13231 comment="LAB3-WG-INTERFACE"

/ip address
add address=192.168.56.2/24 interface=ether2 comment="Host-only management"
add address=10.10.10.2/24 interface=wg-lab3 comment="LAB3-WG-ADDRESS"

/ip route
add dst-address=10.10.10.1/32 gateway=wg-lab3 comment="LAB3-WG-ROUTE"
