using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;

namespace KumariCinema.User
{
    public partial class Userdashboard : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null)
            { Response.Redirect("../Login.aspx"); return; }
            if (Session["IsAdmin"].ToString() == "1")
            { Response.Redirect("../Admin/Dashboard.aspx"); return; }

            string firstName = Session["UserFirstName"].ToString();
            litName.Text = firstName;
            litAvatar.Text = firstName.Substring(0, 1).ToUpper();

            if (!IsPostBack) LoadMovies();
        }

        private void LoadMovies()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    // Only show movies that have at least one scheduled show
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(
                        @"SELECT DISTINCT M.MovieID, M.Title, M.Genre, M.Language, M.Duration, M.PosterImage
                          FROM Movie M
                          JOIN Show_Movie_Hall SMH ON M.MovieID = SMH.MovieID
                          JOIN Show S              ON SMH.ShowID = S.ShowID
                          WHERE S.ShowDate >= TRUNC(SYSDATE)
                          ORDER BY M.Title", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        rptMovies.DataSource = dt;
                        rptMovies.DataBind();
                        pnlEmpty.Visible = false;
                    }
                    else
                    {
                        pnlEmpty.Visible = true;
                    }
                }
                catch
                {
                    pnlEmpty.Visible = true;
                }
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear(); Session.Abandon();
            Response.Redirect("../Login.aspx");
        }
    }
}
