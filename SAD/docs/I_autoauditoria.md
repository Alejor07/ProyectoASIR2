# I. Autoauditoría de la web de RyeNyt

**Fecha:** 20 de diciembre de 2026
**Responsables:** todo el equipo; coordina Alejo Ruiz.
**Web auditada:** https://alejor07.github.io/ProyectoASIR2/SAD/

Autoauditoría del cumplimiento normativo de la web de RyeNyt, bloque a
bloque, con las evidencias comprobadas, los fallos encontrados y las
correcciones aplicadas enlazadas a sus commits.

## Lista de comprobación

### Publicación y estructura

- [x] El repositorio es público y la web carga en GitHub Pages.
- [x] La portada, el aviso legal, la privacidad y la política de
  cookies responden correctamente, igual que la hoja de estilos y los
  dos scripts.
- [x] El README de SAD enlaza la web publicada al principio y la
  documentación de cada bloque.
- [x] Todos los datos personales son ficticios; no hay datos reales de
  ningún miembro del equipo ni de terceros.
- [x] La web no carga recursos externos: fuentes del sistema y ningún
  servicio de terceros. El único enlace externo es el de la AEPD en la
  política de privacidad.

### A. Empresa, normativa y figuras

- [x] La empresa y sus datos ficticios coinciden en el aviso legal, la
  privacidad y el bloque A.
- [x] La normativa aplicable se cita con sus artículos: RGPD, LOPDGDD,
  LSSI-CE y Guía de cookies de la AEPD.
- [x] RyeNyt, S.L. es el responsable del tratamiento, sin
  corresponsables; GitHub y, en el futuro, AWS son encargados según el
  artículo 28 RGPD.
- [x] Se razona por qué el delegado de protección de datos no es
  obligatorio en el estado actual de RyeNyt (art. 37 RGPD y art. 34
  LOPDGDD) y el uso de Facilita RGPD como punto de partida.

### B. Registro de tratamientos y datos ficticios

- [x] Inventario de datos personales con origen, ubicación y finalidad.
- [x] Registro de actividades del artículo 30 RGPD con siete
  tratamientos, más de los dos mínimos exigidos.
- [x] CSV con 15 usuarios ficticios y columnas justificadas.
- [x] Minimización aplicada: sin teléfono, nombre real, DNI, dirección,
  contraseña, datos de pago ni fecha de nacimiento.

### C. Aviso legal

- [x] Datos del titular según el artículo 10 LSSI-CE.
- [x] Condiciones de uso y propiedad intelectual.
- [x] Enlaces a la política de privacidad y a la de cookies.

### D. Política de privacidad

- [x] Información del artículo 13 RGPD: responsable, finalidades,
  bases jurídicas, destinatarios, plazos y derechos.
- [x] Coherente con el registro del bloque B y con la web real,
  incluida la analítica simulada y el alojamiento en GitHub.

### E. Cookies y banner

- [x] Política de cookies con la tabla completa de `ryenyt_consent` y
  `_ryenyt_analytics`: tipo, titularidad, finalidad, duración y si
  requiere consentimiento.
- [x] La analítica simulada está apagada por defecto y la cookie no
  técnica solo se crea tras aceptar.
- [x] Aceptar, Rechazar y Configurar con la misma visibilidad, sin
  casillas premarcadas.
- [x] Retirada o cambio del consentimiento desde «Configurar cookies»
  en el pie de todas las páginas y desde la política de cookies.
- [ ] Tres capturas F12 en `evidencias/`: antes de aceptar no existe
  `_ryenyt_analytics`, tras rechazar sigue sin existir y tras aceptar
  aparece. **Pendiente: las hace Alejo.**

### F. Formulario

- [x] Primera capa de información según el artículo 11 LOPDGDD.
- [x] Casilla de privacidad sin marcar que impide enviar el formulario.
- [x] Boletín aparte y opcional, según el artículo 21 LSSI-CE.
- [x] Solo los campos necesarios, y el envío no transmite ni guarda
  datos: la web es estática.

### G. Ejercicio de derechos

- [x] Procedimiento completo para los derechos de los artículos 15 a 22
  RGPD: canales, identidad, plazos y copias de seguridad.
- [x] Respuesta completa a una solicitud ficticia de acceso del
  artículo 15, con los datos de uno de los usuarios del CSV.

### H. Seguridad

- [x] Medidas del artículo 32 RGPD aplicadas a RyeNyt.
- [x] Control de acceso a la base de datos por mínimo privilegio,
  coherente con los roles y vistas de ASGBD.
- [x] Medidas en AWS para la RDS y comparación ISO/IEC 27001 frente a
  ENS, con la conclusión de que el ENS no obliga a RyeNyt.

## Fallos encontrados y correcciones

| Fallo | Corrección | Commit |
| --- | --- | --- |
| El nombre de la empresa se escribía «ryenyt» o «Ryenyt» según el archivo | Nombre visible unificado como **RyeNyt** en web, documentos y scripts de los tres módulos; los identificadores técnicos (correos, cookies, base de datos y rutas) quedan en minúscula por convención | [3919964](https://github.com/Alejor07/ProyectoASIR2/commit/3919964271ef3e4706c876c15d2c48f65bf730e1) |
| El bloque I era una plantilla vacía | Esta autoauditoría, con la lista de comprobación y las evidencias | Este documento |

Correcciones anteriores a esta autoauditoría que también forman parte
del cumplimiento: la web legal adaptada y publicada con banner que
bloquea la analítica
([0bf9c49](https://github.com/Alejor07/ProyectoASIR2/commit/0bf9c49479b9b89c91d3ee5d9c6d9e357f20869f)),
el renombrado de la empresa de ejemplo a la aplicación de calificación
de música
([dafa33b](https://github.com/Alejor07/ProyectoASIR2/commit/dafa33b68c7e64150ddf2073afcbdb3405f513ef))
y los bloques documentales A, B, G y H
([64635e5](https://github.com/Alejor07/ProyectoASIR2/commit/64635e562ee113eacff05bf62901cc4363fde0e3),
[5f0fe6e](https://github.com/Alejor07/ProyectoASIR2/commit/5f0fe6eb2bbde8ec867d36a6b670fead49e88a99),
[13bc08d](https://github.com/Alejor07/ProyectoASIR2/commit/13bc08d74e4e84127df35d886857d9dcd4189075)
y
[db69b3a](https://github.com/Alejor07/ProyectoASIR2/commit/db69b3a52f6cb3024dd6be62c6526f7900eeca0b)).

## Pendiente antes de la entrega

- [ ] Las tres capturas F12 del banner en `evidencias/` (Alejo).
- [ ] Revisión de esta autoauditoría por todo el equipo en clase y
  correcciones que salgan de ella.
- [ ] Commits propios de cada responsable, para que el historial
  muestre el trabajo repartido.
- [ ] Etiqueta `entrega-final` en el último commit.
- [ ] Entrega del enlace del repositorio por Teams.
