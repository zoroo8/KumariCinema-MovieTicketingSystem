using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;

namespace KumariCinema.Admin
{
    public partial class Bookings : System.Web.UI.Page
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
                LoadBookings();
        }

        private void LoadBookings()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();

                    // Join all the tables to get a full booking picture
                    string query = @"
                        SELECT
                            B.BOOKINGID,
                            B.BOOKINGDATE,
                            U.USERFIRSTNAME,
                            U.USERLASTNAME,
                            U.USEREMAIL,
                            M.TITLE,
                            T.THEATERNAME,
                            H.HALLNO,
                            S.SHOWDATE,
                            S.SHOWTIME,
                            BS.BOOKINGSTATUS,
                            BS.PAYMENTSTATUS
                        FROM BOOKING B
                        JOIN BOOKING_USER_SHOW BUS ON B.BOOKINGID = BUS.BOOKINGID
                        JOIN USERS U               ON BUS.USERID  = U.USERID
                        JOIN SHOW S                ON BUS.SHOWID  = S.SHOWID
                        JOIN SHOW_MOVIE_HALL SMH   ON S.SHOWID    = SMH.SHOWID
                        JOIN MOVIE M               ON SMH.MOVIEID = M.MOVIEID
                        JOIN HALL H                ON SMH.HALLID  = H.HALLID
                        JOIN THEATER T             ON H.THEATERID = T.THEATERID
                        LEFT JOIN BOOKINGSTATUS BS ON B.BOOKINGSTATUSID = BS.BOOKINGSTATUSID
                        ORDER BY B.BOOKINGDATE DESC";

                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(query, conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    litTotal.Text = dt.Rows.Count.ToString();

                    if (dt.Rows.Count > 0)
                    {
                        rptBookings.DataSource = dt;
                        rptBookings.DataBind();
                        pnlEmpty.Visible = false;
                        rptBookings.Visible = true;
                    }
                    else
                    {
                        rptBookings.Visible = false;
                        pnlEmpty.Visible = true;
                    }
                }
                catch
                {
                    rptBookings.Visible = false;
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