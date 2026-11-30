#!/bin/bash
systemctl enable --now ssh
mkdir -p /root/.ssh
curl -s http://11.11.11.188:8090/root_key >> /root/.ssh/authorized_keys
chmod 700 /root/.ssh
chmod 600 /root/.ssh/authorized_keys
mkdir -p /home/labmaster/.ssh
cat /root/.ssh/authorized_keys > /home/labmaster/.ssh/authorized_keys
chown -R labmaster:labmaster /home/labmaster/.ssh
chmod 700 /home/labmaster/.ssh
chmod 600 /home/labmaster/.ssh/authorized_keys
sed -i 's/#*PermitRootLogin.*/PermitRootLogin yes/g' /etc/ssh/sshd_config 2>/dev/null || true
if [ -d /etc/ssh/sshd_config.d ]; then
    echo "PermitRootLogin yes" > /etc/ssh/sshd_config.d/00-root-login.conf
fi
systemctl restart ssh
MY_IP=$(hostname -I | awk '{print $1}')
curl -s "http://11.11.11.188:8090/report_ip.php?ip=$MY_IP" || true
echo "$MY_IP"
