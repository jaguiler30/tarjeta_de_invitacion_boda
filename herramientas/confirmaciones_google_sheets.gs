/**
 * Recibe las confirmaciones de la tarjeta de boda y las guarda en esta hoja.
 *
 * Cómo instalarlo (una sola vez):
 *  1. Crea una hoja de cálculo en Google Sheets (por ejemplo "Confirmaciones boda").
 *  2. Menú Extensiones > Apps Script. Borra lo que haya y pega todo este código. Guarda.
 *  3. Botón "Implementar" > "Nueva implementación" > tipo "Aplicación web".
 *       - Ejecutar como: Yo
 *       - Quién tiene acceso: Cualquier usuario
 *     Autoriza los permisos que pide Google.
 *  4. Copia la "URL de la aplicación web" (termina en /exec) y pégala en
 *     CONFIG.confirmaciones dentro de index.html.
 */

function doPost(e) {
  var lock = LockService.getScriptLock();
  lock.waitLock(10000);   // por si dos invitados confirman al mismo tiempo
  try {
    var libro = SpreadsheetApp.getActiveSpreadsheet();
    var hoja = libro.getSheetByName('Confirmaciones') || libro.insertSheet('Confirmaciones');

    if (hoja.getLastRow() === 0) {
      hoja.appendRow(['Fecha', 'Invitado', '¿Asiste?', 'Personas', 'Cupos reservados', 'Mensaje']);
      hoja.getRange(1, 1, 1, 6).setFontWeight('bold');
      hoja.setFrozenRows(1);
    }

    var p = e.parameter || {};
    hoja.appendRow([
      new Date(),
      limpiar(p.nombre),
      limpiar(p.asiste),
      Number(p.personas) || 0,
      Number(p.cupos) || '',
      limpiar(p.mensaje)
    ]);
    return ContentService.createTextOutput('ok');
  } finally {
    lock.releaseLock();
  }
}

// Evita que un texto que empiece por = + - @ se tome como fórmula
function limpiar(texto) {
  texto = String(texto || '').slice(0, 500);
  return /^[=+\-@]/.test(texto) ? "'" + texto : texto;
}

AKfycbwTQzTzYyDnIgROumpMFH0giDbLn-Kpan80VYHJLiHBdjFJZNKh-6RcSur-LR24TZyOaQ

https://script.google.com/macros/s/AKfycbwTQzTzYyDnIgROumpMFH0giDbLn-Kpan80VYHJLiHBdjFJZNKh-6RcSur-LR24TZyOaQ/exec

https://photos.app.goo.gl/QKcxtEjeMhv8XNyp7

