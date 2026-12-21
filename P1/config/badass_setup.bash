set -e

sudo apt update
sudo apt upgrade --yes

sudo apt-get install ca-certificates curl --yes

sudo add-apt-repository ppa:gns3/ppa
sudo apt update                                
sudo apt install gns3-gui gns3-server --yes

sudo dpkg --add-architecture i386
sudo apt update
sudo apt install gns3-iou --yes

sudo apt remove docker docker-engine docker.io
sudo snap remove docker

sudo apt-get install apt-transport-https ca-certificates curl --yes software-properties-common

curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo apt-key add -
sudo add-apt-repository \
"deb [arch=amd64] https://download.docker.com/linux/ubuntu \
   $(. /etc/os-release && echo $VERSION_CODENAME) stable"

sudo apt update
sudo apt install docker-ce --yes
sudo usermod -aG ubridge,libvirt,kvm,wireshark,docker $(whoami)

sudo apt update
sudo apt upgrade --yes
sudo apt autoremove --yes
