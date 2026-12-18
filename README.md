# Invitación de boda · Jhon & Tatiana

Tarjeta web en estilo papel recortado (azul y crema). Se abre con una cámara que "dispara" y saca una foto con el nombre del invitado.

## Secciones
1. Intro: cámara + foto con el nombre del invitado y sus cupos (también arranca la música)
2. Portada: nombres, cámara y disco "Clic aquí" para la canción
3. Fecha: polaroid, sobre con la fecha y cuenta regresiva
4. Ceremonia y recepción, con botón de ubicación
5. Itinerario
6. ¡Captura nuestro día! (QR del álbum compartido)
7. Código de vestimenta
8. Lluvia de sobres
9. Confirmación por WhatsApp (formulario)

## Enlace personalizado por invitado
Agrega `invitado` y `cupos` al final del enlace:

```
https://TU-USUARIO.github.io/tarjeta_de_invitacion_boda/?invitado=Jorge%20Ospina%20y%20Esposa&cupos=2
```
Los espacios se escriben como `%20`. Sin esos datos, la tarjeta dice "Querido invitado".

## Dónde cambiar los datos
Al inicio del `<script>` en `index.html` está el objeto `CONFIG`: fecha, fecha límite para confirmar, canción, enlace del mapa, número de WhatsApp y enlace del álbum (para el QR).
