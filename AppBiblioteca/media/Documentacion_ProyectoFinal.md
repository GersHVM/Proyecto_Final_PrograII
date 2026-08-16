# Sistema de Gestión de Reparaciones  
## Documentación Técnica — Proyecto Final de Programación II

**Estudiante:** Gerson Villegas Mora  
**Curso:** Programación II  

---

## 1. Introducción

Este documento describe la arquitectura, el diseño y las decisiones de implementación del **Sistema de Gestión de Reparaciones**, desarrollado como proyecto final del curso de Programación II.

El sistema permite administrar equipos, usuarios (propietarios de los equipos), técnicos, solicitudes de reparación, asignaciones de técnicos a cada reparación y el detalle del trabajo realizado. Para este proyecto final incorporé **procedimientos almacenados** en todas las operaciones de base de datos, una **ventana de login** con control de sesión y un diseño unificado con HTML y CSS.

A lo largo del desarrollo prioricé claridad en el código, comentarios que expliquen el porqué de cada decisión y una interfaz coherente en todas las páginas. En las secciones siguientes explico la base de datos, los procedimientos almacenados, las páginas de la capa de vistas, el CSS y los fragmentos de código más relevantes, tal como están en el proyecto entregado.

---

## 2. Objetivos del proyecto

Según el enunciado del curso, el proyecto debía cumplir lo siguiente:

1. Crear el *query* de la base de datos (llaves primarias, foráneas y relaciones).
2. Realizar el mantenimiento (CRUD) de las tablas principales: **Equipos**, **Usuarios** y **Técnicos** (y el resto de módulos del sistema).
3. Implementar **procedimientos almacenados** para las operaciones del CRUD y utilizarlos desde la aplicación.
4. Organizar el sistema con HTML y CSS (se evalúa el diseño).
5. Crear la ventana de **Login**.
6. Publicar el proyecto en GitHub y registrar el enlace en Moodle.

---

## 3. Estructura general del proyecto

El proyecto es una aplicación **ASP.NET Web Forms** con el siguiente esquema de carpetas:

```
AppBiblioteca/
├── CapaVistas/                 # Páginas ASPX y code-behind
│   ├── Login.aspx
│   ├── Logout.aspx
│   ├── Default.aspx            # Página de inicio (Home)
│   ├── Usuarios.aspx
│   ├── Tecnicos.aspx
│   ├── Equipos.aspx
│   ├── Reparaciones.aspx
│   ├── Asignaciones.aspx
│   └── DetallesReparacion.aspx
├── css/
│   └── Estilo.css              # Estilos de todo el sistema
├── basedatos/
│   └── reparacionesBD.sql      # Script de tablas, datos y procedimientos
├── Web.config                  # Cadena de conexión y configuración
└── packages.config
```

La lógica de acceso a datos vive en el **code-behind** de cada página (archivos `.aspx.cs`). Desde ahí invoco los procedimientos almacenados con ADO.NET (`SqlConnection`, `SqlCommand`, `CommandType.StoredProcedure`). No mezclé el SQL embebido en texto dentro de las páginas: todo pasa por procedimientos con nombre `SP_...`.

---

## 4. Base de datos

El script completo está en:

```
AppBiblioteca/basedatos/reparacionesBD.sql
```

### 4.1 Tablas y relaciones

| Tabla                | Descripción                                         | Relación principal              |
|----------------------|-----------------------------------------------------|---------------------------------|
| `Usuarios`           | Propietarios de los equipos                         | Padre de Equipos                |
| `Tecnicos`           | Personal técnico                                    | Padre de Asignaciones           |
| `Equipos`            | Equipos registrados                                 | FK → Usuarios                   |
| `Reparaciones`       | Solicitudes de reparación                           | FK → Equipos                    |
| `Asignaciones`       | Asignación de un técnico a una reparación           | FK → Reparaciones y Tecnicos    |
| `DetallesReparacion` | Descripción y fechas del trabajo                    | FK → Reparaciones               |
| `Login`              | Credenciales de acceso al sistema                   | Independiente                   |

Todas las tablas usan `IDENTITY(1,1)` como llave primaria. Las foráneas se definieron con `CONSTRAINT` explícitos.

Ejemplo de creación de tabla con llave foránea:

```sql
CREATE TABLE Equipos
(
    EquipoID    INT IDENTITY(1,1) PRIMARY KEY,
    TipoEquipo  VARCHAR(50) NOT NULL,
    Modelo      VARCHAR(50) NOT NULL,
    UsuarioID   INT NOT NULL,
    CONSTRAINT FK_Equipos_Usuarios 
        FOREIGN KEY (UsuarioID) REFERENCES Usuarios(UsuarioID)
)
GO
```

### 4.2 Tabla Login

Separé la tabla de acceso de la tabla `Usuarios`, porque en este sistema **Usuarios** representa a los dueños de los equipos, no a las cuentas que inician sesión en la aplicación.

```sql
CREATE TABLE Login
(
    LoginID         INT IDENTITY(1,1) PRIMARY KEY,
    Usuario         VARCHAR(50)  NOT NULL,
    Clave           VARCHAR(50)  NOT NULL,
    NombreCompleto  VARCHAR(100) NOT NULL
)
```

Datos de prueba:

| Usuario | Clave    | NombreCompleto              |
|---------|----------|-----------------------------|
| admin   | admin123 | Administrador del sistema   |

### 4.3 Procedimientos almacenados

Cada módulo tiene procedimientos con el prefijo `SP_` y el nombre de la tabla. Ejemplos:

**Usuarios**

- `SP_Usuarios_Listar`
- `SP_Usuarios_ListarPorID`
- `SP_Usuarios_ListarCombo`
- `SP_Usuarios_Insertar`
- `SP_Usuarios_Actualizar`
- `SP_Usuarios_Eliminar`

El mismo patrón se repite para Técnicos, Equipos, Reparaciones, Asignaciones y DetallesReparacion.

**Login**

```sql
CREATE OR ALTER PROCEDURE SP_Login_Validar
    @Usuario VARCHAR(50),
    @Clave   VARCHAR(50)
AS
BEGIN
    SELECT LoginID, Usuario, NombreCompleto
    FROM Login
    WHERE Usuario = @Usuario AND Clave = @Clave
END
```

Si las credenciales coinciden, el procedimiento devuelve una fila; si no, no devuelve nada. Esa es la base de la validación en `Login.aspx.cs`.

**Por qué usé procedimientos almacenados:**  
Centralizan el SQL en el motor de base de datos, evitan escribir consultas largas dentro del C#, y al trabajar con parámetros (`@UsuarioID`, `@Nombre`, etc.) se reduce el riesgo de inyección SQL.

La cadena de conexión se define en `Web.config`:

```xml
<connectionStrings>
  <add name="conexion"
       connectionString="Data Source=(localdb)\MSSQLLocalDB;Initial Catalog=reparaciones;Integrated Security=True"
       providerName="System.Data.SqlClient" />
</connectionStrings>
```

---

## 5. Capa de vistas (`CapaVistas`)

En esta capa diseñé todas las páginas que ve el usuario. Cada mantenimiento sigue una estructura similar:

1. **Barra superior (topbar)** con el nombre del sistema, el usuario logueado y el enlace para cerrar sesión.
2. **Menú de navegación** (lista de enlaces a Home, Equipos, Usuarios, Técnicos, etc.).
3. **Título y subtítulo** de la sección.
4. **GridView** para listar los registros.
5. **Formulario** con campos de entrada.
6. **Barra de botones** (Guardar, Actualizar, Eliminar, Consultar).
7. **Footer**.

### 5.1 Control de sesión

Al inicio de cada página de mantenimiento verifico si existe sesión activa. Si no, redirijo al login:

```csharp
protected void Page_Load(object sender, EventArgs e)
{
    // Si no hay sesion activa, no dejo entrar a esta pagina.
    if (Session["UsuarioLogueado"] == null)
    {
        Response.Redirect("~/CapaVistas/Login.aspx");
        return;
    }

    LlenarGrid();
}
```

Así ninguna pantalla de CRUD queda accesible sin haber iniciado sesión.

### 5.2 Página de Login

En `Login.aspx` el usuario escribe su usuario y contraseña. El code-behind llama al procedimiento `SP_Login_Validar`:

```csharp
protected void btnIngresar_Click(object sender, EventArgs e)
{
    string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;

    using (SqlConnection con = new SqlConnection(bd))
    using (SqlCommand cmd = new SqlCommand("SP_Login_Validar", con))
    {
        cmd.CommandType = CommandType.StoredProcedure;
        cmd.Parameters.AddWithValue("@Usuario", txtUsuario.Text.Trim());
        cmd.Parameters.AddWithValue("@Clave", txtClave.Text.Trim());

        con.Open();

        using (SqlDataReader rdr = cmd.ExecuteReader())
        {
            // rdr.Read() es true solo si encontro una fila (usuario y clave correctos).
            if (rdr.Read())
            {
                Session["UsuarioLogueado"] = rdr["NombreCompleto"].ToString();
                Session["UsuarioLogin"] = rdr["Usuario"].ToString();
                Response.Redirect("~/CapaVistas/Default.aspx");
            }
            else
            {
                // Credenciales incorrectas: se muestra el mensaje de error en la pagina.
                lblMensaje.Text = "Usuario o contraseña incorrectos.";
                lblMensaje.Visible = true;
            }
        }
    }
}
```

Si la persona ya tiene sesión iniciada y vuelve a abrir el login, la redirijo al Home:

```csharp
if (Session["UsuarioLogueado"] != null)
{
    Response.Redirect("~/CapaVistas/Default.aspx");
}
```

**Credencial de prueba:** `admin` / `admin123`

### 5.3 Cierre de sesión

`Logout.aspx` limpia la sesión y regresa al login:

```csharp
protected void Page_Load(object sender, EventArgs e)
{
    Session.Clear();
    Session.Abandon();
    Response.Redirect("~/CapaVistas/Login.aspx");
}
```

### 5.4 Página de inicio (Default)

Después del login, el usuario llega a `Default.aspx`. Ahí presento un mensaje de bienvenida y tarjetas de acceso rápido a cada módulo (Equipos, Usuarios, Técnicos, Reparaciones, Asignaciones y Detalles). El menú superior se mantiene en todas las páginas.

### 5.5 Mantenimiento de Usuarios (ejemplo de CRUD con SP)

El listado se hace con el procedimiento `SP_Usuarios_Listar`:

```csharp
protected void LlenarGrid()
{
    string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
    using (SqlConnection con = new SqlConnection(bd))
    using (SqlCommand cmd = new SqlCommand("SP_Usuarios_Listar", con))
    {
        // Le indico a ADO.NET que esto es un procedimiento almacenado, no texto SQL.
        cmd.CommandType = CommandType.StoredProcedure;
        con.Open();
        using (SqlDataReader rdr = cmd.ExecuteReader())
        {
            GridView1.DataSource = rdr;
            GridView1.DataBind();
        }
    }
}
```

Para insertar:

```csharp
protected void IngresarUsuario()
{
    string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
    using (SqlConnection con = new SqlConnection(bd))
    using (SqlCommand cmd = new SqlCommand("SP_Usuarios_Insertar", con))
    {
        cmd.CommandType = CommandType.StoredProcedure;
        // Cada parametro tiene que llamarse igual que en el procedimiento almacenado.
        cmd.Parameters.AddWithValue("@Nombre", txtnombre.Text);
        cmd.Parameters.AddWithValue("@CorreoElectronico", txtcorreo.Text);
        cmd.Parameters.AddWithValue("@Telefono", txttelefono.Text);
        con.Open();
        // ExecuteNonQuery porque un INSERT no devuelve filas, solo ejecuta la accion.
        cmd.ExecuteNonQuery();
    }
}
```

Para actualizar y eliminar uso `SP_Usuarios_Actualizar` y `SP_Usuarios_Eliminar`, siempre pasando `@UsuarioID` cuando corresponde. La consulta por ID usa `SP_Usuarios_ListarPorID`.

Los botones de la página llaman a estos métodos y luego refrescan el grid:

```csharp
protected void btnGuardar_Click(object sender, EventArgs e)
{
    IngresarUsuario();
    LlenarGrid();
}
```

### 5.6 Técnicos y Equipos

**Técnicos** sigue el mismo patrón con `SP_Tecnicos_Listar`, `SP_Tecnicos_Insertar`, `SP_Tecnicos_Actualizar`, `SP_Tecnicos_Eliminar` y `SP_Tecnicos_ListarPorID`.

**Equipos** además utiliza un `DropDownList` para elegir el propietario. Ese combo se llena con un procedimiento que devuelve los usuarios (`SP_Usuarios_ListarCombo` o el equivalente definido en el script). Al insertar o actualizar, envío el `UsuarioID` seleccionado como parámetro de `SP_Equipos_Insertar` / `SP_Equipos_Actualizar`. El listado (`SP_Equipos_Listar`) hace JOIN para mostrar el nombre del propietario, no solo el ID.

### 5.7 Reparaciones, Asignaciones y Detalles

Estas páginas mantienen la misma estructura visual (topbar, menú, grid, formulario y botones) y también invocan sus procedimientos almacenados correspondientes (`SP_Reparaciones_...`, `SP_Asignaciones_...`, `SP_DetallesReparacion_...`). Donde hay relaciones (por ejemplo, elegir un equipo o un técnico), uso combos alimentados por procedimientos de listado.

---

## 6. Diseño (HTML y CSS)

Todos los estilos están centralizados en:

```
AppBiblioteca/css/Estilo.css
```

Cada página referencia el archivo así:

```html
<link rel="stylesheet" type="text/css" href="~/css/Estilo.css" runat="server" />
```

### 6.1 Barra superior (topbar)

Muestra el nombre del sistema, el usuario en sesión y el botón de cerrar sesión:

```html
<div class="topbar">
    <span class="topbar-brand">Sistema de Reparaciones</span>
    <span class="topbar-user">
        <span class="topbar-username"><%= Session["UsuarioLogueado"] %></span>
        <a class="btn-logout" href="/CapaVistas/Logout.aspx">Cerrar sesion</a>
    </span>
</div>
```

### 6.2 Menú de navegación

Es una lista horizontal (`<ul>` / `<li>`) con clase `active` en el enlace de la página actual. El CSS define colores de fondo, *hover* y el estado activo para que el usuario sepa en qué sección está.

### 6.3 GridView y formularios

- Las tablas usan la clase `.data-grid` (encabezados, filas alternadas y efecto *hover*).
- Los formularios van dentro de `.form-card`, con grupos `.form-group` para cada etiqueta y caja de texto.
- Los botones usan clases propias (`.btn-guardar`, `.btn-actualizar`, `.btn-eliminar`, `.btn-consultar`) para distinguir cada acción por color.

### 6.4 Login

La pantalla de acceso tiene un diseño centrado (tarjeta de login), sin menú lateral, para enfocar la atención en el usuario y la contraseña.

### 6.5 Responsive

El CSS contempla reglas para pantallas más pequeñas, de modo que el menú y los formularios se adapten mejor en resoluciones reducidas.

---

## 7. Flujo general de la aplicación

1. El usuario abre **Login.aspx**.
2. Se valida con `SP_Login_Validar`. Si es correcto, se guardan datos en `Session` y se redirige a **Default.aspx**.
3. Desde el Home o el menú puede entrar a cualquier módulo (Usuarios, Técnicos, Equipos, etc.).
4. Cada página comprueba la sesión; si no hay, regresa al login.
5. Las operaciones CRUD se ejecutan mediante procedimientos almacenados y el grid se actualiza.
6. Al elegir **Cerrar sesión**, `Logout.aspx` limpia la sesión y vuelve al login.

---

## 8. Cómo ejecutar el proyecto

1. **Base de datos**  
   Ejecutar el script `AppBiblioteca/basedatos/reparacionesBD.sql` en SQL Server o LocalDB.  
   Esto crea la base `reparaciones`, las tablas, los datos de prueba y todos los procedimientos almacenados.

2. **Cadena de conexión**  
   Revisar en `Web.config` que el `Data Source` coincida con la instancia local  
   (por ejemplo `(localdb)\MSSQLLocalDB` o el servidor usado en clase).

3. **Visual Studio**  
   Abrir la solución, establecer como página de inicio `CapaVistas/Login.aspx` y ejecutar (F5).

4. **Acceso**  
   Ingresar con `admin` / `admin123`.

---


## 9. Conclusión

El **Sistema de Gestión de Reparaciones** implementa los requisitos del enunciado: base de datos relacional con llaves primarias y foráneas, mantenimiento CRUD de las tablas del sistema, uso de procedimientos almacenados desde la aplicación, interfaz con HTML y CSS, y ventana de login con control de sesión.

El código está organizado en la carpeta `CapaVistas` (páginas y code-behind), el script SQL en `basedatos` y los estilos en `css`, de forma que cada parte tiene un propósito claro y se puede extender (por ejemplo, agregar más validaciones o roles) sin reescribir todo el proyecto.

---

*Documentación elaborada como parte del Proyecto Final de Programación II.*  
*Gerson Villegas Mora*