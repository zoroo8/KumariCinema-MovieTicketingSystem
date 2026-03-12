using System;
using System.Data.OracleClient;
using System.Configuration;

namespace KumariCinema
{
    public partial class Register : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] != null)
                Response.Redirect("User/Userdashboard.aspx"); 
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            string firstName = txtFirstName.Text.Trim();
            string lastName = txtLastName.Text.Trim();
            string username = txtUsername.Text.Trim();
            string email = txtEmail.Text.Trim();
            string password = txtPassword.Text.Trim();
            string phone = txtPhone.Text.Trim();
            string address = txtAddress.Text.Trim();

            if (string.IsNullOrEmpty(firstName) ||
                string.IsNullOrEmpty(lastName) ||
                string.IsNullOrEmpty(username) ||
                string.IsNullOrEmpty(email) ||
                string.IsNullOrEmpty(password))
            {
                lblMessage.Text = "Please fill all required fields.";
                lblMessage.CssClass = "error";
                lblMessage.Visible = true;
                return;
            }

            string connStr = ConfigurationManager
                .ConnectionStrings["ConnectionString"].ConnectionString;

            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();

                    // Check email exists
                    string checkQuery = "SELECT COUNT(*) FROM USERS " +
                                       "WHERE USEREMAIL = :email";
                    OracleCommand checkCmd = new OracleCommand(checkQuery, conn);
                    checkCmd.Parameters.Add("email", OracleType.VarChar).Value = email;

                    int count = Convert.ToInt32(checkCmd.ExecuteScalar());
                    if (count > 0)
                    {
                        lblMessage.Text = "Email already registered.";
                        lblMessage.CssClass = "error";
                        lblMessage.Visible = true;
                        return;
                    }

                    // Insert user
                    string insertQuery = @"INSERT INTO USERS 
                        (USERNAME, USERFIRSTNAME, USERLASTNAME,
                         USEREMAIL, USERPASSWORD, USERPHONENO, 
                         ADDRESS, ISADMIN)
                        VALUES 
                        (:username, :firstname, :lastname,
                         :email, :password, :phone, 
                         :address, 0)";

                    OracleCommand insertCmd = new OracleCommand(insertQuery, conn);
                    insertCmd.Parameters.Add("username", OracleType.VarChar).Value = username;
                    insertCmd.Parameters.Add("firstname", OracleType.VarChar).Value = firstName;
                    insertCmd.Parameters.Add("lastname", OracleType.VarChar).Value = lastName;
                    insertCmd.Parameters.Add("email", OracleType.VarChar).Value = email;
                    insertCmd.Parameters.Add("password", OracleType.VarChar).Value = password;
                    insertCmd.Parameters.Add("phone", OracleType.VarChar).Value = phone;
                    insertCmd.Parameters.Add("address", OracleType.VarChar).Value = address;

                    insertCmd.ExecuteNonQuery();

                    lblMessage.Text = "Account created! Redirecting...";
                    lblMessage.CssClass = "success";
                    lblMessage.Visible = true;
                    Response.AddHeader("REFRESH", "2;URL=Login.aspx");
                }
                catch (Exception ex)
                {
                    lblMessage.Text = "Error: " + ex.Message;
                    lblMessage.CssClass = "error";
                    lblMessage.Visible = true;
                }
            }
        }
    }
}