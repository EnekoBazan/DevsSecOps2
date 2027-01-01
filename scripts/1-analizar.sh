#!/usr/bin/env bash
# Tareas 1 y 2: construye la imagen, la escanea y genera los SBOM.
# Uso: ./scripts/1-analizar.sh antes     (y luego)     ./scripts/1-analizar.sh despues
set -euo pipefail
cd "$(dirname "$0")/.."

ETAPA="${1:-}"
[[ "$ETAPA" =~ ^(antes|despues)$ ]] || { echo "Uso: $0 antes|despues" >&2; exit 1; }
for c in docker jq trivy syft grype; do
  command -v "$c" >/dev/null || { echo "Falta: $c" >&2; exit 1; }
done
OUT="evidencias/$ETAPA"
IMAGEN="ros2-supply-chain:$ETAPA"
mkdir -p "$OUT"

echo "== 1/5 Imagen base y build"
docker pull --quiet ros:jazzy-ros-base
BASE=$(docker image inspect ros:jazzy-ros-base --format '{{index .RepoDigests 0}}')
docker build --build-arg "BASE_IMAGE=$BASE" -t "$IMAGEN" .

echo "== 2/5 SCA con Trivy (código e imagen)"
trivy fs --quiet --scanners vuln --skip-dirs evidencias --format json --output "$OUT/trivy-codigo.json" .
trivy image --quiet --scanners vuln --format json --output "$OUT/trivy-imagen.json" "$IMAGEN"

echo "== 3/5 SBOM con Syft (código e imagen)"
syft dir:. --quiet --exclude './evidencias/**' --exclude './.git/**' -o "cyclonedx-json=$OUT/sbom-codigo.json"
syft "docker:$IMAGEN" --quiet -o "cyclonedx-json=$OUT/sbom-imagen.json"

echo "== 4/5 Escaneo del SBOM con Grype"
grype "sbom:$OUT/sbom-imagen.json" --quiet -o json > "$OUT/grype-imagen.json"

echo "== 5/5 Comparación y resumen"
for i in codigo imagen; do
  jq -r '.components[]? | select(.type != "file") | [.name, .version] | @tsv' \
    "$OUT/sbom-$i.json" | sort -u > "$OUT/$i.tsv"
done
diff -u "$OUT/codigo.tsv" "$OUT/imagen.tsv" > "$OUT/codigo-vs-imagen.diff" || true

# Lista de trabajo para el plan de remediación
jq -r '["paquete","instalada","corregida","cve","severidad","titulo"],
  ([.Results[]?.Vulnerabilities[]?
    | select(.Severity == "CRITICAL" or .Severity == "HIGH")]
    | sort_by(.Severity, .PkgName)[]
    | [.PkgName, .InstalledVersion, (.FixedVersion // "sin parche"),
       .VulnerabilityID, .Severity, (.Title // "")])
  | @csv' "$OUT/trivy-imagen.json" > "$OUT/altas-y-criticas.csv"

contar() { jq -r --arg s "$2" '[.Results[]?.Vulnerabilities[]? | select(.Severity == $s)] | length' "$1"; }
contar_grype() { jq -r --arg s "$2" '[.matches[]? | select((.vulnerability.severity | ascii_upcase) == $s)] | length' "$1"; }
{
  echo "# Resumen: $ETAPA"
  echo
  echo "- Fecha: $(date -Iseconds)"
  echo "- Commit: $(git rev-parse HEAD 2>/dev/null || echo 'sin commit')"
  echo "- Imagen base: \`$BASE\`"
  echo "- ID de la imagen: \`$(docker image inspect "$IMAGEN" --format '{{.Id}}')\`"
  echo "- $(trivy --version | head -1 | sed 's/Version/Trivy/'), Syft $(syft version -o json | jq -r .version), Grype $(grype version -o json | jq -r .version)"
  echo "- Base de datos de Trivy: $(trivy version --format json | jq -r '.VulnerabilityDB.UpdatedAt // "desconocida"')"
  echo "- Componentes: $(wc -l < "$OUT/codigo.tsv") en el código, $(wc -l < "$OUT/imagen.tsv") en la imagen"
  echo
  echo "| Severidad | Trivy código | Trivy imagen | Grype imagen |"
  echo "|---|---|---|---|"
  for s in CRITICAL HIGH MEDIUM LOW; do
    echo "| $s | $(contar "$OUT/trivy-codigo.json" $s) | $(contar "$OUT/trivy-imagen.json" $s) | $(contar_grype "$OUT/grype-imagen.json" $s) |"
  done
} > "$OUT/resumen.md"
cat "$OUT/resumen.md"

if [[ -f evidencias/antes/imagen.tsv && -f evidencias/despues/imagen.tsv ]]; then
  diff -u evidencias/antes/imagen.tsv evidencias/despues/imagen.tsv > evidencias/antes-vs-despues.diff || true
  echo; echo "Cambios en la imagen entre antes y después:"
  grep -E '^[+-][^+-]' evidencias/antes-vs-despues.diff || echo "(ninguno)"
fi
