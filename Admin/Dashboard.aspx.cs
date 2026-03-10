using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;

namespace KumariCinema.Admin
{
    public partial class Dashboard : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Auth check
            if (Session["UserID"] == null || Session["IsAdmin"].ToString() != "1")
            {
                Response.Redirect("../Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                // Set welcome info
                string firstName = Session["UserFirstName"].ToString();
                litWelcome.Text = firstName;
                litName.Text = firstName;
                litAvatar.Text = firstName.Substring(0, 1).ToUpper();
                litDate.Text = DateTime.Now.ToString("dddd, dd MMM yyyy");

                LoadStats();
                LoadRecentBookings();
                LoadShows();
            }
        }

        private void LoadStats()
        {
            string connStr = ConfigurationManager
                .ConnectionStrings["ConnectionString"].ConnectionString;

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
            OracleCommand cmd = new OracleCommand(sql, conn);
            return Convert.ToInt32(cmd.ExecuteScalar()).ToString();
        }

        private void LoadRecentBookings()
        {
            string connStr = ConfigurationManager
                .ConnectionStrings["ConnectionString"].ConnectionString;

            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    string query = @"
                        SELECT B.BOOKINGID, U.USERNAME, B.BOOKINGDATE, BS.BOOKINGSTATUS
                        FROM BOOKING B
                        JOIN BOOKING_USER_SHOW BUS ON B.BOOKINGID = BUS.BOOKINGID
                        JOIN USERS U ON BUS.USERID = U.USERID
                        JOIN BOOKINGSTATUS BS ON B.BOOKINGSTATUSID = BS.BOOKINGSTATUSID
                        ORDER BY B.BOOKINGID DESC
                        FETCH FIRST 5 ROWS ONLY";

                    OracleCommand cmd = new OracleCommand(query, conn);
                    OracleDataAdapter da = new OracleDataAdapter(cmd);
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

        private void LoadShows()
        {
            string connStr = ConfigurationManager
                .ConnectionStrings["ConnectionString"].ConnectionString;

            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    string query = @"
                        SELECT M.TITLE, T.THEATERNAME, H.HALLNO,
                               S.SHOWDATE, S.SHOWTIME, P.PRICINGTYPE
                        FROM SHOW_MOVIE_HALL SMH
                        JOIN SHOW S ON SMH.SHOWID = S.SHOWID
                        JOIN MOVIE M ON SMH.MOVIEID = M.MOVIEID
                        JOIN HALL H ON SMH.HALLID = H.HALLID
                        JOIN THEATER T ON H.THEATERID = T.THEATERID
                        JOIN PRICING P ON S.PRICINGID = P.PRICINGID
                        WHERE S.SHOWDATE >= TRUNC(SYSDATE)
                        ORDER BY S.SHOWDATE, S.SHOWTIME
                        FETCH FIRST 10 ROWS ONLY";

                    OracleCommand cmd = new OracleCommand(query, conn);
                    OracleDataAdapter da = new OracleDataAdapter(cmd);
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

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("../Login.aspx");
        }
    }
}
