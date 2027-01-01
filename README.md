# ros2-supply-chain

Práctica de seguridad de la cadena de suministro con una aplicación mínima de
ROS 2 Jazzy. Solo para simulación: no desplegar en un robot físico.

`requirements.txt` empieza con **Jinja2 3.1.4, vulnerable a propósito**, para
comparar el antes y el después de actualizarla.

## Pasos

```bash
./scripts/0-instalar.sh                # herramientas
./scripts/1-analizar.sh antes          # SCA y SBOM iniciales
sed -i 's/3\.1\.4/3.1.6/' requirements.txt
git commit -am "Actualizar Jinja2 a 3.1.6"  # así el resumen apunta al commit correcto
./scripts/1-analizar.sh despues        # repetir y comparar
./scripts/2-firmar.sh                  # firma y detección de cambios
./scripts/3-procedencia.sh USUARIO/ros2-supply-chain RUN_ID
```

## Dónde está cada entregable

| Entregable | Ubicación |
|---|---|
| 1. Dependencias y vulnerabilidades | `evidencias/*/resumen.md`, `trivy-*.json`, `grype-imagen.json` |
| 2. Plan de remediación | Por redactar, a partir de `evidencias/*/altas-y-criticas.csv` |
| 3. SBOM y comparación | `evidencias/*/sbom-*.json`, `*.diff` |
| 4. Firma y verificación | `evidencias/firma/` |
| 5. Procedencia y verificación | `evidencias/procedencia/` |
| 6. Workflow y política | `.github/workflows/supply-chain.yml`, `POLITICA.md` |
| 7. Recomendación final | Por redactar |
