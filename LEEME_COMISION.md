# SIGATI — Proyecto de Titulación

**Autor:** Leonardo Antonio Martínez Vera · **Carrera:** Ingeniería Informática.

## Sistema publicado
https://sigati-demo.alwaysdata.net/

## Estructura
- `frontend/`: React + Vite; interfaz web.
- `backend/`: Python + Flask, API REST, reglas de negocio y pruebas unitarias.
- `database/`: SQL de demostración para MariaDB (esquema relacional y datos ficticios).

## Tecnologías
React/Vite, Python/Flask, SQLAlchemy, PyMySQL y MySQL/MariaDB.

## Ejecutar localmente
1. Importar `database/SIGATI_BD_Demostracion_MariaDB_Corregida.sql` en una base MariaDB compatible.
2. Crear un `.env` privado a partir de `.env.example` (no publicar contraseñas).
3. Crear un entorno virtual de Python e instalar `backend/requirements.txt`.
4. Iniciar el backend Flask y ejecutar `npm install` seguido de `npm run dev` en `frontend/`.
5. Abrir la dirección que muestre Vite. La configuración del servidor de desarrollo dirige `/api` al backend local.

## Credenciales de evaluación
Se entregan por correo electrónico a la comisión, no en el repositorio de código.

## Alcance de esta copia
Código académico consolidado a partir del paquete del prototipo y las mejoras de asignación/atención y bandeja. La publicación de Alwaysdata puede contener ajustes de despliegue posteriores: comparar con la copia local de trabajo antes de declarar equivalencia exacta.

## Seguridad
No incluye archivos `.env`, contraseñas de MySQL/Alwaysdata, dependencias de `node_modules` ni entornos virtuales.
