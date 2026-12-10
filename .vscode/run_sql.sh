#!/bin/zsh
DIR="$1"
FILE="$2"
cd "$DIR" 2>/dev/null || exit 1
DB=$(ls *.db 2>/dev/null | head -n 1)
if [ -n "$DB" ]; then
    /usr/bin/sqlite3 -header -column "$DB" < "$FILE"
else
    /usr/bin/sqlite3 -header -column ":memory:" < "$FILE"
fi
