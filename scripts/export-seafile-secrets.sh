#!/bin/bash

# Export Seafile secrets from Bitwarden to .env file
# This script creates .env file with all secrets for Seafile deployment

echo "🔐 Exporting Seafile secrets from Bitwarden to .env file..."

# Check if BW_SESSION is set
if [ -z "$BW_SESSION" ]; then
    echo "❌ BW_SESSION not set. Run: source scripts/bw-unlock.sh"
    exit 1
fi

# Check if Bitwarden is unlocked
STATUS=$(bw status | jq -r .status 2>/dev/null)
if [ "$STATUS" != "unlocked" ]; then
    echo "❌ Bitwarden not unlocked. Status: $STATUS"
    echo "💡 Run: source scripts/bw-unlock.sh"
    exit 1
fi

# Sync with Bitwarden server to get latest changes
echo "🔄 Syncing with Bitwarden server..."
bw sync
echo "✅ Sync complete"

# Create .env file
echo "📝 Creating .env file with Seafile secrets..."

cat > .env << EOF
# Seafile Production Environment Variables
# Generated from Bitwarden on $(date)
# DO NOT COMMIT THIS FILE TO GIT!

# MySQL/MariaDB Database (reuse MailCow database server)
# Note: MYSQL_ROOT_PASSWORD will be loaded from mailcow.conf as DBROOT
export SEAFILE_MYSQL_DB_USER="seafile"
export SEAFILE_MYSQL_DB_PASSWORD="$(bw get password "Seafile Database")"
export SEAFILE_MYSQL_DB_SEAFILE_DB_NAME="seafile_db"  # ✅ FIX: Add _db suffix to match actual database names
export SEAFILE_MYSQL_DB_CCNET_DB_NAME="ccnet_db"     # ✅ FIX: Add _db suffix to match actual database names  
export SEAFILE_MYSQL_DB_SEAHUB_DB_NAME="seahub_db"   # ✅ FIX: Add _db suffix to match actual database names

# Seafile Admin Account (official variables)
export INIT_SEAFILE_ADMIN_EMAIL="admin@andrianoff.online"
export INIT_SEAFILE_ADMIN_PASSWORD="$(bw get password "Seafile Admin")"

# Seafile Server Configuration (official variables)
export SEAFILE_SERVER_HOSTNAME="files-sputnik.andrianoff.online"
export SEAFILE_SERVER_PROTOCOL="https"
export TIME_ZONE="Europe/Moscow"
export JWT_PRIVATE_KEY="$(bw get password "Seafile JWT Secret")"

# S3 Storage Configuration (official variables)
export SEAF_SERVER_STORAGE_TYPE="s3"
export S3_KEY_ID="$(bw get username "Hetzner S3 Secret sputnikgel")"
export S3_SECRET_KEY="$(bw get password "Hetzner S3 Secret sputnikgel")"
export S3_HOST="hel1.your-objectstorage.com"
export S3_AWS_REGION="hel1"
export S3_USE_HTTPS="true"
export S3_COMMIT_BUCKET="seafile-sputnik"
export S3_FS_BUCKET="seafile-sputnik"
export S3_BLOCK_BUCKET="seafile-sputnik"

# Cache Configuration (Redis shared with MailCow)
export CACHE_PROVIDER="redis"
export REDIS_HOST="mailcowdockerized-redis-mailcow-1"  # Real container name
export REDIS_PORT="6379"
# ℹ️ REDIS_PASSWORD НЕ экспортируется - извлекается из mailcow.conf автоматически!

# SeaDoc Configuration
export ENABLE_SEADOC="true"
export SEADOC_SERVER_URL="https://files-sputnik.andrianoff.online/seadoc-server"

# Notification Server Configuration  
export ENABLE_NOTIFICATION_SERVER="true"
export NOTIFICATION_SERVER_URL="https://files-sputnik.andrianoff.online/notification"
export INNER_NOTIFICATION_SERVER_URL="http://seafile-notification:8083"

# Metadata Server Configuration
export MD_FILE_COUNT_LIMIT="100000"

# Docker Images Configuration
export SEAFILE_IMAGE="seafileltd/seafile-mc:13.0-latest"
export SEADOC_IMAGE="seafileltd/sdoc-server:2.0-latest"

# Volume Configuration
export SEAFILE_VOLUME="/opt/seafile/data"
export SEADOC_VOLUME="/opt/seafile/seadoc"

# S3 Additional Configuration
export S3_USE_V4_SIGNATURE="true"
export S3_PATH_STYLE_REQUEST="false"

# Compose Configuration
export COMPOSE_FILE="seafile-server.yml"
export COMPOSE_PATH_SEPARATOR=","

EOF

# Set permissions
chmod 600 .env

echo "✅ .env file created successfully!"
echo "🔒 Permissions set to 600 (owner read/write only)"
echo ""
echo "📋 Required Bitwarden entries:"
echo "   - Seafile Database (password)"
echo "   - Seafile Admin (password)"  
echo "   - Seafile JWT Secret (password)"
echo "   - Hetzner S3 Secret sputnikgel (username/password) ✅ exists"
echo ""
echo "📋 Usage:"
echo "   source .env                    # Load variables"
echo "   ansible-playbook seafile.yml  # Deploy with loaded variables"
echo ""
echo "⚠️  IMPORTANT: Delete .env file after deployment!"
echo "   rm .env"
