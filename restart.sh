#!/bin/zsh
# Repornește MariaDB
export PATH="/opt/homebrew/bin:$PATH"

echo "Repornesc MariaDB..."
brew services restart mariadb

printf "Aștept"
for i in {1..60}; do
  if mariadb-admin ping --silent &>/dev/null; then
    echo "\n✅ MariaDB rulează — 127.0.0.1:3306 (${i}s)"
    exit 0
  fi
  printf "."; sleep 1
done
echo "\n❌ MariaDB nu a pornit în 60s. Log: /opt/homebrew/var/mysql/$(hostname).err"
exit 1
