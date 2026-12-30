#!/usr/bin/env bash
# Local PR-Agent review runner.
#
# Usage:
#   run-pr-agent.sh <PR_URL> ["extra instructions"] [model]
#
# Config (environment variables or ~/.pr-agent.env; see pr-agent.env.example):
#   PR_AGENT_LLM_API_KEY    required — LLM API key (never commit this)
#   PR_AGENT_LLM_MODEL      default deepseek-chat
#   PR_AGENT_LLM_API_BASE   default https://api.deepseek.com
#   PR_AGENT_MAX_TOKENS     default 128000 (model context window)
#   PR_AGENT_ENV            optional path to the env file (default ~/.pr-agent.env)
#
# Requires: pip install pr-agent==0.51.0 ; gh auth login
set -euo pipefail

ENV_FILE="${PR_AGENT_ENV:-$HOME/.pr-agent.env}"
if [ -f "$ENV_FILE" ]; then
  set -a
  # shellcheck disable=SC1090
  . "$ENV_FILE"
  set +a
fi

PR_URL="${1:?usage: $0 <PR_URL> [extra instructions] [model]}"
EXTRA="${2:-}"
MODEL="${3:-${PR_AGENT_LLM_MODEL:-deepseek-chat}}"
BASE="${PR_AGENT_LLM_API_BASE:-https://api.deepseek.com}"
MAX_TOKENS="${PR_AGENT_MAX_TOKENS:-128000}"
KEY="${PR_AGENT_LLM_API_KEY:?set PR_AGENT_LLM_API_KEY in $ENV_FILE or environment}"

export GITHUB__USER_TOKEN="$(gh auth token)"
export OPENAI__KEY="$KEY"
export OPENAI__API_BASE="$BASE"
export CONFIG__MODEL="openai/$MODEL"
export LITELLM_LOCAL_MODEL_COST_MAP=True
export CONFIG__CUSTOM_MODEL_MAX_TOKENS="$MAX_TOKENS"
export CONFIG__FALLBACK_MODELS='[]'
export PR_REVIEWER__EXTRA_INSTRUCTIONS="$EXTRA"

exec pr-agent --pr_url="$PR_URL" review
