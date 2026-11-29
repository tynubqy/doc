#!/bin/sh
# 2026-11-27 tynubqy
# Debian 13 install squid
# squid 設定檔  /etc/apt-cacher/apt-cacher.conf
#相關設定
#Squid 設定檔  /etc/squid/squid.conf
#Port 3128
#設定允許 squid 可代理連線網站  domain name 方式
#/home/squid/allowed_domains.txt
#設定允許 squid 可代理連線網站 IP 方式
#/home/squid/allowed_ips.txt
#異動設定後需重啟才會生效

sudo echo 2>/dev/null || { echo "install sudo"; exit 1; }
sudo apt update;
sudo apt  install -y squid
sudo mv /etc/squid/squid.conf /etc/squid/squid.conf.ori
cat <<EOF >/etc/squid/squid.conf
acl localnet src 0.0.0.1-0.255.255.255  # RFC 1122 "this" network (LAN)
acl localnet src 10.0.0.0/8             # RFC 1918 local private network (LAN)
acl localnet src 100.64.0.0/10          # RFC 6598 shared address space (CGN)
acl localnet src 169.254.0.0/16         # RFC 3927 link-local (directly plugged) machines
acl localnet src 172.16.0.0/12          # RFC 1918 local private network (LAN)
acl localnet src 192.168.0.0/16         # RFC 1918 local private network (LAN)
acl localnet src fc00::/7               # RFC 4193 local private network range
acl localnet src fe80::/10              # RFC 4291 link-local (directly plugged) machines
acl SSL_ports port 443
acl Safe_ports port 80          # http
acl Safe_ports port 21          # ftp
acl Safe_ports port 443         # https
acl Safe_ports port 70          # gopher
acl Safe_ports port 210         # wais
acl Safe_ports port 1025-65535  # unregistered ports
acl Safe_ports port 280         # http-mgmt
acl Safe_ports port 488         # gss-http
acl Safe_ports port 591         # filemaker
acl Safe_ports port 777         # multiling http
http_access deny !Safe_ports
http_access deny CONNECT !SSL_ports
http_access allow localhost manager
http_access deny manager
http_access allow localhost

acl allowed_domains dstdomain "/home/squid/allowed_domains.txt"
acl allowed_ips dst "/home/squid/allowed_ips.txt"
http_access allow localnet allowed_domains
http_access allow localnet allowed_ips

http_access deny to_localhost
http_access deny to_linklocal
http_access deny all

include /etc/squid/conf.d/*.conf
http_port 3128
coredump_dir /var/spool/squid
refresh_pattern ^ftp:           1440    20%     10080
refresh_pattern -i (/cgi-bin/|\?) 0     0%      0
refresh_pattern .               0       20%     4320
EOF

mkdir -p /home/squid
cat <<EOF >/home/squid/allowed_ips.txt 
192.168.104.0/24
EOF
cat <<EOF >/home/squid/allowed_domains.txt 
.debian.org
.proxmox.com
.ubuntu.com
.canonical.com
.cdn.snapcraft.io
.edu.tw
.github.com
.proxmox.com
.r.cloudfront.net
api.snapcraft.io
cloud.r-project.org
cran.rstudio.com
dashboard.snapcraft.io
developer.download.nvidia.com
docker.com
docker.io
download.docker.com
download.fedoraproject.org
dualstack.osff.map.fastly.net
fastly.cdn.snapcraft.io
files.pythonhosted.org
mirror.centos.org
mirror01.idc.hinet.net
mirrorlist.centos.org
nvidia.github.io
ppa.launchpad.net
pypi.org
pypi.python.org
www.cpan.org
EOF
systemctl restart squid
