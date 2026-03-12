using System;
using System.Data.OracleClient;
using System.Configuration;

namespace KumariCinema.User
{
    public partial class Profile : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null) { Response.Redirect("../Login.aspx"); return; }
            string firstName = Session["UserFirstName"].ToString();
            litName.Text = firstName;
            litAvatar.Text = firstName.Substring(0, 1).ToUpper();
            if (!IsPostBack) LoadProfile();
        }

        private void LoadProfile()
        {
            int userId = Convert.ToInt32(Session["UserID"]);
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "SELECT UserFirstName, UserLastName, UserEmail, UserPhoneNo, Address FROM Users WHERE UserID = :p1", conn);
                    cmd.Parameters.Add("p1", OracleType.Number).Value = userId;
                    OracleDataReader r = cmd.ExecuteReader();
                    if (r.Read())
                    {
                        txtFirst.Text = r["UserFirstName"].ToString();
                        txtLast.Text = r["UserLastName"].ToString();
                        txtEmail.Text = r["UserEmail"].ToString();
                        txtPhone.Text = r["UserPhoneNo"] != DBNull.Value ? r["UserPhoneNo"].ToString() : "";
                        txtAddress.Text = r["Address"] != DBNull.Value ? r["Address"].ToString() : "";
                    }
                    r.Close();
                }
                catch { }
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            int userId = Convert.ToInt32(Session["UserID"]);
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    string sql = @"UPDATE Users SET
                                   UserFirstName = :p1,
                                   UserLastName  = :p2,
                                   UserEmail     = :p3,
                                   UserPhoneNo   = :p4,
                                   Address       = :p5";
                    if (!string.IsNullOrWhiteSpace(txtPassword.Text))
                        sql += ", UserPassword = :p6";
                    sql += " WHERE UserID = :p7";

                    OracleCommand cmd = new OracleCommand(sql, conn);
                    cmd.Parameters.Add("p1", OracleType.VarChar).Value = txtFirst.Text.Trim();
                    cmd.Parameters.Add("p2", OracleType.VarChar).Value = txtLast.Text.Trim();
                    cmd.Parameters.Add("p3", OracleType.VarChar).Value = txtEmail.Text.Trim();
                    cmd.Parameters.Add("p4", OracleType.VarChar).Value = txtPhone.Text.Trim();
                    cmd.Parameters.Add("p5", OracleType.VarChar).Value = txtAddress.Text.Trim();
                    if (!string.IsNullOrWhiteSpace(txtPassword.Text))
                        cmd.Parameters.Add("p6", OracleType.VarChar).Value = txtPassword.Text;
                    cmd.Parameters.Add("p7", OracleType.Number).Value = userId;
                    cmd.ExecuteNonQuery();

                    // Update session name
                    Session["UserFirstName"] = txtFirst.Text.Trim();
                    litName.Text = txtFirst.Text.Trim();
                    litAvatar.Text = txtFirst.Text.Trim().Substring(0, 1).ToUpper();

                    ShowMsg("Profile updated successfully!", true);
                }
                catch (Exception ex) { ShowMsg("Error: " + ex.Message, false); }
            }
        }

        private void ShowMsg(string msg, bool success)
        {
            lblMessage.Text = msg;
            lblMessage.CssClass = success ? "msg-success" : "msg-error";
            lblMessage.Visible = true;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        { Session.Clear(); Session.Abandon(); Response.Redirect("../Login.aspx"); }
    }
}
