#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" == "--help" ]]; then
  cat <<'EOF'
Usage: ./scripts/start-cockroachdb.sh

Start Minikube with Docker, deploy CockroachDB, and forward its web console.
Requires Docker, Minikube, and kubectl. On macOS, starts Docker Desktop if needed.

Optional environment variables:
  KUBE_NAMESPACE  Existing Minikube namespace (default: default)
  CONSOLE_PORT    Local HTTPS port (default: 8080)
EOF
  exit 0
fi

if [[ $# -ne 0 ]]; then
  printf 'Unexpected argument. Run with --help for usage.\n' >&2
  exit 1
fi

for command in docker minikube kubectl; do
  if ! command -v "$command" >/dev/null 2>&1; then
    printf '%s is required. Install it before running this script.\n' "$command" >&2
    exit 1
  fi
done

if ! docker info >/dev/null 2>&1; then
  if [[ "$(uname -s)" != Darwin ]]; then
    printf 'Start your Docker engine and rerun this script.\n' >&2
    exit 1
  fi
  printf 'Starting Docker Desktop...\n'
  docker desktop start --timeout 120
fi

scripts_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
export KUBE_CONTEXT=minikube

# Minikube starts the Kubernetes API and refreshes its endpoint in kubeconfig.
minikube start -p "$KUBE_CONTEXT" --driver=docker --keep-context
"$scripts_dir/deploy-cockroachdb.sh"
exec "$scripts_dir/cockroachdb-console.sh"
