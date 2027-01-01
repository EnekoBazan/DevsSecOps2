#!/usr/bin/env bash
# Instala Trivy, Syft, Grype, Cosign y GitHub CLI en ~/.local/bin.
# Versiones y sumas SHA-256 fijadas: si un archivo cambia, no se instala.
set -euo pipefail

DESTINO="${DESTINO:-$HOME/.local/bin}"
mkdir -p "$DESTINO"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

case "$(uname -m)" in
  x86_64)
    ARQ=amd64; TRIVY_ARQ=64bit
    SHA_TRIVY=c9504e6ff8184b91e8e7266c84ad8538f76347f1e5488e07cb083855883cd9a6
    SHA_SYFT=8bf6b1b9f1cd0b9eaca595f8f4b45f5d2815850a5b0f78d31fac0023772d24e8
    SHA_GRYPE=eac3d7bfde660dcf286c32da3e470e1dd957fe5fe31bf4b32967587b35fb28fe
    SHA_COSIGN=51c91de4d1a42872db0067b48518175e8cb08f6c1d53c21bdc8cb1c552f53afe
    SHA_GH=09e70fd99387e52be0194131aafbac111d3404970ccc0a936f77654bba5f691e ;;
  aarch64)
    ARQ=arm64; TRIVY_ARQ=ARM64
    SHA_TRIVY=fd74c0251b136a68532f1cdbe38c3a52c2da1b4f11b0b81f643babfbc36ca595
    SHA_SYFT=3d9c44f7ce58599d3bd81461dfec1db79d0df5590485376831b079896448b1e2
    SHA_GRYPE=aa47fcf12b17facbb55c7d620ce2eb819e2bc4a2fd3f1b5a67c416532cb5f145
    SHA_COSIGN=c84ae4e7cf6e53144927a255cc74f160d737d916332d2e78eec681ec33b90977
    SHA_GH=46bb1b078dc84ce817b6a14dc1eeb3e1d7c7e6c16f61a84b73ed8a2f4466df02 ;;
  *) echo "Arquitectura no contemplada: $(uname -m)" >&2; exit 1 ;;
esac

descargar() { # url sha256 destino
  curl -fsSL --retry 3 -o "$3" "$1"
  echo "$2  $3" | sha256sum --check --quiet
}
GH=https://github.com

echo "Instalando en $DESTINO ..."
descargar "$GH/aquasecurity/trivy/releases/download/v0.77.0/trivy_0.77.0_Linux-$TRIVY_ARQ.tar.gz" "$SHA_TRIVY" "$TMP/trivy.tgz"
tar -xzf "$TMP/trivy.tgz" -C "$DESTINO" trivy
descargar "$GH/anchore/syft/releases/download/v1.58.0/syft_1.58.0_linux_$ARQ.tar.gz" "$SHA_SYFT" "$TMP/syft.tgz"
tar -xzf "$TMP/syft.tgz" -C "$DESTINO" syft
descargar "$GH/anchore/grype/releases/download/v0.124.0/grype_0.124.0_linux_$ARQ.tar.gz" "$SHA_GRYPE" "$TMP/grype.tgz"
tar -xzf "$TMP/grype.tgz" -C "$DESTINO" grype
descargar "$GH/sigstore/cosign/releases/download/v3.1.7/cosign-linux-$ARQ" "$SHA_COSIGN" "$TMP/cosign"
install -m 755 "$TMP/cosign" "$DESTINO/cosign"
descargar "$GH/cli/cli/releases/download/v2.108.0/gh_2.108.0_linux_$ARQ.tar.gz" "$SHA_GH" "$TMP/gh.tgz"
tar -xzf "$TMP/gh.tgz" -C "$TMP"
install -m 755 "$TMP/gh_2.108.0_linux_$ARQ/bin/gh" "$DESTINO/gh"

echo "Instalado: trivy 0.77.0, syft 1.58.0, grype 0.124.0, cosign 3.1.7, gh 2.108.0"
case ":$PATH:" in
  *":$DESTINO:"*) ;;
  *) echo "Falta en el PATH. Ejecuta:  export PATH=\"$DESTINO:\$PATH\"" ;;
esac
