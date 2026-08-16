using System;

namespace AppBiblioteca.CapaVistas
{
    public partial class Logout : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Borro todo lo que tenia guardado en la sesion (nombre de usuario, etc).
            Session.Clear();

            // Ademas de vaciarla, termino la sesion por completo en el servidor.
            Session.Abandon();

            // Y regreso al Login para que la persona tenga que iniciar sesion de nuevo.
            Response.Redirect("~/CapaVistas/Login.aspx");
        }
    }
}