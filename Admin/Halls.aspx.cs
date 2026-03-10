using System;
using System.Configuration;
using System.Data;
using System.Data.OracleClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace KumariCinema.Admin
{
    public partial class Halls : System.Web.UI.Page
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
            {
                LoadTheaterDropdown(ddlTheater);
                LoadHalls();
            }
        }

        // Reusable: fill any DropDownList with theaters
        private void LoadTheaterDropdown(DropDownList ddl)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand("SELECT THEATERID, THEATERNAME FROM THEATER ORDER BY THEATERNAME", conn);
                    OracleDataAdapter da = new OracleDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    ddl.Items.Clear();
                    ddl.Items.Add(new ListItem("-- Select Theater --", ""));
                    foreach (DataRow row in dt.Rows)
                        ddl.Items.Add(new ListItem(row["THEATERNAME"].ToString(), row["THEATERID"].ToString()));
                }
                catch { }
            }
        }

        private void LoadHalls()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    // Join with THEATER to show theater name
                    OracleCommand cmd = new OracleCommand(
                        @"SELECT H.HALLID, H.HALLNO, H.HALLCAPACITY, H.THEATERID, T.THEATERNAME
                          FROM HALL H
                          JOIN THEATER T ON H.THEATERID = T.THEATERID
                          ORDER BY T.THEATERNAME, H.HALLNO", conn);
                    OracleDataAdapter da = new OracleDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        gvHalls.DataSource = dt;
                        gvHalls.DataBind();
                        pnlEmpty.Visible = false;
                        gvHalls.Visible = true;
                    }
                    else
                    {
                        gvHalls.Visible = false;
                        pnlEmpty.Visible = true;
                    }
                }
                catch
                {
                    gvHalls.Visible = false;
                    pnlEmpty.Visible = true;
                }
            }
        }

        // ── ADD ────────────────────────────────────────────────
        protected void btnAdd_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(ddlTheater.SelectedValue))
            { ShowMessage("Please select a theater.", false); return; }

            int theaterId = Convert.ToInt32(ddlTheater.SelectedValue);

            int hallNo = 0, capacity = 0;
            if (!int.TryParse(txtHallNo.Text.Trim(), out hallNo) || hallNo <= 0)
            { ShowMessage("Enter a valid hall number.", false); return; }
            int.TryParse(txtCapacity.Text.Trim(), out capacity);

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "INSERT INTO HALL (HALLNO, HALLCAPACITY, THEATERID) VALUES (:hallno, :capacity, :theaterid)", conn);
                    cmd.Parameters.Add("hallno", OracleType.Number).Value = hallNo;
                    cmd.Parameters.Add("capacity", OracleType.Number).Value = capacity > 0 ? (object)capacity : DBNull.Value;
                    cmd.Parameters.Add("theaterid", OracleType.Number).Value = theaterId;
                    cmd.ExecuteNonQuery();

                    txtHallNo.Text = ""; txtCapacity.Text = "";
                    ddlTheater.SelectedIndex = 0;
                    ShowMessage("Hall added successfully!", true);
                    LoadHalls();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── EDIT ───────────────────────────────────────────────
        protected void gvHalls_RowEditing(object sender, GridViewEditEventArgs e)
        {
            gvHalls.EditIndex = e.NewEditIndex;
            LoadHalls();
        }

        protected void gvHalls_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        {
            gvHalls.EditIndex = -1;
            LoadHalls();
        }

        // ── UPDATE ─────────────────────────────────────────────
        protected void gvHalls_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            int hallId = Convert.ToInt32(gvHalls.DataKeys[e.RowIndex].Value);
            var row = gvHalls.Rows[e.RowIndex];

            DropDownList ddl = (DropDownList)row.FindControl("ddlEditTheater");
            int theaterId = Convert.ToInt32(ddl.SelectedValue);

            int hallNo = 0, capacity = 0;
            int.TryParse(((TextBox)row.FindControl("txtEditHallNo")).Text.Trim(), out hallNo);
            int.TryParse(((TextBox)row.FindControl("txtEditCapacity")).Text.Trim(), out capacity);

            if (hallNo <= 0) { ShowMessage("Enter a valid hall number.", false); return; }

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "UPDATE HALL SET HALLNO=:hallno, HALLCAPACITY=:capacity, THEATERID=:theaterid WHERE HALLID=:id", conn);
                    cmd.Parameters.Add("hallno", OracleType.Number).Value = hallNo;
                    cmd.Parameters.Add("capacity", OracleType.Number).Value = capacity > 0 ? (object)capacity : DBNull.Value;
                    cmd.Parameters.Add("theaterid", OracleType.Number).Value = theaterId;
                    cmd.Parameters.Add("id", OracleType.Number).Value = hallId;
                    cmd.ExecuteNonQuery();

                    gvHalls.EditIndex = -1;
                    ShowMessage("Hall updated!", true);
                    LoadHalls();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── DELETE ─────────────────────────────────────────────
        protected void gvHalls_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int hallId = Convert.ToInt32(gvHalls.DataKeys[e.RowIndex].Value);
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    new OracleCommand("DELETE FROM SHOW_MOVIE_HALL WHERE HALLID=:id", conn)
                    { Parameters = { new OracleParameter("id", hallId) } }.ExecuteNonQuery();
                    new OracleCommand("DELETE FROM HALL WHERE HALLID=:id", conn)
                    { Parameters = { new OracleParameter("id", hallId) } }.ExecuteNonQuery();

                    ShowMessage("Hall deleted.", true);
                    LoadHalls();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── Row bound: populate edit dropdown & pre-select current theater ──
        protected void gvHalls_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                if ((e.Row.RowState & DataControlRowState.Edit) != 0)
                {
                    e.Row.CssClass = "editing-row";

                    // Populate the theater dropdown in the edit row
                    DropDownList ddl = (DropDownList)e.Row.FindControl("ddlEditTheater");
                    if (ddl != null)
                    {
                        LoadTheaterDropdown(ddl);
                        // Pre-select the current theater
                        string currentTheaterId = gvHalls.DataKeys[e.Row.RowIndex]["HALLID"] != null
                            ? DataBinder.Eval(e.Row.DataItem, "THEATERID").ToString()
                            : "";
                        if (ddl.Items.FindByValue(currentTheaterId) != null)
                            ddl.SelectedValue = currentTheaterId;
                    }
                }
            }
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
