using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;

namespace KumariCinema.Admin
{
    public partial class Shows : System.Web.UI.Page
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
                LoadMovieDropdown();
                LoadHallDropdown();
                LoadPricingDropdown();
                LoadShows();
            }
        }

        private void LoadMovieDropdown()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleDataAdapter da = new OracleDataAdapter(
                        new OracleCommand("SELECT MOVIEID, TITLE FROM MOVIE ORDER BY TITLE", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    ddlMovie.Items.Clear();
                    ddlMovie.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select Movie --", ""));
                    foreach (DataRow row in dt.Rows)
                        ddlMovie.Items.Add(new System.Web.UI.WebControls.ListItem(row["TITLE"].ToString(), row["MOVIEID"].ToString()));
                }
                catch { }
            }
        }

        private void LoadHallDropdown()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    // Show "Hall 1 - QFX Civil Mall" so admin knows which hall they're picking
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(
                        @"SELECT H.HALLID, 'Hall ' || H.HALLNO || ' - ' || T.THEATERNAME AS HALLLABEL
                          FROM HALL H JOIN THEATER T ON H.THEATERID = T.THEATERID
                          ORDER BY T.THEATERNAME, H.HALLNO", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    ddlHall.Items.Clear();
                    ddlHall.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select Hall --", ""));
                    foreach (DataRow row in dt.Rows)
                        ddlHall.Items.Add(new System.Web.UI.WebControls.ListItem(row["HALLLABEL"].ToString(), row["HALLID"].ToString()));
                }
                catch { }
            }
        }

        private void LoadPricingDropdown()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(
                        "SELECT PRICINGID, PRICINGTYPE || ' - Rs. ' || TICKETPRICE AS LABEL FROM PRICING ORDER BY TICKETPRICE", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    ddlPricing.Items.Clear();
                    ddlPricing.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select Pricing --", ""));
                    foreach (DataRow row in dt.Rows)
                        ddlPricing.Items.Add(new System.Web.UI.WebControls.ListItem(row["LABEL"].ToString(), row["PRICINGID"].ToString()));
                }
                catch { }
            }
        }

        private void LoadShows()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(
                        @"SELECT S.SHOWID, M.TITLE, T.THEATERNAME, H.HALLNO,
                                 S.SHOWDATE, S.SHOWTIME, P.PRICINGTYPE, P.TICKETPRICE
                          FROM SHOW S
                          JOIN SHOW_MOVIE_HALL SMH ON S.SHOWID = SMH.SHOWID
                          JOIN MOVIE M            ON SMH.MOVIEID = M.MOVIEID
                          JOIN HALL H             ON SMH.HALLID = H.HALLID
                          JOIN THEATER T          ON H.THEATERID = T.THEATERID
                          LEFT JOIN PRICING P     ON S.PRICINGID = P.PRICINGID
                          ORDER BY S.SHOWDATE DESC, S.SHOWTIME", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        rptShows.DataSource = dt;
                        rptShows.DataBind();
                        pnlEmpty.Visible = false;
                        rptShows.Visible = true;
                    }
                    else
                    {
                        rptShows.Visible = false;
                        pnlEmpty.Visible = true;
                    }
                }
                catch
                {
                    rptShows.Visible = false;
                    pnlEmpty.Visible = true;
                }
            }
        }

        // ── ADD ────────────────────────────────────────────────
        protected void btnAdd_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(ddlMovie.SelectedValue))
            { ShowMessage("Please select a movie.", false); return; }

            if (string.IsNullOrEmpty(ddlHall.SelectedValue))
            { ShowMessage("Please select a hall.", false); return; }

            string dateStr = txtShowDate.Text.Trim();
            string time = txtShowTime.Text.Trim();

            if (string.IsNullOrEmpty(dateStr))
            { ShowMessage("Show date is required.", false); return; }

            if (string.IsNullOrEmpty(time))
            { ShowMessage("Show time is required.", false); return; }

            DateTime showDate;
            if (!DateTime.TryParseExact(dateStr, "dd-MM-yyyy",
                System.Globalization.CultureInfo.InvariantCulture,
                System.Globalization.DateTimeStyles.None, out showDate))
            { ShowMessage("Date format must be DD-MM-YYYY.", false); return; }

            int movieId = Convert.ToInt32(ddlMovie.SelectedValue);
            int hallId = Convert.ToInt32(ddlHall.SelectedValue);
            object pricingId = string.IsNullOrEmpty(ddlPricing.SelectedValue)
                               ? (object)DBNull.Value
                               : Convert.ToInt32(ddlPricing.SelectedValue);

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();

                    // 1. Insert into SHOW, get the new SHOWID back
                    OracleCommand cmdShow = new OracleCommand(
                        @"INSERT INTO SHOW (SHOWDATE, SHOWTIME, PRICINGID)
                          VALUES (:showdate, :showtime, :pricingid)
                          RETURNING SHOWID INTO :newid", conn);
                    cmdShow.Parameters.Add("showdate", OracleType.DateTime).Value = showDate;
                    cmdShow.Parameters.Add("showtime", OracleType.VarChar).Value = time;
                    cmdShow.Parameters.Add("pricingid", OracleType.Number).Value = pricingId;
                    OracleParameter newIdParam = cmdShow.Parameters.Add("newid", OracleType.Number);
                    newIdParam.Direction = System.Data.ParameterDirection.Output;
                    cmdShow.ExecuteNonQuery();

                    int newShowId = Convert.ToInt32(newIdParam.Value);

                    // 2. Insert into SHOW_MOVIE_HALL linking show + movie + hall
                    OracleCommand cmdLink = new OracleCommand(
                        "INSERT INTO SHOW_MOVIE_HALL (SHOWID, MOVIEID, HALLID) VALUES (:showid, :movieid, :hallid)", conn);
                    cmdLink.Parameters.Add("showid", OracleType.Number).Value = newShowId;
                    cmdLink.Parameters.Add("movieid", OracleType.Number).Value = movieId;
                    cmdLink.Parameters.Add("hallid", OracleType.Number).Value = hallId;
                    cmdLink.ExecuteNonQuery();

                    // Clear form
                    ddlMovie.SelectedIndex = 0;
                    ddlHall.SelectedIndex = 0;
                    ddlPricing.SelectedIndex = 0;
                    txtShowDate.Text = "";
                    txtShowTime.Text = "";

                    ShowMessage("Show scheduled successfully!", true);
                    LoadShows();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── DELETE ─────────────────────────────────────────────
        protected void rptShows_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "DeleteShow")
            {
                int showId = Convert.ToInt32(e.CommandArgument);
                string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
                using (OracleConnection conn = new OracleConnection(connStr))
                {
                    try
                    {
                        conn.Open();
                        // Delete link first, then show
                        new OracleCommand("DELETE FROM SHOW_MOVIE_HALL WHERE SHOWID=:id", conn)
                        { Parameters = { new OracleParameter("id", showId) } }.ExecuteNonQuery();
                        new OracleCommand("DELETE FROM SHOW WHERE SHOWID=:id", conn)
                        { Parameters = { new OracleParameter("id", showId) } }.ExecuteNonQuery();

                        ShowMessage("Show deleted.", true);
                        LoadShows();
                    }
                    catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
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
