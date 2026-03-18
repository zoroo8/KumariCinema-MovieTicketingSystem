<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="MyBookings.aspx.cs" Inherits="KumariCinema.User.MyBookings" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - My Bookings</title>
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
    <style>
        * { margin:0; padding:0; box-sizing:border-box; }
        :root { --bg:#0d0d0d; --surface:#161616; --surface2:#1f1f1f; --border:#2a2a2a; --gold:#e8b400; --gold-dim:#a07d00; --text:#f0f0f0; --muted:#666; --danger:#e84040; --success:#40c070; }
        body { font-family:'DM Sans',sans-serif; background:var(--bg); color:var(--text); min-height:100vh; }
        .topbar { background:var(--surface); border-bottom:1px solid var(--border); padding:0 32px; display:flex; align-items:center; justify-content:space-between; height:60px; position:sticky; top:0; z-index:100; }
        .logo { font-family:'Bebas Neue',sans-serif; font-size:1.4rem; color:var(--gold); letter-spacing:3px; }
        .nav-links { display:flex; gap:24px; }
        .nav-links a { color:#999; text-decoration:none; font-size:0.88rem; font-weight:500; }
        .nav-links a:hover, .nav-links a.active { color:var(--gold); }
        .user-pill { display:flex; align-items:center; gap:10px; }
        .avatar { width:32px; height:32px; border-radius:50%; background:var(--gold); color:#111; display:flex; align-items:center; justify-content:center; font-weight:700; font-size:0.85rem; }
        .btn-logout { padding:6px 14px; background:transparent; border:1px solid #444; border-radius:5px; color:var(--muted); font-size:0.8rem; cursor:pointer; font-family:'DM Sans',sans-serif; }
        .btn-logout:hover { border-color:var(--danger); color:var(--danger); }
        .content { padding:36px 32px; max-width:1100px; margin:0 auto; }
        .page-title { font-family:'Bebas Neue',sans-serif; font-size:1.8rem; letter-spacing:2px; margin-bottom:4px; }
        .page-sub { font-size:0.82rem; color:var(--muted); margin-bottom:28px; }
        .msg-success { background:rgba(64,192,112,0.1); border:1px solid var(--success); color:var(--success); border-radius:8px; padding:12px 16px; margin-bottom:20px; font-size:0.85rem; }
        .msg-error { background:rgba(232,64,64,0.1); border:1px solid var(--danger); color:var(--danger); border-radius:8px; padding:12px 16px; margin-bottom:20px; font-size:0.85rem; }
        table { width:100%; border-collapse:collapse; font-size:0.84rem; background:var(--surface); border-radius:10px; overflow:hidden; border:1px solid var(--border); }
        th { padding:10px 16px; text-align:left; font-size:0.72rem; color:var(--muted); text-transform:uppercase; letter-spacing:1px; font-weight:500; border-bottom:1px solid var(--border); }
        td { padding:12px 16px; border-bottom:1px solid #1a1a1a; color:#ccc; vertical-align:middle; }
        tr:last-child td { border-bottom:none; }
        tr:hover td { background:var(--surface2); }
        .booking-id { font-family:'Bebas Neue',sans-serif; font-size:1rem; color:var(--gold); }
        .movie-name { font-weight:600; color:#fff; }
        .sub-text { font-size:0.75rem; color:var(--muted); margin-top:2px; }
        .seat-badge { display:inline-block; background:rgba(232,180,0,0.1); color:var(--gold); border-radius:6px; padding:3px 10px; font-family:'Bebas Neue',sans-serif; font-size:0.95rem; }
        .badge { display:inline-block; padding:3px 10px; border-radius:20px; font-size:0.72rem; font-weight:600; }
        .badge-confirmed { background:rgba(64,192,112,0.15); color:var(--success); }
        .badge-pending   { background:rgba(232,180,0,0.15);  color:var(--gold); }
        .badge-cancelled { background:rgba(232,64,64,0.15);  color:var(--danger); }
        .badge-paid      { background:rgba(64,192,112,0.15); color:var(--success); }
        .badge-unpaid    { background:rgba(232,64,64,0.15);  color:var(--danger); }
        .badge-refunded  { background:rgba(160,125,0,0.15);  color:#cca800; }
        .btn-cancel { padding:5px 12px; background:transparent; color:var(--danger); border:1px solid var(--danger); border-radius:5px; font-size:0.75rem; cursor:pointer; font-family:'DM Sans',sans-serif; }
        .btn-cancel:hover { background:rgba(232,64,64,0.1); }
        .empty { padding:60px; text-align:center; color:var(--muted); }
        .empty-icon { font-size:2.5rem; margin-bottom:12px; color:var(--muted); }
    </style>
</head>
<body>
<form id="form1" runat="server">
    <div class="topbar">
        <div class="logo">KUMARI CINEMAS</div>
        <div class="nav-links">
            <a href="Userdashboard.aspx"><i class="fa-solid fa-clapperboard" style="margin-right:5px;"></i> Now Showing</a>
            <a href="MyBookings.aspx" class="active"><i class="fa-solid fa-receipt" style="margin-right:5px;"></i> My Bookings</a>
            <a href="Profile.aspx"><i class="fa-solid fa-user" style="margin-right:5px;"></i> Profile</a>
        </div>
        <div class="user-pill">
            <div class="avatar"><asp:Literal ID="litAvatar" runat="server" /></div>
            <span style="font-size:0.85rem;font-weight:500;"><asp:Literal ID="litName" runat="server" /></span>
            <asp:LinkButton ID="btnLogout" runat="server" CssClass="btn-logout" OnClick="btnLogout_Click" Text="Sign Out" />
        </div>
    </div>

    <div class="content">
        <div class="page-title">My Bookings</div>
        <div class="page-sub">All your ticket bookings</div>
        <asp:Label ID="lblMessage" runat="server" Visible="false" />

        <asp:GridView ID="gvBookings" runat="server"
            AutoGenerateColumns="false"
            DataKeyNames="BOOKINGSTATUSID"
            OnRowCommand="gvBookings_RowCommand"
            OnRowDataBound="gvBookings_RowDataBound"
            GridLines="None">
            <Columns>
                <asp:TemplateField HeaderText="#">
                    <ItemTemplate><span class="booking-id">#<%# Eval("BookingID") %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Movie">
                    <ItemTemplate><div class="movie-name"><%# Eval("Title") %></div></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Venue">
                    <ItemTemplate>
                        <div><%# Eval("TheaterName") %></div>
                        <div class="sub-text">Hall <%# Eval("HallNo") %> · <%# Eval("TheaterCity") %></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Date & Time">
                    <ItemTemplate>
                        <div><%# Eval("ShowDate") != DBNull.Value ? Convert.ToDateTime(Eval("ShowDate")).ToString("dd MMM yyyy") : "—" %></div>
                        <div class="sub-text"><%# Eval("ShowTime") %></div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Seat">
                    <ItemTemplate>
                        <%# Eval("SeatNo") != DBNull.Value && !string.IsNullOrEmpty(Eval("SeatNo").ToString())
                            ? "<span class='seat-badge'>" + Eval("SeatNo") + "</span>"
                            : "<span style='color:var(--muted)'>—</span>" %>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Booked On">
                    <ItemTemplate>
                        <span style="font-size:0.78rem;color:var(--muted);">
                            <%# Eval("BookingDate") != DBNull.Value ? Convert.ToDateTime(Eval("BookingDate")).ToString("dd MMM yyyy") : "—" %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Status">
                    <ItemTemplate><%# GetBookingBadge(Eval("BookingStatus")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Payment">
                    <ItemTemplate><%# GetPaymentBadge(Eval("PaymentStatus")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Action">
                    <ItemTemplate>
                    <asp:LinkButton ID="btnCancel" runat="server"
                    CommandName="CancelBooking"
                    CommandArgument='<%# Eval("BookingStatusID") %>'
                    CssClass="btn-cancel"
                    OnClientClick="return confirm('Cancel this booking?');"><i class="fa-solid fa-xmark" style="margin-right:4px;"></i> Cancel</asp:LinkButton>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>

        <asp:Panel ID="pnlEmpty" runat="server" CssClass="empty" Visible="false">
            <div class="empty-icon"><i class="fa-solid fa-ticket" style="font-size:2.5rem; color:var(--muted);"></i></div>
            <div>No bookings yet. <a href="Userdashboard.aspx" style="color:var(--gold);">Browse movies →</a></div>
        </asp:Panel>
    </div>
</form>
</body>
</html>
