#!/bin/sh
# 2026-11-27 tynubqy
# Debian 13 install apt-cacher
#APT Cacher 設定檔  /etc/apt-cacher/apt-cacher.conf
#相關設定
#Cache dir /var/cache/apt-cacher/
#Port 3142

#Client 使用 Apt Cacher 設定範例
#編輯  /etc/apt/apt.conf.d/90-at-proxy 內容如下
#apt-proxy
#Acquire::http::Proxy "http://<apt-proxy.loc>:3142"; 
# HTTPS 使用 Squid Porxy 
#Acquire::https::Proxy "http://<apt-proxy.loc>:3128";
# HTTPS 不使用 APT Cacher
#Acquire::HTTPS::proxy "DIRECT";

sudo echo 2>/dev/null || { echo "install sudo"; exit 1; }
sudo apt update;
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -o Dpkg::Options::="--force-confdef" apt-cacher
sudo mv /etc/apt-cacher/apt-cacher.conf /etc/apt-cacher/apt-cacher.conf.ori

sudo cat <<EOF >/etc/apt-cacher/apt-cacher.conf
group = www-data
user = www-data
distinct_namespaces = 1
allowed_hosts = *
EOF
systemctl restart apt-cacher
