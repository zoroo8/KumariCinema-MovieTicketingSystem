using System;
using System.Configuration;
using System.Data;
using System.Data.OracleClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace KumariCinema.Admin
{
    public partial class Bookings : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null || Session["IsAdmin"].ToString() != "1")
            { Response.Redirect("../Login.aspx"); return; }

            string firstName = Session["UserFirstName"].ToString();
            litName.Text = firstName;
            litAvatar.Text = firstName.Substring(0, 1).ToUpper();

            if (!IsPostBack)
            {
                LoadMovieDropdown();
                LoadBookings();
            }
        }

        // ── MOVIE DROPDOWN for IRL form ───────────────────────────────────────
        private void LoadMovieDropdown()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    // Only movies that have at least one scheduled show
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(
                        @"SELECT DISTINCT M.MOVIEID, M.TITLE
                          FROM MOVIE M
                          JOIN SHOW_MOVIE_HALL SMH ON M.MOVIEID = SMH.MOVIEID
                          JOIN SHOW S              ON SMH.SHOWID = S.SHOWID
                          ORDER BY M.TITLE", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    ddlMovie.Items.Clear();
                    ddlMovie.Items.Add(new ListItem("-- Select Movie --", ""));
                    foreach (DataRow row in dt.Rows)
                        ddlMovie.Items.Add(new ListItem(row["TITLE"].ToString(), row["MOVIEID"].ToString()));
                }
                catch { }
            }
        }

        // ── SHOW DROPDOWN — filtered by selected movie ────────────────────────
        protected void ddlMovie_SelectedIndexChanged(object sender, EventArgs e)
        {
            litKeepFormOpen.Text = "true";
            ddlShow.Items.Clear();
            if (string.IsNullOrEmpty(ddlMovie.SelectedValue))
            {
                ddlShow.Items.Add(new ListItem("-- Select Movie first --", ""));
                return;
            }
            int movieId = Convert.ToInt32(ddlMovie.SelectedValue);
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        @"SELECT S.SHOWID,
                                 TO_CHAR(S.SHOWDATE,'DD Mon YYYY') || ' ' || S.SHOWTIME
                                 || ' — ' || T.THEATERNAME || ' Hall ' || H.HALLNO
                                 || ' (Rs.' || P.TICKETPRICE || ')' AS LABEL
                          FROM SHOW S
                          JOIN SHOW_MOVIE_HALL SMH ON S.SHOWID    = SMH.SHOWID
                          JOIN HALL H              ON SMH.HALLID  = H.HALLID
                          JOIN THEATER T           ON H.THEATERID = T.THEATERID
                          JOIN PRICING P           ON S.PRICINGID = P.PRICINGID
                          WHERE SMH.MOVIEID = :p1
                          AND   S.SHOWDATE >= TRUNC(SYSDATE)
                          ORDER BY S.SHOWDATE, S.SHOWTIME", conn);
                    cmd.Parameters.Add("p1", OracleType.Number).Value = movieId;
                    OracleDataAdapter da = new OracleDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    ddlShow.Items.Add(new ListItem("-- Select Show --", ""));
                    if (dt.Rows.Count == 0)
                        ddlShow.Items.Add(new ListItem("No upcoming shows for this movie", ""));
                    else
                        foreach (DataRow row in dt.Rows)
                            ddlShow.Items.Add(new ListItem(row["LABEL"].ToString(), row["SHOWID"].ToString()));
                }
                catch { ddlShow.Items.Add(new ListItem("Error loading shows", "")); }
            }
        }

        // ── CREATE IRL BOOKING ────────────────────────────────────────────────
        protected void btnCreateIRL_Click(object sender, EventArgs e)
        {
            litKeepFormOpen.Text = "true";

            // ── Validate inputs ──
            string firstName = txtFirstName.Text.Trim();
            if (string.IsNullOrEmpty(firstName))
            { ShowMessage("First name is required.", false); return; }

            if (string.IsNullOrEmpty(ddlShow.SelectedValue))
            { ShowMessage("Please select a movie and show.", false); return; }

            string seatInput = txtSeats.Text.Trim();
            if (string.IsNullOrEmpty(seatInput))
            { ShowMessage("Please enter at least one seat number.", false); return; }

            // Parse seats
            string[] rawSeats = seatInput.Split(',');
            var seats = new System.Collections.Generic.List<string>();
            foreach (string s in rawSeats)
            {
                string clean = s.Trim();
                if (!string.IsNullOrEmpty(clean)) seats.Add(clean);
            }
            if (seats.Count == 0)
            { ShowMessage("Please enter valid seat numbers.", false); return; }

            string lastName = txtLastName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string phone = txtPhone.Text.Trim();
            int showId = Convert.ToInt32(ddlShow.SelectedValue);

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();

                    // ── 1. Create guest user ──────────────────────────────────
                    // Username: guest_<firstname>_<timestamp> to keep it unique
                    string guestUsername = "guest_" + firstName.ToLower().Replace(" ", "") +
                                          "_" + DateTime.Now.ToString("yyMMddHHmmss");

                    OracleCommand cmdUser = new OracleCommand(
                        @"INSERT INTO USERS (USERID, USERNAME, USERFIRSTNAME, USERLASTNAME,
                                             USEREMAIL, USERPASSWORD, USERPHONENO, ISADMIN)
                          VALUES ((SELECT NVL(MAX(USERID),0)+1 FROM USERS), :p1, :p2, :p3, :p4, 'irl_guest', :p5, 0)
                          RETURNING USERID INTO :newid", conn);
                    cmdUser.Parameters.Add("p1", OracleType.VarChar).Value = guestUsername;
                    cmdUser.Parameters.Add("p2", OracleType.VarChar).Value = firstName;
                    cmdUser.Parameters.Add("p3", OracleType.VarChar).Value =
                        !string.IsNullOrEmpty(lastName) ? (object)lastName : DBNull.Value;
                    cmdUser.Parameters.Add("p4", OracleType.VarChar).Value =
                        !string.IsNullOrEmpty(email) ? (object)email : DBNull.Value;
                    cmdUser.Parameters.Add("p5", OracleType.VarChar).Value =
                        !string.IsNullOrEmpty(phone) ? (object)phone : DBNull.Value;
                    OracleParameter userIdParam = cmdUser.Parameters.Add("newid", OracleType.Number);
                    userIdParam.Direction = System.Data.ParameterDirection.Output;
                    cmdUser.ExecuteNonQuery();
                    int newUserId = Convert.ToInt32(userIdParam.Value);

                    // ── 2. Insert BookingStatus (Confirmed + Paid — IRL cash) ─
                    OracleCommand cmdBS = new OracleCommand(
                        @"INSERT INTO BOOKINGSTATUS (BOOKINGSTATUSID, BOOKINGSTATUS, PAYMENTSTATUS)
                          VALUES (BOOKINGSTATUS_SEQ.NEXTVAL, 'Confirmed', 'Paid')
                          RETURNING BOOKINGSTATUSID INTO :newid", conn);
                    OracleParameter bsIdParam = cmdBS.Parameters.Add("newid", OracleType.Number);
                    bsIdParam.Direction = System.Data.ParameterDirection.Output;
                    cmdBS.ExecuteNonQuery();
                    int newBsId = Convert.ToInt32(bsIdParam.Value);

                    // ── 3. Insert Booking ─────────────────────────────────────
                    OracleCommand cmdB = new OracleCommand(
                        @"INSERT INTO BOOKING (BOOKINGID, BOOKINGDATE, BOOKINGSTATUSID)
                          VALUES (BOOKING_SEQ.NEXTVAL, SYSDATE, :p1)
                          RETURNING BOOKINGID INTO :newid", conn);
                    cmdB.Parameters.Add("p1", OracleType.Number).Value = newBsId;
                    OracleParameter bIdParam = cmdB.Parameters.Add("newid", OracleType.Number);
                    bIdParam.Direction = System.Data.ParameterDirection.Output;
                    cmdB.ExecuteNonQuery();
                    int newBookingId = Convert.ToInt32(bIdParam.Value);

                    // ── 4. Insert Booking_User_Show ───────────────────────────
                    OracleCommand cmdBUS = new OracleCommand(
                        @"INSERT INTO BOOKING_USER_SHOW (BOOKINGID, USERID, SHOWID)
                          VALUES (:p1, :p2, :p3)", conn);
                    cmdBUS.Parameters.Add("p1", OracleType.Number).Value = newBookingId;
                    cmdBUS.Parameters.Add("p2", OracleType.Number).Value = newUserId;
                    cmdBUS.Parameters.Add("p3", OracleType.Number).Value = showId;
                    cmdBUS.ExecuteNonQuery();

                    // ── 5. Insert one Ticket per seat ─────────────────────────
                    foreach (string seat in seats)
                    {
                        OracleCommand cmdT = new OracleCommand(
                            @"INSERT INTO TICKET (TICKETID, SEATNO)
                              VALUES (TICKET_SEQ.NEXTVAL, :p1)
                              RETURNING TICKETID INTO :newid", conn);
                        cmdT.Parameters.Add("p1", OracleType.VarChar).Value = seat;
                        OracleParameter tIdParam = cmdT.Parameters.Add("newid", OracleType.Number);
                        tIdParam.Direction = System.Data.ParameterDirection.Output;
                        cmdT.ExecuteNonQuery();
                        int newTicketId = Convert.ToInt32(tIdParam.Value);

                        OracleCommand cmdTB = new OracleCommand(
                            @"INSERT INTO TICKET_BOOKING (TICKETID, BOOKINGID) VALUES (:p1, :p2)", conn);
                        cmdTB.Parameters.Add("p1", OracleType.Number).Value = newTicketId;
                        cmdTB.Parameters.Add("p2", OracleType.Number).Value = newBookingId;
                        cmdTB.ExecuteNonQuery();
                    }

                    // ── Clear form ────────────────────────────────────────────
                    txtFirstName.Text = "";
                    txtLastName.Text = "";
                    txtEmail.Text = "";
                    txtPhone.Text = "";
                    txtSeats.Text = "";
                    ddlMovie.SelectedIndex = 0;
                    ddlShow.Items.Clear();
                    ddlShow.Items.Add(new ListItem("-- Select Movie first --", ""));
                    litKeepFormOpen.Text = "false";

                    string seatList = string.Join(", ", seats);
                    ShowMessage(string.Format(
                        "✅ IRL Booking #{0} created for <strong>{1} {2}</strong> — {3} ticket(s), seats: {4}. Status: Confirmed · Paid.",
                        newBookingId, firstName, lastName, seats.Count, seatList), true);

                    LoadBookings();
                }
                catch (Exception ex)
                {
                    ShowMessage("Error: " + ex.Message, false);
                }
            }
        }

        // ── LOAD ALL BOOKINGS ─────────────────────────────────────────────────
        private void LoadBookings()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    string query = @"
                        SELECT B.BOOKINGID, B.BOOKINGDATE,
                               U.USERNAME, U.USERFIRSTNAME, U.USERLASTNAME, U.USEREMAIL,
                               M.TITLE,
                               TH.THEATERNAME, H.HALLNO,
                               S.SHOWDATE, S.SHOWTIME,
                               BS.BOOKINGSTATUSID,
                               BS.BOOKINGSTATUS, BS.PAYMENTSTATUS
                        FROM BOOKING B
                        JOIN BOOKING_USER_SHOW BUS ON B.BOOKINGID       = BUS.BOOKINGID
                        JOIN USERS U               ON BUS.USERID        = U.USERID
                        JOIN SHOW S                ON BUS.SHOWID        = S.SHOWID
                        JOIN SHOW_MOVIE_HALL SMH   ON S.SHOWID          = SMH.SHOWID
                        JOIN MOVIE M               ON SMH.MOVIEID       = M.MOVIEID
                        JOIN HALL H                ON SMH.HALLID        = H.HALLID
                        JOIN THEATER TH            ON H.THEATERID       = TH.THEATERID
                        LEFT JOIN BOOKINGSTATUS BS ON B.BOOKINGSTATUSID = BS.BOOKINGSTATUSID
                        ORDER BY B.BOOKINGDATE DESC";

                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(query, conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    litTotal.Text = dt.Rows.Count.ToString();

                    if (dt.Rows.Count > 0)
                    {
                        gvBookings.DataSource = dt;
                        gvBookings.DataBind();
                        pnlEmpty.Visible = false;
                        gvBookings.Visible = true;
                    }
                    else
                    {
                        gvBookings.Visible = false;
                        pnlEmpty.Visible = true;
                    }
                }
                catch
                {
                    gvBookings.Visible = false;
                    pnlEmpty.Visible = true;
                }
            }
        }

        // ── EDIT / CANCEL / UPDATE ────────────────────────────────────────────
        protected void gvBookings_RowEditing(object sender, GridViewEditEventArgs e)
        {
            gvBookings.EditIndex = e.NewEditIndex;
            LoadBookings();
        }

        protected void gvBookings_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        {
            gvBookings.EditIndex = -1;
            LoadBookings();
        }

        protected void gvBookings_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            int bookingId = Convert.ToInt32(gvBookings.DataKeys[e.RowIndex].Value);
            var row = gvBookings.Rows[e.RowIndex];

            string newBookingStatus = ((DropDownList)row.FindControl("ddlBookingStatus")).SelectedValue;
            string newPaymentStatus = ((DropDownList)row.FindControl("ddlPaymentStatus")).SelectedValue;

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand getIdCmd = new OracleCommand(
                        "SELECT BOOKINGSTATUSID FROM BOOKING WHERE BOOKINGID = :p1", conn);
                    getIdCmd.Parameters.Add("p1", OracleType.Number).Value = bookingId;
                    object statusIdObj = getIdCmd.ExecuteScalar();

                    if (statusIdObj != null && statusIdObj != DBNull.Value)
                    {
                        int statusId = Convert.ToInt32(statusIdObj);
                        OracleCommand updateCmd = new OracleCommand(
                            @"UPDATE BOOKINGSTATUS
                              SET BOOKINGSTATUS   = :p1,
                                  PAYMENTSTATUS   = :p2,
                                  CANCELLATIONDATE = CASE WHEN :p3 = 'Cancelled' THEN SYSDATE ELSE CANCELLATIONDATE END
                              WHERE BOOKINGSTATUSID = :p4", conn);
                        updateCmd.Parameters.Add("p1", OracleType.VarChar).Value = newBookingStatus;
                        updateCmd.Parameters.Add("p2", OracleType.VarChar).Value = newPaymentStatus;
                        updateCmd.Parameters.Add("p3", OracleType.VarChar).Value = newBookingStatus;
                        updateCmd.Parameters.Add("p4", OracleType.Number).Value = statusId;
                        updateCmd.ExecuteNonQuery();
                    }
                    else
                    {
                        OracleCommand insertCmd = new OracleCommand(
                            @"INSERT INTO BOOKINGSTATUS (BOOKINGSTATUSID, BOOKINGSTATUS, PAYMENTSTATUS)
                              VALUES (BOOKINGSTATUS_SEQ.NEXTVAL, :p1, :p2)", conn);
                        insertCmd.Parameters.Add("p1", OracleType.VarChar).Value = newBookingStatus;
                        insertCmd.Parameters.Add("p2", OracleType.VarChar).Value = newPaymentStatus;
                        insertCmd.ExecuteNonQuery();

                        OracleCommand linkCmd = new OracleCommand(
                            "UPDATE BOOKING SET BOOKINGSTATUSID = BOOKINGSTATUS_SEQ.CURRVAL WHERE BOOKINGID = :p1", conn);
                        linkCmd.Parameters.Add("p1", OracleType.Number).Value = bookingId;
                        linkCmd.ExecuteNonQuery();
                    }

                    ShowMessage("Booking #" + bookingId + " updated.", true);
                    gvBookings.EditIndex = -1;
                    LoadBookings();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        protected void gvBookings_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow
                && (e.Row.RowState & DataControlRowState.Edit) != 0)
            {
                e.Row.CssClass = "editing-row";
                string cb = DataBinder.Eval(e.Row.DataItem, "BOOKINGSTATUS") != DBNull.Value
                    ? DataBinder.Eval(e.Row.DataItem, "BOOKINGSTATUS").ToString() : "";
                string cp = DataBinder.Eval(e.Row.DataItem, "PAYMENTSTATUS") != DBNull.Value
                    ? DataBinder.Eval(e.Row.DataItem, "PAYMENTSTATUS").ToString() : "";

                DropDownList ddlB = (DropDownList)e.Row.FindControl("ddlBookingStatus");
                DropDownList ddlP = (DropDownList)e.Row.FindControl("ddlPaymentStatus");
                if (ddlB != null && ddlB.Items.FindByValue(cb) != null) ddlB.SelectedValue = cb;
                if (ddlP != null && ddlP.Items.FindByValue(cp) != null) ddlP.SelectedValue = cp;
            }
        }

        // ── BADGE HELPERS ─────────────────────────────────────────────────────
        protected string GetBookingBadge(object val)
        {
            string s = (val == null || val == DBNull.Value) ? "—" : val.ToString();
            string css = s.ToLower().Contains("cancel") ? "badge-cancelled" :
                         s.ToLower().Contains("confirm") ? "badge-confirmed" : "badge-pending";
            return "<span class='badge " + css + "'>" + s + "</span>";
        }

        protected string GetPaymentBadge(object val)
        {
            string s = (val == null || val == DBNull.Value) ? "—" : val.ToString();
            string css = s.ToLower() == "paid" ? "badge-paid" :
                         s.ToLower() == "refunded" ? "badge-refunded" : "badge-unpaid";
            return "<span class='badge " + css + "'>" + s + "</span>";
        }

        private void ShowMessage(string msg, bool success)
        {
            lblMessage.Text = msg;
            lblMessage.CssClass = success ? "msg-success" : "msg-error";
            lblMessage.Visible = true;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear(); Session.Abandon();
            Response.Redirect("../Login.aspx");
        }
    }
}
    