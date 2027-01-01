# Plan de remediación

Análisis del 1 de enero de 2027 con Trivy 0.77.0, Syft 1.58.0 y Grype 0.124.0.
Base de datos de Trivy: 31 de diciembre de 2026. Las cifras cambiarán con otra
base de datos o al actualizarse la imagen base.

## Resultado

| Trivy | Código antes | Código después | Imagen antes | Imagen después |
|---|---|---|---|---|
| CRITICAL | 0 | 0 | 18 | 18 |
| HIGH | 0 | 0 | 385 | 383 |
| MEDIUM | 3 | 0 | 956 | 953 |
| LOW | 0 | 0 | 718 | 718 |

Son hallazgos, no CVE únicos: si un CVE afecta a varios paquetes, cuenta varias
veces. Tras la remediación, **todas las altas y críticas que quedan en Trivy son
de un solo paquete, `linux-libc-dev`, y ninguna tiene parche**.

## Dependencias

- **Directa:** Jinja2, declarada en `requirements.txt`.
- **Transitiva:** MarkupSafe, que instala Jinja2. No aparece en el SBOM del
  código, solo en el de la imagen.
- **Heredadas:** casi todo lo demás. El código declara 5 componentes (Jinja2 y 4
  acciones de GitHub) y la imagen contiene 761, que vienen de Ubuntu y ROS.

## Corregido

| Componente | Cambio | Vulnerabilidad | Riesgo en esta aplicación |
|---|---|---|---|
| `login`, `passwd` | 4ubuntu3.2 → 4ubuntu3.4 | CVE-2026-150246 (HIGH), escalada local a root | Bajo: requiere acceso local y el contenedor no usa root. Se corrige porque hay parche |
| Jinja2 | 3.1.4 → 3.1.6 | CVE-2024-56201, CVE-2024-56326 y CVE-2025-27516 (MEDIUM), escape del *sandbox* | Muy bajo: la plantilla es fija y no usa datos externos. Se corrige porque es una dependencia directa y fácil de actualizar |

## Riesgo residual documentado

### `linux-libc-dev`: 18 CRITICAL y 383 HIGH, sin parche

- **Qué es:** las cabeceras del kernel, necesarias para compilar. No contiene el
  kernel. Lo arrastra `libc6-dev`.
- **Alcance:** el contenedor usa el kernel del equipo anfitrión, así que estos
  fallos no se explotan a través de este paquete.
- **Contraste:** Grype no los muestra porque, por defecto, no asocia las
  cabeceras con las vulnerabilidades del kernel.
- **Decisión:** aceptar temporalmente en la imagen.
- **Condición:** el kernel del robot o servidor sí puede estar afectado. Debe
  analizarse y actualizarse aparte.
- **Mejora:** usar una imagen final sin herramientas de compilación.

### Librerías de Python de Ubuntu: 16 HIGH, solo en Grype

Afectan a `cryptography` (12), `setuptools` (2), `docutils` (1) y `lxml` (1).

- Grype compara el número de versión original de cada librería. Ubuntu suele
  corregir fallos sin cambiar ese número, así que **pueden ser falsos positivos**.
- Trivy, que usa los datos de Ubuntu, solo confirma el de `docutils`
  (CVE-2026-144963), como MEDIUM y sin parche.
- Las 12 de `cryptography` están infladas: se detecta dos veces, y algunos fallos
  aparecen con identificador CVE y GHSA.
- El nodo no importa directamente ninguna de estas librerías.
- **Decisión:** aceptar temporalmente y comprobar cada una en los avisos de Ubuntu.

## Pendiente

| Prioridad | Acción |
|---|---|
| Media | Actualizar `sudo` (2 MEDIUM) y `libsqlite3` (2 MEDIUM en 2 paquetes): ya tienen parche |
| Baja | Actualizar `curl` y `libcurl` (1 LOW en 3 paquetes): ya tienen parche |
| Media | Comprobar en los avisos de Ubuntu las altas que solo detecta Grype |
| Media | Probar una imagen final sin compiladores |
| Continua | Repetir el análisis cada semana y al publicar una versión de la imagen base |

El *security gate* no bloquea las pendientes porque solo actúa sobre HIGH y
CRITICAL con parche.

Próxima revisión del riesgo aceptado: **1 de febrero de 2027**.

Evidencias: `evidencias/antes`, `evidencias/despues` y
`evidencias/antes-vs-despues.diff`.
