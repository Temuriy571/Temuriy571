#!/usr/bin/env bash
# Ambre Parfumes botini yangi Ubuntu serverga o'rnatish.
# Ishlatish (serverda, root sifatida):
#   bash <(curl -fsSL https://raw.githubusercontent.com/Temuriy571/Temuriy571/claude/intelligent-cori-gt7w7j/ambre_install.sh)
# Qayta ishga tushirsa ham bo'ladi: kodni yangilaydi, .env va bazaga tegmaydi.
set -euo pipefail

REPO="git@github.com:Temuriy571/ambre-bot.git"
DIR="/root/ambre-bot"
KEY="/root/.ssh/ambre_deploy"

say() { printf "\n\033[1;33m== %s\033[0m\n" "$*"; }

if [ "$(id -u)" != "0" ]; then echo "root sifatida ishga tushiring (sudo -i)"; exit 1; fi

say "1/6 Kerakli dasturlar o'rnatilmoqda"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq git python3 python3-venv python3-pip >/dev/null

say "2/6 GitHub kaliti"
mkdir -p /root/.ssh && chmod 700 /root/.ssh
if [ ! -f "$KEY" ]; then
  ssh-keygen -t ed25519 -N "" -C "ambre-server" -f "$KEY" >/dev/null
fi
cat > /root/.ssh/config <<EOF
Host github.com
  IdentityFile $KEY
  StrictHostKeyChecking accept-new
EOF
chmod 600 /root/.ssh/config
if ! git ls-remote "$REPO" >/dev/null 2>&1; then
  echo "Quyidagi kalitni GitHub'ga qo'shing:"
  echo "  github.com/Temuriy571/ambre-bot → Settings → Deploy keys → Add deploy key"
  echo "  Title: ambre-server, «Allow write access» belgilanMASIN."
  echo
  cat "$KEY.pub"
  echo
  read -r -p "Qo'shib bo'lgach, Enter bosing... " _ </dev/tty
  git ls-remote "$REPO" >/dev/null || { echo "GitHub kalitni qabul qilmadi. Qayta urinib ko'ring."; exit 1; }
fi

say "3/6 Bot kodi yuklanmoqda"
if [ -d "$DIR/.git" ]; then
  git -C "$DIR" pull --ff-only
else
  git clone -q "$REPO" "$DIR"
fi
cd "$DIR"
python3 -m venv venv
venv/bin/pip install -q --upgrade pip
venv/bin/pip install -q -r requirements.txt

say "4/6 Sozlamalar (.env)"
if [ ! -f .env ]; then
  echo "Bot tokeni ekranda ko'rinmaydi — bu normal."
  read -r -s -p "BotFather bergan token: " TOKEN </dev/tty; echo
  read -r -p "Sizning Telegram ID'ingiz (@userinfobot beradi): " ADMIN </dev/tty
  umask 077
  cat > .env <<EOF
BOT_TOKEN=$TOKEN
ADMIN_IDS=$ADMIN
BRAND=Ambre Parfumes
DB_PATH=ambre.db
EOF
  chmod 600 .env
else
  echo ".env bor — o'zgartirilmadi."
fi

say "5/6 Atrlar bazaga yuklanmoqda"
if [ ! -f ambre.db ]; then
  venv/bin/python import_products.py atrlar.csv
else
  echo "Baza bor — atrlar qayta yuklanmadi."
fi

say "6/6 Bot doimiy ishlaydigan qilib qo'yilmoqda"
cat > /etc/systemd/system/ambre-bot.service <<EOF
[Unit]
Description=Ambre Parfumes bot
After=network-online.target
Wants=network-online.target

[Service]
WorkingDirectory=$DIR
ExecStart=$DIR/venv/bin/python main.py
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
# Har kecha 03:15 da bazaning zaxira nusxasi (backups/ papkasi, oxirgi 30 kun)
echo "15 3 * * * root cd $DIR && venv/bin/python tools/backup.py >/dev/null 2>&1" > /etc/cron.d/ambre-backup
chmod 644 /etc/cron.d/ambre-backup

systemctl daemon-reload
systemctl enable -q ambre-bot
systemctl restart ambre-bot
sleep 4
if systemctl is-active -q ambre-bot; then
  say "Tayyor! Bot ishlayapti. Telegram'da botga /start yozing, keyin /admin."
else
  echo "Bot ishga tushmadi. Xatoni ko'rish:"
  journalctl -u ambre-bot -n 30 --no-pager
  exit 1
fi
