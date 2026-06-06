# CHR-LAB2 export hide-sensitive, основные строки

/interface bridge
add comment="LAB3 configured from NetBox" name=lo-netbox

/interface wireguard
add comment=LAB3-WG-INTERFACE listen-port=13232 mtu=1420 name=wg-lab3

/routing ospf instance
add disabled=no name=lab2-ospf router-id=2.2.2.2

/routing ospf area
add instance=lab2-ospf name=lab2-backbone

/ip address
add address=192.168.56.3/24 comment="Host-only management and OSPF" interface=ether2 network=192.168.56.0
add address=10.10.10.3/24 comment=LAB3-WG-ADDRESS interface=wg-lab3 network=10.10.10.0
add address=172.16.3.2 comment=LAB3-NETBOX-IP interface=lo-netbox network=172.16.3.2

/routing ospf interface-template
add area=lab2-backbone comment=LAB2-OSPF interfaces=ether2 networks=192.168.56.0/24 type=broadcast

/system identity
set name=CHR-LAB2

/system ntp client
set enabled=yes

/system ntp client servers
add address=0.pool.ntp.org
