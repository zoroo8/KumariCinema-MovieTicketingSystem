using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;

namespace KumariCinema.User
{
    public partial class MovieDetail : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null) { Response.Redirect("../Login.aspx"); return; }

            string firstName = Session["UserFirstName"].ToString();
            litName.Text = firstName;
            litAvatar.Text = firstName.Substring(0, 1).ToUpper();

            if (!IsPostBack)
            {
                string midStr = Request.QueryString["mid"];
                if (string.IsNullOrEmpty(midStr)) { Response.Redirect("Userdashboard.aspx"); return; }
                LoadMovie(Convert.ToInt32(midStr));
                LoadShows(Convert.ToInt32(midStr));
            }
        }

        private void LoadMovie(int movieId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "SELECT Title, Genre, Language, Duration, ReleaseDate, PosterImage FROM Movie WHERE MovieID = :p1", conn);
                    cmd.Parameters.Add("p1", OracleType.Number).Value = movieId;
                    OracleDataReader r = cmd.ExecuteReader();
                    if (r.Read())
                    {
                        litTitle.Text = r["Title"].ToString();
                        litGenre.Text = r["Genre"].ToString();
                        litLanguage.Text = r["Language"].ToString();
                        litDuration.Text = r["Duration"].ToString();
                        litRelease.Text = r["ReleaseDate"] != DBNull.Value
                            ? Convert.ToDateTime(r["ReleaseDate"]).ToString("dd MMM yyyy") : "—";

                        string poster = r["PosterImage"] != DBNull.Value ? r["PosterImage"].ToString() : "";
                        litPoster.Text = !string.IsNullOrEmpty(poster)
                            ? "<img class='hero-poster' src='../Image/Movies/" + poster + "' onerror=\"this.style.display='none'\" />"
                            : "<div class='poster-placeholder'>🎬</div>";

                        pnlMovie.Visible = true;
                        pnlNotFound.Visible = false;
                    }
                    else
                    {
                        pnlMovie.Visible = false;
                        pnlNotFound.Visible = true;
                    }
                    r.Close();
                }
                catch { pnlMovie.Visible = false; pnlNotFound.Visible = true; }
            }
        }

        private void LoadShows(int movieId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        @"SELECT S.ShowID, S.ShowDate, S.ShowTime,
                                 TH.TheaterName, TH.TheaterCity, H.HallNo,
                                 P.TicketPrice, P.PricingType
                          FROM Show S
                          JOIN Show_Movie_Hall SMH ON S.ShowID    = SMH.ShowID
                          JOIN Hall H              ON SMH.HallID  = H.HallID
                          JOIN Theater TH          ON H.TheaterID = TH.TheaterID
                          LEFT JOIN Pricing P      ON S.PricingID = P.PricingID
                          WHERE SMH.MovieID = :p1
                            AND S.ShowDate >= TRUNC(SYSDATE)
                          ORDER BY S.ShowDate, S.ShowTime", conn);
                    cmd.Parameters.Add("p1", OracleType.Number).Value = movieId;

                    OracleDataAdapter da = new OracleDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        rptShows.DataSource = dt;
                        rptShows.DataBind();
                        pnlNoShows.Visible = false;
                    }
                    else { pnlNoShows.Visible = true; }
                }
                catch { pnlNoShows.Visible = true; }
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        { Session.Clear(); Session.Abandon(); Response.Redirect("../Login.aspx"); }
    }
}
