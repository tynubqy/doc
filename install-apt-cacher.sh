#!/bin/sh
# 2026-11-27 tynubqy
# Debian 13 install apt-cacher  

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
