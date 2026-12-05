# SC-504 Lenguajes de Base de Datos - Proyecto integrador (Entrega final)

Tienda web de regalos personalizados. Oracle Autonomous Database (esquema `PROYECTO_SC504`) + Java 17 / Spring Boot / Thymeleaf.

**Grupo 3** - Andrés Josué Ortiz Fonseca, Steven Soto Ampie, Armando Layana Camacho, Ariel Cedeño Chavarria.

## Qué hay en el repositorio

| Carpeta | Contenido |
|---|---|
| `BaseDeDatos/SC504_EntregaFinal.sql` | Instalación completa en un solo archivo, comentado línea por línea: 13 secuencias, 15 tablas, datos iniciales, vistas, **22 paquetes** (21 + `pkg_consultas_regex`), **12 triggers** |
| `BaseDeDatos/SC504_ClavesDemo.sql` | Claves BCrypt de demostración para iniciar sesión en la web |
| `BaseDeDatos/pruebas/` | Scripts de prueba (imprimen `[OK]` / `[FALLO]`) y consultas para capturas |
| `BaseDeDatos/utilidades/` | `99_limpiar_esquema.sql`: borra todo para reinstalar |
| `BaseDeDatos/LEEME_orden_de_ejecucion.txt` | Orden de ejecución y códigos de error |
| `AplicacionWeb/` | Aplicación Spring Boot (sin wallet, sin claves) |
| `DiccionarioDeDatos.pdf` | Diccionario de datos del esquema |

## Base de datos

Conectado como `PROYECTO_SC504` en SQL Developer, con el esquema vacío, ejecutar con **Run Script (F5)**:

1. `BaseDeDatos/SC504_EntregaFinal.sql`
2. `BaseDeDatos/SC504_ClavesDemo.sql`
3. Opcional, pruebas: `pruebas/08`, `09`, `10`, `13`, `14`, `15`, y al final `11` y `12`.

### Qué contiene

- **Paquetes**: un CRUD por tabla (`pkg_rol`, `pkg_usuario`, `pkg_usuario_rol`, `pkg_direccion_envio`, `pkg_factura`, `pkg_mensaje_contacto`, `pkg_categoria`, `pkg_producto`, `pkg_tamano`, `pkg_material`, `pkg_producto_tamano`, `pkg_producto_material`, `pkg_estado_pedido`, `pkg_pedido`, `pkg_detalle_pedido`), tres de funciones (`pkg_funciones_usuarios/catalogo/compra`) y tres de reportes (`pkg_reportes_usuarios/catalogo/compra`).
- **Cursores**: seis procedimientos `sp_reporte_*` (implícito en `FOR`, `OPEN/FETCH/CLOSE` y explícito con `FOR`) y los `sp_listar_*` con `SYS_REFCURSOR`.
- **Expresiones regulares**: `pkg_consultas_regex` (4 consultas + 1 función), `fn_texto_valido` y los triggers de rol y usuario.
- **Triggers**: 12 en 6 tablas (`rol`, `usuario`, `usuario_rol`, `direccion_envio`, `estado_pedido`, `pedido`), dos por cada acción INSERT / UPDATE / DELETE en cada grupo de tablas.

Códigos de error: paquetes `-20001` a `-20006` y `-20999`; triggers `-20101` a `-20107` y `-20111` a `-20118`.

## Aplicación web

Regla de arquitectura: la lógica de negocio vive en la base de datos. Java **solo llama** a los paquetes con `SimpleJdbcCall` (nombre calificado `paquete.procedimiento`, ver `Repository/LlamadaBd.java`). No hay `SELECT`, `INSERT`, `UPDATE` ni `DELETE` en Java y no se usa JPA.

```
controller  ->  service  ->  repository (SimpleJdbcCall)  ->  paquetes en Oracle
```

### Cómo correrla

1. Descargar el Cloud Wallet de la base y descomprimirlo en una carpeta local (por ejemplo `C:/wallet/Wallet_LenguajeBD`). **No subirlo al repositorio.**
2. Definir las variables de entorno y levantar la app (PowerShell):

   ```powershell
   $env:WALLET_PATH = "C:/wallet/Wallet_LenguajeBD"
   $env:DB_PASSWORD = "la-clave-del-usuario"
   cd AplicacionWeb
   mvn spring-boot:run
   ```

   Opcionales: `DB_USER` (por defecto `PROYECTO_SC504`) y `DB_SERVICE` (por defecto `lenguajebd_high`).
3. Abrir http://localhost:8081

Usuarios de demostración (después de `SC504_ClavesDemo.sql`), clave `Demo2026!`: `admin@ejemplo.com`, `cliente1@ejemplo.com`, `cliente2@ejemplo.com`.

### Flujo de compra

1. `pkg_pedido.sp_insertar_pedido`: crea el pedido Pendiente con la dirección elegida.
2. `pkg_detalle_pedido.sp_agregar_detalle`: una llamada por línea; la base valida producto/tamaño/material y calcula el precio (`fn_precio_final`).
3. `pkg_pedido.sp_cambiar_estado_pedido`: pasa a Pagado y genera la factura.

El administrador avanza los pedidos (Pendiente, Pagado, En preparación, Enviado, Entregado) o los cancela desde `/pedidos/admin`; el flujo válido lo decide `fn_transicion_valida`.

### Notas

- El modelo no guarda costo de envío ni "producto destacado": el inicio muestra los primeros productos del catálogo.
- La subida de imágenes de productos usa Firebase (`app.firebase.enabled`, apagado por defecto); los productos de la demo vienen cargados en la base.

## Si no conecta

- `ORA-01017`: usuario o clave incorrectos (el usuario es `PROYECTO_SC504`).
- `ORA-12506` / `ORA-12154`: revisar `WALLET_PATH` (usar `/` y no `\`) y que el servicio exista en `tnsnames.ora`.
- Error de wallet / SSL: confirmar que la carpeta tiene `cwallet.sso`, `tnsnames.ora` y `sqlnet.ora`.
