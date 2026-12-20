# SAD · Cumplimiento normativo de la web de RyeNyt (RA7)

**Web publicada: https://alejor07.github.io/ProyectoASIR2/SAD/**

Web de **RyeNyt**, la aplicación de calificación de música del proyecto intermodular, publicada con GitHub Pages y preparada para cumplir el RGPD, la LOPDGDD y la LSSI-CE: textos legales, banner de cookies que bloquea las cookies no técnicas hasta que se aceptan y formulario que informa y pide consentimiento. En esta carpeta se documenta también qué datos personales trata RyeNyt, quién los trata y cómo se protegen.

> Todos los datos personales de esta web y de esta documentación son **ficticios**. El repositorio es público y la web no recoge datos de verdad: el formulario valida los campos pero no envía nada, y la analítica es simulada.

## Equipo

Alejo Ruiz, Natalia Arce, Mateo Gutiérrez y Simón Jiménez.

## Responsables por bloque

| Bloque | Responsable | Archivos |
|---|---|---|
| A. Empresa, normativa y figuras | Natalia Arce | [`docs/A_empresa_y_figuras.md`](docs/A_empresa_y_figuras.md) |
| B. Registro de tratamientos y BDD de clientes | Mateo Gutiérrez | [`docs/B_registro_tratamientos.md`](docs/B_registro_tratamientos.md), [`datos/clientes_ficticios.csv`](datos/clientes_ficticios.csv) |
| C. Aviso legal | Simón Jiménez | [`aviso-legal.html`](aviso-legal.html) |
| D. Política de privacidad | Natalia Arce | [`privacidad.html`](privacidad.html) |
| E. Cookies: política y banner | Alejo Ruiz | [`cookies.html`](cookies.html), [`js/consentimiento.js`](js/consentimiento.js) |
| F. Formulario de contacto | Mateo Gutiérrez | [`index.html`](index.html), [`js/formulario.js`](js/formulario.js) |
| G. Ejercicio de derechos | Simón Jiménez | [`docs/G_ejercicio_derechos.md`](docs/G_ejercicio_derechos.md) |
| H. Seguridad y normas de gestión | Simón Jiménez | [`docs/H_seguridad.md`](docs/H_seguridad.md) |
| I. Autoauditoría | Todo el equipo, coordina Alejo Ruiz | [`docs/I_autoauditoria.md`](docs/I_autoauditoria.md) |

Alejo coordina además la integración: pie común con enlaces legales en todas las páginas, este README y la comprobación final de la web publicada.

## Índice

- [Portada y formulario de contacto](index.html) (bloque F)
- [Aviso legal](aviso-legal.html) (bloque C)
- [Política de privacidad](privacidad.html) (bloque D)
- [Política de cookies](cookies.html) (bloque E)
- [A. Empresa, normativa y figuras](docs/A_empresa_y_figuras.md)
- [B. Registro de tratamientos](docs/B_registro_tratamientos.md) y [datos de clientes ficticios](datos/clientes_ficticios.csv)
- [G. Ejercicio de derechos](docs/G_ejercicio_derechos.md)
- [H. Seguridad y normas de gestión](docs/H_seguridad.md)
- [I. Autoauditoría](docs/I_autoauditoria.md)
- [Evidencias](evidencias/) — capturas de las pruebas con F12

## Estado actual (20 de diciembre de 2026)

- [x] Web publicada en GitHub Pages con los bloques C, D, E y F: aviso
  legal, privacidad, cookies con banner que bloquea la analítica
  simulada hasta aceptar y formulario con primera capa y boletín
  opcional.
- [x] Bloques documentales A, B, G y H completos, con el CSV de 15
  usuarios ficticios.
- [x] Bloque I, autoauditoría, con la lista de comprobación y las
  correcciones enlazadas a commits.
- [ ] Tres capturas F12 del banner en `evidencias/` (Alejo).
- [ ] Cerrar la revisión de la autoauditoría en clase con todo el
  equipo y aplicar las correcciones que salgan.
- [ ] Commits propios de cada responsable y confirmación del reparto
  por todo el equipo.
- [ ] Etiqueta `entrega-final` en el último commit y entrega del
  enlace del repositorio por Teams.

Los datos del titular de RyeNyt están confirmados y son los mismos en
todos los módulos del proyecto; el formulario lleva boletín opcional y
la analítica es simulada.

## Plan de trabajo seguido

| Cuándo | Qué | Quién |
|---|---|---|
| Semana 1 | Lecturas de la AEPD y Facilita RGPD. Bloques A y B | Natalia, Mateo |
| Semana 2 | Bloques C, D, E y F publicados | Simón, Natalia, Alejo, Mateo |
| Sesión 2 (clase) | Enseñar el registro de tratamientos y el banner funcionando en F12; corregir | Todo el equipo |
| Semanas 2-3 | Bloques G y H | Simón |
| Semana 3 (clase) | Autoauditoría I, correcciones y etiqueta `entrega-final` | Todo el equipo |

## Reglas de trabajo

- Cada responsable sube su bloque con sus propios commits, repartidos a lo largo de las tres semanas. El historial de commits forma parte de la evaluación y la nota es individual.
- Ningún dato personal real en archivos, capturas ni mensajes de commit.
- Los textos legales deben coincidir entre sí y con lo que la web hace de verdad: mismos datos del titular en el aviso legal y en privacidad, mismos tratamientos en el registro y en privacidad, y mismas cookies en la política y en el banner.
- En la revisión final, cualquier miembro debe poder explicar cualquier bloque, también el JavaScript del banner.
