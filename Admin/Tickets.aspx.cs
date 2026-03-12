using System;
using System.Configuration;
using System.Data;
using System.Data.OracleClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace KumariCinema.Admin
{
    public partial class Tickets : System.Web.UI.Page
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
            {
                LoadBookingDropdown(ddlBooking);
                LoadTickets();
            }
        }

        // ── Load bookings into any dropdown ───────────────────
        private void LoadBookingDropdown(DropDownList ddl)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    // Show "Booking #3 - Pratibha Gurung" for clarity
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(
                        @"SELECT B.BOOKINGID,
                                 '#' || B.BOOKINGID || ' - ' || U.USERFIRSTNAME || ' ' || U.USERLASTNAME AS LABEL
                          FROM BOOKING B
                          JOIN BOOKING_USER_SHOW BUS ON B.BOOKINGID = BUS.BOOKINGID
                          JOIN USERS U ON BUS.USERID = U.USERID
                          ORDER BY B.BOOKINGID DESC", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    ddl.Items.Clear();
                    ddl.Items.Add(new ListItem("-- Select Booking (optional) --", ""));
                    foreach (DataRow row in dt.Rows)
                        ddl.Items.Add(new ListItem(row["LABEL"].ToString(), row["BOOKINGID"].ToString()));
                }
                catch { }
            }
        }

        private void LoadTickets()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    // Left join to TICKET_BOOKING and then to BOOKING/USER/MOVIE
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(
                        @"SELECT T.TICKETID, T.SEATNO,
                                 TB.BOOKINGID,
                                 U.USERFIRSTNAME, U.USERLASTNAME,
                                 M.TITLE
                          FROM TICKET T
                          LEFT JOIN TICKET_BOOKING TB ON T.TICKETID = TB.TICKETID
                          LEFT JOIN BOOKING_USER_SHOW BUS ON TB.BOOKINGID = BUS.BOOKINGID
                          LEFT JOIN USERS U ON BUS.USERID = U.USERID
                          LEFT JOIN SHOW_MOVIE_HALL SMH ON BUS.SHOWID = SMH.SHOWID
                          LEFT JOIN MOVIE M ON SMH.MOVIEID = M.MOVIEID
                          ORDER BY T.TICKETID DESC", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    litTotal.Text = dt.Rows.Count.ToString();

                    if (dt.Rows.Count > 0)
                    {
                        gvTickets.DataSource = dt;
                        gvTickets.DataBind();
                        pnlEmpty.Visible = false;
                        gvTickets.Visible = true;
                    }
                    else
                    {
                        gvTickets.Visible = false;
                        pnlEmpty.Visible = true;
                    }
                }
                catch
                {
                    gvTickets.Visible = false;
                    pnlEmpty.Visible = true;
                }
            }
        }

        // ── ADD ────────────────────────────────────────────────
        protected void btnAdd_Click(object sender, EventArgs e)
        {
            string seatNo = txtSeatNo.Text.Trim();
            if (string.IsNullOrEmpty(seatNo)) { ShowMessage("Seat number is required.", false); return; }

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();

                    // 1. Insert into TICKET, get new TICKETID
                    OracleCommand cmdTicket = new OracleCommand(
                        "INSERT INTO TICKET (SEATNO) VALUES (:seatno) RETURNING TICKETID INTO :newid", conn);
                    cmdTicket.Parameters.Add("seatno", OracleType.VarChar).Value = seatNo;
                    OracleParameter newIdParam = cmdTicket.Parameters.Add("newid", OracleType.Number);
                    newIdParam.Direction = System.Data.ParameterDirection.Output;
                    cmdTicket.ExecuteNonQuery();

                    int newTicketId = Convert.ToInt32(newIdParam.Value);

                    // 2. If a booking was selected, link via TICKET_BOOKING
                    if (!string.IsNullOrEmpty(ddlBooking.SelectedValue))
                    {
                        int bookingId = Convert.ToInt32(ddlBooking.SelectedValue);
                        OracleCommand cmdLink = new OracleCommand(
                            "INSERT INTO TICKET_BOOKING (TICKETID, BOOKINGID) VALUES (:tid, :bid)", conn);
                        cmdLink.Parameters.Add("tid", OracleType.Number).Value = newTicketId;
                        cmdLink.Parameters.Add("bid", OracleType.Number).Value = bookingId;
                        cmdLink.ExecuteNonQuery();
                    }

                    txtSeatNo.Text = "";
                    ddlBooking.SelectedIndex = 0;
                    ShowMessage("Ticket added successfully!", true);
                    LoadTickets();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── EDIT ───────────────────────────────────────────────
        protected void gvTickets_RowEditing(object sender, GridViewEditEventArgs e)
        {
            gvTickets.EditIndex = e.NewEditIndex;
            LoadTickets();
        }

        protected void gvTickets_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        {
            gvTickets.EditIndex = -1;
            LoadTickets();
        }

        // ── UPDATE ─────────────────────────────────────────────
        protected void gvTickets_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            int ticketId = Convert.ToInt32(gvTickets.DataKeys[e.RowIndex].Value);
            var row = gvTickets.Rows[e.RowIndex];

            string seatNo = ((TextBox)row.FindControl("txtEditSeatNo")).Text.Trim();
            DropDownList ddl = (DropDownList)row.FindControl("ddlEditBooking");

            if (string.IsNullOrEmpty(seatNo)) { ShowMessage("Seat number is required.", false); return; }

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();

                    // Update seat number
                    OracleCommand cmd = new OracleCommand(
                        "UPDATE TICKET SET SEATNO=:seatno WHERE TICKETID=:id", conn);
                    cmd.Parameters.Add("seatno", OracleType.VarChar).Value = seatNo;
                    cmd.Parameters.Add("id", OracleType.Number).Value = ticketId;
                    cmd.ExecuteNonQuery();

                    // Update booking link — remove old, add new if selected
                    new OracleCommand("DELETE FROM TICKET_BOOKING WHERE TICKETID=:id", conn)
                    { Parameters = { new OracleParameter("id", ticketId) } }.ExecuteNonQuery();

                    if (ddl != null && !string.IsNullOrEmpty(ddl.SelectedValue))
                    {
                        int bookingId = Convert.ToInt32(ddl.SelectedValue);
                        OracleCommand cmdLink = new OracleCommand(
                            "INSERT INTO TICKET_BOOKING (TICKETID, BOOKINGID) VALUES (:tid, :bid)", conn);
                        cmdLink.Parameters.Add("tid", OracleType.Number).Value = ticketId;
                        cmdLink.Parameters.Add("bid", OracleType.Number).Value = bookingId;
                        cmdLink.ExecuteNonQuery();
                    }

                    gvTickets.EditIndex = -1;
                    ShowMessage("Ticket updated!", true);
                    LoadTickets();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── DELETE ─────────────────────────────────────────────
        protected void gvTickets_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int ticketId = Convert.ToInt32(gvTickets.DataKeys[e.RowIndex].Value);
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    // Remove link first, then ticket
                    new OracleCommand("DELETE FROM TICKET_BOOKING WHERE TICKETID=:id", conn)
                    { Parameters = { new OracleParameter("id", ticketId) } }.ExecuteNonQuery();
                    new OracleCommand("DELETE FROM TICKET WHERE TICKETID=:id", conn)
                    { Parameters = { new OracleParameter("id", ticketId) } }.ExecuteNonQuery();

                    ShowMessage("Ticket deleted.", true);
                    LoadTickets();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── Row bound: populate edit booking dropdown ──────────
        protected void gvTickets_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow
                && (e.Row.RowState & DataControlRowState.Edit) != 0)
            {
                e.Row.CssClass = "editing-row";

                DropDownList ddl = (DropDownList)e.Row.FindControl("ddlEditBooking");
                if (ddl != null)
                {
                    LoadBookingDropdown(ddl);
                    // Pre-select current booking if linked
                    string currentBookingId = DataBinder.Eval(e.Row.DataItem, "BOOKINGID") != DBNull.Value
                        ? DataBinder.Eval(e.Row.DataItem, "BOOKINGID").ToString()
                        : "";
                    if (!string.IsNullOrEmpty(currentBookingId) && ddl.Items.FindByValue(currentBookingId) != null)
                        ddl.SelectedValue = currentBookingId;
                }
            }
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