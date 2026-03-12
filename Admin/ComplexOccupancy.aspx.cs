using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;
using System.Text;
using System.Web.UI;

namespace KumariCinema.Admin
{
    public partial class ComplexOccupancy : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null || Session["IsAdmin"].ToString() != "1")
            { Response.Redirect("../Login.aspx"); return; }

            string firstName = Session["UserFirstName"].ToString();
            litName.Text = firstName;
            litAvatar.Text = firstName.Substring(0, 1).ToUpper();

            if (!IsPostBack) LoadMoviesDropdown();
        }

        private void LoadMoviesDropdown()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(
                        "SELECT MOVIEID, TITLE FROM MOVIE ORDER BY TITLE", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    ddlMovies.Items.Clear();
                    ddlMovies.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select a movie --", ""));
                    foreach (DataRow row in dt.Rows)
                        ddlMovies.Items.Add(new System.Web.UI.WebControls.ListItem(row["TITLE"].ToString(), row["MOVIEID"].ToString()));
                }
                catch { }
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(ddlMovies.SelectedValue))
            {
                lblError.Text = "Please select a movie.";
                lblError.Visible = true;
                pnlResults.Visible = false;
                pnlPrompt.Visible = true;
                return;
            }
            lblError.Visible = false;

            int movieId = Convert.ToInt32(ddlMovies.SelectedValue);
            LoadMovieInfo(movieId);
            LoadOccupancy(movieId);

            pnlPrompt.Visible = false;
            pnlResults.Visible = true;
        }

        private void LoadMovieInfo(int movieId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "SELECT TITLE, GENRE, LANGUAGE, DURATION, POSTERIMAGE FROM MOVIE WHERE MOVIEID=:id", conn);
                    cmd.Parameters.Add("id", OracleType.Number).Value = movieId;
                    OracleDataReader r = cmd.ExecuteReader();
                    if (r.Read())
                    {
                        litMovieTitle.Text = r["TITLE"].ToString();
                        litGenre.Text = r["GENRE"].ToString();
                        litLanguage.Text = r["LANGUAGE"].ToString();
                        litDuration.Text = r["DURATION"].ToString();

                        string poster = r["POSTERIMAGE"] != DBNull.Value ? r["POSTERIMAGE"].ToString() : "";
                        litPosterHtml.Text = !string.IsNullOrEmpty(poster)
                            ? $"<img class='movie-poster' src='../Image/Movies/{poster}' onerror=\"this.style.display='none';this.nextSibling.style.display='flex';\" /><div class='poster-placeholder' style='display:none'>🎬</div>"
                            : "<div class='poster-placeholder'>🎬</div>";
                    }
                    r.Close();
                }
                catch { }
            }
        }

        private void LoadOccupancy(int movieId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();

                    // Aggregate: for each theater showing this movie,
                    // sum paid tickets and sum hall capacity across all shows,
                    // then calculate occupancy %. Take top 3.
                    OracleCommand cmd = new OracleCommand(
                        @"SELECT * FROM (
                            SELECT TH.THEATERID,
                                   TH.THEATERNAME,
                                   TH.THEATERCITY,
                                   COUNT(T.TICKETID)                          AS PAID_TICKETS,
                                   SUM(H.HALLCAPACITY)                        AS TOTAL_CAPACITY,
                                   ROUND(COUNT(T.TICKETID) * 100.0
                                         / NULLIF(SUM(H.HALLCAPACITY), 0), 1) AS OCCUPANCY_PCT
                            FROM SHOW S
                            JOIN SHOW_MOVIE_HALL SMH   ON S.SHOWID     = SMH.SHOWID
                            JOIN MOVIE M               ON SMH.MOVIEID  = M.MOVIEID
                            JOIN HALL H                ON SMH.HALLID   = H.HALLID
                            JOIN THEATER TH            ON H.THEATERID  = TH.THEATERID
                            LEFT JOIN BOOKING_USER_SHOW BUS ON S.SHOWID = BUS.SHOWID
                            LEFT JOIN BOOKING B         ON BUS.BOOKINGID = B.BOOKINGID
                            LEFT JOIN BOOKINGSTATUS BS  ON B.BOOKINGSTATUSID = BS.BOOKINGSTATUSID
                            LEFT JOIN TICKET_BOOKING TB ON B.BOOKINGID = TB.BOOKINGID
                            LEFT JOIN TICKET T          ON TB.TICKETID  = T.TICKETID
                                                       AND UPPER(BS.PAYMENTSTATUS) = 'PAID'
                            WHERE M.MOVIEID = :mid
                            GROUP BY TH.THEATERID, TH.THEATERNAME, TH.THEATERCITY
                            ORDER BY OCCUPANCY_PCT DESC NULLS LAST
                          )
                          WHERE ROWNUM <= 3", conn);

                    cmd.Parameters.Add("mid", OracleType.Number).Value = movieId;

                    OracleDataAdapter da = new OracleDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count == 0)
                    {
                        pnlPodium.Visible = false;
                        pnlEmpty.Visible = true;
                        return;
                    }

                    pnlPodium.Visible = true;
                    pnlEmpty.Visible = false;

                    // Build podium HTML
                    string[] rankClass = { "rank-1", "rank-2", "rank-3" };
                    string[] rankLabel = { "🥇", "🥈", "🥉" };

                    StringBuilder sb = new StringBuilder();
                    sb.Append("<div class='podium'>");

                    for (int i = 0; i < dt.Rows.Count; i++)
                    {
                        DataRow row = dt.Rows[i];
                        string name = row["THEATERNAME"].ToString();
                        string city = row["THEATERCITY"].ToString();
                        int paid = Convert.ToInt32(row["PAID_TICKETS"]);
                        int capacity = Convert.ToInt32(row["TOTAL_CAPACITY"]);
                        double pct = row["OCCUPANCY_PCT"] != DBNull.Value ? Convert.ToDouble(row["OCCUPANCY_PCT"]) : 0;

                        sb.Append($@"
                        <div class='podium-card {rankClass[i]}'>
                            <div class='rank-badge'>{rankLabel[i]}</div>
                            <div class='podium-theater'>{name}</div>
                            <div class='podium-city'>📍 {city}</div>
                            <div class='occupancy-pct'>{pct:0.0}%</div>
                            <div class='occupancy-lbl'>Seat Occupancy</div>
                            <div class='progress-bar-wrap'>
                                <div class='progress-bar' style='width:{Math.Min(pct, 100):0.0}%'></div>
                            </div>
                            <div class='podium-stats'>
                                <span>Paid: <strong>{paid}</strong></span>
                                <span>Capacity: <strong>{capacity}</strong></span>
                            </div>
                        </div>");
                    }

                    sb.Append("</div>");
                    litPodiumHtml.Text = sb.ToString();
                }
                catch (Exception ex)
                {
                    lblError.Text = "Error: " + ex.Message;
                    lblError.Visible = true;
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
