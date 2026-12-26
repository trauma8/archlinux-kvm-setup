#!/bin/bash
set -e

echo "Installing necessary packages."
sudo pacman -Syu --needed qemu-full libvirt virt-manager virt-viewer dnsmasq edk2-ovmf iptables-nft swtpm


echo "Changing libvirt firewall backend."
sudo sed -i 's/#firewall_backend = "nftables"/firewall_backend = "iptables"/' /etc/libvirt/network.conf


echo "Adding our user to libvirt group."
sudo usermod -aG libvirt "$USER"


echo "Enabling libvirt service."
sudo systemctl enable --now libvirtd.socket


echo "Checking our libvirt network status."
if sudo virsh net-list --all | grep -q "default.*inactive"; then
echo "Default network exists and is inactive."
else echo "Default network is missing or not inactive. Check it manually."
exit 1 
fi


echo "Start and enabling autostart for libvirt network."
sudo virsh net-start default
sudo virsh net-autostart default
echo "SUCCESS.Don't forget to reboot your machine."
