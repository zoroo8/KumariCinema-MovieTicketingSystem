using System;
using System.Configuration;
using System.Data;
using System.Data.OracleClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace KumariCinema.User
{
    public partial class MyBookings : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null) { Response.Redirect("../Login.aspx"); return; }
            string firstName = Session["UserFirstName"].ToString();
            litName.Text = firstName;
            litAvatar.Text = firstName.Substring(0, 1).ToUpper();
            if (!IsPostBack) LoadBookings();
        }

        private void LoadBookings()
        {
            int userId = Convert.ToInt32(Session["UserID"]);
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        @"SELECT B.BookingID, B.BookingDate,
                                 M.Title,
                                 TH.TheaterName, TH.TheaterCity, H.HallNo,
                                 S.ShowDate, S.ShowTime,
                                 T.SeatNo,
                                 BS.BookingStatusID, BS.BookingStatus, BS.PaymentStatus
                          FROM Booking B
                          JOIN Booking_User_Show BUS ON B.BookingID       = BUS.BookingID
                          JOIN Show S                ON BUS.ShowID        = S.ShowID
                          JOIN Show_Movie_Hall SMH   ON S.ShowID          = SMH.ShowID
                          JOIN Movie M               ON SMH.MovieID       = M.MovieID
                          JOIN Hall H                ON SMH.HallID        = H.HallID
                          JOIN Theater TH            ON H.TheaterID       = TH.TheaterID
                          LEFT JOIN BookingStatus BS ON B.BookingStatusID = BS.BookingStatusID
                          LEFT JOIN Ticket_Booking TB ON B.BookingID      = TB.BookingID
                          LEFT JOIN Ticket T          ON TB.TicketID      = T.TicketID
                          WHERE BUS.UserID = :p1
                          ORDER BY B.BookingDate DESC", conn);
                    cmd.Parameters.Add("p1", OracleType.Number).Value = userId;

                    OracleDataAdapter da = new OracleDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        gvBookings.DataSource = dt;
                        gvBookings.DataBind();
                        pnlEmpty.Visible = false;
                        gvBookings.Visible = true;
                    }
                    else { gvBookings.Visible = false; pnlEmpty.Visible = true; }
                }
                catch { gvBookings.Visible = false; pnlEmpty.Visible = true; }
            }
        }

        protected void gvBookings_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "CancelBooking") return;
            int statusId = Convert.ToInt32(e.CommandArgument);

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        @"UPDATE BookingStatus
                          SET BookingStatus = 'Cancelled', CancellationDate = SYSDATE
                          WHERE BookingStatusID = :p1", conn);
                    cmd.Parameters.Add("p1", OracleType.Number).Value = statusId;
                    cmd.ExecuteNonQuery();

                    ShowMsg("Booking cancelled successfully.", true);
                    LoadBookings();
                }
                catch (Exception ex) { ShowMsg("Error: " + ex.Message, false); }
            }
        }

        protected void gvBookings_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;
            // Hide cancel button if already cancelled
            string status = DataBinder.Eval(e.Row.DataItem, "BookingStatus") != DBNull.Value
                ? DataBinder.Eval(e.Row.DataItem, "BookingStatus").ToString().ToLower() : "";
            LinkButton btn = (LinkButton)e.Row.FindControl("btnCancel");
            if (btn != null && status.Contains("cancel"))
            {
                btn.Visible = false;
            }
        }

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
