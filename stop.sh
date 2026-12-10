#!/bin/zsh
# Oprește MariaDB (nu mai pornește automat la login până la ./start.sh)
export PATH="/opt/homebrew/bin:$PATH"

echo "Opresc MariaDB..."
brew services stop mariadb

if mariadb-admin ping --silent &>/dev/null; then
  echo "❌ MariaDB încă rulează"
  exit 1
fi
echo "⏹  MariaDB oprit"
