// Bloque E: banner y bloqueo de cookies
//
// Idea principal: la analítica (simulada) está APAGADA por defecto.
// Solo se carga si el usuario acepta en el banner o en la ventana
// de configuración. Si rechaza o retira el consentimiento, la
// cookie de analítica se borra. La elección se guarda 12 meses
// en la cookie técnica "novatech_consent".
//
// Comprobación con F12 (Application > Cookies), en ventana privada:
//   1. Antes de aceptar: no existe "_novatech_analytics".
//   2. Tras rechazar: sigue sin existir.
//   3. Tras aceptar: aparece "_novatech_analytics".

(function () {
  "use strict";

  var COOKIE_CONSENTIMIENTO = "novatech_consent";
  var COOKIE_ANALITICA = "_novatech_analytics";
  var DIAS = 365;

  // Las cookies se limitan a la carpeta de esta web
  // (en GitHub Pages, /ProyectoASIR2/SAD/), no a todo el dominio.
  var ruta = window.location.pathname.replace(/[^/]*$/, "") || "/";
  var segura = window.location.protocol === "https:" ? "; Secure" : "";

  function crearCookie(nombre, valor, dias) {
    document.cookie =
      nombre + "=" + encodeURIComponent(valor) +
      "; max-age=" + dias * 86400 +
      "; path=" + ruta +
      "; SameSite=Lax" + segura;
  }

  function borrarCookie(nombre) {
    document.cookie =
      nombre + "=; max-age=0; path=" + ruta + "; SameSite=Lax" + segura;
  }

  function leerCookie(nombre) {
    var partes = document.cookie.split("; ");
    for (var i = 0; i < partes.length; i++) {
      if (partes[i].indexOf(nombre + "=") === 0) {
        return decodeURIComponent(partes[i].slice(nombre.length + 1));
      }
    }
    return undefined;
  }

  // Analítica simulada: no se envía nada a ningún servidor externo.
  // Representa el script de estadísticas que solo debe cargarse
  // con consentimiento.
  var analiticaActiva = false;

  function cargarAnalitica() {
    if (analiticaActiva) return;
    analiticaActiva = true;
    crearCookie(
      COOKIE_ANALITICA,
      "visitante-" + Math.random().toString(36).slice(2, 8),
      DIAS
    );
  }

  function detenerAnalitica() {
    analiticaActiva = false;
    borrarCookie(COOKIE_ANALITICA);
  }

  // Banner y ventana de configuración. Se crean desde aquí para
  // que estén en todas las páginas sin repetir el HTML en cada una.
  var banner = document.createElement("div");
  banner.className = "banner";
  banner.setAttribute("role", "region");
  banner.setAttribute("aria-label", "Aviso de cookies");
  banner.hidden = true;
  banner.innerHTML =
    '<div class="wrap">' +
      "<div>" +
        "<h2>Usamos cookies</h2>" +
        "<p>Usamos cookies técnicas, necesarias para que la web funcione, " +
        "y, solo si las aceptas, cookies de analítica para contar visitas. " +
        "Puedes aceptarlas, rechazarlas o elegir. Más información en la " +
        '<a href="cookies.html">política de cookies</a>.</p>' +
      "</div>" +
      '<div class="btns">' +
        '<button type="button" id="bn-aceptar">Aceptar</button>' +
        '<button type="button" id="bn-rechazar">Rechazar</button>' +
        '<button type="button" id="bn-configurar">Configurar</button>' +
      "</div>" +
    "</div>";

  var dialogo = document.createElement("dialog");
  dialogo.setAttribute("aria-labelledby", "dlg-titulo");
  dialogo.innerHTML =
    '<form method="dialog">' +
      '<h2 id="dlg-titulo" style="font-size:24px">Configurar cookies</h2>' +
      '<div class="opt">' +
        '<label for="opt-tecnicas">Técnicas</label>' +
        "<p>Guardan tu elección sobre cookies y el funcionamiento básico. Siempre activas.</p>" +
        '<input type="checkbox" id="opt-tecnicas" checked disabled>' +
      "</div>" +
      '<div class="opt">' +
        '<label for="opt-analitica">Analítica</label>' +
        "<p>Cuentan visitas y páginas vistas de forma agregada. Desactivadas salvo que las actives.</p>" +
        '<input type="checkbox" id="opt-analitica">' +
      "</div>" +
      '<div class="btns">' +
        '<button type="button" id="dlg-guardar">Guardar mi elección</button>' +
        '<button type="button" id="dlg-rechazar">Rechazar todas</button>' +
        '<button type="button" id="dlg-aceptar">Aceptar todas</button>' +
      "</div>" +
    "</form>";

  document.body.appendChild(banner);
  document.body.appendChild(dialogo);

  var casillaAnalitica = dialogo.querySelector("#opt-analitica");

  function decidir(aceptaAnalitica) {
    var eleccion = {
      analitica: aceptaAnalitica,
      fecha: new Date().toLocaleDateString("es-ES")
    };
    crearCookie(COOKIE_CONSENTIMIENTO, JSON.stringify(eleccion), DIAS);
    if (aceptaAnalitica) {
      cargarAnalitica();
    } else {
      detenerAnalitica();
    }
    banner.hidden = true;
    if (dialogo.open) dialogo.close();
  }

  function abrirConfiguracion() {
    var guardada = {};
    try {
      guardada = JSON.parse(leerCookie(COOKIE_CONSENTIMIENTO) || "{}");
    } catch (e) {
      guardada = {};
    }
    // Marcada solo si antes se aceptó; nunca premarcada de inicio.
    casillaAnalitica.checked = !!guardada.analitica;
    if (typeof dialogo.showModal === "function") {
      dialogo.showModal();
    } else {
      dialogo.setAttribute("open", "");
    }
  }

  banner.querySelector("#bn-aceptar").addEventListener("click", function () {
    decidir(true);
  });
  banner.querySelector("#bn-rechazar").addEventListener("click", function () {
    decidir(false);
  });
  banner.querySelector("#bn-configurar").addEventListener("click", abrirConfiguracion);
  dialogo.querySelector("#dlg-aceptar").addEventListener("click", function () {
    decidir(true);
  });
  dialogo.querySelector("#dlg-rechazar").addEventListener("click", function () {
    decidir(false);
  });
  dialogo.querySelector("#dlg-guardar").addEventListener("click", function () {
    decidir(casillaAnalitica.checked);
  });

  // Enlaces fijos para cambiar o retirar el consentimiento:
  // el botón del pie y el de la política de cookies.
  var botonesConfigurar = document.querySelectorAll(".configurar-cookies");
  for (var i = 0; i < botonesConfigurar.length; i++) {
    botonesConfigurar[i].addEventListener("click", abrirConfiguracion);
  }

  // Al abrir la página: si ya había elección, se respeta;
  // si es la primera visita, se muestra el banner y la
  // analítica sigue bloqueada hasta que se acepte.
  var guardada = null;
  try {
    guardada = JSON.parse(leerCookie(COOKIE_CONSENTIMIENTO) || "null");
  } catch (e) {
    guardada = null;
  }

  if (guardada) {
    if (guardada.analitica) cargarAnalitica();
  } else {
    banner.hidden = false;
  }
})();
