# Part 2

## Set up

* In GNS3 UI : 
Add the images to `Edit` -> `Preferences` -> `Docker containers` -> `New`
Choose `End device` for hosts and `Routers` for routers.
Draw and drop the containers and switch. Add links with the right interfaces as showed in the subject.
Right click each node to `Change symbol` to be like the subject.
Turn on `View` -> `Show interface labels` and check each link against the table above.

Then check the host:
```
/ # ifconfig eth1
eth1      Link encap:Ethernet  HWaddr 02:42:3B:1C:1A:01  
          inet6 addr: fe80::42:3bff:fe1c:1a01/64 Scope:Link
          UP BROADCAST RUNNING MULTICAST  MTU:1500  Metric:1
          RX packets:9 errors:0 dropped:1 overruns:0 frame:0
          TX packets:10 errors:0 dropped:0 overruns:0 carrier:0
          collisions:0 txqueuelen:1000 
          RX bytes:706 (706.0 B)  TX bytes:796 (796.0 B)
```
Notice no ip4 address here as the subject.

## static mode

routeur-1: `/config/_yzhuang-1_s`
routeur-2: `/config/_yzhuang-2_s`
host-1: `/config/_yzhuang-1_host`
host-2: `/config/_yzhuang-2_host`

Test: `ping 10.1.1.2` on routeur-1 (underlay), then `ping 30.1.1.2` on host-1 (through the VXLAN).

routeur-1:
```
bash
ip link set eth0 up;
ip link set eth1 up;
ip addr add 10.1.1.1/24 dev eth0;
ifconfig
```
routeur-2:
```
bash
ip link set eth0 up;
ip link set eth1 up;
ip addr add 10.1.1.2/24 dev eth0;
ifconfig
```

For first part of Part 2, we config vxlan with explicitely src and dest informations.
In each router, we set up the vxlan as vxlan10, 
then set up the bridge as br0,
then plug the 2 interfaces (eth1 for the host and vxlan10) to br0, so they become ports:
routeur-1:
```
ip link add vxlan10 type vxlan id 10 dev eth0 local 10.1.1.1 remote 10.1.1.2 dstport 4789;
ip link set vxlan10 up;
ip link add name br0 type bridge vlan_filtering 0;
ip link set br0 up;
ip link set eth1 master br0;
ip link set vxlan10 master br0;
ip link

```
routeur-2:
```
ip link add vxlan10 type vxlan id 10 dev eth0 local 10.1.1.2 remote 10.1.1.1 dstport 4789;
ip link set vxlan10 up;
ip link add name br0 type bridge vlan_filtering 0;
ip link set br0 up;
ip link set eth1 master br0;
ip link set vxlan10 master br0;
ip link

```

Set host ip.
host-1:
```
ip link set eth0 down;
ip link set eth1 up;
ip addr add 30.1.1.1/24 dev eth1;
ifconfig eth1

```
host-2:
```
ip link set eth0 down;
ip link set eth1 up;
ip addr add 30.1.1.2/24 dev eth1;
ifconfig eth1
```
Test hosts connection with ping. Ex:
host-1:
```
ping 30.1.1.2
```

* debug router
```
ip link del vxlan10; 
ip link set br0 down;
ip link del br0 
```
then reset it.

Test routers connection with ping. Ex:
routeur-1:
```
ping 10.1.1.2
```

* debug connection

Click on link to start capture. Wireshark will open automatically.
For debug:```ip neigh flush all``` // clear ARP cache in hosts

## dynamic multicast mode

Hosts: nothing to change; we run `/config/_yzhuang-1_host` / `/config/_yzhuang-2_host` only if the nodes were restarted.
Our `_g` files delete the static vxlan10 and br0 before creating the new ones.

routeur-1: `/config/_yzhuang-1_g`
routeur-2: `/config/_yzhuang-2_g`

The first 4 lines do not change. Then config VXLAN multicast.
routeur-1:
```
bash
ip link set eth0 up;
ip link set eth1 up;
ip addr add 10.1.1.1/24 dev eth0;
ip link add vxlan10 type vxlan id 10 group 239.1.1.1 dev eth0 dstport 4789
ip link set vxlan10 up
ip link add br0 type bridge
ip link set br0 up
ip link set eth1 master br0
ip link set vxlan10 master br0
ip link show
```
routeur-2:
```
bash
ip link set eth0 up;
ip link set eth1 up;
ip addr add 10.1.1.2/24 dev eth0;
ip link add vxlan10 type vxlan id 10 group 239.1.1.1 dev eth0 dstport 4789
ip link set vxlan10 up
ip link add br0 type bridge
ip link set br0 up
ip link set eth1 master br0
ip link set vxlan10 master br0
ip link show
```

Test: `ping 30.1.1.2` on host-1.
MAC address table of a router (shown in the subject): `bridge fdb show br br0`.

* debug

When the host ping fails

```
ip -d link show vxlan10       # check no error: id 10, dev eth0, right local/remote or group
bridge link                   # eth1 and vxlan10, master br0, state forwarding
bridge fdb show dev vxlan10   # static: 00:00:00:00:00:00 dst <other router>
```
On the hosts: `ip -br addr show eth1` and `ip neigh` (FAILED / INCOMPLETE = ARP doesn't get across).

Capture on the routeur-1 <-> switch link while host-1 pings:
- no UDP 4789 packets: the problem is on the host side (cable, eth1, bridge)
- VXLAN in one direction only: the other router's vxlan10 or br0 is wrong

* Resetting

Stop + start a node in GNS3 (or `Reload`) clears all its network config: interfaces, IPs, vxlan10, br0.
We've also done the cleansing in the nodes. No need to restart Docker. Files changed inside the container are kept; the network config is not.
