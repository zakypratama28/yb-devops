#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

TO=${1:?pakai: approve.sh beta|live VERSI}
TAG=${2:?pakai: approve.sh beta|live VERSI}
case "$TO" in beta|live) ;; *) echo "target harus beta atau live"; exit 1 ;; esac

read -rp "Setujui $TAG untuk $TO? ketik APPROVE: " A
[ "$A" = APPROVE ] || { echo dibatalkan; exit 1; }
mkdir -p approvals
echo "$(date -Is) oleh $(whoami) menyetujui $TAG -> $TO" | tee "approvals/$TO-$TAG.approved"
