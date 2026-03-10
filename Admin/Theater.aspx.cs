using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;

namespace KumariCinema.Admin
{
    public partial class Theaters : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null || Session["IsAdmin"].ToString() != "1")
            {
                Response.Redirect("../Login.aspx");
                return;
            }
            string firstName = Session["UserFirstName"].ToString();
            litName.Text = firstName;
            litAvatar.Text = firstName.Substring(0, 1).ToUpper();

            if (!IsPostBack)
                LoadTheaters();
        }

        private void LoadTheaters()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "SELECT THEATERID, THEATERNAME, THEATERCITY FROM THEATER ORDER BY THEATERID DESC", conn);
                    OracleDataAdapter da = new OracleDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        gvTheaters.DataSource = dt;
                        gvTheaters.DataBind();
                        pnlEmpty.Visible = false;
                        gvTheaters.Visible = true;
                    }
                    else
                    {
                        gvTheaters.Visible = false;
                        pnlEmpty.Visible = true;
                    }
                }
                catch
                {
                    gvTheaters.Visible = false;
                    pnlEmpty.Visible = true;
                }
            }
        }

        // ── ADD ────────────────────────────────────────────────
        protected void btnAdd_Click(object sender, EventArgs e)
        {
            string name = txtName.Text.Trim();
            if (string.IsNullOrEmpty(name)) { ShowMessage("Theater name is required.", false); return; }

            string city = txtCity.Text.Trim();

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "INSERT INTO THEATER (THEATERNAME, THEATERCITY) VALUES (:name, :city)", conn);
                    cmd.Parameters.Add("name", OracleType.VarChar).Value = name;
                    cmd.Parameters.Add("city", OracleType.VarChar).Value = !string.IsNullOrEmpty(city) ? (object)city : DBNull.Value;
                    cmd.ExecuteNonQuery();

                    txtName.Text = "";
                    txtCity.Text = "";
                    ShowMessage("Theater added successfully!", true);
                    LoadTheaters();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── EDIT ───────────────────────────────────────────────
        protected void gvTheaters_RowEditing(object sender, System.Web.UI.WebControls.GridViewEditEventArgs e)
        {
            gvTheaters.EditIndex = e.NewEditIndex;
            LoadTheaters();
        }

        protected void gvTheaters_RowCancelingEdit(object sender, System.Web.UI.WebControls.GridViewCancelEditEventArgs e)
        {
            gvTheaters.EditIndex = -1;
            LoadTheaters();
        }

        // ── UPDATE ─────────────────────────────────────────────
        protected void gvTheaters_RowUpdating(object sender, System.Web.UI.WebControls.GridViewUpdateEventArgs e)
        {
            int theaterId = Convert.ToInt32(gvTheaters.DataKeys[e.RowIndex].Value);
            var row = gvTheaters.Rows[e.RowIndex];

            string name = ((System.Web.UI.WebControls.TextBox)row.FindControl("txtEditName")).Text.Trim();
            string city = ((System.Web.UI.WebControls.TextBox)row.FindControl("txtEditCity")).Text.Trim();

            if (string.IsNullOrEmpty(name)) { ShowMessage("Theater name is required.", false); return; }

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "UPDATE THEATER SET THEATERNAME=:name, THEATERCITY=:city WHERE THEATERID=:id", conn);
                    cmd.Parameters.Add("name", OracleType.VarChar).Value = name;
                    cmd.Parameters.Add("city", OracleType.VarChar).Value = !string.IsNullOrEmpty(city) ? (object)city : DBNull.Value;
                    cmd.Parameters.Add("id", OracleType.Number).Value = theaterId;
                    cmd.ExecuteNonQuery();

                    gvTheaters.EditIndex = -1;
                    ShowMessage("Theater updated!", true);
                    LoadTheaters();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── DELETE ─────────────────────────────────────────────
        protected void gvTheaters_RowDeleting(object sender, System.Web.UI.WebControls.GridViewDeleteEventArgs e)
        {
            int theaterId = Convert.ToInt32(gvTheaters.DataKeys[e.RowIndex].Value);
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    // Delete shows linked to this theater's halls first (FK safety)
                    new OracleCommand("DELETE FROM SHOW_MOVIE_HALL WHERE HALLID IN (SELECT HALLID FROM HALL WHERE THEATERID=:id)", conn)
                    { Parameters = { new OracleParameter("id", theaterId) } }.ExecuteNonQuery();
                    // Delete halls
                    new OracleCommand("DELETE FROM HALL WHERE THEATERID=:id", conn)
                    { Parameters = { new OracleParameter("id", theaterId) } }.ExecuteNonQuery();
                    // Delete theater
                    new OracleCommand("DELETE FROM THEATER WHERE THEATERID=:id", conn)
                    { Parameters = { new OracleParameter("id", theaterId) } }.ExecuteNonQuery();

                    ShowMessage("Theater deleted.", true);
                    LoadTheaters();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        protected void gvTheaters_RowDataBound(object sender, System.Web.UI.WebControls.GridViewRowEventArgs e)
        {
            if (e.Row.RowType == System.Web.UI.WebControls.DataControlRowType.DataRow
                && (e.Row.RowState & System.Web.UI.WebControls.DataControlRowState.Edit) != 0)
                e.Row.CssClass = "editing-row";
        }

        private void ShowMessage(string msg, bool success)
        {
            lblMessage.Text = msg;
            lblMessage.CssClass = success ? "msg-success" : "msg-error";
            lblMessage.Visible = true;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear(); Session.Abandon();
            Response.Redirect("../Login.aspx");
        }
    }
}
