<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="SeatSelection.aspx.cs" Inherits="KumariCinema.User.SeatSelection" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Book Seat</title>
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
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
        .content { padding:36px 32px; max-width:640px; margin:0 auto; }
        .back-link { color:var(--muted); text-decoration:none; font-size:0.82rem; display:inline-flex; align-items:center; gap:6px; margin-bottom:24px; }
        .back-link:hover { color:var(--gold); }
        .page-title { font-family:'Bebas Neue',sans-serif; font-size:1.8rem; letter-spacing:2px; margin-bottom:4px; }
        .page-sub { font-size:0.82rem; color:var(--muted); margin-bottom:28px; }
        .show-summary { background:var(--surface); border:1px solid var(--border); border-radius:10px; padding:20px; margin-bottom:28px; }
        .summary-row { display:flex; justify-content:space-between; padding:7px 0; border-bottom:1px solid #1a1a1a; font-size:0.85rem; }
        .summary-row:last-child { border-bottom:none; }
        .summary-label { color:var(--muted); }
        .summary-value { font-weight:600; color:var(--text); }
        .price-highlight { color:var(--gold); font-family:'Bebas Neue',sans-serif; font-size:1.2rem; }
        .form-panel { background:var(--surface); border:1px solid var(--border); border-radius:10px; padding:24px; }
        .form-title { font-size:0.9rem; font-weight:600; margin-bottom:20px; }
        label { display:block; color:#aaa; font-size:0.78rem; margin-bottom:6px; letter-spacing:0.5px; text-transform:uppercase; }
        input[type="text"] { width:100%; padding:10px 14px; background:#222; border:1px solid #444; border-radius:5px; color:#fff; font-size:0.9rem; outline:none; font-family:'DM Sans',sans-serif; margin-bottom:6px; }
        input[type="text"]:focus { border-color:var(--gold); }
        .field-hint { font-size:0.72rem; color:var(--muted); margin-bottom:20px; }
        .price-preview { margin-bottom:16px; padding:12px; background:#1a1a1a; border-radius:6px; font-size:0.85rem; color:var(--muted); }
        .btn-confirm { width:100%; padding:12px; background:var(--gold); color:#111; border:none; border-radius:5px; font-size:1rem; font-weight:700; cursor:pointer; font-family:'DM Sans',sans-serif; margin-top:8px; }
        .btn-confirm:hover { background:var(--gold-dim); }
        .msg-error { background:rgba(232,64,64,0.1); border:1px solid var(--danger); color:var(--danger); border-radius:8px; padding:14px 18px; margin-bottom:20px; font-size:0.88rem; }

        /* ══ TICKET RECEIPT ═══════════════════════════════════ */
        .ticket-wrap { animation: fadeIn 0.4s ease; }
        @keyframes fadeIn { from { opacity:0; transform:translateY(14px); } to { opacity:1; transform:none; } }

        .success-banner { background:rgba(64,192,112,0.08); border:1px solid rgba(64,192,112,0.25); border-radius:8px; padding:14px 18px; margin-bottom:24px; display:flex; align-items:center; gap:14px; }
        .success-banner .ck { font-size:1.8rem; }
        .success-banner .sm { font-size:0.92rem; color:var(--success); font-weight:600; }
        .success-banner .ss { font-size:0.78rem; color:#888; margin-top:3px; }

        .ticket { background:var(--surface); border:1px solid rgba(232,180,0,0.25); border-radius:12px; overflow:hidden; box-shadow:0 4px 32px rgba(0,0,0,0.4); }

        .t-head { background:linear-gradient(135deg,#1a1400,#221a00); border-bottom:2px solid var(--gold); padding:18px 24px; display:flex; justify-content:space-between; align-items:center; }
        .t-cinema { font-family:'Bebas Neue',sans-serif; font-size:1.4rem; color:var(--gold); letter-spacing:4px; }
        .t-type { font-size:0.65rem; color:#a07d00; letter-spacing:2px; text-transform:uppercase; margin-top:2px; }
        .t-ref-label { font-size:0.62rem; color:var(--muted); letter-spacing:1px; text-transform:uppercase; text-align:right; }
        .t-ref-val { font-family:'Bebas Neue',sans-serif; font-size:1.7rem; color:var(--gold); letter-spacing:2px; text-align:right; }

        .t-movie { padding:16px 24px; border-bottom:1px solid var(--border); background:rgba(255,255,255,0.02); }
        .t-movie-title { font-family:'Bebas Neue',sans-serif; font-size:1.35rem; color:#fff; letter-spacing:2px; }
        .t-movie-meta { font-size:0.76rem; color:var(--muted); margin-top:3px; }

        .t-grid { display:grid; grid-template-columns:1fr 1fr; }
        .t-cell { padding:13px 24px; border-right:1px solid var(--border); border-bottom:1px solid var(--border); }
        .t-cell:nth-child(even) { border-right:none; }
        .t-cell.no-bottom { border-bottom:none; }
        .t-lbl { font-size:0.62rem; color:var(--muted); text-transform:uppercase; letter-spacing:1.5px; margin-bottom:4px; }
        .t-val { font-size:0.9rem; font-weight:600; color:var(--text); }
        .t-val.gold { color:var(--gold); font-family:'Bebas Neue',sans-serif; font-size:1.05rem; letter-spacing:1px; }

        .t-tear { border:none; border-top:2px dashed #2a2a2a; margin:0; }

        .t-seats { padding:14px 24px; border-bottom:1px solid var(--border); }
        .t-seats .t-lbl { margin-bottom:8px; }
        .seat-chips { display:flex; flex-wrap:wrap; gap:8px; }
        .s-chip { background:rgba(232,180,0,0.1); border:1px solid rgba(232,180,0,0.3); color:var(--gold); border-radius:6px; padding:5px 14px; font-family:'Bebas Neue',sans-serif; font-size:1rem; letter-spacing:2px; }

        .t-customer { padding:13px 24px; border-bottom:1px solid var(--border); display:flex; justify-content:space-between; align-items:center; }
        .t-customer-name { font-size:0.92rem; font-weight:600; color:#fff; }
        .t-booked { text-align:right; font-size:0.8rem; color:var(--muted); }

        .t-foot { padding:16px 24px; background:rgba(232,180,0,0.03); display:flex; justify-content:space-between; align-items:center; }
        .t-total-lbl { font-size:0.72rem; color:var(--muted); text-transform:uppercase; letter-spacing:1px; }
        .t-total-val { font-family:'Bebas Neue',sans-serif; font-size:1.9rem; color:var(--gold); letter-spacing:2px; margin-top:2px; }
        .t-chips { display:flex; gap:8px; align-items:center; }
        .t-chip { padding:4px 12px; border-radius:20px; font-size:0.7rem; font-weight:600; }
        .tc-confirmed { background:rgba(64,192,112,0.15); color:var(--success); }
        .tc-unpaid { background:rgba(232,64,64,0.12); color:#e87070; }

        .t-actions { display:flex; gap:12px; margin-top:20px; }
        .btn-mybookings { flex:1; padding:11px; background:var(--gold); color:#111; border:none; border-radius:6px; font-size:0.9rem; font-weight:700; cursor:pointer; font-family:'DM Sans',sans-serif; text-align:center; text-decoration:none; display:block; }
        .btn-another { flex:1; padding:11px; background:transparent; color:var(--muted); border:1px solid var(--border); border-radius:6px; font-size:0.9rem; cursor:pointer; font-family:'DM Sans',sans-serif; text-align:center; text-decoration:none; display:block; }
        .btn-another:hover { color:var(--text); border-color:#555; }
    </style>
</head>
<body>
<form id="form1" runat="server">
    <div class="topbar">
        <div class="logo">KUMARI CINEMAS</div>
        <div class="nav-links">
            <a href="Userdashboard.aspx"><i class="fa-solid fa-clapperboard" style="margin-right:5px;"></i> Now Showing</a>
            <a href="MyBookings.aspx"><i class="fa-solid fa-receipt" style="margin-right:5px;"></i> My Bookings</a>
            <a href="Profile.aspx"><i class="fa-solid fa-user" style="margin-right:5px;"></i> Profile</a>
        </div>
        <div class="user-pill">
            <div class="avatar"><asp:Literal ID="litAvatar" runat="server" /></div>
            <span style="font-size:0.85rem;font-weight:500;"><asp:Literal ID="litName" runat="server" /></span>
            <asp:LinkButton ID="btnLogout" runat="server" CssClass="btn-logout" OnClick="btnLogout_Click" Text="Sign Out" />
        </div>
    </div>

    <div class="content">
        <a class="back-link" href="javascript:history.back()"><i class="fa-solid fa-arrow-left" style="margin-right:6px;"></i> Back to showtimes</a>

        <%-- ══ BOOKING FORM ══════════════════════════════════════════ --%>
        <asp:Panel ID="pnlBooking" runat="server">
            <div class="page-title">Book Your Seat</div>
            <div class="page-sub">Review show details and enter your seat number</div>

            <asp:Label ID="lblError" runat="server" Visible="false" CssClass="msg-error" />

            <div class="show-summary">
                <div class="summary-row">
                    <span class="summary-label"><i class="fa-solid fa-film" style="margin-right:5px;"></i> Movie</span>
                    <span class="summary-value"><asp:Literal ID="litMovie" runat="server" /></span>
                </div>
                <div class="summary-row">
                    <span class="summary-label"><i class="fa-solid fa-building" style="margin-right:5px;"></i> Theater</span>
                    <span class="summary-value"><asp:Literal ID="litTheater" runat="server" /></span>
                </div>
                <div class="summary-row">
                    <span class="summary-label"><i class="fa-solid fa-couch" style="margin-right:5px;"></i> Hall</span>
                    <span class="summary-value">Hall <asp:Literal ID="litHall" runat="server" /></span>
                </div>
                <div class="summary-row">
                    <span class="summary-label"><i class="fa-solid fa-calendar" style="margin-right:5px;"></i> Date</span>
                    <span class="summary-value"><asp:Literal ID="litDate" runat="server" /></span>
                </div>
                <div class="summary-row">
                    <span class="summary-label"><i class="fa-regular fa-clock" style="margin-right:5px;"></i> Time</span>
                    <span class="summary-value"><asp:Literal ID="litTime" runat="server" /></span>
                </div>
                <div class="summary-row">
                    <span class="summary-label"><i class="fa-solid fa-dollar-sign" style="margin-right:5px;"></i> Price per seat</span>
                    <span class="summary-value price-highlight">Rs. <asp:Literal ID="litPrice" runat="server" /></span>
                </div>
            </div>

            <div class="form-panel">
                <div class="form-title"><i class="fa-solid fa-ticket" style="margin-right:6px;"></i> Enter Seat Details</div>
                <label>Seat Numbers * <span style="color:var(--muted);font-weight:400;text-transform:none;letter-spacing:0;">(separate multiple with commas)</span></label>
                <asp:TextBox ID="txtSeatNo" runat="server" placeholder="e.g. A1, B5, C12" />
                <div class="field-hint">Each seat = one ticket. Total price updates as you type.</div>
                <div class="price-preview">
                    Total: <span id="totalPrice" style="color:var(--gold);font-family:'Bebas Neue',sans-serif;font-size:1.1rem;">Rs. <asp:Literal ID="litPriceCalc" runat="server" /></span>
                    &nbsp;<span id="seatCount" style="font-size:0.75rem;">(1 seat)</span>
                </div>
                <asp:Button ID="btnConfirm" runat="server" OnClick="btnConfirm_Click" style="display:none;" />
                <button type="submit" class="btn-confirm" onclick="document.getElementById('<%= btnConfirm.ClientID %>').click(); return false;">
                    <i class="fa-solid fa-check" style="margin-right:6px;"></i> Confirm Booking
                </button>
            </div>
        </asp:Panel>

        <%-- ══ TICKET RECEIPT ════════════════════════════════════════ --%>
        <asp:Panel ID="pnlTicket" runat="server" Visible="false">
            <div class="ticket-wrap">

                <div class="success-banner">
                    <span class="ck"><i class="fa-solid fa-circle-check" style="color:var(--success);"></i></span>
                    <div>
                        <div class="sm">Booking Confirmed!</div>
                        <div class="ss">Your ticket has been issued. Present this at the counter.</div>
                    </div>
                </div>

                <div class="ticket">

                    <div class="t-head">
                        <div>
                            <div class="t-cinema">KUMARI CINEMAS</div>
                            <div class="t-type">Movie Ticket</div>
                        </div>
                        <div>
                            <div class="t-ref-label">Booking Ref</div>
                            <div class="t-ref-val">#<asp:Literal ID="litTktBookingId" runat="server" /></div>
                        </div>
                    </div>

                    <div class="t-movie">
                        <div class="t-movie-title"><asp:Literal ID="litTktMovie" runat="server" /></div>
                        <div class="t-movie-meta"><asp:Literal ID="litTktGenreLang" runat="server" /></div>
                    </div>

                    <div class="t-grid">
                        <div class="t-cell">
                            <div class="t-lbl">Theater</div>
                            <div class="t-val"><asp:Literal ID="litTktTheater" runat="server" /></div>
                        </div>
                        <div class="t-cell">
                            <div class="t-lbl">City</div>
                            <div class="t-val"><asp:Literal ID="litTktCity" runat="server" /></div>
                        </div>
                        <div class="t-cell no-bottom">
                            <div class="t-lbl">Hall</div>
                            <div class="t-val gold">Hall <asp:Literal ID="litTktHall" runat="server" /></div>
                        </div>
                        <div class="t-cell no-bottom">
                            <div class="t-lbl">Hall Capacity</div>
                            <div class="t-val"><asp:Literal ID="litTktCapacity" runat="server" /> seats</div>
                        </div>
                    </div>

                    <div class="t-grid" style="border-top:1px solid var(--border);">
                        <div class="t-cell no-bottom">
                            <div class="t-lbl">Show Date</div>
                            <div class="t-val"><asp:Literal ID="litTktDate" runat="server" /></div>
                        </div>
                        <div class="t-cell no-bottom">
                            <div class="t-lbl">Show Time</div>
                            <div class="t-val gold"><asp:Literal ID="litTktTime" runat="server" /></div>
                        </div>
                    </div>

                    <hr class="t-tear" />

                    <div class="t-seats">
                        <div class="t-lbl">Seat(s) — <asp:Literal ID="litTktSeatCount" runat="server" /> ticket(s)</div>
                        <div class="seat-chips">
                            <asp:Literal ID="litTktSeatChips" runat="server" />
                        </div>
                    </div>

                    <div class="t-customer">
                        <div>
                            <div class="t-lbl">Customer</div>
                            <div class="t-customer-name"><asp:Literal ID="litTktCustomer" runat="server" /></div>
                        </div>
                        <div>
                            <div class="t-lbl" style="text-align:right;">Booked On</div>
                            <div class="t-booked"><asp:Literal ID="litTktBookedOn" runat="server" /></div>
                        </div>
                    </div>

                    <div class="t-foot">
                        <div>
                            <div class="t-total-lbl">Total Amount</div>
                            <div class="t-total-val">Rs. <asp:Literal ID="litTktTotal" runat="server" /></div>
                        </div>
                        <div class="t-chips">
                            <span class="t-chip tc-confirmed">Confirmed</span>
                            <span class="t-chip tc-unpaid">Pay at Counter</span>
                        </div>
                    </div>

                </div>

                <div class="t-actions">
                    <a class="btn-mybookings" href="MyBookings.aspx"><i class="fa-solid fa-receipt" style="margin-right:5px;"></i> View My Bookings</a>
                    <a class="btn-another" href="Userdashboard.aspx"><i class="fa-solid fa-arrow-left" style="margin-right:5px;"></i> Book Another</a>
                </div>

            </div>
        </asp:Panel>

        <asp:Panel ID="pnlNotFound" runat="server" Visible="false" style="text-align:center;padding:40px;color:var(--muted);">
            Show not found. <a href="Userdashboard.aspx" style="color:var(--gold);">Go back</a>
        </asp:Panel>
        <%-- Hidden base price for JS price preview --%>
        <asp:Literal ID="litPriceJs" runat="server" />
    </div>

</form>

<script>
    (function () {
        var basePrice = window.__basePrice || 0;
        var input = document.getElementById('<%= txtSeatNo.ClientID %>');
        if (!input) return;
        input.addEventListener('input', function () {
            var seats = this.value.trim()
                ? this.value.split(',').map(function (s) { return s.trim(); }).filter(function (s) { return s.length > 0; })
                : [];
            var count = seats.length || 1;
            var sc = document.getElementById('seatCount');
            var tp = document.getElementById('totalPrice');
            if (sc) sc.innerText = '(' + count + ' seat' + (count > 1 ? 's' : '') + ')';
            if (tp) tp.innerHTML = 'Rs. ' + (basePrice * count).toFixed(0);
        });
    })();
</script>
</body>
</html>
