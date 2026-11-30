# SIGATI — Prototipo académico actualizado (MySQL + Laragon + React + Flask)

**Estado:** prototipo de desarrollo local. Esta entrega actualiza el ZIP original `SIGATI_Prototipo_React_Flask_PostgreSQL` y adapta la aplicación a **MySQL 8.4.3** y al esquema de **11 tablas** creado en Laragon. No usar con pacientes, datos institucionales ni en un entorno productivo.

## Qué contiene

- Acceso mediante cuentas ficticias de **solicitante, técnico y administrador**; autorización por perfil en el servidor.
- **Mockup 10 → portal de funcionario** con dos acciones destacadas: informar una falla y consultar sus solicitudes.
- **Mockup 11 → SIGATI Express** con botones de categorías, gravedad, servicio precargado, textos sugeridos editables y activo opcional.
- **Mockup 12 → confirmación Express** con número de seguimiento y alerta de recurrencia cuando corresponda.
- Cálculo automático de prioridad: `criticidad (1..3) × gravedad (1..3)`; 1–3 Normal, 4–8 Alta, 9 Crítica.
- Alerta por tres tickets del mismo activo y categoría dentro de treinta días.
- Inventario básico, tickets, asignación, comentarios, cambio de estado y cierre con solución, cambios de prioridad con motivo, historial, usuarios ficticios, analítica y exportación CSV.
- Reglas unitarias en `backend/test_rules.py`.

**Pendiente de validación real:** integración completa sobre tu instalación local de MySQL, pruebas de permisos y funcionamiento en navegador, usabilidad y rendimiento; no afirmar que esas pruebas están aprobadas hasta ejecutarlas y capturar evidencias.

## 1. Requisitos

- Windows 10/11 con **Laragon y MySQL 8.4.3** en ejecución.
- Base `sigati_db`, 11 tablas y 21 registros de catálogo creados según los scripts que ya utilizaste en este proyecto.
- Python 3.11+ (`py --version`), Node.js (`node -v`) y npm (`npm -v`).

## 2. Configurar conexión de MySQL (sin borrar nada)

1. Copia `.env.example` y renombra la copia a `.env` en la carpeta raíz del proyecto.
2. En `.env`, edita `DATABASE_URL` con el usuario/contraseña de **TU** MySQL local. Si Laragon usa root sin contraseña, se indica un ejemplo comentado. Recomendado: usuario específico con permisos para `sigati_db`.
3. Cambia `SIGATI_SECRET_KEY` por una cadena larga y aleatoria. **No compartas `.env` ni contraseñas.**
4. **No ejecutes** `db.create_all()`, migraciones destructivas o scripts `DROP`. El prototipo usa las once tablas que ya creaste.

Ejemplo de conexión local sin contraseña (solo si realmente aplica a tu Laragon):

```ini
DATABASE_URL=mysql+pymysql://root@127.0.0.1:3306/sigati_db?charset=utf8mb4
SIGATI_SECRET_KEY=pon-aqui-una-cadena-aleatoria-larga
```

## 3. Ejecutar backend

Abre PowerShell **en la carpeta `backend`**:

```powershell
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m flask --app app:create_app seed-demo
.\.venv\Scripts\python.exe -m flask --app app:create_app run --host 127.0.0.1 --port 5000
```

**Importante:** `seed-demo` crea solo tres usuarios ficticios y un activo de muestra, **no borra ni reemplaza** tus catálogos. Puedes ejecutarlo más de una vez sin duplicar esos usuarios. En una base con datos existentes, usa una copia de respaldo antes de empezar.

Comprueba en el navegador `http://127.0.0.1:5000/api/health`. Debería indicar `conexion: operativa` y `tablas: 11`.

### Cuentas ficticias (solo localhost)

| Perfil | Correo | Contraseña inicial |
| --- | --- | --- |
| Solicitante | funcionario@demo.local | Demo1234! |
| Técnico | tecnico@demo.local | Demo1234! |
| Administrador | admin@demo.local | Demo1234! |

La clave anterior es **solamente para pruebas locales** y puede cambiarse en `.env` mediante `SIGATI_DEMO_PASSWORD` antes de ejecutar `seed-demo` por primera vez. No conectar este entorno a ninguna red hospitalaria.

## 4. Ejecutar frontend

Abre **otra ventana PowerShell** en la carpeta `frontend`:

```powershell
npm install
npm run dev
```

Abre `http://127.0.0.1:5173` en el navegador. Mantén las dos terminales abiertas. El proxy de Vite redirige `/api` a Flask.

## 5. Evidencias sugeridas y pruebas

1. `/api/health`: conexión correcta y 11 tablas.
2. Captura de las tres cuentas ficticias / tres perfiles.
3. Portal del solicitante: dos accesos principales.
4. SIGATI Express: registrar ticket y confirmar ID.
5. Prioridad: cubrir las 9 combinaciones de 1..3.
6. Recurrencia: tres tickets mismo activo/categoría en 30 días; probar también dos tickets y categorías distintas.
7. Técnico: solo ver ticket asignado; administrador asigna un técnico.
8. Cierre: rechazar cierre sin solución, aceptar con solución y revisar historial.
9. Administración: activos, usuarios y CSV de tickets.

Pruebas de lógica independientes del servidor:

```powershell
cd backend
.\.venv\Scripts\python.exe -m unittest test_rules.py
```

## Alcance y límites

- No hay métricas de rendimiento ni evaluación de usabilidad todavía; deben medirse en pruebas reales.
- Seguridad suficiente solo como punto de partida académico: requiere fortalecimiento antes de cualquier despliegue (HTTPS, limitación de intentos, pruebas de seguridad, respaldos y monitoreo).
- El prototipo no gestiona datos clínicos ni se conecta con sistemas del hospital.
- El diseño de portada y mockups puede diferir en detalles menores de la interfaz implementada.

## Archivos

- `backend/app.py`: API Flask + modelos adaptados a 11 tablas MySQL.
- `backend/rules.py`: reglas de prioridad y recurrencia.
- `backend/test_rules.py`: pruebas unitarias.
- `frontend/src/main.jsx`: interfaz React con tres perfiles y SIGATI Express.
- `frontend/src/style.css`: estilos.
- `.env.example`: configuración de conexión.


## Actualización de validación y atención rápida (noviembre 2026)
- Se bloquea desde Flask una segunda asignación del mismo ticket al mismo técnico (`409 Conflict`); no se agrega un segundo movimiento.
- No se puede asignar un ticket cerrado. La reasignación a otro técnico de un ticket abierto continúa permitida y auditada.
- El formulario de asignación muestra al responsable actual y deshabilita el botón si se selecciona al mismo técnico.
- Botón **Comenzar atención** en la vista de detalle: cambia de Abierto a En atención en un clic. El cierre sigue exigiendo una solución.
- El parámetro `?utm_source=chatgpt.com` no es parte del proyecto: acceda escribiendo `http://127.0.0.1:5173/` manualmente en el navegador.
- Esta actualización no requiere volver a crear tablas, ejecutar `seed-demo` ni borrar datos. Detenga React y Flask, respalde el proyecto anterior y reemplace únicamente `backend/app.py`, `frontend/src/main.jsx` y `frontend/src/style.css`; reinicie ambos servicios.
