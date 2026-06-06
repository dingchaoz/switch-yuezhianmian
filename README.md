# Kimi CLI Switch Kit

Small local setup kit for switching Kimi CLI between:

- `gateway`: route through your private Anthropic-compatible gateway.
- `native`: route directly through official Kimi Code API with your Kimi Coding API key.
- `oauth`: route directly through official Kimi Code OAuth login.

No API keys are stored in this repository. The installer writes private config files under `~/.kimi`.

## Install

```bash
git clone <your-repo-url> kimi-cli-switch-kit
cd kimi-cli-switch-kit
./install.sh
```

The installer asks for your Gateway token and optionally your Kimi Coding API key. It writes:

- `~/.local/bin/kimi-use`
- `~/.kimi/profiles/gateway.toml`
- `~/.kimi/profiles/native.toml`
- `~/.kimi/profiles/oauth.toml`

It also backs up the current `~/.kimi/config.toml` before switching.

## Use

```bash
kimi-use gateway
kimi --print --final-message-only -p "Reply exactly: gateway-ok"
```

```bash
kimi-use native
kimi --print --final-message-only -p "Reply exactly: native-ok"
```

```bash
kimi-use oauth
kimi login
kimi --print --final-message-only -p "Reply exactly: oauth-ok"
```

If native mode returns an auth error, check the Kimi Coding API key stored in:

```bash
~/.kimi/profiles/native.toml
```

If oauth mode returns an auth error, refresh official Kimi Code login:

```bash
kimi login
kimi-use oauth
```

## Environment Overrides

For non-interactive install:

```bash
GATEWAY_TOKEN="..." KIMI_CODING_API_KEY="..." ./install.sh
```

Optional variables:

```bash
GATEWAY_URL="https://fmr.finr.it.com"
KIMI_INSTALL_BIN_DIR="$HOME/.local/bin"
KIMI_NATIVE_BASE_URL="https://api.kimi.com/coding/v1"
```
