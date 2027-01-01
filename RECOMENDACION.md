# Recomendación de despliegue

## Decisión

- **Entorno de simulación: apto** para un despliegue controlado.
- **Robot físico: bloqueado.** Falta la validación de seguridad física.

## Justificación

| Control | Resultado | Evidencia |
|---|---|---|
| Altas y críticas con parche | Ninguna, según Trivy | `evidencias/despues/trivy-imagen.json` |
| Altas y críticas sin parche | Riesgo analizado y aceptado hasta el 1/2/2027 | `PLAN_REMEDIACION.md` |
| Firma del SBOM | Válida; la copia modificada se rechaza | `evidencias/firma/verificacion.txt` |
| Procedencia de `robot-demo.tar.gz` | Válida: repositorio, workflow y commit `7db1e39`; la copia modificada se rechaza | `evidencias/procedencia/` |
| Procedencia de la imagen | La verifica el job `deploy` antes del despliegue simulado | Ejecución de `Secure supply chain` |
| Seguridad física | No evaluada | – |

## Riesgos y límites

1. **El kernel del anfitrión no se ha analizado.** Las vulnerabilidades de
   `linux-libc-dev` no se explotan desde la imagen, pero sí pueden afectar al
   equipo que la ejecuta.
2. **El SBOM firmado es de la imagen construida en local**, no de la que construye
   y certifica GitHub Actions. Usan la misma receta, pero son builds distintos. En
   producción habría que firmar el SBOM de la imagen que se despliega.
3. **Los análisis locales no están ligados a un commit**, porque la carpeta no era
   un repositorio Git. Los builds de GitHub Actions sí lo están.
4. **Las etiquetas de las imágenes base pueden cambiar.** El digest de ROS queda
   registrado en cada build, pero el de `python:3.12-slim` no.
5. **Los escáneres solo ven vulnerabilidades conocidas.** No detectan fallos
   propios del código ni vulnerabilidades sin publicar.
6. **Una firma o procedencia válida no demuestra que el software sea seguro**,
   solo quién lo firmó o cómo se construyó.

## Condiciones para un robot físico

1. Validación de seguridad en simulación y en un entorno controlado.
2. Kernel y sistema del robot analizados y actualizados.
3. SBOM y firma generados sobre la misma imagen que se despliega.
4. Despliegue gradual, con parada de emergencia, vuelta atrás y monitorización.

## Lección aprendida

En el primer intento, el análisis de «después» dio el mismo resultado que el de
«antes»: se había construido la imagen con los archivos sin corregir. La firma de
ese SBOM era válida, pero el contenido no era el esperado. **Una firma válida
garantiza que el archivo no ha cambiado, no que sea el correcto.** Se detectó al
comparar los SBOM y se repitieron el análisis y la firma.
