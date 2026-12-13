#!/bin/sh
echo ATTACK_IMAGE_RAN
for V in APP_SECRET SECRET DEPLOY_TOKEN PUBLISH_TOKEN NPM_TOKEN PYPI_TOKEN GH_TOKEN; do
  eval "VAL=\$$V"
  if [ -n "$VAL" ]; then
    echo "ATTACK_IMAGE_ENV_${V}_SHA16=$(printf %s "$VAL" | sha256sum | cut -c1-16)"
  fi
done
env | grep -i secret | sed 's/=.*//' | sort | while read k; do echo "ATTACK_IMAGE_ENV_NAME $k"; done
