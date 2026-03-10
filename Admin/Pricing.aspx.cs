using System;
using System.Data;
using System.Data.OracleClient;
using System.Configuration;
using System.Web.UI.WebControls;

namespace KumariCinema.Admin
{
    public partial class Pricing : System.Web.UI.Page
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
                LoadPricing();
        }

        private void LoadPricing()
        {
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleDataAdapter da = new OracleDataAdapter(
                        new OracleCommand("SELECT PRICINGID, PRICINGTYPE, TICKETPRICE FROM PRICING ORDER BY TICKETPRICE", conn));
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        gvPricing.DataSource = dt;
                        gvPricing.DataBind();
                        pnlEmpty.Visible = false;
                        gvPricing.Visible = true;
                    }
                    else
                    {
                        gvPricing.Visible = false;
                        pnlEmpty.Visible = true;
                    }
                }
                catch
                {
                    gvPricing.Visible = false;
                    pnlEmpty.Visible = true;
                }
            }
        }

        // ── ADD ────────────────────────────────────────────────
        protected void btnAdd_Click(object sender, EventArgs e)
        {
            string type = txtType.Text.Trim();
            if (string.IsNullOrEmpty(type)) { ShowMessage("Pricing type is required.", false); return; }

            decimal price = 0;
            if (!decimal.TryParse(txtPrice.Text.Trim(), out price) || price <= 0)
            { ShowMessage("Enter a valid ticket price.", false); return; }

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "INSERT INTO PRICING (PRICINGTYPE, TICKETPRICE) VALUES (:type, :price)", conn);
                    cmd.Parameters.Add("type", OracleType.VarChar).Value = type;
                    cmd.Parameters.Add("price", OracleType.Number).Value = price;
                    cmd.ExecuteNonQuery();

                    txtType.Text = ""; txtPrice.Text = "";
                    ShowMessage("Pricing tier added!", true);
                    LoadPricing();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── EDIT ───────────────────────────────────────────────
        protected void gvPricing_RowEditing(object sender, GridViewEditEventArgs e)
        {
            gvPricing.EditIndex = e.NewEditIndex;
            LoadPricing();
        }

        protected void gvPricing_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        {
            gvPricing.EditIndex = -1;
            LoadPricing();
        }

        // ── UPDATE ─────────────────────────────────────────────
        protected void gvPricing_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            int pricingId = Convert.ToInt32(gvPricing.DataKeys[e.RowIndex].Value);
            var row = gvPricing.Rows[e.RowIndex];

            string type = ((TextBox)row.FindControl("txtEditType")).Text.Trim();
            decimal price = 0;
            decimal.TryParse(((TextBox)row.FindControl("txtEditPrice")).Text.Trim(), out price);

            if (string.IsNullOrEmpty(type)) { ShowMessage("Pricing type is required.", false); return; }
            if (price <= 0) { ShowMessage("Enter a valid ticket price.", false); return; }

            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    OracleCommand cmd = new OracleCommand(
                        "UPDATE PRICING SET PRICINGTYPE=:type, TICKETPRICE=:price WHERE PRICINGID=:id", conn);
                    cmd.Parameters.Add("type", OracleType.VarChar).Value = type;
                    cmd.Parameters.Add("price", OracleType.Number).Value = price;
                    cmd.Parameters.Add("id", OracleType.Number).Value = pricingId;
                    cmd.ExecuteNonQuery();

                    gvPricing.EditIndex = -1;
                    ShowMessage("Pricing updated!", true);
                    LoadPricing();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        // ── DELETE ─────────────────────────────────────────────
        protected void gvPricing_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int pricingId = Convert.ToInt32(gvPricing.DataKeys[e.RowIndex].Value);
            string connStr = ConfigurationManager.ConnectionStrings["ConnectionString"].ConnectionString;
            using (OracleConnection conn = new OracleConnection(connStr))
            {
                try
                {
                    conn.Open();
                    // Null out PRICINGID on shows that use this tier before deleting
                    new OracleCommand("UPDATE SHOW SET PRICINGID=NULL WHERE PRICINGID=:id", conn)
                    { Parameters = { new OracleParameter("id", pricingId) } }.ExecuteNonQuery();
                    new OracleCommand("DELETE FROM PRICING WHERE PRICINGID=:id", conn)
                    { Parameters = { new OracleParameter("id", pricingId) } }.ExecuteNonQuery();

                    ShowMessage("Pricing tier deleted.", true);
                    LoadPricing();
                }
                catch (Exception ex) { ShowMessage("Error: " + ex.Message, false); }
            }
        }

        protected void gvPricing_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow
                && (e.Row.RowState & DataControlRowState.Edit) != 0)
                e.Row.CssClass = "editing-row";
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
