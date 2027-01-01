#!/usr/bin/env bash
# Tarea 3: firma el SBOM, verifica la firma y comprueba que detecta cambios.
set -euo pipefail
cd "$(dirname "$0")/.."

SBOM=evidencias/despues/sbom-imagen.json
OUT=evidencias/firma
CLAVES="${CLAVES:-$HOME/.cosign-practica}"   # fuera del repositorio
[[ -f "$SBOM" ]] || { echo "Falta $SBOM: ejecuta antes ./scripts/1-analizar.sh despues" >&2; exit 1; }
mkdir -p "$OUT" "$CLAVES"; chmod 700 "$CLAVES"

if [[ ! -f "$CLAVES/cosign.key" ]]; then
  echo "Creando claves en $CLAVES (elige una contraseña y guárdala)"
  (cd "$CLAVES" && cosign generate-key-pair)
fi
cp "$CLAVES/cosign.pub" "$OUT/cosign.pub"
sha256sum "$SBOM" | tee "$OUT/sbom.sha256"

# shellcheck disable=SC2086  # COSIGN_EXTRA puede llevar varias opciones
cosign sign-blob --yes ${COSIGN_EXTRA:-} --key "$CLAVES/cosign.key" --bundle "$OUT/sbom.bundle.json" "$SBOM"

verificar() { # shellcheck disable=SC2086
  cosign verify-blob ${COSIGN_VERIFY_EXTRA:-} --key "$OUT/cosign.pub" --bundle "$OUT/sbom.bundle.json" "$1"; }

{
  echo "## SBOM original"
  verificar "$SBOM" 2>&1
  echo "Código de salida: 0"
} | tee "$OUT/verificacion.txt"

MOD=$(mktemp); trap 'rm -f "$MOD"' EXIT
cp "$SBOM" "$MOD"; echo 'Modified content' >> "$MOD"
set +e
SALIDA=$(verificar "$MOD" 2>&1); RC=$?
set -e
{ echo; echo "## Copia modificada"; echo "$SALIDA"; echo "Código de salida: $RC"; } | tee -a "$OUT/verificacion.txt"
[[ $RC -ne 0 ]] || { echo "ERROR: la copia modificada se ha aceptado" >&2; exit 1; }
echo; echo "Correcto: el original se acepta y la copia modificada se rechaza."
