<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="MovieDetail.aspx.cs" Inherits="KumariCinema.User.MovieDetail" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Showtimes</title>
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        :root { --bg:#0d0d0d; --surface:#161616; --surface2:#1f1f1f; --border:#2a2a2a; --gold:#e8b400; --gold-dim:#a07d00; --text:#f0f0f0; --muted:#666; --danger:#e84040; --success:#40c070; }
        body { font-family:'DM Sans',sans-serif; background:var(--bg); color:var(--text); min-height:100vh; }
        .topbar { background:var(--surface); border-bottom:1px solid var(--border); padding:0 32px; display:flex; align-items:center; justify-content:space-between; height:60px; position:sticky; top:0; z-index:100; }
        .logo { font-family:'Bebas Neue',sans-serif; font-size:1.4rem; color:var(--gold); letter-spacing:3px; }
        .nav-links { display:flex; align-items:center; gap:24px; }
        .nav-links a { color:#999; text-decoration:none; font-size:0.88rem; font-weight:500; transition:color 0.15s; }
        .nav-links a:hover, .nav-links a.active { color:var(--gold); }
        .user-pill { display:flex; align-items:center; gap:10px; }
        .avatar { width:32px; height:32px; border-radius:50%; background:var(--gold); color:#111; display:flex; align-items:center; justify-content:center; font-weight:700; font-size:0.85rem; }
        .btn-logout { padding:6px 14px; background:transparent; border:1px solid #444; border-radius:5px; color:var(--muted); font-size:0.8rem; cursor:pointer; font-family:'DM Sans',sans-serif; text-decoration:none; }
        .btn-logout:hover { border-color:var(--danger); color:var(--danger); }
        .content { padding:36px 32px; max-width:900px; margin:0 auto; }
        .back-link { color:var(--muted); text-decoration:none; font-size:0.82rem; display:inline-flex; align-items:center; gap:6px; margin-bottom:24px; }
        .back-link:hover { color:var(--gold); }

        /* Movie hero */
        .movie-hero { display:flex; gap:28px; margin-bottom:36px; }
        .hero-poster { width:140px; height:200px; object-fit:cover; border-radius:8px; flex-shrink:0; background:#1a1a1a; }
        .poster-placeholder { width:140px; height:200px; background:#1a1a1a; border-radius:8px; display:flex; align-items:center; justify-content:center; font-size:1.5rem; color:var(--muted); flex-shrink:0; }
        .hero-info { flex:1; }
        .hero-title { font-family:'Bebas Neue',sans-serif; font-size:2rem; letter-spacing:2px; margin-bottom:8px; }
        .hero-meta { display:flex; gap:16px; flex-wrap:wrap; font-size:0.82rem; color:var(--muted); margin-bottom:12px; }
        .hero-meta span { display:flex; align-items:center; gap:4px; }
        .lang-badge { display:inline-block; background:rgba(232,180,0,0.1); color:var(--gold); border-radius:20px; padding:3px 12px; font-size:0.78rem; }

        /* Showtimes */
        .section-title { font-family:'Bebas Neue',sans-serif; font-size:1.3rem; letter-spacing:1px; margin-bottom:16px; }
        .show-list { display:flex; flex-direction:column; gap:12px; }
        .show-card { background:var(--surface); border:1px solid var(--border); border-radius:10px; padding:16px 20px; display:flex; align-items:center; justify-content:space-between; gap:16px; }
        .show-card:hover { border-color:var(--gold-dim); }
        .show-info { display:flex; gap:24px; flex-wrap:wrap; align-items:center; }
        .show-date { font-family:'Bebas Neue',sans-serif; font-size:1.2rem; color:var(--gold); letter-spacing:1px; }
        .show-time { font-size:1rem; font-weight:600; }
        .show-venue { font-size:0.82rem; color:var(--muted); }
        .show-price { font-family:'Bebas Neue',sans-serif; font-size:1.1rem; color:var(--gold); }
        .hall-chip { display:inline-block; background:rgba(255,255,255,0.06); color:#bbb; border-radius:4px; padding:2px 8px; font-size:0.72rem; }
        .btn-select { padding:9px 20px; background:var(--gold); color:#111; border:none; border-radius:5px; font-size:0.85rem; font-weight:700; cursor:pointer; font-family:'DM Sans',sans-serif; text-decoration:none; white-space:nowrap; }
        .btn-select:hover { background:var(--gold-dim); }
        .empty { padding:40px; text-align:center; color:var(--muted); }
    </style>
</head>
<body>
<form id="form1" runat="server">
    <div class="topbar">
        <div class="logo">KUMARI CINEMAS</div>
        <div class="nav-links">
            <a href="Userdashboard.aspx" class="active"><i class="fa-solid fa-clapperboard" style="margin-right:5px;"></i> Now Showing</a>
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
        <a href="Userdashboard.aspx" class="back-link"><i class="fa-solid fa-arrow-left" style="margin-right:6px;"></i> Back to movies</a>

        <asp:Panel ID="pnlMovie" runat="server">
            <div class="movie-hero">
                <asp:Literal ID="litPoster" runat="server" />
                <div class="hero-info">
                    <div class="hero-title"><asp:Literal ID="litTitle" runat="server" /></div>
                    <div class="hero-meta">
                        <span><i class="fa-solid fa-masks-theater" style="margin-right:4px;"></i><asp:Literal ID="litGenre" runat="server" /></span>
                        <span><i class="fa-regular fa-clock" style="margin-right:4px;"></i><asp:Literal ID="litDuration" runat="server" /> min</span>
                        <span><i class="fa-solid fa-calendar" style="margin-right:4px;"></i><asp:Literal ID="litRelease" runat="server" /></span>
                    </div>
                    <span class="lang-badge"><asp:Literal ID="litLanguage" runat="server" /></span>
                </div>
            </div>

            <div class="section-title">Available Showtimes</div>
            <div class="show-list">
                <asp:Repeater ID="rptShows" runat="server">
                    <ItemTemplate>
                        <div class="show-card">
                            <div class="show-info">
                                <div class="show-date"><%# Eval("ShowDate") != DBNull.Value ? Convert.ToDateTime(Eval("ShowDate")).ToString("dd MMM yyyy") : "—" %></div>
                                <div class="show-time"><%# Eval("ShowTime") %></div>
                                <div class="show-venue">
                                    <%# Eval("TheaterName") %> &nbsp;
                                    <span class="hall-chip">Hall <%# Eval("HallNo") %></span>
                                    <br/><span style="font-size:0.72rem;"><%# Eval("TheaterCity") %></span>
                                </div>
                                <div class="show-price">Rs. <%# Eval("TicketPrice") != DBNull.Value ? Eval("TicketPrice") : "—" %></div>
                            </div>
                            <a class="btn-select" href='SeatSelection.aspx?sid=<%# Eval("ShowID") %>'>Book</a>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
            <asp:Panel ID="pnlNoShows" runat="server" CssClass="empty" Visible="false">No upcoming shows for this movie.</asp:Panel>
        </asp:Panel>

        <asp:Panel ID="pnlNotFound" runat="server" CssClass="empty" Visible="false">Movie not found.</asp:Panel>
    </div>
</form>
</body>
</html>
