<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="AppBiblioteca.CapaVistas.Login" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
     <link rel="stylesheet" type="text/css" href="~/css/Estilo.css" runat="server" />
    <title>Reparaciones | Iniciar sesion</title>
</head>
<body class="login-body">
    <form id="form1" runat="server">
        <div class="login-wrapper">
            <div class="login-card">
                <h1>Sistema de Reparaciones</h1>
                <p class="login-subtitle">Ingresa tus credenciales para continuar</p>

                <asp:Label ID="lblError" runat="server" CssClass="login-error" Visible="false"></asp:Label>

                <div class="form-group">
                    <asp:Label ID="lusuario" runat="server" Text="Usuario"></asp:Label>
                    <asp:TextBox ID="txtUsuario" runat="server"></asp:TextBox>
                </div>
                <div class="form-group">
                    <asp:Label ID="lclave" runat="server" Text="Clave"></asp:Label>
                    <asp:TextBox ID="txtClave" runat="server" TextMode="Password"></asp:TextBox>
                </div>

                <asp:Button ID="btnIngresar" runat="server" Text="Ingresar" OnClick="btnIngresar_Click" CssClass="login-btn" />

                <p class="login-hint">Usuario de prueba: admin / admin123</p>
            </div>
        </div>
    </form>
</body>
</html>