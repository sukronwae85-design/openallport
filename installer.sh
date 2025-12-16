#!/bin/bash
# Script: open-all-for-vpn.sh
# Description: Open ALL ports for VPN server use

echo "================================================"
echo "          VPN SERVER FIREWALL SETUP"
echo "================================================"

# Update system
sudo apt update -y
sudo apt upgrade -y

# Install UFW if not installed
sudo apt install ufw -y

# Stop and reset any existing firewall
sudo ufw --force disable
sudo ufw --force reset

# SET ALL DEFAULTS TO ALLOW (NO DENY)
echo "Setting ALL defaults to ALLOW..."
sudo ufw default allow incoming    # IZINKAN semua yang masuk
sudo ufw default allow outgoing    # IZINKAN semua yang keluar
sudo ufw default allow routed      # IZINKAN semua yang diroute

# Open ALL UDP ports 1-65535
echo "Opening ALL UDP ports 1-65535..."
sudo ufw allow proto udp from any to any comment 'ALL UDP ports'

# Open ALL TCP ports 1-65535
echo "Opening ALL TCP ports 1-65535..."
sudo ufw allow proto tcp from any to any comment 'ALL TCP ports'

# Specifically ensure common VPN ports are open (redundant but safe)
echo "Ensuring common VPN ports are open..."
sudo ufw allow 1194/udp comment 'OpenVPN'
sudo ufw allow 1194/tcp comment 'OpenVPN TCP'
sudo ufw allow 51820/udp comment 'WireGuard'
sudo ufw allow 500/udp comment 'IPSec IKE'
sudo ufw allow 4500/udp comment 'IPSec NAT-T'
sudo ufw allow 1701/udp comment 'L2TP'
sudo ufw allow 1723/tcp comment 'PPTP'

# Open SSH, HTTP, HTTPS
sudo ufw allow 22/tcp comment 'SSH'
sudo ufw allow 80/tcp comment 'HTTP'
sudo ufw allow 443/tcp comment 'HTTPS'
sudo ufw allow 443/udp comment 'HTTPS/QUIC'

# Open DNS ports
sudo ufw allow 53/tcp comment 'DNS TCP'
sudo ufw allow 53/udp comment 'DNS UDP'

# Open common game/VoIP ports for full connectivity
sudo ufw allow 10000:20000/udp comment 'VoIP/RTP ports'

# Enable UFW with logging
sudo ufw logging on
sudo ufw --force enable

# Reload to apply
sudo ufw reload

# Disable IPv6 blocking if exists
sudo sed -i '/^IPV6=/s/=.*$/=yes/' /etc/default/ufw 2>/dev/null || true

# Create iptables rules to allow everything (double protection)
sudo iptables -P INPUT ACCEPT
sudo iptables -P FORWARD ACCEPT
sudo iptables -P OUTPUT ACCEPT
sudo iptables -F

# Save iptables rules if persistent is installed
sudo apt install iptables-persistent -y 2>/dev/null || true
sudo netfilter-persistent save 2>/dev/null || true

# Create test script
cat > /root/test-ports.sh << 'EOF'
#!/bin/bash
echo "=== VPN SERVER PORT STATUS ==="
echo "All ports are OPEN:"
echo "- UDP: 1-65535 (ALL)"
echo "- TCP: 1-65535 (ALL)"
echo ""
echo "Firewall Status:"
sudo ufw status verbose
echo ""
echo "Active Connections:"
sudo ss -tuln | head -20
echo ""
echo "Test from external:"
echo "Use: nc -vz YOUR_IP PORT"
echo "Or: nmap -p PORT YOUR_IP"
EOF

chmod +x /root/test-ports.sh

# Final output
echo ""
echo "================================================"
echo "            SETUP COMPLETED SUCCESSFULLY"
echo "================================================"
echo ""
echo "✅ SEMUA PORT TERBUKA FULL:"
echo "   • Semua port UDP 1-65535: IZIN"
echo "   • Semua port TCP 1-65535: IZIN"
echo "   • Default incoming: ALLOW (IZIN)"
echo "   • Default outgoing: ALLOW (IZIN)"
echo ""
echo "🔧 Untuk VPN, install:"
echo "   1. OpenVPN: sudo apt install openvpn"
echo "   2. WireGuard: sudo apt install wireguard"
echo "   3. SoftEther: Download from softether.org"
echo ""
echo "📊 Cek status:"
echo "   sudo ufw status numbered"
echo "   sudo ./test-ports.sh"
echo ""
echo "⚠️  PERHATIAN:"
echo "   - Server Anda SEKARANG TERBUKA FULL"
echo "   - Pastikan password SSH kuat!"
echo "   - Monitor log: sudo tail -f /var/log/ufw.log"
echo ""
echo "================================================"