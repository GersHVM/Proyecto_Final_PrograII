using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace AppBiblioteca.CapaVistas
{
    public partial class Asignaciones : System.Web.UI.Page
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
                CargarReparaciones();
                CargarTecnicos();
            }
            LlenarGrid();
        }

        protected void CargarReparaciones()
        {
            // Combo de reparaciones: reutilizo el mismo procedimiento que usa DetallesReparacion.
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Reparaciones_ListarCombo", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    ddlReparacion.DataSource = rdr;
                    ddlReparacion.DataBind();
                }
            }
        }

        protected void CargarTecnicos()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Tecnicos_ListarCombo", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    ddlTecnico.DataSource = rdr;
                    ddlTecnico.DataBind();
                }
            }
        }

        protected void LlenarGrid()
        {
            // JOIN con Tecnicos para mostrar el nombre del tecnico en vez de solo el TecnicoID.
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Asignaciones_Listar", con))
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
            using (SqlCommand cmd = new SqlCommand("SP_Asignaciones_ListarPorID", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@AsignacionID", txtid.Text);
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    GridView1.DataSource = rdr;
                    GridView1.DataBind();
                }
            }
        }

        protected void IngresarAsignacion()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Asignaciones_Insertar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                // Aqui mando dos IDs: cual reparacion y a cual tecnico se le asigna.
                cmd.Parameters.AddWithValue("@ReparacionID", ddlReparacion.SelectedValue);
                cmd.Parameters.AddWithValue("@TecnicoID", ddlTecnico.SelectedValue);

                DateTime fecha;
                cmd.Parameters.AddWithValue("@FechaAsignacion", DateTime.TryParse(txtfecha.Text, out fecha) ? fecha : DateTime.Now);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void BorrarAsignacion()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Asignaciones_Eliminar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@AsignacionID", txtid.Text);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void ActualizarAsignacion()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_Asignaciones_Actualizar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@AsignacionID", txtid.Text);
                cmd.Parameters.AddWithValue("@ReparacionID", ddlReparacion.SelectedValue);
                cmd.Parameters.AddWithValue("@TecnicoID", ddlTecnico.SelectedValue);

                DateTime fecha;
                cmd.Parameters.AddWithValue("@FechaAsignacion", DateTime.TryParse(txtfecha.Text, out fecha) ? fecha : DateTime.Now);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            IngresarAsignacion();
            LlenarGrid();
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            BorrarAsignacion();
            LlenarGrid();
        }

        protected void btnActualizar_Click(object sender, EventArgs e)
        {
            ActualizarAsignacion();
            LlenarGrid();
        }

        protected void btnConsultar_Click(object sender, EventArgs e)
        {
            ConsultarConFiltro();
        }
    }
}