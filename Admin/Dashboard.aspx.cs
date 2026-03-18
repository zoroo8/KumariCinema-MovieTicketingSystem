using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;
using System.Text;

namespace KumariCinema.Admin
{
    public partial class Dashboard : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null || Session["IsAdmin"].ToString() != "1")
            {
                Response.Redirect("../Login.aspx");
                return;
            }
            if (!IsPostBack)
            {
                string firstName = Session["UserFirstName"].ToString();
                litWelcome.Text = firstName;
                litName.Text = firstName;
                litAvatar.Text = firstName.Substring(0, 1).ToUpper();
                litDate.Text = DateTime.Now.ToString("dddd, dd MMM yyyy");

                LoadStats();
                LoadRecentBookings();
                LoadShows();
                LoadChartData();
            }
        }

        // ── STATS ────────────────────────────────────────────────
        private void LoadStats()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    litMovies.Text = GetCount(conn, "SELECT COUNT(*) FROM MOVIE");
                    litTheaters.Text = GetCount(conn, "SELECT COUNT(*) FROM THEATER");
                    litBookings.Text = GetCount(conn, "SELECT COUNT(*) FROM BOOKING");
                    litUsers.Text = GetCount(conn, "SELECT COUNT(*) FROM USERS WHERE ISADMIN = 0");
                }
                catch { /* stats stay 0 */ }
            }
        }

        private string GetCount(OracleConnection conn, string sql)
        {
            return Convert.ToInt32(new OracleCommand(sql, conn).ExecuteScalar()).ToString();
        }

        // ── CHART DATA ───────────────────────────────────────────
        // Queries counts for Pending / Confirmed / Cancelled and injects
        // a small <script> block that sets window._chartData for Chart.js.
        private void LoadChartData()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            int pending = 0, confirmed = 0, cancelled = 0;

            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    string sql = @"SELECT BS.BOOKINGSTATUS, COUNT(*) AS CNT
                                   FROM BOOKING B
                                   JOIN BOOKINGSTATUS BS ON B.BOOKINGSTATUSID = BS.BOOKINGSTATUSID
                                   GROUP BY BS.BOOKINGSTATUS";
                    OracleCommand cmd = new OracleCommand(sql, conn);
                    OracleDataAdapter da = new OracleDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    foreach (DataRow row in dt.Rows)
                    {
                        string status = row["BOOKINGSTATUS"].ToString().ToLower();
                        int count = Convert.ToInt32(row["CNT"]);
                        if (status.Contains("pend")) pending = count;
                        else if (status.Contains("conf")) confirmed = count;
                        else if (status.Contains("canc")) cancelled = count;
                    }
                }
                catch { /* chart shows zeros */ }
            }

            // Inject JS variable so the inline script can use it
            StringBuilder sb = new StringBuilder();
            sb.Append("<script>");
            sb.AppendFormat("var _chartData = {{ labels: ['Pending','Confirmed','Cancelled'], values: [{0},{1},{2}] }};",
                pending, confirmed, cancelled);
            sb.Append("</script>");
            litChartScript.Text = sb.ToString();
        }

        // ── RECENT BOOKINGS ──────────────────────────────────────
        private void LoadRecentBookings()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    string query = @"
                        SELECT * FROM (
                            SELECT B.BOOKINGID, U.USERNAME, B.BOOKINGDATE, BS.BOOKINGSTATUS
                            FROM BOOKING B
                            JOIN BOOKING_USER_SHOW BUS ON B.BOOKINGID  = BUS.BOOKINGID
                            JOIN USERS U               ON BUS.USERID   = U.USERID
                            JOIN BOOKINGSTATUS BS       ON B.BOOKINGSTATUSID = BS.BOOKINGSTATUSID
                            ORDER BY B.BOOKINGID DESC
                        ) WHERE ROWNUM <= 5";
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(query, conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    if (dt.Rows.Count > 0)
                    {
                        rptBookings.DataSource = dt;
                        rptBookings.DataBind();
                        pnlNoBookings.Visible = false;
                    }
                    else
                    {
                        rptBookings.Visible = false;
                        pnlNoBookings.Visible = true;
                    }
                }
                catch
                {
                    rptBookings.Visible = false;
                    pnlNoBookings.Visible = true;
                }
            }
        }

        // ── UPCOMING SHOWS ───────────────────────────────────────
        private void LoadShows()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    string query = @"
                        SELECT * FROM (
                            SELECT M.TITLE, T.THEATERNAME, H.HALLNO,
                                   S.SHOWDATE, S.SHOWTIME, P.PRICINGTYPE
                            FROM SHOW_MOVIE_HALL SMH
                            JOIN SHOW    S  ON SMH.SHOWID  = S.SHOWID
                            JOIN MOVIE   M  ON SMH.MOVIEID = M.MOVIEID
                            JOIN HALL    H  ON SMH.HALLID  = H.HALLID
                            JOIN THEATER T  ON H.THEATERID = T.THEATERID
                            LEFT JOIN PRICING P ON S.PRICINGID = P.PRICINGID
                            WHERE S.SHOWDATE >= TRUNC(SYSDATE)
                            ORDER BY S.SHOWDATE, S.SHOWTIME
                        ) WHERE ROWNUM <= 8";
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(query, conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    if (dt.Rows.Count > 0)
                    {
                        rptShows.DataSource = dt;
                        rptShows.DataBind();
                        pnlNoShows.Visible = false;
                    }
                    else
                    {
                        rptShows.Visible = false;
                        pnlNoShows.Visible = true;
                    }
                }
                catch
                {
                    rptShows.Visible = false;
                    pnlNoShows.Visible = true;
                }
            }
        }

        // ── BADGE HELPER ─────────────────────────────────────────
        protected string GetBookingBadge(object val)
        {
            if (val == null || val == DBNull.Value) return "<span class=\"badge badge-pending\">Pending</span>";
            string s = val.ToString().ToLower();
            if (s.Contains("confirm")) return "<span class=\"badge badge-confirmed\">Confirmed</span>";
            if (s.Contains("cancel")) return "<span class=\"badge badge-cancelled\">Cancelled</span>";
            return "<span class=\"badge badge-pending\">Pending</span>";
        }

        // ── LOGOUT ───────────────────────────────────────────────
        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("../Login.aspx");
        }
    }
}