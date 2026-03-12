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

            if (!IsPostBack) LoadBookings();
        }

        private void LoadBookings()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    string query = @"
                        SELECT B.BookingID, B.BookingDate,
                               U.UserFirstName, U.UserLastName, U.UserEmail,
                               M.Title,
                               TH.TheaterName, H.HallNo,
                               S.ShowDate, S.ShowTime,
                               BS.BookingStatusID,
                               BS.BookingStatus, BS.PaymentStatus
                        FROM Booking B
                        JOIN Booking_User_Show BUS ON B.BookingID       = BUS.BookingID
                        JOIN Users U               ON BUS.UserID        = U.UserID
                        JOIN Show S                ON BUS.ShowID        = S.ShowID
                        JOIN Show_Movie_Hall SMH   ON S.ShowID          = SMH.ShowID
                        JOIN Movie M               ON SMH.MovieID       = M.MovieID
                        JOIN Hall H                ON SMH.HallID        = H.HallID
                        JOIN Theater TH            ON H.TheaterID       = TH.TheaterID
                        LEFT JOIN BookingStatus BS ON B.BookingStatusID = BS.BookingStatusID
                        ORDER BY B.BookingDate DESC";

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

        // ── EDIT ──────────────────────────────────────────────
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

        // ── UPDATE — only updates BookingStatus and PaymentStatus ──
        protected void gvBookings_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            // Get the BookingStatusID from the data key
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

                    // Get the BookingStatusID for this booking
                    OracleCommand getIdCmd = new OracleCommand(
                        "SELECT BookingStatusID FROM Booking WHERE BookingID = :p1", conn);
                    getIdCmd.Parameters.Add("p1", OracleType.Number).Value = bookingId;
                    object statusIdObj = getIdCmd.ExecuteScalar();

                    if (statusIdObj != null && statusIdObj != DBNull.Value)
                    {
                        int statusId = Convert.ToInt32(statusIdObj);

                        // Update the BookingStatus row
                        OracleCommand updateCmd = new OracleCommand(
                            @"UPDATE BookingStatus
                              SET BookingStatus  = :p1,
                                  PaymentStatus  = :p2,
                                  CancellationDate = CASE WHEN :p3 = 'Cancelled' THEN SYSDATE ELSE CancellationDate END
                              WHERE BookingStatusID = :p4", conn);
                        updateCmd.Parameters.Add("p1", OracleType.VarChar).Value = newBookingStatus;
                        updateCmd.Parameters.Add("p2", OracleType.VarChar).Value = newPaymentStatus;
                        updateCmd.Parameters.Add("p3", OracleType.VarChar).Value = newBookingStatus;
                        updateCmd.Parameters.Add("p4", OracleType.Number).Value = statusId;
                        updateCmd.ExecuteNonQuery();
                    }
                    else
                    {
                        // No BookingStatus row yet — insert one and link it
                        OracleCommand insertCmd = new OracleCommand(
                            @"INSERT INTO BookingStatus (BookingStatusID, BookingStatus, PaymentStatus)
                              VALUES (BookingStatus_SEQ.NEXTVAL, :p1, :p2)", conn);
                        insertCmd.Parameters.Add("p1", OracleType.VarChar).Value = newBookingStatus;
                        insertCmd.Parameters.Add("p2", OracleType.VarChar).Value = newPaymentStatus;
                        insertCmd.ExecuteNonQuery();

                        OracleCommand linkCmd = new OracleCommand(
                            "UPDATE Booking SET BookingStatusID = BookingStatus_SEQ.CURRVAL WHERE BookingID = :p1", conn);
                        linkCmd.Parameters.Add("p1", OracleType.Number).Value = bookingId;
                        linkCmd.ExecuteNonQuery();
                    }

                    ShowMessage("Booking #" + bookingId + " updated successfully.", true);
                    gvBookings.EditIndex = -1;
                    LoadBookings();
                }
                catch (Exception ex)
                {
                    ShowMessage("Error: " + ex.Message, false);
                }
            }
        }

        // ── RowDataBound: pre-select dropdowns in edit mode ───
        protected void gvBookings_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow
                && (e.Row.RowState & DataControlRowState.Edit) != 0)
            {
                e.Row.CssClass = "editing-row";

                string currentBooking = DataBinder.Eval(e.Row.DataItem, "BOOKINGSTATUS") != DBNull.Value
                    ? DataBinder.Eval(e.Row.DataItem, "BOOKINGSTATUS").ToString() : "";
                string currentPayment = DataBinder.Eval(e.Row.DataItem, "PAYMENTSTATUS") != DBNull.Value
                    ? DataBinder.Eval(e.Row.DataItem, "PAYMENTSTATUS").ToString() : "";

                DropDownList ddlB = (DropDownList)e.Row.FindControl("ddlBookingStatus");
                DropDownList ddlP = (DropDownList)e.Row.FindControl("ddlPaymentStatus");

                if (ddlB != null && ddlB.Items.FindByValue(currentBooking) != null)
                    ddlB.SelectedValue = currentBooking;

                if (ddlP != null && ddlP.Items.FindByValue(currentPayment) != null)
                    ddlP.SelectedValue = currentPayment;
            }
        }

        // ── Badge helpers ──────────────────────────────────────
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
