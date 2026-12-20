#!/usr/bin/env zsh

# Distribute stepca/service-certs/localhost.{crt,key} to the desktop containers.
# Obsidian mounts ./obsidian/config on the host, so copy there.
# Firefox uses the named volume firefox-config:/config, so copy into the
# running container and restart it to pick up the new certificate.

cd "$(dirname "$0")/.."

CERT_FILE_PATH="stepca/service-certs/localhost.crt"
KEY_FILE_PATH="stepca/service-certs/localhost.key"

if [[ ! -f "$CERT_FILE_PATH" ]]; then
  echo "No $CERT_FILE_PATH found, generate certificate & key first."
  exit 1
fi

if [[ ! -f "$KEY_FILE_PATH" ]]; then
  echo "No $KEY_FILE_PATH found, generate certificate & key first."
  exit 1
fi

BACKUP_DATE=$(date +"%Y-%m-%dT%H:%M:%S")

# Obsidian (host-mounted config)

OBSIDIAN_SSL_PATH="obsidian/obsidian/config/ssl"
OBSIDIAN_CERT_PATH="$OBSIDIAN_SSL_PATH/cert.pem"
OBSIDIAN_KEY_PATH="$OBSIDIAN_SSL_PATH/cert.key"

echo "Distributing certificate to $OBSIDIAN_SSL_PATH"

if [[ -f "$OBSIDIAN_CERT_PATH" ]]; then
  echo "Backing up existing certificate at $OBSIDIAN_CERT_PATH => $OBSIDIAN_CERT_PATH.$BACKUP_DATE"
  mv "$OBSIDIAN_CERT_PATH" "$OBSIDIAN_CERT_PATH.$BACKUP_DATE"
fi
cp "$CERT_FILE_PATH" "$OBSIDIAN_CERT_PATH"

if [[ -f "$OBSIDIAN_KEY_PATH" ]]; then
  echo "Backing up existing key at $OBSIDIAN_KEY_PATH => $OBSIDIAN_KEY_PATH.$BACKUP_DATE"
  mv "$OBSIDIAN_KEY_PATH" "$OBSIDIAN_KEY_PATH.$BACKUP_DATE"
fi
cp "$KEY_FILE_PATH" "$OBSIDIAN_KEY_PATH"

# Firefox (named volume: copy into the running container)

echo "Distributing certificate to firefox:/config/ssl"

if ! docker compose cp "$CERT_FILE_PATH" firefox:/config/ssl/cert.pem; then
  echo "WARNING: could not copy cert into firefox container (is it running?)."
  echo "Copy manually: docker compose cp stepca/service-certs/localhost.crt firefox:/config/ssl/cert.pem"
  exit 1
fi

if ! docker compose cp "$KEY_FILE_PATH" firefox:/config/ssl/cert.key; then
  echo "WARNING: could not copy key into firefox container (is it running?)."
  exit 1
fi

docker compose restart --no-deps firefox
