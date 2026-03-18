<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ComplexOccupancy.aspx.cs" Inherits="KumariCinema.Admin.ComplexOccupancy" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Occupancy Report</title>
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        :root {
            --bg: #0d0d0d; --surface: #161616; --surface2: #1f1f1f;
            --border: #2a2a2a; --gold: #e8b400; --gold-dim: #a07d00;
            --text: #f0f0f0; --muted: #666; --danger: #e84040; --success: #40c070;
        }
        html, body { width: 100%; height: 100%; overflow-x: hidden; }
        body { font-family: 'DM Sans', sans-serif; background: var(--bg); color: var(--text); min-height: 100vh; }
        form { display: flex; min-height: 100vh; width: 100%; }

        .sidebar { width: 240px; min-height: 100vh; height: 100vh; background: var(--surface); border-right: 1px solid var(--border); display: flex; flex-direction: column; position: fixed; top: 0; left: 0; bottom: 0; overflow-y: auto; }
        .sidebar::-webkit-scrollbar { width: 4px; }
        .sidebar::-webkit-scrollbar-track { background: transparent; }
        .sidebar::-webkit-scrollbar-thumb { background: #2a2a2a; border-radius: 2px; }
        .sidebar-logo { padding: 20px 20px 16px; border-bottom: 1px solid var(--border); display: flex; flex-direction: column; align-items: center; gap: 10px; }
        .logo-img-wrap { width: 140px; display: flex; align-items: center; justify-content: center; }
        .logo-img-wrap img { width: 100%; height: auto; object-fit: contain; display: block; border-radius: 8px; }
        .logo-fallback { display: flex; flex-direction: column; align-items: center; gap: 2px; }
        .logo-fallback .brand { font-family: 'Bebas Neue', sans-serif; font-size: 1.5rem; color: var(--gold); letter-spacing: 3px; line-height: 1; }
        .logo-fallback .sub { font-size: 0.62rem; color: var(--muted); letter-spacing: 3px; text-transform: uppercase; }
        .role-tag { font-size: 0.65rem; color: var(--muted); letter-spacing: 2px; text-transform: uppercase; background: rgba(232,180,0,0.07); border: 1px solid rgba(232,180,0,0.15); border-radius: 20px; padding: 3px 10px; }
        .sidebar-nav { padding: 16px 0; flex: 1; }
        .nav-section { padding: 10px 20px 4px; font-size: 0.65rem; color: var(--muted); letter-spacing: 2px; text-transform: uppercase; }
        .nav-item { display: flex; align-items: center; gap: 12px; padding: 10px 24px; color: #999; text-decoration: none; font-size: 0.88rem; font-weight: 500; transition: all 0.15s; border-left: 3px solid transparent; }
        .nav-item:hover { color: var(--text); background: var(--surface2); }
        .nav-item.active { color: var(--gold); border-left-color: var(--gold); background: rgba(232,180,0,0.06); }
        .nav-item .icon { width: 18px; text-align: center; display:flex; align-items:center; justify-content:center; font-size:0.95rem; }
        .sidebar-footer { padding: 16px 24px; border-top: 1px solid var(--border); }
        .admin-info { display: flex; align-items: center; gap: 10px; margin-bottom: 12px; }
        .avatar { width: 34px; height: 34px; border-radius: 50%; background: var(--gold); color: #111; display: flex; align-items: center; justify-content: center; font-weight: 700; font-size: 0.85rem; }
        .admin-name { font-size: 0.85rem; font-weight: 600; }
        .admin-role { font-size: 0.72rem; color: var(--muted); }
        .logout-btn { display: block; width: 100%; padding: 8px; background: transparent; border: 1px solid var(--border); border-radius: 5px; color: var(--muted); font-size: 0.82rem; cursor: pointer; text-align: center; text-decoration: none; transition: all 0.15s; font-family: 'DM Sans', sans-serif; }
        .logout-btn:hover { border-color: var(--danger); color: var(--danger); }

        .main { margin-left: 240px; flex: 1; min-width: 0; width: calc(100% - 240px); display: flex; flex-direction: column; }
        .topbar { padding: 20px 32px; border-bottom: 1px solid var(--border); display: flex; align-items: center; background: var(--surface); }
        .page-title { font-family: 'Bebas Neue', sans-serif; font-size: 1.8rem; letter-spacing: 2px; }
        .page-sub { font-size: 0.82rem; color: var(--muted); margin-top: 2px; }
        .content { padding: 32px; flex: 1; }

        .panel { background: var(--surface); border: 1px solid var(--border); border-radius: 10px; overflow: hidden; margin-bottom: 28px; }
        .panel-header { padding: 16px 20px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; }
        .panel-title { font-size: 0.88rem; font-weight: 600; }
        .panel-body { padding: 24px; }

        .selector-row { display: flex; align-items: flex-end; gap: 16px; }
        .selector-row .field { flex: 1; }
        label { display: block; color: #aaa; font-size: 0.78rem; margin-bottom: 6px; letter-spacing: 0.5px; text-transform: uppercase; }
        select { width: 100%; padding: 10px 14px; background: #222; border: 1px solid #444; border-radius: 5px; color: #fff; font-size: 0.9rem; outline: none; font-family: 'DM Sans', sans-serif; }
        select:focus { border-color: var(--gold); }
        select option { background: #222; }
        .btn-primary { padding: 10px 24px; background: var(--gold); color: #111; border: none; border-radius: 5px; font-size: 0.9rem; font-weight: 700; cursor: pointer; font-family: 'DM Sans', sans-serif; white-space: nowrap; }
        .btn-primary:hover { background: var(--gold-dim); }

        /* Movie info card */
        .movie-card { background: var(--surface2); border: 1px solid var(--border); border-radius: 10px; padding: 20px 24px; margin-bottom: 24px; display: flex; align-items: center; gap: 20px; }
        .movie-poster { width: 60px; height: 84px; object-fit: cover; border-radius: 6px; flex-shrink: 0; }
        .poster-placeholder { width: 60px; height: 84px; background: #2a2a2a; border-radius: 6px; display: flex; align-items: center; justify-content: center; font-size: 1.2rem; color: var(--gold); flex-shrink: 0; }
        .movie-details { flex: 1; }
        .movie-title-lg { font-size: 1.15rem; font-weight: 700; margin-bottom: 6px; }
        .movie-meta { font-size: 0.82rem; color: var(--muted); display: flex; gap: 16px; flex-wrap: wrap; }
        .note-box { background: rgba(232,180,0,0.06); border: 1px solid rgba(232,180,0,0.15); border-radius: 8px; padding: 10px 16px; font-size: 0.78rem; color: #bbb; margin-bottom: 20px; }
        .note-box strong { color: var(--gold); }

        /* Podium cards */
        .podium { display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; margin-bottom: 28px; }
        .podium-card { background: var(--surface); border: 1px solid var(--border); border-radius: 12px; padding: 24px 20px; text-align: center; position: relative; overflow: hidden; }
        .podium-card.rank-1 { border-color: var(--gold); background: rgba(232,180,0,0.04); }
        .podium-card.rank-2 { border-color: #888; }
        .podium-card.rank-3 { border-color: #cd7f32; }
        .rank-badge { font-family: 'Bebas Neue', sans-serif; font-size: 2.5rem; line-height: 1; margin-bottom: 8px; }
        .rank-1 .rank-badge { color: var(--gold); }
        .rank-2 .rank-badge { color: #aaa; }
        .rank-3 .rank-badge { color: #cd7f32; }
        .podium-theater { font-size: 1rem; font-weight: 700; margin-bottom: 4px; }
        .podium-city { font-size: 0.78rem; color: var(--muted); margin-bottom: 16px; }
        .occupancy-pct { font-family: 'Bebas Neue', sans-serif; font-size: 2.8rem; color: var(--gold); line-height: 1; margin-bottom: 4px; }
        .rank-2 .occupancy-pct { color: #bbb; }
        .rank-3 .occupancy-pct { color: #cd7f32; }
        .occupancy-lbl { font-size: 0.7rem; color: var(--muted); text-transform: uppercase; letter-spacing: 1px; margin-bottom: 16px; }
        .progress-bar-wrap { background: #2a2a2a; border-radius: 20px; height: 8px; overflow: hidden; }
        .progress-bar { height: 100%; border-radius: 20px; transition: width 0.6s ease; }
        .rank-1 .progress-bar { background: var(--gold); }
        .rank-2 .progress-bar { background: #888; }
        .rank-3 .progress-bar { background: #cd7f32; }
        .podium-stats { display: flex; justify-content: center; gap: 20px; margin-top: 14px; font-size: 0.75rem; color: var(--muted); }
        .podium-stats span strong { color: var(--text); }

        .empty { padding: 48px 20px; text-align: center; color: var(--muted); }
        .empty-icon { font-size: 2.5rem; margin-bottom: 12px; }
        .prompt-msg { padding: 48px 20px; text-align: center; color: var(--muted); font-size: 0.88rem; }
        .prompt-icon { font-size: 2.5rem; margin-bottom: 12px; }
        .msg-error { color: var(--danger); font-size: 0.85rem; margin-top: 8px; }
    </style>
</head>
<body>
<form id="form1" runat="server">

    <div class="sidebar">
        <div class="sidebar-logo">
            <div class="logo-img-wrap">
                <img src="../Image/Logo/kumaricinemas.png" alt="Kumari Cinemas"
                     onerror="this.parentElement.style.display='none'; document.getElementById('logoFallback').style.display='flex';" />
            </div>
            <div class="logo-fallback" id="logoFallback" style="display:none;">
                <div class="brand">KUMARI</div><div class="sub">Cinemas</div>
            </div>
            <div class="role-tag">Admin Panel</div>
        </div>
        <nav class="sidebar-nav">
            <div class="nav-section">Main</div>
            <a class="nav-item" href="Dashboard.aspx"><span class="icon"><i class="fa-solid fa-chart-line"></i></span> Dashboard</a>
            <div class="nav-section">Manage</div>
            <a class="nav-item" href="Movies.aspx"><span class="icon"><i class="fa-solid fa-film"></i></span> Movies</a>
            <a class="nav-item" href="Theater.aspx"><span class="icon"><i class="fa-solid fa-building"></i></span> Theaters</a>
            <a class="nav-item" href="Halls.aspx"><span class="icon"><i class="fa-solid fa-couch"></i></span> Halls</a>
            <a class="nav-item" href="Shows.aspx"><span class="icon"><i class="fa-solid fa-calendar"></i></span> Shows</a>
            <a class="nav-item" href="Pricing.aspx"><span class="icon"><i class="fa-solid fa-dollar-sign"></i></span> Pricing</a>
            <a class="nav-item" href="Tickets.aspx"><span class="icon"><i class="fa-solid fa-ticket"></i></span> Tickets</a>
            <div class="nav-section">Reports</div>
            <a class="nav-item" href="Bookings.aspx"><span class="icon"><i class="fa-solid fa-receipt"></i></span> Bookings</a>
            <a class="nav-item" href="Users.aspx"><span class="icon"><i class="fa-solid fa-users"></i></span> Users</a>
            <div class="nav-section">Complex Reports</div>
            <a class="nav-item" href="ComplexUserTicket.aspx"><span class="icon"><i class="fa-solid fa-user"></i></span> User Tickets</a>
            <a class="nav-item" href="ComplexTheaterMovies.aspx"><span class="icon"><i class="fa-solid fa-building"></i></span> Theater Movies</a>
            <a class="nav-item active" href="ComplexOccupancy.aspx"><span class="icon"><i class="fa-solid fa-chart-pie"></i></span> Occupancy</a>
        </nav>
        <div class="sidebar-footer">
            <div class="admin-info">
                <div class="avatar"><asp:Literal ID="litAvatar" runat="server" /></div>
                <div>
                    <div class="admin-name"><asp:Literal ID="litName" runat="server" /></div>
                    <div class="admin-role">Administrator</div>
                </div>
            </div>
            <asp:LinkButton ID="btnLogout" runat="server" CssClass="logout-btn" OnClick="btnLogout_Click" Text="Sign Out" />
        </div>
    </div>

    <div class="main">
        <div class="topbar">
            <div>
                <div class="page-title">Occupancy Report</div>
                <div class="page-sub">Top 3 theaters by seat occupancy % for a selected movie</div>
            </div>
        </div>

        <div class="content">

            <div class="panel">
                <div class="panel-header"><div class="panel-title"><i class="fa-solid fa-clapperboard" style="margin-right:6px;"></i> Select a Movie</div></div>
                <div class="panel-body">
                    <div class="selector-row">
                        <div class="field">
                            <label>Movie</label>
                            <asp:DropDownList ID="ddlMovies" runat="server">
                                <asp:ListItem Value="" Text="-- Select a movie --" />
                            </asp:DropDownList>
                        </div>
                        <asp:Button ID="btnSearch" runat="server" Text="View Occupancy" CssClass="btn-primary" OnClick="btnSearch_Click" />
                    </div>
                    <asp:Label ID="lblError" runat="server" CssClass="msg-error" Visible="false" />
                </div>
            </div>

            <asp:Panel ID="pnlResults" runat="server" Visible="false">

                <!-- Movie info -->
                <div class="movie-card">
                    <asp:Literal ID="litPosterHtml" runat="server" />
                    <div class="movie-details">
                        <div class="movie-title-lg"><asp:Literal ID="litMovieTitle" runat="server" /></div>
                        <div class="movie-meta">
                            <span><i class="fa-solid fa-masks-theater" style="margin-right:4px;"></i><asp:Literal ID="litGenre" runat="server" /></span>
                            <span><i class="fa-solid fa-globe" style="margin-right:4px;"></i><asp:Literal ID="litLanguage" runat="server" /></span>
                            <span><i class="fa-regular fa-clock" style="margin-right:4px;"></i><asp:Literal ID="litDuration" runat="server" /> min</span>
                        </div>
                    </div>
                </div>

                <div class="note-box">
                    <i class="fa-solid fa-thumbtack" style="margin-right:6px; color:var(--gold);"></i><strong>Note:</strong> Occupancy % is calculated as <strong>paid tickets ÷ hall capacity × 100</strong>. Only bookings with payment status <strong>PAID</strong> are counted. Rankings are aggregated across all shows of this movie per theater.
                </div>

                <!-- Podium -->
                <asp:Panel ID="pnlPodium" runat="server">
                    <asp:Literal ID="litPodiumHtml" runat="server" />
                </asp:Panel>

                <asp:Panel ID="pnlEmpty" runat="server" CssClass="empty" Visible="false">
                    <div class="empty-icon"><i class="fa-solid fa-chart-bar" style="font-size:2.5rem; color:var(--muted);"></i></div>
                    <div>No paid bookings found for this movie yet.</div>
                </asp:Panel>

            </asp:Panel>

            <asp:Panel ID="pnlPrompt" runat="server" Visible="true">
                <div class="prompt-msg">
                    <div class="prompt-icon"><i class="fa-solid fa-arrow-pointer" style="font-size:2.5rem; color:var(--muted);"></i></div>
                    <div>Select a movie above and click <strong style="color:var(--gold);">View Occupancy</strong> to see the top 3 theaters by seat fill rate.</div>
                </div>
            </asp:Panel>

        </div>
    </div>

</form>
</body>
</html>
