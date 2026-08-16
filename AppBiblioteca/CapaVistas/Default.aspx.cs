using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace AppBiblioteca.CapaVistas
{
    public partial class Default : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Reviso si hay una sesion activa. Si Session esta vacia es que nadie inicio sesion
            // (o la sesion expiro), entonces no dejo ver el Home y mando al Login.
            if (Session["UsuarioLogueado"] == null)
            {
                Response.Redirect("~/CapaVistas/Login.aspx");
                return; // corto aqui para que no siga ejecutando el resto del metodo
            }
        }
    }
}