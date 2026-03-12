using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;

namespace KumariCinema.User
{
    public partial class SeatSelection : System.Web.UI.Page
    {
        private int _showId;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null) { Response.Redirect("../Login.aspx"); return; }

            string firstName = Session["UserFirstName"].ToString();
            litName.Text = firstName;
            litAvatar.Text = firstName.Substring(0, 1).ToUpper();

            string sidStr = Request.QueryString["sid"];
            if (string.IsNullOrEmpty(sidStr)) { Response.Redirect("Userdashboard.aspx"); return; }
            _showId = Convert.ToInt32(sidStr);

            if (!IsPostBack) LoadShowDetails(_showId);
        }

        private void LoadShowDetails(int showId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        @"SELECT M.Title, TH.TheaterName, TH.TheaterCity,
                                 H.HallNo, S.ShowDate, S.ShowTime,
                                 P.TicketPrice
                          FROM Show S
                          JOIN Show_Movie_Hall SMH ON S.ShowID    = SMH.ShowID
                          JOIN Movie M             ON SMH.MovieID = M.MovieID
                          JOIN Hall H              ON SMH.HallID  = H.HallID
                          JOIN Theater TH          ON H.TheaterID = TH.TheaterID
                          LEFT JOIN Pricing P      ON S.PricingID = P.PricingID
                          WHERE S.ShowID = :p1", conn);
                    cmd.Parameters.Add("p1", OracleType.Number).Value = showId;

                    OracleDataReader r = cmd.ExecuteReader();
                    if (r.Read())
                    {
                        litMovie.Text = r["Title"].ToString();
                        litTheater.Text = r["TheaterName"] + ", " + r["TheaterCity"];
                        litHall.Text = r["HallNo"].ToString();
                        litDate.Text = r["ShowDate"] != DBNull.Value
                            ? Convert.ToDateTime(r["ShowDate"]).ToString("dd MMM yyyy") : "—";
                        litTime.Text = r["ShowTime"].ToString();
                        string priceVal = r["TicketPrice"] != DBNull.Value ? r["TicketPrice"].ToString() : "0";
                        litPrice.Text = priceVal;
                        litPriceCalc.Text = priceVal;
                        litPriceJs.Text = priceVal;

                        pnlBooking.Visible = true;
                        pnlNotFound.Visible = false;
                    }
                    else { pnlBooking.Visible = false; pnlNotFound.Visible = true; }
                    r.Close();
                }
                catch { pnlBooking.Visible = false; pnlNotFound.Visible = true; }
            }
        }

        protected void btnConfirm_Click(object sender, EventArgs e)
        {
            string seatInput = txtSeatNo.Text.Trim();
            if (string.IsNullOrEmpty(seatInput))
            { ShowMsg("Please enter at least one seat number.", false); return; }

            // Split comma-separated seats, clean up
            string[] seats = seatInput.Split(',');
            var seatList = new System.Collections.Generic.List<string>();
            foreach (string s in seats)
            {
                string clean = s.Trim();
                if (!string.IsNullOrEmpty(clean)) seatList.Add(clean);
            }
            if (seatList.Count == 0)
            { ShowMsg("Please enter valid seat numbers.", false); return; }

            string sidStr = Request.QueryString["sid"];
            if (string.IsNullOrEmpty(sidStr)) return;
            int showId = Convert.ToInt32(sidStr);
            int userId = Convert.ToInt32(Session["UserID"]);

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();

                    // 1. Insert BookingStatus
                    OracleCommand cmdBS = new OracleCommand(
                        @"INSERT INTO BookingStatus (BookingStatusID, BookingStatus, PaymentStatus)
                          VALUES (BookingStatus_SEQ.NEXTVAL, 'Confirmed', 'Unpaid')
                          RETURNING BookingStatusID INTO :newid", conn);
                    OracleParameter bsId = cmdBS.Parameters.Add("newid", OracleType.Number);
                    bsId.Direction = System.Data.ParameterDirection.Output;
                    cmdBS.ExecuteNonQuery();
                    int bookingStatusId = Convert.ToInt32(bsId.Value);

                    // 2. Insert Booking
                    OracleCommand cmdB = new OracleCommand(
                        @"INSERT INTO Booking (BookingID, BookingDate, BookingStatusID)
                          VALUES (Booking_SEQ.NEXTVAL, SYSDATE, :p1)
                          RETURNING BookingID INTO :newid", conn);
                    cmdB.Parameters.Add("p1", OracleType.Number).Value = bookingStatusId;
                    OracleParameter bId = cmdB.Parameters.Add("newid", OracleType.Number);
                    bId.Direction = System.Data.ParameterDirection.Output;
                    cmdB.ExecuteNonQuery();
                    int bookingId = Convert.ToInt32(bId.Value);

                    // 3. Insert Booking_User_Show
                    OracleCommand cmdBUS = new OracleCommand(
                        @"INSERT INTO Booking_User_Show (BookingID, UserID, ShowID)
                          VALUES (:p1, :p2, :p3)", conn);
                    cmdBUS.Parameters.Add("p1", OracleType.Number).Value = bookingId;
                    cmdBUS.Parameters.Add("p2", OracleType.Number).Value = userId;
                    cmdBUS.Parameters.Add("p3", OracleType.Number).Value = showId;
                    cmdBUS.ExecuteNonQuery();

                    // 4. Insert one Ticket per seat
                    foreach (string seat in seatList)
                    {
                        OracleCommand cmdT = new OracleCommand(
                            @"INSERT INTO Ticket (TicketID, SeatNo)
                              VALUES (Ticket_SEQ.NEXTVAL, :p1)
                              RETURNING TicketID INTO :newid", conn);
                        cmdT.Parameters.Add("p1", OracleType.VarChar).Value = seat;
                        OracleParameter tId = cmdT.Parameters.Add("newid", OracleType.Number);
                        tId.Direction = System.Data.ParameterDirection.Output;
                        cmdT.ExecuteNonQuery();
                        int ticketId = Convert.ToInt32(tId.Value);

                        // 5. Link each ticket to the booking
                        OracleCommand cmdTB = new OracleCommand(
                            @"INSERT INTO Ticket_Booking (TicketID, BookingID) VALUES (:p1, :p2)", conn);
                        cmdTB.Parameters.Add("p1", OracleType.Number).Value = ticketId;
                        cmdTB.Parameters.Add("p2", OracleType.Number).Value = bookingId;
                        cmdTB.ExecuteNonQuery();
                    }

                    txtSeatNo.Text = "";
                    string seatSummary = string.Join(", ", seatList);
                    ShowMsg("✅ Booking confirmed! Booking #" + bookingId + " — " + seatList.Count + " ticket(s) for seats: " + seatSummary + ". <a href='MyBookings.aspx' style='color:var(--gold);'>View My Bookings →</a>", true);
                    pnlBooking.Visible = false;
                }
                catch (Exception ex)
                {
                    ShowMsg("Error: " + ex.Message, false);
                }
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
