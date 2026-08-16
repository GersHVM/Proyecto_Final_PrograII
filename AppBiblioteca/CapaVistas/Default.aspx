<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="AppBiblioteca.CapaVistas.Default" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="stylesheet" type="text/css" href="~/css/Estilo.css" runat="server" />
    <title>Reparaciones | Inicio</title>
</head>
<body>
    <form id="form1" runat="server">
        <div class="topbar">
            <span class="topbar-brand">&#128295; Sistema de Reparaciones</span>
            <span class="topbar-user">
                <span class="topbar-username">&#128100; <%= Session["UsuarioLogueado"] %></span>
                <a class="btn-logout" href="/CapaVistas/Logout.aspx">Cerrar sesion</a>
            </span>
        </div>
        <div>
            <ul>
    <li><a class="active" href="/CapaVistas/Default.aspx">Home</a></li>
    <li><a href="/CapaVistas/Equipos.aspx">Equipos</a></li>
    <li><a href="/CapaVistas/Usuarios.aspx">Usuarios</a></li>
    <li><a href="/CapaVistas/Tecnicos.aspx">Tecnicos</a></li>
    <li><a href="/CapaVistas/Reparaciones.aspx">Reparaciones</a></li>
    <li><a href="/CapaVistas/Asignaciones.aspx">Asignaciones</a></li>
    <li><a href="/CapaVistas/DetallesReparacion.aspx">Detalles</a></li>
</ul>
        </div>

        <div class="hero">
            <h1>Sistema de Gestion de Reparaciones</h1>
            <p>Administra equipos, usuarios, tecnicos, reparaciones, asignaciones y el detalle de cada reparacion.</p>
        </div>

        <div class="card-grid">
            <a class="card" href="/CapaVistas/Equipos.aspx">
                <span class="card-icon">&#128187;</span>
                <h3>Equipos</h3>
                <p>Consulta, agrega, actualiza y elimina los equipos registrados.</p>
            </a>
            <a class="card" href="/CapaVistas/Usuarios.aspx">
                <span class="card-icon">&#128100;</span>
                <h3>Usuarios</h3>
                <p>Administra a los propietarios de los equipos.</p>
            </a>
            <a class="card" href="/CapaVistas/Tecnicos.aspx">
                <span class="card-icon">&#128295;</span>
                <h3>Tecnicos</h3>
                <p>Administra a los tecnicos y su especialidad.</p>
            </a>
            <a class="card" href="/CapaVistas/Reparaciones.aspx">
                <span class="card-icon">&#128203;</span>
                <h3>Reparaciones</h3>
                <p>Solicitudes de reparacion asociadas a cada equipo.</p>
            </a>
            <a class="card" href="/CapaVistas/Asignaciones.aspx">
                <span class="card-icon">&#128221;</span>
                <h3>Asignaciones</h3>
                <p>Asigna un tecnico a cada reparacion.</p>
            </a>
            <a class="card" href="/CapaVistas/DetallesReparacion.aspx">
                <span class="card-icon">&#128269;</span>
                <h3>Detalles</h3>
                <p>Bitacora de cada reparacion: descripcion, inicio y fin.</p>
            </a>
        </div>

        <footer>
            <p>&copy; 2026 Sistema de Reparaciones. Curso de Programaci&oacute;n 2 / Gerson VM</p>
        </footer>
    </form>
</body>
</html>