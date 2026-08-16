using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace AppBiblioteca.CapaVistas
{
    public partial class DetallesReparacion : System.Web.UI.Page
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
            }
            LlenarGrid();
        }

        protected void CargarReparaciones()
        {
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

        protected void LlenarGrid()
        {
            // Esta tabla no necesita JOIN, por eso el procedimiento es un SELECT simple.
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_DetallesReparacion_Listar", con))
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
            using (SqlCommand cmd = new SqlCommand("SP_DetallesReparacion_ListarPorID", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@DetalleID", txtid.Text);
                con.Open();
                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    GridView1.DataSource = rdr;
                    GridView1.DataBind();
                }
            }
        }

        protected void IngresarDetalle()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_DetallesReparacion_Insertar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@ReparacionID", ddlReparacion.SelectedValue);
                cmd.Parameters.AddWithValue("@Descripcion", txtdescripcion.Text);

                // FechaFin puede quedar vacia (la reparacion sigue en proceso), por eso
                // si no se pudo convertir mando DBNull.Value en vez de una fecha inventada.
                DateTime inicio;
                cmd.Parameters.AddWithValue("@FechaInicio", DateTime.TryParse(txtinicio.Text, out inicio) ? (object)inicio : DateTime.Now);

                DateTime fin;
                cmd.Parameters.AddWithValue("@FechaFin", DateTime.TryParse(txtfin.Text, out fin) ? (object)fin : DBNull.Value);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void BorrarDetalle()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_DetallesReparacion_Eliminar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@DetalleID", txtid.Text);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void ActualizarDetalle()
        {
            string bd = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(bd))
            using (SqlCommand cmd = new SqlCommand("SP_DetallesReparacion_Actualizar", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@DetalleID", txtid.Text);
                cmd.Parameters.AddWithValue("@ReparacionID", ddlReparacion.SelectedValue);
                cmd.Parameters.AddWithValue("@Descripcion", txtdescripcion.Text);

                DateTime inicio;
                cmd.Parameters.AddWithValue("@FechaInicio", DateTime.TryParse(txtinicio.Text, out inicio) ? (object)inicio : DateTime.Now);

                DateTime fin;
                cmd.Parameters.AddWithValue("@FechaFin", DateTime.TryParse(txtfin.Text, out fin) ? (object)fin : DBNull.Value);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            IngresarDetalle();
            LlenarGrid();
        }

        protected void btnEliminar_Click(object sender, EventArgs e)
        {
            BorrarDetalle();
            LlenarGrid();
        }

        protected void btnActualizar_Click(object sender, EventArgs e)
        {
            ActualizarDetalle();
            LlenarGrid();
        }

        protected void btnConsultar_Click(object sender, EventArgs e)
        {
            ConsultarConFiltro();
        }
    }
}