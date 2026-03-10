using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;
using System.IO;

namespace KumariCinema.Admin
{
    public partial class Movies : System.Web.UI.Page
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
                LoadMovies();
        }

        private void LoadMovies()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "SELECT MOVIEID, TITLE, GENRE, DURATION, LANGUAGE, RELEASEDATE, POSTERIMAGE FROM MOVIE ORDER BY MOVIEID DESC", conn);
                    OracleDataAdapter da = new OracleDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        gvMovies.DataSource = dt;
                        gvMovies.DataBind();
                        pnlEmpty.Visible = false;
                        gvMovies.Visible = true;
                    }
                    else
                    {
                        gvMovies.Visible = false;
                        pnlEmpty.Visible = true;
                    }
                }
                catch
                {
                    gvMovies.Visible = false;
                    pnlEmpty.Visible = true;
                }
            }
        }

        // ── ADD ────────────────────────────────────────────────
        protected void btnAdd_Click(object sender, EventArgs e)
        {
            string title = txtTitle.Text.Trim();
            if (string.IsNullOrEmpty(title)) { ShowMessage("Title is required.", false); return; }

            string genre = txtGenre.Text.Trim();
            string language = txtLanguage.Text.Trim();
            string durationStr = txtDuration.Text.Trim();
            string releaseDateStr = txtReleaseDate.Text.Trim();

            int duration = 0;
            int.TryParse(durationStr, out duration);

            DateTime? releaseDate = null;
            if (!string.IsNullOrEmpty(releaseDateStr))
            {
                DateTime parsed;
                if (DateTime.TryParseExact(releaseDateStr, "dd-MM-yyyy",
                    System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, out parsed))
                    releaseDate = parsed;
                else { ShowMessage("Date format must be DD-MM-YYYY.", false); return; }
            }

            string posterFileName = "";
            if (fuPoster.HasFile)
            {
                string ext = Path.GetExtension(fuPoster.FileName).ToLower();
                if (ext != ".jpg" && ext != ".jpeg" && ext != ".png" && ext != ".webp")
                { ShowMessage("Only JPG, PNG, or WEBP allowed.", false); return; }
                if (fuPoster.PostedFile.ContentLength > 2 * 1024 * 1024)
                { ShowMessage("Image must be under 2MB.", false); return; }

                string folder = Server.MapPath("~/Image/Movies/");
                if (!Directory.Exists(folder)) Directory.CreateDirectory(folder);
                posterFileName = Guid.NewGuid().ToString("N") + ext;
                fuPoster.SaveAs(folder + posterFileName);
            }

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "INSERT INTO MOVIE (TITLE, DURATION, LANGUAGE, GENRE, RELEASEDATE, POSTERIMAGE) VALUES (:title, :duration, :language, :genre, :releasedate, :poster)", conn);
                    cmd.Parameters.Add("title", OracleType.VarChar).Value = title;
                    cmd.Parameters.Add("duration", OracleType.Number).Value = duration > 0 ? (object)duration : DBNull.Value;
                    cmd.Parameters.Add("language", OracleType.VarChar).Value = !string.IsNullOrEmpty(language) ? (object)language : DBNull.Value;
                    cmd.Parameters.Add("genre", OracleType.VarChar).Value = !string.IsNullOrEmpty(genre) ? (object)genre : DBNull.Value;
                    cmd.Parameters.Add("releasedate", OracleType.DateTime).Value = releaseDate.HasValue ? (object)releaseDate.Value : DBNull.Value;
                    cmd.Parameters.Add("poster", OracleType.VarChar).Value = !string.IsNullOrEmpty(posterFileName) ? (object)posterFileName : DBNull.Value;
                    cmd.ExecuteNonQuery();

                    txtTitle.Text = ""; txtGenre.Text = ""; txtDuration.Text = ""; txtLanguage.Text = ""; txtReleaseDate.Text = "";
                    ShowMessage("Movie added successfully!", true);
                    LoadMovies();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── EDIT (just sets EditIndex) ──────────────────────────
        protected void gvMovies_RowEditing(object sender, System.Web.UI.WebControls.GridViewEditEventArgs e)
        {
            gvMovies.EditIndex = e.NewEditIndex;
            LoadMovies();
        }

        protected void gvMovies_RowCancelingEdit(object sender, System.Web.UI.WebControls.GridViewCancelEditEventArgs e)
        {
            gvMovies.EditIndex = -1;
            LoadMovies();
        }

        // ── UPDATE ─────────────────────────────────────────────
        protected void gvMovies_RowUpdating(object sender, System.Web.UI.WebControls.GridViewUpdateEventArgs e)
        {
            int movieId = Convert.ToInt32(gvMovies.DataKeys[e.RowIndex].Value);

            System.Web.UI.WebControls.GridViewRow row = gvMovies.Rows[e.RowIndex];
            string title = ((System.Web.UI.WebControls.TextBox)row.FindControl("txtEditTitle")).Text.Trim();
            string genre = ((System.Web.UI.WebControls.TextBox)row.FindControl("txtEditGenre")).Text.Trim();
            string durStr = ((System.Web.UI.WebControls.TextBox)row.FindControl("txtEditDuration")).Text.Trim();
            string language = ((System.Web.UI.WebControls.TextBox)row.FindControl("txtEditLanguage")).Text.Trim();
            string dateStr = ((System.Web.UI.WebControls.TextBox)row.FindControl("txtEditDate")).Text.Trim();

            if (string.IsNullOrEmpty(title)) { ShowMessage("Title is required.", false); return; }

            int duration = 0;
            int.TryParse(durStr, out duration);

            DateTime? releaseDate = null;
            if (!string.IsNullOrEmpty(dateStr))
            {
                DateTime parsed;
                if (DateTime.TryParseExact(dateStr, "dd-MM-yyyy",
                    System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, out parsed))
                    releaseDate = parsed;
                else { ShowMessage("Date format must be DD-MM-YYYY.", false); return; }
            }

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "UPDATE MOVIE SET TITLE=:title, GENRE=:genre, DURATION=:duration, LANGUAGE=:language, RELEASEDATE=:releasedate WHERE MOVIEID=:id", conn);
                    cmd.Parameters.Add("title", OracleType.VarChar).Value = title;
                    cmd.Parameters.Add("genre", OracleType.VarChar).Value = !string.IsNullOrEmpty(genre) ? (object)genre : DBNull.Value;
                    cmd.Parameters.Add("duration", OracleType.Number).Value = duration > 0 ? (object)duration : DBNull.Value;
                    cmd.Parameters.Add("language", OracleType.VarChar).Value = !string.IsNullOrEmpty(language) ? (object)language : DBNull.Value;
                    cmd.Parameters.Add("releasedate", OracleType.DateTime).Value = releaseDate.HasValue ? (object)releaseDate.Value : DBNull.Value;
                    cmd.Parameters.Add("id", OracleType.Number).Value = movieId;
                    cmd.ExecuteNonQuery();

                    gvMovies.EditIndex = -1;
                    ShowMessage("Movie updated!", true);
                    LoadMovies();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── DELETE ─────────────────────────────────────────────
        protected void gvMovies_RowDeleting(object sender, System.Web.UI.WebControls.GridViewDeleteEventArgs e)
        {
            int movieId = Convert.ToInt32(gvMovies.DataKeys[e.RowIndex].Value);
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand getCmd = new OracleCommand("SELECT POSTERIMAGE FROM MOVIE WHERE MOVIEID=:id", conn);
                    getCmd.Parameters.Add("id", OracleType.Number).Value = movieId;
                    object posterObj = getCmd.ExecuteScalar();

                    new OracleCommand("DELETE FROM SHOW_MOVIE_HALL WHERE MOVIEID=:id", conn) { Parameters = { new OracleParameter("id", movieId) } }.ExecuteNonQuery();
                    new OracleCommand("DELETE FROM MOVIE WHERE MOVIEID=:id", conn) { Parameters = { new OracleParameter("id", movieId) } }.ExecuteNonQuery();

                    if (posterObj != null && posterObj != DBNull.Value)
                    {
                        string path = Server.MapPath("~/Image/Movies/" + posterObj.ToString());
                        if (File.Exists(path)) File.Delete(path);
                    }

                    ShowMessage("Movie deleted.", true);
                    LoadMovies();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── Style the editing row ──────────────────────────────
        protected void gvMovies_RowDataBound(object sender, System.Web.UI.WebControls.GridViewRowEventArgs e)
        {
            if (e.Row.RowType == System.Web.UI.WebControls.DataControlRowType.DataRow
                && (e.Row.RowState & System.Web.UI.WebControls.DataControlRowState.Edit) != 0)
            {
                e.Row.CssClass = "editing-row";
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
