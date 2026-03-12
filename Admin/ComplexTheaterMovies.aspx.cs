using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;
using System.Web.UI;

namespace KumariCinema.Admin
{
    public partial class ComplexTheaterMovies : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null || Session["IsAdmin"].ToString() != "1")
            { Response.Redirect("../Login.aspx"); return; }

            string firstName = Session["UserFirstName"].ToString();
            litName.Text = firstName;
            litAvatar.Text = firstName.Substring(0, 1).ToUpper();

            if (!IsPostBack) LoadTheatersDropdown();
        }

        private void LoadTheatersDropdown()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleDataAdapter da = new OracleDataAdapter(new OracleCommand(
                        "SELECT THEATERID, THEATERNAME || ' — ' || THEATERCITY AS LABEL FROM THEATER ORDER BY THEATERNAME", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    ddlTheaters.Items.Clear();
                    ddlTheaters.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select a theater --", ""));
                    foreach (DataRow row in dt.Rows)
                        ddlTheaters.Items.Add(new System.Web.UI.WebControls.ListItem(row["LABEL"].ToString(), row["THEATERID"].ToString()));
                }
                catch { }
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(ddlTheaters.SelectedValue))
            {
                lblError.Text = "Please select a theater.";
                lblError.Visible = true;
                pnlResults.Visible = false;
                pnlPrompt.Visible = true;
                return;
            }
            lblError.Visible = false;

            int theaterId = Convert.ToInt32(ddlTheaters.SelectedValue);
            LoadTheaterInfo(theaterId);
            LoadTheaterShows(theaterId);

            pnlPrompt.Visible = false;
            pnlResults.Visible = true;
        }

        private void LoadTheaterInfo(int theaterId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "SELECT THEATERNAME, THEATERCITY FROM THEATER WHERE THEATERID=:id", conn);
                    cmd.Parameters.Add("id", OracleType.Number).Value = theaterId;
                    OracleDataReader r = cmd.ExecuteReader();
                    if (r.Read())
                    {
                        litTheaterName.Text = r["THEATERNAME"].ToString();
                        litTheaterCity.Text = r["THEATERCITY"].ToString();
                    }
                    r.Close();

                    // Hall count
                    OracleCommand cmdH = new OracleCommand(
                        "SELECT COUNT(*) FROM HALL WHERE THEATERID=:id", conn);
                    cmdH.Parameters.Add("id", OracleType.Number).Value = theaterId;
                    litHallCount.Text = cmdH.ExecuteScalar().ToString();
                }
                catch { }
            }
        }

        private void LoadTheaterShows(int theaterId)
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        @"SELECT M.TITLE, M.GENRE, M.LANGUAGE, M.DURATION, M.POSTERIMAGE,
                                 H.HALLNO, H.HALLCAPACITY,
                                 S.SHOWDATE, S.SHOWTIME,
                                 P.PRICINGTYPE, P.TICKETPRICE
                          FROM SHOW S
                          JOIN SHOW_MOVIE_HALL SMH ON S.SHOWID    = SMH.SHOWID
                          JOIN MOVIE M             ON SMH.MOVIEID = M.MOVIEID
                          JOIN HALL H              ON SMH.HALLID  = H.HALLID
                          JOIN THEATER TH          ON H.THEATERID = TH.THEATERID
                          LEFT JOIN PRICING P      ON S.PRICINGID = P.PRICINGID
                          WHERE TH.THEATERID = :tid
                          ORDER BY S.SHOWDATE DESC, S.SHOWTIME", conn);
                    cmd.Parameters.Add("tid", OracleType.Number).Value = theaterId;

                    OracleDataAdapter da = new OracleDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    litTotal.Text = dt.Rows.Count.ToString();
                    litShowCount.Text = dt.Rows.Count.ToString();

                    // Distinct movies count
                    DataView dv = new DataView(dt);
                    DataTable distinctMovies = dv.ToTable(true, "TITLE");
                    litMovieCount.Text = distinctMovies.Rows.Count.ToString();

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
                catch (Exception ex)
                {
                    lblError.Text = "Error: " + ex.Message;
                    lblError.Visible = true;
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
