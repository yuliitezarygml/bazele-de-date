#!/bin/zsh
# Arată dacă MariaDB rulează
export PATH="/opt/homebrew/bin:$PATH"

if mariadb-admin ping --silent &>/dev/null; then
  echo "✅ MariaDB rulează — 127.0.0.1:3306"
  mariadb -N -e "SELECT CONCAT('Versiune: ', VERSION())" 2>/dev/null
else
  echo "⏹  MariaDB este oprit (pornește cu ./start.sh)"
fi
