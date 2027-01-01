#!/usr/bin/env bash
# Tarea 3: verifica la procedencia de robot-demo.tar.gz (workflow provenance.yml).
# Uso: ./scripts/3-procedencia.sh USUARIO/REPO RUN_ID
set -euo pipefail
cd "$(dirname "$0")/.."

[[ $# -eq 2 ]] || { echo "Uso: $0 USUARIO/REPO RUN_ID" >&2; exit 1; }
REPO="$1"; RUN="$2"
OUT=evidencias/procedencia
mkdir -p "$OUT"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

gh run download "$RUN" --repo "$REPO" -n robot-demo -D "$TMP"
ART="$TMP/robot-demo.tar.gz"
verificar() { gh attestation verify "$1" --repo "$REPO" \
  --signer-workflow "$REPO/.github/workflows/provenance.yml" "${@:2}"; }

verificar "$ART" --format json > "$OUT/attestation.json"
{
  echo "## Artefacto original"
  echo "SHA-256: $(sha256sum "$ART" | cut -d' ' -f1)"
  echo "Verificación correcta. Código de salida: 0"
  echo "Commit del build:    $(jq -r '.[0].verificationResult.signature.certificate.sourceRepositoryDigest' "$OUT/attestation.json")"
  echo "Commit de este repo: $(git rev-parse HEAD 2>/dev/null || echo desconocido)"
} | tee "$OUT/verificacion.txt"

cp "$ART" "$TMP/modificado.tar.gz"; echo x >> "$TMP/modificado.tar.gz"
set +e
SALIDA=$(verificar "$TMP/modificado.tar.gz" 2>&1); RC=$?
set -e
{ echo; echo "## Copia modificada"; echo "$SALIDA"; echo "Código de salida: $RC"; } | tee -a "$OUT/verificacion.txt"
[[ $RC -ne 0 ]] || { echo "ERROR: la copia modificada se ha aceptado" >&2; exit 1; }
