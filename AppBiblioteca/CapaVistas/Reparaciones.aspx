<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Reparaciones.aspx.cs" Inherits="AppBiblioteca.CapaVistas.Reparaciones" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
     <link rel="stylesheet" type="text/css" href="~/css/Estilo.css" runat="server" />
    <title>Reparaciones | Reparaciones</title>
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
    <li><a href="/CapaVistas/Default.aspx">Home</a></li>
    <li><a href="/CapaVistas/Equipos.aspx">Equipos</a></li>
    <li><a href="/CapaVistas/Usuarios.aspx">Usuarios</a></li>
    <li><a href="/CapaVistas/Tecnicos.aspx">Tecnicos</a></li>
    <li><a class="active" href="/CapaVistas/Reparaciones.aspx">Reparaciones</a></li>
    <li><a href="/CapaVistas/Asignaciones.aspx">Asignaciones</a></li>
    <li><a href="/CapaVistas/DetallesReparacion.aspx">Detalles</a></li>
</ul>
        </div>

        <div class="page-wrapper">
            <h1 class="page-title">Reparaciones</h1>
            <p class="page-subtitle">Solicitudes de reparacion asociadas a cada equipo.</p>

            <div>
                <asp:GridView ID="GridView1" runat="server" CssClass="data-grid" AutoGenerateColumns="true"></asp:GridView>
            </div>

            <div class="form-card">
                <div class="form-group">
                    <asp:Label ID="lid" runat="server" Text="ReparacionID (para actualizar/eliminar/consultar)"></asp:Label>
                    <asp:TextBox ID="txtid" runat="server" TextMode="Number"></asp:TextBox>
                </div>
                <div class="form-group">
                    <asp:Label ID="lequipo" runat="server" Text="Equipo"></asp:Label>
                    <asp:DropDownList ID="ddlEquipo" runat="server" DataTextField="Descripcion" DataValueField="EquipoID"></asp:DropDownList>
                </div>
                <div class="form-group">
                    <asp:Label ID="lfecha" runat="server" Text="Fecha de solicitud"></asp:Label>
                    <asp:TextBox ID="txtfecha" runat="server" TextMode="Date"></asp:TextBox>
                </div>
                <div class="form-group">
                    <asp:Label ID="lestado" runat="server" Text="Estado"></asp:Label>
                    <asp:TextBox ID="txtestado" runat="server"></asp:TextBox>
                </div>
            </div>

            <div class="btn-bar">
                <asp:Button ID="btnGuardar" runat="server" Text="Guardar" OnClick="btnGuardar_Click" CssClass="btn-guardar" />
                <asp:Button ID="btnActualizar" runat="server" Text="Actualizar" OnClick="btnActualizar_Click" CssClass="btn-actualizar" />
                <asp:Button ID="btnEliminar" runat="server" Text="Eliminar" OnClick="btnEliminar_Click" CssClass="btn-eliminar" />
                <asp:Button ID="btnConsultar" runat="server" Text="Consultar" OnClick="btnConsultar_Click" CssClass="btn-consultar" />
            </div>
        </div>

        <footer>
            <p>&copy; 2026 Sistema de Reparaciones. Curso de Programaci&oacute;n 2 / Gerson VM</p>
        </footer>
    </form>
</body>
</html>