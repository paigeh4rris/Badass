# P1

* set up the VM with `badass_setup.bash` .

```bash
bash badass_setup.bash
```

Check:
```
yz42@yz42-VirtualBox:~/Documents/Badass/P1$ which docker
/usr/bin/docker
yz42@yz42-VirtualBox:~/Documents/Badass/P1$ which gns3
/usr/bin/gns3
```

Open and setup the GNS3 with default config.
* In GNS3 UI : 
Add the images to `Edit` -> `Preferences` -> `Docker containers` -> `New`
Choose `End device` for hosts and `Routers` for routers.

* build docker images

The docker images will be shared through the whole project.
From root, build the 2 Docker images:

```bash
docker build --no-cache -t host_yzhuang -f P1/_yzhuang-1_host .
docker build --no-cache -t routeur_yzhuang -f P1/_yzhuang-2 .
```

Check `ps` in consoles.
