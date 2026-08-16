using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace AppBiblioteca.CapaVistas
{
    public partial class Reparaciones : System.Web.UI.Page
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
                CargarEquipos();
            }
            LlenarGrid();
        }

        protected void CargarEquipos()
        {
            // Combo con la descripcion de cada equipo (tipo + modelo), para elegir a cual
            // equipo pertenece la reparacion que se va a registrar.
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Equipos_ListarCombo", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    ddlEquipo.DataSource = rdr;
                    ddlEquipo.DataBind();
                }
            }
        }

        protected void LlenarGrid()
        {
            // Este procedimiento hace el JOIN con Equipos para mostrar en la grilla el
            // tipo y modelo del equipo, en vez de solo el EquipoID.
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Reparaciones_Listar", con))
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
            using (SqlCommand cmd = new SqlCommand("SP_Reparaciones_ListarPorID", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@ReparacionID", txtid.Text);
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    GridView1.DataSource = rdr;
                    GridView1.DataBind();
                }
            }
        }

        protected void IngresarReparacion()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Reparaciones_Insertar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@EquipoID", ddlEquipo.SelectedValue);

                // El SP espera un DATETIME, entonces convierto el texto del formulario.
                // Si viene vacio o mal escrito, uso la fecha de hoy para que no truene.
                DateTime fecha;
                cmd.Parameters.AddWithValue("@FechaSolicitud", DateTime.TryParse(txtfecha.Text, out fecha) ? fecha : DateTime.Now);

                cmd.Parameters.AddWithValue("@Estado", txtestado.Text);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void BorrarReparacion()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Reparaciones_Eliminar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@ReparacionID", txtid.Text);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void ActualizarReparacion()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Reparaciones_Actualizar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@ReparacionID", txtid.Text);
                cmd.Parameters.AddWithValue("@EquipoID", ddlEquipo.SelectedValue);

                DateTime fecha;
                cmd.Parameters.AddWithValue("@FechaSolicitud", DateTime.TryParse(txtfecha.Text, out fecha) ? fecha : DateTime.Now);

                cmd.Parameters.AddWithValue("@Estado", txtestado.Text);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            IngresarReparacion();
            LlenarGrid();
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            BorrarReparacion();
            LlenarGrid();
        }

        protected void btnActualizar_Click(object sender, EventArgs e)
        {
            ActualizarReparacion();
            LlenarGrid();
        }

        protected void btnConsultar_Click(object sender, EventArgs e)
        {
            ConsultarConFiltro();
        }
    }
}