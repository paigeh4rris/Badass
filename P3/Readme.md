# P3: BGP EVPN

## Tests finaux


### 1. Underlay OSPF

Sur `_yzhuang-4` :

```
vtysh -c "show ip route"
```

→ Routes `O` vers `1.1.1.1`, `1.1.1.2` et `1.1.1.3`, via `10.1.1.9` (le RR).

Chaque routeur connaît les loopbacks des autres. C'est indispensable, car les sessions BGP et les tunnels VXLAN relient les loopbacks.

### 2. Sessions BGP

Sur `_yzhuang-4`:

```
vtysh -c "show bgp summary"
```

→ Un seul voisin, `1.1.1.1` (le RR), avec une durée `Up/Down`.

Sur `_yzhuang-1` (RR):

```
vtysh -c "show bgp l2vpn evpn summary"
```

→ Trois voisins (`1.1.1.2`, `.3`, `.4`), marqués `*` (voisins dynamiques)

Chaque leaf n'a qu'une session, avec le RR, et le RR accepte les leaves dynamiquement (`bgp listen range`).

### 3. EVPN sans hôte

Hôtes **arrêtés**. Sur `_yzhuang-4:

```
vtysh -c "show bgp l2vpn evpn"
```

→ Trois routes **type 3** (`[3]:[0]:[32]:[1.1.1.x]`), aucune route type 2.

Chaque leaf connaît tous les VTEP du VNI 10, appris via le RR, alors qu'aucun hôte n'existe encore.


### 4. EVPN avec les hôtes

Démarrer les 3 hôtes, attendre quelques secondes **sans leur attribuer d'IP**, puis relancer sur `_yzhuang-4`:

```
vtysh -c "show bgp l2vpn evpn"
```

→ Une route **type 2** (`[2]:[0]:[48]:[<MAC>]`) par hôte, avec pour next hop le VTEP derrière lequel il se trouve.

Les leaves découvrent les MAC des hôtes même sans IP et se les annoncent par BGP.


### 5. Ping et capture Wireshark

Apres attribution des IP:

 Sur `host_yzhuang-1` et `host_yzhuang-2`, vider le cache ARP pour voir les requêtes ARP dans la capture :
   ```sh
   ip neigh flush all
   ```

 Dans GNS3 : clic droit sur le lien **`_yzhuang-1` eth0 ↔ `_yzhuang-2` eth0** → **Start capture** → **OK**. Wireshark s'ouvre.

 Sur `host_yzhuang-1` :
   ```sh
   ping -c 3 20.1.1.2
   ping -c 3 20.1.1.3
   ```
   → Les deux pings répondent.

 Attendre un peu pour voir un OSPF Hello, puis dans Wireshark, **sans filtre** :
   - des **ARP**, des **OSPF Hello** (vers `224.0.0.5`) et des **ICMP** ;
   - en ouvrant un ICMP request : IP externe `1.1.1.2 → 1.1.1.x`, UDP port `4789`, **`VXLAN Network Identifier (VNI): 10`**, puis la trame d'origine `20.1.1.1 → 20.1.1.x`.
Arrêter: clic droit sur le lien → **Stop capture**.

→ Les hôtes, sur des leaves différents, communiquent comme sur un même réseau local. La capture montre l'encapsulation VXLAN (VNI 10) entre loopbacks, et OSPF qui fonctionne en parallèle.


## Export

Arrêter les nœuds, puis `File → Export portable project`:

- Path: `P3/P3.gns3project`
- Compression: Zip
- **Include base images**: coché
