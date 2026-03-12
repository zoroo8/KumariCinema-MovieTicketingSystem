using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;
using System.Web.UI;

namespace KumariCinema.Admin
{
    public partial class ComplexUserTicket : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null || Session["IsAdmin"].ToString() != "1")
            { Response.Redirect("../Login.aspx"); return; }

            string firstName = Session["UserFirstName"].ToString();
            litName.Text = firstName;
            litAvatar.Text = firstName.Substring(0, 1).ToUpper();

            if (!IsPostBack) LoadUsersDropdown();
        }

        private void LoadUsersDropdown()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(
                        @"SELECT UserID,
                                 UserFirstName || ' ' || UserLastName || ' (' || UserEmail || ')' AS LABEL
                          FROM Users
                          WHERE IsAdmin = 0
                          ORDER BY UserFirstName", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    ddlUsers.Items.Clear();
                    ddlUsers.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select a customer --", ""));
                    foreach (DataRow row in dt.Rows)
                        ddlUsers.Items.Add(new System.Web.UI.WebControls.ListItem(
                            row["LABEL"].ToString(), row["USERID"].ToString()));
                }
                catch { }
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(ddlUsers.SelectedValue))
            {
                lblError.Text = "Please select a customer.";
                lblError.Visible = true;
                pnlResults.Visible = false;
                pnlPrompt.Visible = true;
                return;
            }
            lblError.Visible = false;

            int userId = Convert.ToInt32(ddlUsers.SelectedValue);
            LoadUserInfo(userId);
            LoadUserTickets(userId);

            pnlPrompt.Visible = false;
            pnlResults.Visible = true;
        }

        private void LoadUserInfo(int userId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        @"SELECT UserFirstName, UserLastName, UserEmail, UserPhoneNo, Address
                          FROM Users WHERE UserID = :p1", conn);
                    cmd.Parameters.Add("p1", OracleType.Number).Value = userId;
                    OracleDataReader r = cmd.ExecuteReader();
                    if (r.Read())
                    {
                        string first = r["USERFIRSTNAME"].ToString();
                        string last = r["USERLASTNAME"].ToString();
                        litUserInitial.Text = first.Length > 0 ? first.Substring(0, 1).ToUpper() : "?";
                        litUserFullName.Text = first + " " + last;
                        litUserEmail.Text = r["USEREMAIL"].ToString();
                        litUserPhone.Text = r["USERPHONENO"] != DBNull.Value ? r["USERPHONENO"].ToString() : "—";
                        litUserAddress.Text = r["ADDRESS"] != DBNull.Value ? r["ADDRESS"].ToString() : "—";
                    }
                    r.Close();
                }
                catch { }
            }
        }

        private void LoadUserTickets(int userId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();

                    DateTime today = DateTime.Today;
                    DateTime dt6m = today.AddMonths(-6);

                    litDateRange.Text = dt6m.ToString("dd MMM yyyy") + " → " + today.ToString("dd MMM yyyy");

                    // Use :p1 and :p2 — simple short names, no confusion for Oracle client
                    OracleCommand cmd = new OracleCommand(
                        @"SELECT T.TicketID, T.SeatNo,
                                 M.Title, M.Genre, M.Language,
                                 TH.TheaterName, TH.TheaterCity,
                                 H.HallNo,
                                 S.ShowDate, S.ShowTime,
                                 B.BookingDate,
                                 BS.BookingStatus, BS.PaymentStatus
                          FROM Ticket T
                          JOIN Ticket_Booking TB     ON T.TicketID        = TB.TicketID
                          JOIN Booking B             ON TB.BookingID      = B.BookingID
                          JOIN Booking_User_Show BUS ON B.BookingID       = BUS.BookingID
                          JOIN Show S                ON BUS.ShowID        = S.ShowID
                          JOIN Show_Movie_Hall SMH   ON S.ShowID          = SMH.ShowID
                          JOIN Movie M               ON SMH.MovieID       = M.MovieID
                          JOIN Hall H                ON SMH.HallID        = H.HallID
                          JOIN Theater TH            ON H.TheaterID       = TH.TheaterID
                          JOIN BookingStatus BS       ON B.BookingStatusID = BS.BookingStatusID
                          WHERE BUS.UserID    = :p1
                            AND B.BookingDate >= :p2
                          ORDER BY B.BookingDate DESC", conn);

                    cmd.Parameters.Add("p1", OracleType.Number).Value = userId;
                    cmd.Parameters.Add("p2", OracleType.DateTime).Value = dt6m;

                    OracleDataAdapter da = new OracleDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    litTotal.Text = dt.Rows.Count.ToString();
                    litTicketCount.Text = dt.Rows.Count.ToString();

                    LoadTotalSpent(userId, dt6m, conn);

                    if (dt.Rows.Count > 0)
                    {
                        rptTickets.DataSource = dt;
                        rptTickets.DataBind();
                        pnlEmpty.Visible = false;
                        pnlTickets.Visible = true;
                    }
                    else
                    {
                        pnlTickets.Visible = false;
                        pnlEmpty.Visible = true;
                    }
                }
                catch (Exception ex)
                {
                    lblError.Text = "Error loading tickets: " + ex.Message;
                    lblError.Visible = true;
                }
            }
        }

        private void LoadTotalSpent(int userId, DateTime dt6m, OracleConnection conn)
        {
            try
            {
                OracleCommand cmd = new OracleCommand(
                    @"SELECT NVL(SUM(P.TicketPrice), 0)
                      FROM Booking B
                      JOIN Booking_User_Show BUS ON B.BookingID       = BUS.BookingID
                      JOIN Show S                ON BUS.ShowID        = S.ShowID
                      JOIN Pricing P             ON S.PricingID       = P.PricingID
                      JOIN BookingStatus BS       ON B.BookingStatusID = BS.BookingStatusID
                      WHERE BUS.UserID         = :p1
                        AND B.BookingDate     >= :p2
                        AND UPPER(BS.PaymentStatus) = 'PAID'", conn);

                cmd.Parameters.Add("p1", OracleType.Number).Value = userId;
                cmd.Parameters.Add("p2", OracleType.DateTime).Value = dt6m;
                object result = cmd.ExecuteScalar();
                litTotalSpent.Text = (result != null && result != DBNull.Value)
                    ? Convert.ToDecimal(result).ToString("N0") : "0";
            }
            catch { litTotalSpent.Text = "—"; }
        }

        protected string GetBookingStatusBadge(object statusObj)
        {
            string status = (statusObj == null || statusObj == DBNull.Value) ? "" : statusObj.ToString();
            if (string.IsNullOrEmpty(status)) return "<span style='color:var(--muted)'>—</span>";
            string css = status.ToUpper().Contains("CANCEL") ? "status-cancelled" :
                         status.ToUpper().Contains("CONFIRM") ? "status-confirmed" : "status-pending";
            return "<span class='" + css + "'>" + status + "</span>";
        }

        protected string GetPaymentStatusBadge(object statusObj)
        {
            string status = (statusObj == null || statusObj == DBNull.Value) ? "" : statusObj.ToString();
            if (string.IsNullOrEmpty(status)) return "<span style='color:var(--muted)'>—</span>";
            string css = status.ToUpper() == "PAID" ? "status-paid" :
                         status.ToUpper().Contains("CANCEL") ? "status-cancelled" : "status-pending";
            return "<span class='" + css + "'>" + status + "</span>";
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear(); Session.Abandon();
            Response.Redirect("../Login.aspx");
        }
    }
}
