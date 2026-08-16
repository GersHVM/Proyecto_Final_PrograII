using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace AppBiblioteca.CapaVistas
{
    public partial class Usuarios : System.Web.UI.Page
    {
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

        protected void LlenarGrid()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            // En vez de escribir el SELECT a mano, le paso el nombre del procedimiento almacenado.
            using (SqlCommand cmd = new SqlCommand("SP_Usuarios_Listar", con))
            {
                // Le indico a ADO.NET que esto es un procedimiento almacenado, no texto SQL.
                cmd.CommandType = CommandType.StoredProcedure;
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    // Lleno el GridView directo con lo que devuelve el procedimiento.
                    GridView1.DataSource = rdr;
                    GridView1.DataBind();
                }
            }
        }

        protected void ConsultarConFiltro()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Usuarios_ListarPorID", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                // Le mando el ID que la persona escribio en el textbox como parametro del SP.
                cmd.Parameters.AddWithValue("@UsuarioID", txtid.Text);
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    GridView1.DataSource = rdr;
                    GridView1.DataBind();
                }
            }
        }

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

        protected void BorrarUsuario()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Usuarios_Eliminar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                // Solo necesito el ID para borrar el registro.
                cmd.Parameters.AddWithValue("@UsuarioID", txtid.Text);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void ActualizarUsuario()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Usuarios_Actualizar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                // Aqui si mando el ID ademas de los datos nuevos, porque necesito saber cual fila actualizar.
                cmd.Parameters.AddWithValue("@UsuarioID", txtid.Text);
                cmd.Parameters.AddWithValue("@Nombre", txtnombre.Text);
                cmd.Parameters.AddWithValue("@CorreoElectronico", txtcorreo.Text);
                cmd.Parameters.AddWithValue("@Telefono", txttelefono.Text);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        // Los cuatro metodos de abajo son los que disparan los botones del formulario (CRUD completo).

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            IngresarUsuario();
            LlenarGrid(); // refresco la tabla para que se vea el nuevo registro
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            BorrarUsuario();
            LlenarGrid();
        }

        protected void btnActualizar_Click(object sender, EventArgs e)
        {
            ActualizarUsuario();
            LlenarGrid();
        }

        protected void btnConsultar_Click(object sender, EventArgs e)
        {
            ConsultarConFiltro();
        }
    }
}