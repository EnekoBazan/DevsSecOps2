# Política de despliegue

Propuesta inicial. Revísala con los resultados reales antes de entregarla.

| Condición | Decisión | Dónde se comprueba |
|---|---|---|
| Vulnerabilidad HIGH o CRITICAL **con parche disponible** | Bloquear hasta actualizar | `Security gate` |
| Vulnerabilidad HIGH o CRITICAL **sin parche** | No bloquea sola; se analiza y se documenta el riesgo | Revisión manual del informe |
| Procedencia ausente, inválida, o de otro repo, workflow o commit | Bloquear | Job `deploy` |
| Firma del SBOM inválida | Bloquear | Manual: `scripts/2-firmar.sh` |
| Riesgo residual aprobado | Excepción temporal | `.trivyignore.yaml` |
| Validación de seguridad física incompleta | Bloquear el despliegue en robot | Manual |

## Diferencia con el PDF

El ejemplo de la solución 12 bloquea cualquier HIGH o CRITICAL. Aquí se añade
`--ignore-unfixed`, porque bloquear por algo que nadie ha corregido aún no da
ninguna acción posible. A cambio, las vulnerabilidades sin parche **deben
revisarse a mano**: siguen apareciendo en `trivy-imagen.json`.

## Excepciones

Van en `.trivyignore.yaml`, mediante Pull Request, con CVE, motivo, responsable y
`expired_at`. Al caducar, el gate vuelve a bloquear.
