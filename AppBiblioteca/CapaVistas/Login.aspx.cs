using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace AppBiblioteca.CapaVistas
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Si la persona ya inicio sesion antes (o sea que Session ya tiene el nombre guardado),
            // no tiene sentido que vuelva a ver el formulario de login, entonces la mando directo al Home.
            if (Session["UsuarioLogueado"] != null)
            {
                Response.Redirect("~/CapaVistas/Default.aspx");
            }
        }

        protected void btnIngresar_Click(object sender, EventArgs e)
        {
            // Traigo el connection string desde el Web.config, igual que en todas las demas paginas.
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;

            using (SqlConnection con = new SqlConnection(bd))
            // Le paso el nombre del procedimiento almacenado en vez de escribir el SELECT a mano.
            using (SqlCommand cmd = new SqlCommand("SP_Login_Validar", con))
            {
                // Esta linea le dice a ADO.NET que "SP_Login_Validar" es un procedimiento almacenado,
                // no un texto SQL. Si se me olvida ponerla, el programa truena.
                cmd.CommandType = CommandType.StoredProcedure;

                // Uso Trim() por si la persona deja un espacio de mas al escribir el usuario o la clave.
                cmd.Parameters.AddWithValue("@Usuario", txtUsuario.Text.Trim());
                cmd.Parameters.AddWithValue("@Clave", txtClave.Text.Trim());

                con.Open();

                // El procedimiento me devuelve una fila SOLO si el usuario y la clave coinciden.
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    // rdr.Read() intenta avanzar a la primera fila del resultado.
                    // Si devuelve true, es que si encontro un usuario con esa clave (login correcto).
                    if (rdr.Read())
                    {
                        // Guardo el nombre en la Session para poder mostrarlo despues en el menu
                        // y para que las demas paginas sepan que ya inicie sesion.
                        Session["UsuarioLogueado"] = rdr["NombreCompleto"].ToString();
                        Session["UsuarioLogin"] = rdr["Usuario"].ToString();

                        // Login correcto, entro al sistema.
                        Response.Redirect("~/CapaVistas/Default.aspx");
                    }
                    else
                    {
                        // Si no encontro nada, no dejo pasar a la persona y le muestro el error
                        // sin decirle si fallo el usuario o la clave (por seguridad, no doy pistas).
                        lblError.Text = "Usuario o clave incorrectos.";
                        lblError.Visible = true;
                    }
                }
            }
        }
    }
}