#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
gateway_url="${GATEWAY_URL:-https://fmr.finr.it.com}"
native_base_url="${KIMI_NATIVE_BASE_URL:-https://api.kimi.com/coding/v1}"
config_dir="${KIMI_CONFIG_DIR:-$HOME/.kimi}"
profiles_dir="$config_dir/profiles"
bin_dir="${KIMI_INSTALL_BIN_DIR:-$HOME/.local/bin}"
gateway_token="${GATEWAY_TOKEN:-}"
kimi_coding_api_key="${KIMI_CODING_API_KEY:-}"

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

if [[ -z "$kimi_coding_api_key" ]]; then
  printf "Configure native Kimi Coding API key now? [y/N]: "
  read -r configure_native
  case "$configure_native" in
    y|Y|yes|YES)
      printf "Kimi native Base URL [%s]: " "$native_base_url"
      read -r input_native_base_url
      if [[ -n "$input_native_base_url" ]]; then
        native_base_url="$input_native_base_url"
      fi

      printf "Kimi Coding API key: "
      stty -echo
      read -r kimi_coding_api_key
      stty echo
      printf "\n"
      ;;
  esac
fi

mkdir -p "$profiles_dir" "$config_dir/backups" "$bin_dir"

sed \
  -e "s#__GATEWAY_URL__#${gateway_url}#g" \
  -e "s#__GATEWAY_TOKEN__#${gateway_token}#g" \
  "$script_dir/profiles/gateway.toml.template" > "$profiles_dir/gateway.toml"

if [[ -n "$kimi_coding_api_key" ]]; then
  sed \
    -e "s#__KIMI_NATIVE_BASE_URL__#${native_base_url}#g" \
    -e "s#__KIMI_CODING_API_KEY__#${kimi_coding_api_key}#g" \
    "$script_dir/profiles/native.toml.template" > "$profiles_dir/native.toml"
else
  sed \
    -e "s#__KIMI_NATIVE_BASE_URL__#${native_base_url}#g" \
    -e "s#__KIMI_CODING_API_KEY__##g" \
    "$script_dir/profiles/native.toml.template" > "$profiles_dir/native.toml"
fi

install -m 600 "$script_dir/profiles/oauth.toml" "$profiles_dir/oauth.toml"
install -m 700 "$script_dir/bin/kimi-use" "$bin_dir/kimi-use"
chmod 600 "$profiles_dir/gateway.toml" "$profiles_dir/native.toml" "$profiles_dir/oauth.toml"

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
  kimi-use oauth

Test:
  kimi --print --final-message-only -p 'Reply exactly: gateway-ok'

If your shell cannot find kimi-use, add this to your shell profile:
  export PATH="\$HOME/.local/bin:\$PATH"
MSG
