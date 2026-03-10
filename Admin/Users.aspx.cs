using System;
using System.Configuration;
using System.Data;
using System.Data.OracleClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace KumariCinema.Admin
{
    public partial class Users : System.Web.UI.Page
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
                LoadUsers();
        }

        private void LoadUsers()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(
                        @"SELECT USERID, USERNAME, USERFIRSTNAME, USERLASTNAME,
                                 USEREMAIL, USERPASSWORD, USERPHONENO, ADDRESS, ISADMIN
                          FROM USERS
                          ORDER BY ISADMIN DESC, USERFIRSTNAME", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    litTotal.Text = dt.Rows.Count.ToString();

                    if (dt.Rows.Count > 0)
                    {
                        gvUsers.DataSource = dt;
                        gvUsers.DataBind();
                        pnlEmpty.Visible = false;
                        gvUsers.Visible = true;
                    }
                    else
                    {
                        gvUsers.Visible = false;
                        pnlEmpty.Visible = true;
                    }
                }
                catch
                {
                    gvUsers.Visible = false;
                    pnlEmpty.Visible = true;
                }
            }
        }

        // ── EDIT ───────────────────────────────────────────────
        protected void gvUsers_RowEditing(object sender, GridViewEditEventArgs e)
        {
            gvUsers.EditIndex = e.NewEditIndex;
            LoadUsers();
        }

        protected void gvUsers_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        {
            gvUsers.EditIndex = -1;
            LoadUsers();
        }

        // ── UPDATE ─────────────────────────────────────────────
        protected void gvUsers_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            int userId = Convert.ToInt32(gvUsers.DataKeys[e.RowIndex].Value);
            var row = gvUsers.Rows[e.RowIndex];

            string firstName = ((TextBox)row.FindControl("txtFirstName")).Text.Trim();
            string lastName = ((TextBox)row.FindControl("txtLastName")).Text.Trim();
            string username = ((TextBox)row.FindControl("txtUsername")).Text.Trim();
            string email = ((TextBox)row.FindControl("txtEmail")).Text.Trim();
            string password = ((TextBox)row.FindControl("txtPassword")).Text.Trim();
            string phone = ((TextBox)row.FindControl("txtPhone")).Text.Trim();
            string address = ((TextBox)row.FindControl("txtAddress")).Text.Trim();
            int isAdmin = Convert.ToInt32(((DropDownList)row.FindControl("ddlRole")).SelectedValue);

            if (string.IsNullOrEmpty(username)) { ShowMessage("Username is required.", false); return; }
            if (string.IsNullOrEmpty(password)) { ShowMessage("Password cannot be empty.", false); return; }

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        @"UPDATE USERS SET
                            USERNAME=:username, USERFIRSTNAME=:firstname, USERLASTNAME=:lastname,
                            USEREMAIL=:email, USERPASSWORD=:password,
                            USERPHONENO=:phone, ADDRESS=:address, ISADMIN=:isadmin
                          WHERE USERID=:id", conn);

                    cmd.Parameters.Add("username", OracleType.VarChar).Value = username;
                    cmd.Parameters.Add("firstname", OracleType.VarChar).Value = !string.IsNullOrEmpty(firstName) ? (object)firstName : DBNull.Value;
                    cmd.Parameters.Add("lastname", OracleType.VarChar).Value = !string.IsNullOrEmpty(lastName) ? (object)lastName : DBNull.Value;
                    cmd.Parameters.Add("email", OracleType.VarChar).Value = !string.IsNullOrEmpty(email) ? (object)email : DBNull.Value;
                    cmd.Parameters.Add("password", OracleType.VarChar).Value = password;
                    cmd.Parameters.Add("phone", OracleType.VarChar).Value = !string.IsNullOrEmpty(phone) ? (object)phone : DBNull.Value;
                    cmd.Parameters.Add("address", OracleType.VarChar).Value = !string.IsNullOrEmpty(address) ? (object)address : DBNull.Value;
                    cmd.Parameters.Add("isadmin", OracleType.Number).Value = isAdmin;
                    cmd.Parameters.Add("id", OracleType.Number).Value = userId;
                    cmd.ExecuteNonQuery();

                    gvUsers.EditIndex = -1;
                    ShowMessage("User updated successfully!", true);
                    LoadUsers();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── DELETE ─────────────────────────────────────────────
        protected void gvUsers_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int userId = Convert.ToInt32(gvUsers.DataKeys[e.RowIndex].Value);
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    // Remove booking links first
                    new OracleCommand("DELETE FROM BOOKING_USER_SHOW WHERE USERID=:id", conn)
                    { Parameters = { new OracleParameter("id", userId) } }.ExecuteNonQuery();
                    // Delete user
                    new OracleCommand("DELETE FROM USERS WHERE USERID=:id", conn)
                    { Parameters = { new OracleParameter("id", userId) } }.ExecuteNonQuery();

                    ShowMessage("User deleted.", true);
                    LoadUsers();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── Row bound: pre-select the role dropdown ─────────────
        protected void gvUsers_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow
                && (e.Row.RowState & DataControlRowState.Edit) != 0)
            {
                e.Row.CssClass = "editing-row";

                // Pre-select current role in the dropdown
                DropDownList ddl = (DropDownList)e.Row.FindControl("ddlRole");
                if (ddl != null)
                {
                    string currentRole = DataBinder.Eval(e.Row.DataItem, "ISADMIN").ToString();
                    ListItem item = ddl.Items.FindByValue(currentRole == "1" ? "1" : "0");
                    if (item != null) item.Selected = true;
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
