#!/bin/bash
# Installer Dropbear 2019.78 dengan Banner FighterTunnel

# Hapus dropbear lama
systemctl stop dropbear 2>/dev/null
systemctl disable dropbear 2>/dev/null
apt remove --purge -y dropbear
apt autoremove -y
apt clean

# Fix dependency broken kalau ada
apt --fix-broken install -y

# Update dan install tools build
apt update -y
apt install -y build-essential wget curl git

# Download dan compile Dropbear 2019.78
cd /usr/src
wget https://matt.ucc.asn.au/dropbear/releases/dropbear-2019.78.tar.bz2
tar -xjf dropbear-2019.78.tar.bz2
cd dropbear-2019.78
./configure
make && make install

# Buat folder config dropbear
mkdir -p /etc/dropbear

# Generate host keys
dropbearkey -t rsa -f /etc/dropbear/dropbear_rsa_host_key
dropbearkey -t dss -f /etc/dropbear/dropbear_dss_host_key
dropbearkey -t ecdsa -f /etc/dropbear/dropbear_ecdsa_host_key
dropbearkey -t ed25519 -f /etc/dropbear/dropbear_ed25519_host_key

# Buat banner custom
cat <<EOF > /etc/fightertunnel.txt
<div class style ="text-align: center;">
<font color="#00ffff">S</font><font color="#17e8ff">S</font><font color="#2ed1ff">H</font><font color="#45baff"> </font><font color="#5ca3ff">P</font><font color="#738cff">R</font><font color="#8a75ff">E</font><font color="#a15eff">M</font><font color="#b847ff">I</font><font color="#cf30ff">U</font><font color="#e619ff">M</font><font color="#ff00ff"> </font><font color="#ff17e8">B</font><font color="#ff2ed1">Y</font><font color="#ff45ba"> </font><font color="#ff5ca3">1</font><font color="#ff738c">F</font><font color="#ff8a75">O</font><font color="#ffa15e">R</font><font color="#ffb847">C</font><font color="#ffcf30">R</font><br><br>
<font color="red">MAXIMAL DIPAKAI SESUAI ORDER!!</font><br>
<font color="#84ecdb">
JIKA BELI AKUN UNTUK 1 PENGGUNA<br>
MAKA DIPAKAI UNTUK 1 ORANG<br>
JIKA BELI AKUN UNTUK 2 PENGGUNA <br>
MAKA DIPAKAI UNTUK 2 ORANG</font><br><br>
</font>
<font color="red">JIKA MELANGGAR, AKUN AKAN EXPIRED<br>
DAN TIDAK AKAN BISA DIGUNAKAN</font><br>
<font color="#84ecdb">
JIKA AKUN EXPIRED SEBELUM WAKTUNYA<br>
HUBUNGI ADMIN</font><br>
http://wa.me/6289527159281

<br>
<br>
</font>
<font color="#84ecdb">
ORDER VIA BOT 1FORCR STORE<br>
https://t.me/BOT1FORCR_STORE_bot
<br>
INFORMASI SEPUTAR CONFIG DAN SSH<br>
https://t.me/Oneforcr_info<br>

JIKA ADA KENDALA WA<br>
http://wa.me/6289527159281</font>
EOF

# Link juga ke /etc/issue.net biar semua client baca
ln -sf /etc/fightertunnel.txt /etc/issue.net

# Buat systemd service baru
cat <<EOF > /etc/systemd/system/dropbear.service
[Unit]
Description=Dropbear SSH server
After=network.target

[Service]
ExecStart=/usr/local/sbin/dropbear -F -p 109 -p 143 -b /etc/fightertunnel.txt


[Install]
WantedBy=multi-user.target
EOF

# Reload systemd dan aktifkan dropbear
systemctl daemon-reload
systemctl enable dropbear
systemctl restart dropbear

echo "✅ Dropbear 2019.78 berhasil diinstall"
echo "📌 Banner aktif di: /etc/fightertunnel.txt"
