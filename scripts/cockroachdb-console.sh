#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" == "--help" ]]; then
  cat <<'EOF'
Usage: ./scripts/cockroachdb-console.sh

Forward the web console of an existing CockroachDB Deployment to localhost.
Keep this script running while using the console. Press Ctrl+C to stop forwarding.

Optional environment variables:
  KUBE_CONTEXT    Kubernetes context (default: minikube)
  KUBE_NAMESPACE  Existing namespace (default: default)
  CONSOLE_PORT    Local HTTPS port (default: 8080)
EOF
  exit 0
fi

if [[ $# -ne 0 ]]; then
  printf 'Unexpected argument. Run with --help for usage.\n' >&2
  exit 1
fi

context="${KUBE_CONTEXT:-minikube}"
namespace="${KUBE_NAMESPACE:-default}"
port="${CONSOLE_PORT:-8080}"

if [[ ! "$port" =~ ^[1-9][0-9]{0,4}$ ]] || (( port > 65535 )); then
  printf 'CONSOLE_PORT must be a number from 1 to 65535.\n' >&2
  exit 1
fi

printf 'Once forwarding starts, open https://localhost:%s (Ctrl+C to stop).\n' "$port"
exec kubectl --context "$context" --namespace "$namespace" port-forward \
  --address localhost deployment/cockroachdb-deployment "$port:8080"
