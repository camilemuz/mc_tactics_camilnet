# Guía de Sincronización Automática Google Sheets ➔ Firestore (Sin Duplicados)

Para que cada edición en tu Google Sheets se sincronice automáticamente con Firestore y se refleje en tiempo real en la app móvil/web sin duplicar datos, sigue estos sencillos pasos:

---

## 1. Abrir Apps Script en tu Hoja de Google Sheets
1. Abre tu hoja de cálculo de Google Sheets donde registras las estadísticas.
2. En el menú superior de Google Sheets, ve a: **Extensiones** ➔ **Apps Script** (o *Herramientas* ➔ *Editor de secuencias de comandos*).
3. Se abrirá una pestaña con el editor de código.

---

## 2. Pegar el Script de Sincronización
1. Borra cualquier código existente en el archivo `Código.gs` (o `Code.gs`).
2. Abre el archivo local [`google_apps_script/Codigo.js`](file:///E:/proyectos%20flutter/mc_tactics_camilnet/google_apps_script/Codigo.js).
3. Copia todo su contenido y pégalo en el editor de Apps Script.
4. Si el nombre de tu pestaña en Google Sheets es diferente de `"Hoja 1"` (por ejemplo `"Partidos"` o `"Datos"`), cambia la línea 20 en la configuración:
   ```javascript
   SHEET_NAME: 'NombreDeTuPestaña',
   ```
5. Presiona el icono de **Guardar** (💾) o presiona `Ctrl + S`.

---

## 2.5. Configurar el Manifiesto `appsscript.json` (Obligatorio con Reglas Seguras)
Para que Google Sheets siga escribiendo automáticamente en `estadisticas_sheets` aun cuando las reglas de Firestore bloqueen escrituras públicas (`allow write: if false;`), el script debe incluir el scope de Cloud Firestore (`datastore`):

1. En el editor de Apps Script, ve a **Configuración del proyecto** (icono de engranaje ⚙️ en el menú izquierdo).
2. Activa la casilla **Mostrar el archivo de manifiesto "appsscript.json" en el editor**.
3. Regresa al **Editor** (`< >`), abre `appsscript.json` y reemplaza su contenido por el del archivo local [`google_apps_script/appsscript.json`](file:///E:/proyectos%20flutter/mc_tactics_camilnet/google_apps_script/appsscript.json).
4. Guarda (`Ctrl + S`). Al ejecutar **⚽ MC-Tactics ➔ 🔍 Probar Conexión con Firebase**, Google pedirá reautorizar una única vez con el permiso de Firestore (usando tu cuenta propietaria del proyecto `mc-tactics`).

---

## 3. Autorizar y Activar la Automatización
1. Regresa a tu hoja de cálculo de Google Sheets y **recarga la página** (`F5`).
2. En la barra de menú superior verás aparecer un nuevo menú llamado: **⚽ MC-Tactics**.
3. Haz clic en **⚽ MC-Tactics** ➔ **⚡ Instalar Sincronización Automática (Trigger)**.
4. Google te solicitará autorizar el script por primera vez:
   - Haz clic en **Continuar**.
   - Elige tu cuenta de Google.
   - Haz clic en **Opciones avanzadas** (o *Advanced*).
   - Haz clic en **Ir a MC-Tactics (no seguro)** y luego en **Permitir**.
5. Verás una alerta de confirmación: *"Triggers Automáticos Instalados"*.

---

## 4. ¿Por qué NO se duplican los datos? (Regla de Idempotencia)
El script implementa una clave primaria única por cada actuación deportiva:
```text
Document ID en Firestore = [FECHA]_[TORNEO]_[JUGADOR]
Ejemplo: 2026-06-05_torneo_clausura_mateo_gonzalez
```
- Cuando un analista edita una fila existente, Firestore realiza un `UPSERT` (`PATCH`), **sobrescribiendo los valores de esa fila específica**.
- No genera documentos con IDs aleatorios.
- Si sincronizas la hoja 1 o 100 veces, **la base de datos tendrá exactamente 1 registro por jugador por partido**.
- Adicionalmente, la aplicación Flutter cuenta con filtros en memoria en [`lib/models/estadisticas.dart`](file:///E:/proyectos%20flutter/mc_tactics_camilnet/lib/models/estadisticas.dart) que impiden registrar dos veces a un mismo jugador en una misma fecha/torneo.

---

## 5. Modos de Sincronización Integrados (Optimizados por Lotes)
1. **Instantánea (`onEditTrigger`)**: Al editar cualquier celda en `📋 Registro Global`, sube únicamente las filas editadas en 1 sola llamada `:commit`.
2. **Respaldo programado (cada 1 hora)**: Verifica si hubo cambios con un hash MD5. Si no hubo cambios hace **0 llamadas HTTP**; si hubo cambios sube hasta 400 filas en **1 sola llamada `:commit`**.
3. **Manual**: Usa **⚽ MC-Tactics ➔ 🚀 Sincronizar Todo a Firebase (1 llamada)** o **🧹 Limpiar BD y Resincronizar** (~3 llamadas totales).
