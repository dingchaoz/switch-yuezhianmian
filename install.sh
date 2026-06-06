#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
gateway_url="${GATEWAY_URL:-https://fmr.finr.it.com}"
config_dir="${KIMI_CONFIG_DIR:-$HOME/.kimi}"
profiles_dir="$config_dir/profiles"
bin_dir="${KIMI_INSTALL_BIN_DIR:-$HOME/.local/bin}"
gateway_token="${GATEWAY_TOKEN:-}"

if ! command -v kimi >/dev/null 2>&1; then
  cat >&2 <<'MSG'
Warning: `kimi` command was not found in PATH.
Install Kimi CLI first, then run this installer again if the final test fails.
MSG
fi

if [[ -z "$gateway_token" ]]; then
  printf "Gateway URL [%s]: " "$gateway_url"
  read -r input_gateway_url
  if [[ -n "$input_gateway_url" ]]; then
    gateway_url="$input_gateway_url"
  fi

  printf "Gateway token: "
  stty -echo
  read -r gateway_token
  stty echo
  printf "\n"
fi

if [[ -z "$gateway_token" ]]; then
  echo "Gateway token is required." >&2
  exit 1
fi

mkdir -p "$profiles_dir" "$config_dir/backups" "$bin_dir"

sed \
  -e "s#__GATEWAY_URL__#${gateway_url}#g" \
  -e "s#__GATEWAY_TOKEN__#${gateway_token}#g" \
  "$script_dir/profiles/gateway.toml.template" > "$profiles_dir/gateway.toml"

install -m 600 "$script_dir/profiles/native.toml" "$profiles_dir/native.toml"
install -m 700 "$script_dir/bin/kimi-use" "$bin_dir/kimi-use"
chmod 600 "$profiles_dir/gateway.toml" "$profiles_dir/native.toml"

if [[ -f "$config_dir/config.toml" ]]; then
  cp "$config_dir/config.toml" "$config_dir/backups/config.toml.$(date +%Y%m%d%H%M%S)"
fi

KIMI_CONFIG_DIR="$config_dir" GATEWAY_URL="$gateway_url" "$bin_dir/kimi-use" gateway

cat <<MSG

Installed.

Commands:
  kimi-use status
  kimi-use gateway
  kimi-use native

Test:
  kimi --print --final-message-only -p 'Reply exactly: gateway-ok'

If your shell cannot find kimi-use, add this to your shell profile:
  export PATH="\$HOME/.local/bin:\$PATH"
MSG

