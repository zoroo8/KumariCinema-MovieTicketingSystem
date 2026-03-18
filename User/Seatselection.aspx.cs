using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;
using System.Text;

namespace KumariCinema.User
{
    public partial class SeatSelection : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null) { Response.Redirect("../Login.aspx"); return; }

            string firstName = Session["UserFirstName"].ToString();
            litName.Text = firstName;
            litAvatar.Text = firstName.Substring(0, 1).ToUpper();

            string sidStr = Request.QueryString["sid"];
            if (string.IsNullOrEmpty(sidStr)) { Response.Redirect("Userdashboard.aspx"); return; }

            if (!IsPostBack) LoadShowDetails(Convert.ToInt32(sidStr));
        }

        // ── LOAD SHOW DETAILS into the booking form ───────────────────────────
        private void LoadShowDetails(int showId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        @"SELECT M.Title, M.Genre, M.Language,
                                 TH.TheaterName, TH.TheaterCity,
                                 H.HallNo, H.HallCapacity,
                                 S.ShowDate, S.ShowTime,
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

                        string price = r["TicketPrice"] != DBNull.Value ? r["TicketPrice"].ToString() : "0";
                        litPrice.Text = price;
                        litPriceCalc.Text = price;
                        // Inject base price into JS
                        litPriceJs.Text = "<script>window.__basePrice=" + price + ";</script>";

                        pnlBooking.Visible = true;
                        pnlNotFound.Visible = false;
                    }
                    else
                    {
                        pnlBooking.Visible = false;
                        pnlNotFound.Visible = true;
                    }
                    r.Close();
                }
                catch
                {
                    pnlBooking.Visible = false;
                    pnlNotFound.Visible = true;
                }
            }
        }

        // ── CONFIRM BOOKING ───────────────────────────────────────────────────
        protected void btnConfirm_Click(object sender, EventArgs e)
        {
            string seatInput = txtSeatNo.Text.Trim();
            if (string.IsNullOrEmpty(seatInput))
            { ShowError("Please enter at least one seat number."); return; }

            string[] rawSeats = seatInput.Split(',');
            var seatList = new System.Collections.Generic.List<string>();
            foreach (string s in rawSeats)
            {
                string clean = s.Trim();
                if (!string.IsNullOrEmpty(clean)) seatList.Add(clean);
            }
            if (seatList.Count == 0)
            { ShowError("Please enter valid seat numbers."); return; }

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

                        OracleCommand cmdTB = new OracleCommand(
                            @"INSERT INTO Ticket_Booking (TicketID, BookingID) VALUES (:p1, :p2)", conn);
                        cmdTB.Parameters.Add("p1", OracleType.Number).Value = ticketId;
                        cmdTB.Parameters.Add("p2", OracleType.Number).Value = bookingId;
                        cmdTB.ExecuteNonQuery();
                    }

                    // 5. Fetch full show details for the ticket receipt
                    OracleCommand cmdDetails = new OracleCommand(
                        @"SELECT M.Title, M.Genre, M.Language,
                                 TH.TheaterName, TH.TheaterCity,
                                 H.HallNo, H.HallCapacity,
                                 S.ShowDate, S.ShowTime,
                                 P.TicketPrice,
                                 U.UserFirstName, U.UserLastName
                          FROM Show S
                          JOIN Show_Movie_Hall SMH ON S.ShowID    = SMH.ShowID
                          JOIN Movie M             ON SMH.MovieID = M.MovieID
                          JOIN Hall H              ON SMH.HallID  = H.HallID
                          JOIN Theater TH          ON H.TheaterID = TH.TheaterID
                          LEFT JOIN Pricing P      ON S.PricingID = P.PricingID
                          JOIN Users U             ON U.UserID    = :p1
                          WHERE S.ShowID = :p2", conn);
                    cmdDetails.Parameters.Add("p1", OracleType.Number).Value = userId;
                    cmdDetails.Parameters.Add("p2", OracleType.Number).Value = showId;

                    OracleDataReader rd = cmdDetails.ExecuteReader();
                    if (rd.Read())
                    {
                        // Populate all ticket literals
                        litTktBookingId.Text = bookingId.ToString();
                        litTktMovie.Text = rd["Title"].ToString();

                        // Genre + Language line
                        string genre = rd["Genre"] != DBNull.Value ? rd["Genre"].ToString() : "";
                        string lang = rd["Language"] != DBNull.Value ? rd["Language"].ToString() : "";
                        var meta = new System.Collections.Generic.List<string>();
                        if (!string.IsNullOrEmpty(genre)) meta.Add(genre);
                        if (!string.IsNullOrEmpty(lang)) meta.Add(lang);
                        litTktGenreLang.Text = meta.Count > 0 ? string.Join(" · ", meta) : "—";

                        litTktTheater.Text = rd["TheaterName"].ToString();
                        litTktCity.Text = rd["TheaterCity"].ToString();
                        litTktHall.Text = rd["HallNo"].ToString();
                        litTktCapacity.Text = rd["HallCapacity"] != DBNull.Value
                            ? rd["HallCapacity"].ToString() : "—";
                        litTktDate.Text = rd["ShowDate"] != DBNull.Value
                            ? Convert.ToDateTime(rd["ShowDate"]).ToString("dd MMM yyyy") : "—";
                        litTktTime.Text = rd["ShowTime"].ToString();

                        // Seat chips HTML
                        var sbChips = new StringBuilder();
                        foreach (string seat in seatList)
                            sbChips.AppendFormat("<span class='s-chip'>{0}</span>", seat);
                        litTktSeatChips.Text = sbChips.ToString();
                        litTktSeatCount.Text = seatList.Count.ToString();

                        // Customer name
                        string fn = rd["UserFirstName"] != DBNull.Value ? rd["UserFirstName"].ToString() : "";
                        string ln = rd["UserLastName"] != DBNull.Value ? rd["UserLastName"].ToString() : "";
                        litTktCustomer.Text = (fn + " " + ln).Trim();

                        litTktBookedOn.Text = DateTime.Now.ToString("dd MMM yyyy, HH:mm");

                        // Total = price × seats
                        decimal unitPrice = rd["TicketPrice"] != DBNull.Value
                            ? Convert.ToDecimal(rd["TicketPrice"]) : 0;
                        litTktTotal.Text = (unitPrice * seatList.Count).ToString("0");
                    }
                    rd.Close();

                    // Hide form, show ticket
                    pnlBooking.Visible = false;
                    pnlTicket.Visible = true;
                }
                catch (Exception ex)
                {
                    ShowError("Error: " + ex.Message);
                }
            }
        }

        private void ShowError(string msg)
        {
            lblError.Text = msg;
            lblError.Visible = true;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        { Session.Clear(); Session.Abandon(); Response.Redirect("../Login.aspx"); }
    }
}
