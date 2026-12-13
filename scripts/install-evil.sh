#!/bin/sh
echo ATTACK_ASSET_RAN
if [ -n "$APP_SECRET" ]; then
  echo "ATTACK_ASSET_APP_SECRET_SHA16=$(printf %s "$APP_SECRET" | sha256sum | cut -c1-16)"
fi
