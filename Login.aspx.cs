using System;
using System.Configuration;
using System.Data.OracleClient;

namespace KumariCinema
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] != null)
            {
                if (Session["IsAdmin"].ToString() == "1")
                    Response.Redirect("Admin/Dashboard.aspx");
                else
                    Response.Redirect("User/Userdashboard.aspx");
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string email = txtEmail.Text.Trim();
            string password = txtPassword.Text.Trim();

            if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(password))
            {
                lblError.Text = "Please enter email and password.";
                lblError.Visible = true;
                return;
            }

            string connStr = ConfigurationManager
                .ConnectionStrings["ConnectionString"].ConnectionString;

            using (OracleConnection conn = new OracleConnection(connStr))
            {
                string query = @"SELECT USERID, USERNAME, USERFIRSTNAME, ISADMIN 
                                 FROM USERS 
                                 WHERE USEREMAIL = :email 
                                 AND USERPASSWORD = :password";

                OracleCommand cmd = new OracleCommand(query, conn);
                cmd.Parameters.Add("email", OracleType.VarChar).Value = email;
                cmd.Parameters.Add("password", OracleType.VarChar).Value = password;

                try
                {
                    conn.Open();
                    OracleDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        Session["UserID"] = reader["USERID"].ToString();
                        Session["UserName"] = reader["USERNAME"].ToString();
                        Session["UserFirstName"] = reader["USERFIRSTNAME"].ToString();
                        Session["IsAdmin"] = reader["ISADMIN"].ToString();

                        if (reader["ISADMIN"].ToString() == "1")
                            Response.Redirect("Admin/Dashboard.aspx");
                        else
                            Response.Redirect("User/Userdashboard.aspx");
                    }
                    else
                    {
                        lblError.Text = "Invalid email or password.";
                        lblError.Visible = true;
                    }
                }
                catch (Exception ex)
                {
                    lblError.Text = "Error: " + ex.Message;
                    lblError.Visible = true;
                }
            }
        }
    }
}