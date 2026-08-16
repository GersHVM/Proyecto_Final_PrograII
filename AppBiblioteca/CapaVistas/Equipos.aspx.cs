using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace AppBiblioteca.CapaVistas
{
    public partial class Equipos : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UsuarioLogueado"] == null)
            {
                Response.Redirect("~/CapaVistas/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                // Solo cargo el combo de usuarios la primera vez que entro a la pagina,
                // para no perder lo que la persona ya selecciono en cada postback.
                CargarUsuarios();
            }
            LlenarGrid();
        }

        protected void CargarUsuarios()
        {
            // Este combo necesita solo ID y Nombre, por eso uso un procedimiento aparte
            // (SP_Usuarios_ListarCombo) en vez del que trae todos los campos.
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Usuarios_ListarCombo", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    ddlUsuario.DataSource = rdr;
                    ddlUsuario.DataBind();
                }
            }
        }

        protected void LlenarGrid()
        {
            // Este procedimiento trae el equipo ya combinado (JOIN) con el nombre del propietario,
            // para no mostrar en la grilla solo el UsuarioID sino el nombre de la persona.
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Equipos_Listar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    GridView1.DataSource = rdr;
                    GridView1.DataBind();
                }
            }
        }

        protected void ConsultarConFiltro()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Equipos_ListarPorID", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@EquipoID", txtid.Text);
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    GridView1.DataSource = rdr;
                    GridView1.DataBind();
                }
            }
        }

        protected void IngresarEquipo()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Equipos_Insertar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@TipoEquipo", txttipo.Text);
                cmd.Parameters.AddWithValue("@Modelo", txtmodelo.Text);
                // El valor seleccionado en el DropDownList es el UsuarioID (el dueño del equipo).
                cmd.Parameters.AddWithValue("@UsuarioID", ddlUsuario.SelectedValue);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void BorrarEquipo()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Equipos_Eliminar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@EquipoID", txtid.Text);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void ActualizarEquipo()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Equipos_Actualizar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@EquipoID", txtid.Text);
                cmd.Parameters.AddWithValue("@TipoEquipo", txttipo.Text);
                cmd.Parameters.AddWithValue("@Modelo", txtmodelo.Text);
                cmd.Parameters.AddWithValue("@UsuarioID", ddlUsuario.SelectedValue);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            IngresarEquipo();
            LlenarGrid();
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            BorrarEquipo();
            LlenarGrid();
        }

        protected void btnActualizar_Click(object sender, EventArgs e)
        {
            ActualizarEquipo();
            LlenarGrid();
        }

        protected void btnConsultar_Click(object sender, EventArgs e)
        {
            ConsultarConFiltro();
        }
    }
}