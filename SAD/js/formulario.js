// Bloque F: validación del formulario de contacto
//
// La web es estática (GitHub Pages): el formulario valida los
// campos pero NO envía ni guarda nada. Por eso se intercepta
// el envío con preventDefault: sin esto, el navegador enviaría
// el formulario por GET y los datos quedarían en la URL.

(function () {
  "use strict";

  var formulario = document.getElementById("formulario-contacto");
  if (!formulario) return;

  var salida = document.getElementById("formulario-salida");

  formulario.addEventListener("submit", function (evento) {
    evento.preventDefault();

    var nombre = document.getElementById("nombre").value.trim();
    var email = document.getElementById("email").value.trim();
    var mensaje = document.getElementById("mensaje").value.trim();
    var aceptaPrivacidad = document.getElementById("privacidad").checked;

    salida.hidden = false;

    if (!nombre || !email || !mensaje) {
      salida.textContent = "Rellena nombre, correo y mensaje.";
      return;
    }
    if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) {
      salida.textContent = "Revisa el correo electrónico.";
      return;
    }
    if (!aceptaPrivacidad) {
      salida.textContent =
        "Para enviar la solicitud tienes que aceptar la política de privacidad.";
      return;
    }

    salida.textContent =
      "Formulario válido. En esta web de ejemplo no se envía ni se guarda nada.";
    formulario.reset();
  });
})();
