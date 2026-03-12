<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="SeatSelection.aspx.cs" Inherits="KumariCinema.User.SeatSelection" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Book Seat</title>
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet"/>
    <style>
        * { margin:0; padding:0; box-sizing:border-box; }
        :root { --bg:#0d0d0d; --surface:#161616; --surface2:#1f1f1f; --border:#2a2a2a; --gold:#e8b400; --gold-dim:#a07d00; --text:#f0f0f0; --muted:#666; --danger:#e84040; --success:#40c070; }
        body { font-family:'DM Sans',sans-serif; background:var(--bg); color:var(--text); min-height:100vh; }
        .topbar { background:var(--surface); border-bottom:1px solid var(--border); padding:0 32px; display:flex; align-items:center; justify-content:space-between; height:60px; position:sticky; top:0; z-index:100; }
        .logo { font-family:'Bebas Neue',sans-serif; font-size:1.4rem; color:var(--gold); letter-spacing:3px; }
        .nav-links { display:flex; align-items:center; gap:24px; }
        .nav-links a { color:#999; text-decoration:none; font-size:0.88rem; font-weight:500; }
        .nav-links a:hover { color:var(--gold); }
        .user-pill { display:flex; align-items:center; gap:10px; }
        .avatar { width:32px; height:32px; border-radius:50%; background:var(--gold); color:#111; display:flex; align-items:center; justify-content:center; font-weight:700; font-size:0.85rem; }
        .btn-logout { padding:6px 14px; background:transparent; border:1px solid #444; border-radius:5px; color:var(--muted); font-size:0.8rem; cursor:pointer; font-family:'DM Sans',sans-serif; }
        .btn-logout:hover { border-color:var(--danger); color:var(--danger); }

        .content { padding:36px 32px; max-width:600px; margin:0 auto; }
        .back-link { color:var(--muted); text-decoration:none; font-size:0.82rem; display:inline-flex; align-items:center; gap:6px; margin-bottom:24px; }
        .back-link:hover { color:var(--gold); }
        .page-title { font-family:'Bebas Neue',sans-serif; font-size:1.8rem; letter-spacing:2px; margin-bottom:4px; }
        .page-sub { font-size:0.82rem; color:var(--muted); margin-bottom:28px; }

        /* Show summary card */
        .show-summary { background:var(--surface); border:1px solid var(--border); border-radius:10px; padding:20px; margin-bottom:28px; }
        .summary-row { display:flex; justify-content:space-between; padding:6px 0; border-bottom:1px solid #1a1a1a; font-size:0.85rem; }
        .summary-row:last-child { border-bottom:none; }
        .summary-label { color:var(--muted); }
        .summary-value { font-weight:600; color:var(--text); }
        .price-highlight { color:var(--gold); font-family:'Bebas Neue',sans-serif; font-size:1.2rem; }

        /* Booking form */
        .form-panel { background:var(--surface); border:1px solid var(--border); border-radius:10px; padding:24px; }
        .form-title { font-size:0.9rem; font-weight:600; margin-bottom:20px; }
        label { display:block; color:#aaa; font-size:0.78rem; margin-bottom:6px; letter-spacing:0.5px; text-transform:uppercase; }
        input[type="text"] { width:100%; padding:10px 14px; background:#222; border:1px solid #444; border-radius:5px; color:#fff; font-size:0.9rem; outline:none; font-family:'DM Sans',sans-serif; margin-bottom:6px; }
        input[type="text"]:focus { border-color:var(--gold); }
        .field-hint { font-size:0.72rem; color:var(--muted); margin-bottom:20px; }
        .btn-confirm { width:100%; padding:12px; background:var(--gold); color:#111; border:none; border-radius:5px; font-size:1rem; font-weight:700; cursor:pointer; font-family:'DM Sans',sans-serif; margin-top:8px; }
        .btn-confirm:hover { background:var(--gold-dim); }

        .msg-success { background:rgba(64,192,112,0.1); border:1px solid var(--success); color:var(--success); border-radius:8px; padding:16px 20px; margin-bottom:20px; font-size:0.88rem; }
        .msg-error { background:rgba(232,64,64,0.1); border:1px solid var(--danger); color:var(--danger); border-radius:8px; padding:16px 20px; margin-bottom:20px; font-size:0.88rem; }
    </style>
</head>
<body>
<form id="form1" runat="server">
    <div class="topbar">
        <div class="logo">KUMARI CINEMAS</div>
        <div class="nav-links">
            <a href="Userdashboard.aspx">🎬 Now Showing</a>
            <a href="MyBookings.aspx">🎟️ My Bookings</a>
            <a href="Profile.aspx">👤 Profile</a>
        </div>
        <div class="user-pill">
            <div class="avatar"><asp:Literal ID="litAvatar" runat="server" /></div>
            <span style="font-size:0.85rem;font-weight:500;"><asp:Literal ID="litName" runat="server" /></span>
            <asp:LinkButton ID="btnLogout" runat="server" CssClass="btn-logout" OnClick="btnLogout_Click" Text="Sign Out" />
        </div>
    </div>

    <div class="content">
        <a class="back-link" href="javascript:history.back()">← Back to showtimes</a>
        <div class="page-title">Book Your Seat</div>
        <div class="page-sub">Review show details and enter your seat number</div>

        <asp:Label ID="lblMessage" runat="server" Visible="false" />

        <asp:Panel ID="pnlBooking" runat="server">
            <div class="show-summary">
                <div class="summary-row">
                    <span class="summary-label">🎬 Movie</span>
                    <span class="summary-value"><asp:Literal ID="litMovie" runat="server" /></span>
                </div>
                <div class="summary-row">
                    <span class="summary-label">🏛️ Theater</span>
                    <span class="summary-value"><asp:Literal ID="litTheater" runat="server" /></span>
                </div>
                <div class="summary-row">
                    <span class="summary-label">🪑 Hall</span>
                    <span class="summary-value">Hall <asp:Literal ID="litHall" runat="server" /></span>
                </div>
                <div class="summary-row">
                    <span class="summary-label">📅 Date</span>
                    <span class="summary-value"><asp:Literal ID="litDate" runat="server" /></span>
                </div>
                <div class="summary-row">
                    <span class="summary-label">🕐 Time</span>
                    <span class="summary-value"><asp:Literal ID="litTime" runat="server" /></span>
                </div>
                <div class="summary-row">
                    <span class="summary-label">💰 Price</span>
                    <span class="summary-value price-highlight">Rs. <asp:Literal ID="litPrice" runat="server" /></span>
                </div>
            </div>

            <div class="form-panel">
                <div class="form-title">🎫 Enter Seat Details</div>
                <label>Seat Numbers * <span style="color:var(--muted);font-weight:400;text-transform:none;letter-spacing:0;">(separate multiple seats with commas)</span></label>
                <asp:TextBox ID="txtSeatNo" runat="server" placeholder="e.g. A1, B5, C12" />
                <div class="field-hint">Enter one or more seat numbers separated by commas. Each seat = one ticket. Total price will be multiplied accordingly.</div>
                <div id="pricePreview" style="margin-bottom:16px;padding:12px;background:#1a1a1a;border-radius:6px;font-size:0.85rem;color:var(--muted);">
                    Total: <span id="totalPrice" style="color:var(--gold);font-family:'Bebas Neue',sans-serif;font-size:1.1rem;">Rs. <asp:Literal ID="litPriceCalc" runat="server" /></span>
                    &nbsp;<span id="seatCount" style="font-size:0.75rem;">(1 seat)</span>
                </div>
                <asp:Button ID="btnConfirm" runat="server" Text="✔ Confirm Booking" CssClass="btn-confirm" OnClick="btnConfirm_Click" />
            </div>
            <script>
                var basePrice = parseFloat('<asp:Literal ID="litPriceJs" runat="server" />') || 0;
                document.getElementById('<%= txtSeatNo.ClientID %>').addEventListener('input', function() {
                    var val = this.value.trim();
                    var seats = val ? val.split(',').map(s => s.trim()).filter(s => s.length > 0) : [];
                    var count = seats.length || 1;
                    document.getElementById('seatCount').innerText = '(' + count + ' seat' + (count > 1 ? 's' : '') + ')';
                    document.getElementById('totalPrice').innerHTML = 'Rs. ' + (basePrice * count).toFixed(0);
                });
            </script>
        </asp:Panel>

        <asp:Panel ID="pnlNotFound" runat="server" Visible="false" style="text-align:center;padding:40px;color:var(--muted);">
            Show not found. <a href="Userdashboard.aspx" style="color:var(--gold);">Go back</a>
        </asp:Panel>
    </div>
</form>
</body>
</html>
