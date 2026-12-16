#!/bin/sh
set -e
# JWT keys live in a volume: generated once, kept across deploys so logged-in users stay logged in
if [ ! -f /app/keys/app.key ]; then
  echo "Gerando par de chaves JWT em /app/keys"
  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out /app/keys/app.key
  openssl rsa -in /app/keys/app.key -pubout -out /app/keys/app.pub
fi
exec java $JAVA_OPTS -jar /app/app.jar
