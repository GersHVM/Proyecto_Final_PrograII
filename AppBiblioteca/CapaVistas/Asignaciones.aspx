<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Asignaciones.aspx.cs" Inherits="AppBiblioteca.CapaVistas.Asignaciones" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
     <link rel="stylesheet" type="text/css" href="~/css/Estilo.css" runat="server" />
    <title>Reparaciones | Asignaciones</title>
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
    <li><a href="/CapaVistas/Reparaciones.aspx">Reparaciones</a></li>
    <li><a class="active" href="/CapaVistas/Asignaciones.aspx">Asignaciones</a></li>
    <li><a href="/CapaVistas/DetallesReparacion.aspx">Detalles</a></li>
</ul>
        </div>

        <div class="page-wrapper">
            <h1 class="page-title">Asignaciones</h1>
            <p class="page-subtitle">Asigna un tecnico a cada reparacion.</p>

            <div>
                <asp:GridView ID="GridView1" runat="server" CssClass="data-grid" AutoGenerateColumns="true"></asp:GridView>
            </div>

            <div class="form-card">
                <div class="form-group">
                    <asp:Label ID="lid" runat="server" Text="AsignacionID (para actualizar/eliminar/consultar)"></asp:Label>
                    <asp:TextBox ID="txtid" runat="server" TextMode="Number"></asp:TextBox>
                </div>
                <div class="form-group">
                    <asp:Label ID="lreparacion" runat="server" Text="Reparacion"></asp:Label>
                    <asp:DropDownList ID="ddlReparacion" runat="server" DataTextField="Descripcion" DataValueField="ReparacionID"></asp:DropDownList>
                </div>
                <div class="form-group">
                    <asp:Label ID="ltecnico" runat="server" Text="Tecnico"></asp:Label>
                    <asp:DropDownList ID="ddlTecnico" runat="server" DataTextField="Nombre" DataValueField="TecnicoID"></asp:DropDownList>
                </div>
                <div class="form-group">
                    <asp:Label ID="lfecha" runat="server" Text="Fecha de asignacion"></asp:Label>
                    <asp:TextBox ID="txtfecha" runat="server" TextMode="Date"></asp:TextBox>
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