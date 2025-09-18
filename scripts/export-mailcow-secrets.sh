#!/bin/bash

# Export MailCow secrets from Bitwarden to .env file
# This script creates .env file with all secrets for MailCow deployment

echo "🔐 Exporting MailCow secrets from Bitwarden to .env file..."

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
echo "📝 Creating .env file with MailCow secrets..."

cat > .env << EOF
# MailCow Production Environment Variables
# Generated from Bitwarden on $(date)
# DO NOT COMMIT THIS FILE TO GIT!

# Hetzner Cloud API (only needed if creating new server)
export HCLOUD_TOKEN="$(bw get password "Hetzner Cloud API Token")"

# MailCow Admin Password
export MAILCOW_ADMIN_PASSWORD="$(bw get password "Admin login")"

# Backup Configuration (Hetzner Storage Box)
export BACKUP_PASSPHRASE="$(bw get password "MailCow Backup Passphrase")"
export BACKUP_PRIVATE_KEY="$(bw get notes "MailCow Backup SSH Key")"
export BACKUP_USER="$(bw get username "Hetzner Storage Box MailCow")"
export BACKUP_HOST="$(bw get uri "Hetzner Storage Box MailCow" | sed 's|ssh://||' | sed 's|:23||')"

# Healthchecks.io monitoring (optional)
export BACKUP_HEALTHCHECK_URL="$(bw get uri "HealthChecks MailCow Backup" 2>/dev/null || echo '')"

# SSH Key for server access
export SSH_PUBLIC_KEY="$(bw get notes "MailCow Server SSH Key")"
EOF

# Set permissions
chmod 600 .env

echo "✅ .env file created successfully!"
echo "🔒 Permissions set to 600 (owner read/write only)"
echo ""
echo "📋 Usage:"
echo "   source .env                                           # Load variables"
echo "   ansible-playbook ansible/site.yml --extra-vars \"@config.yml\"  # Deploy with loaded variables"
echo ""
echo "⚠️  IMPORTANT: Delete .env file after deployment!"
echo "   rm .env"
echo ""
echo "🔐 Store these secrets in Bitwarden:"
echo "   - 'Hetzner Cloud API Token' (password) - only if creating new server"
echo "   - 'Admin login' (login with password) - MailCow admin password"
echo "   - 'MailCow Backup Passphrase' (login with password)"
echo "   - 'MailCow Backup SSH Key' (secure note with base64 private key)"
echo "   - 'Hetzner Storage Box MailCow' (login with username/URI)"
echo "   - 'MailCow Server SSH Key' (secure note with public key)"
echo "   - 'HealthChecks MailCow Backup' (login with URI) - OPTIONAL"
