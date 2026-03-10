<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="KumariCinema.Admin.Dashboard" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Admin Dashboard</title>
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet"/>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }

        :root {
            --bg: #0d0d0d;
            --surface: #161616;
            --surface2: #1f1f1f;
            --border: #2a2a2a;
            --gold: #e8b400;
            --gold-dim: #a07d00;
            --text: #f0f0f0;
            --muted: #666;
            --danger: #e84040;
            --success: #40c070;
        }

        html, body { width: 100%; height: 100%; overflow-x: hidden; }
        body { font-family: 'DM Sans', sans-serif; background: var(--bg); color: var(--text); min-height: 100vh; }
        form { display: flex; min-height: 100vh; width: 100%; }

        /* ── SIDEBAR ── */
        .sidebar {
            width: 240px; min-height: 100vh; background: var(--surface);
            border-right: 1px solid var(--border); display: flex;
            flex-direction: column; position: fixed; top: 0; left: 0; bottom: 0;
        }

        /* LOGO AREA */
        .sidebar-logo {
            padding: 20px 20px 16px;
            border-bottom: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 10px;
        }

        .logo-img-wrap {
            width: 140px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .logo-img-wrap img {
            width: 100%;
            height: auto;
            object-fit: contain;
            display: block;
            border-radius: 8px;
        }

        /* Fallback if image missing */
        .logo-fallback {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 2px;
        }
        .logo-fallback .brand {
            font-family: 'Bebas Neue', sans-serif;
            font-size: 1.5rem;
            color: var(--gold);
            letter-spacing: 3px;
            line-height: 1;
        }
        .logo-fallback .sub {
            font-size: 0.62rem;
            color: var(--muted);
            letter-spacing: 3px;
            text-transform: uppercase;
        }

        .role-tag {
            font-size: 0.65rem;
            color: var(--muted);
            letter-spacing: 2px;
            text-transform: uppercase;
            background: rgba(232,180,0,0.07);
            border: 1px solid rgba(232,180,0,0.15);
            border-radius: 20px;
            padding: 3px 10px;
        }

        .sidebar-nav { padding: 16px 0; flex: 1; }
        .nav-section { padding: 10px 20px 4px; font-size: 0.65rem; color: var(--muted); letter-spacing: 2px; text-transform: uppercase; }
        .nav-item {
            display: flex; align-items: center; gap: 12px; padding: 10px 24px;
            color: #999; text-decoration: none; font-size: 0.88rem; font-weight: 500;
            transition: all 0.15s; border-left: 3px solid transparent;
        }
        .nav-item:hover { color: var(--text); background: var(--surface2); }
        .nav-item.active { color: var(--gold); border-left-color: var(--gold); background: rgba(232,180,0,0.06); }
        .nav-item .icon { font-size: 1rem; width: 18px; text-align: center; }

        .sidebar-footer { padding: 16px 24px; border-top: 1px solid var(--border); }
        .admin-info { display: flex; align-items: center; gap: 10px; margin-bottom: 12px; }
        .avatar {
            width: 34px; height: 34px; border-radius: 50%; background: var(--gold);
            color: #111; display: flex; align-items: center; justify-content: center;
            font-weight: 700; font-size: 0.85rem;
        }
        .admin-name { font-size: 0.85rem; font-weight: 600; }
        .admin-role { font-size: 0.72rem; color: var(--muted); }
        .logout-btn {
            display: block; width: 100%; padding: 8px; background: transparent;
            border: 1px solid var(--border); border-radius: 5px; color: var(--muted);
            font-size: 0.82rem; cursor: pointer; text-align: center; text-decoration: none;
            transition: all 0.15s; font-family: 'DM Sans', sans-serif;
        }
        .logout-btn:hover { border-color: var(--danger); color: var(--danger); }

        /* ── MAIN ── */
        .main { margin-left: 240px; flex: 1; min-width: 0; width: calc(100% - 240px); display: flex; flex-direction: column; }
        .topbar {
            padding: 20px 32px; border-bottom: 1px solid var(--border);
            display: flex; align-items: center; justify-content: space-between; background: var(--surface);
        }
        .page-title { font-family: 'Bebas Neue', sans-serif; font-size: 1.8rem; letter-spacing: 2px; }
        .page-sub { font-size: 0.82rem; color: var(--muted); margin-top: 2px; }
        .topbar-right { display: flex; align-items: center; gap: 12px; }
        .date-badge {
            padding: 6px 14px; background: var(--surface2);
            border: 1px solid var(--border); border-radius: 20px;
            font-size: 0.8rem; color: var(--muted);
        }

        .content { padding: 32px; flex: 1; }

        .stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; margin-bottom: 32px; }
        .stat-card {
            background: var(--surface); border: 1px solid var(--border);
            border-radius: 10px; padding: 22px; position: relative;
            overflow: hidden; transition: border-color 0.2s;
        }
        .stat-card:hover { border-color: var(--gold-dim); }
        .stat-card::before {
            content: ''; position: absolute; top: 0; left: 0; right: 0;
            height: 2px; background: var(--gold); opacity: 0; transition: opacity 0.2s;
        }
        .stat-card:hover::before { opacity: 1; }
        .stat-icon { font-size: 1.4rem; margin-bottom: 12px; display: block; }
        .stat-value { font-family: 'Bebas Neue', sans-serif; font-size: 2.2rem; color: var(--gold); letter-spacing: 1px; line-height: 1; }
        .stat-label { font-size: 0.78rem; color: var(--muted); margin-top: 4px; text-transform: uppercase; letter-spacing: 1px; }

        .two-col { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 24px; }
        .panel { background: var(--surface); border: 1px solid var(--border); border-radius: 10px; overflow: hidden; }
        .panel-header { padding: 16px 20px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; }
        .panel-title { font-size: 0.88rem; font-weight: 600; letter-spacing: 0.5px; }
        .panel-link { font-size: 0.78rem; color: var(--gold); text-decoration: none; }
        .panel-link:hover { text-decoration: underline; }

        table { width: 100%; border-collapse: collapse; font-size: 0.84rem; }
        th { padding: 10px 20px; text-align: left; font-size: 0.72rem; color: var(--muted); text-transform: uppercase; letter-spacing: 1px; font-weight: 500; border-bottom: 1px solid var(--border); }
        td { padding: 12px 20px; border-bottom: 1px solid #1a1a1a; color: #ccc; }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: var(--surface2); color: var(--text); }

        .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 0.72rem; font-weight: 600; }
        .badge-confirmed { background: rgba(64,192,112,0.15); color: var(--success); }
        .badge-pending   { background: rgba(232,180,0,0.15);  color: var(--gold); }
        .badge-cancelled { background: rgba(232,64,64,0.15);  color: var(--danger); }

        .actions-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; padding: 20px; }
        .action-btn {
            display: flex; flex-direction: column; align-items: center; gap: 8px;
            padding: 16px 10px; background: var(--surface2); border: 1px solid var(--border);
            border-radius: 8px; text-decoration: none; color: #aaa; font-size: 0.78rem;
            text-align: center; transition: all 0.15s;
        }
        .action-btn:hover { border-color: var(--gold); color: var(--gold); background: rgba(232,180,0,0.05); }
        .action-btn .action-icon { font-size: 1.4rem; }

        .empty { padding: 40px 20px; text-align: center; color: var(--muted); font-size: 0.85rem; }
        .full-panel { margin-bottom: 24px; }
    </style>
</head>
<body>
<form id="form1" runat="server">

    <!-- SIDEBAR -->
    <div class="sidebar">
        <div class="sidebar-logo">
            <div class="logo-img-wrap">
                <img src="../Image/Logo/kumaricinemas.png" alt="Kumari Cinemas"
                     onerror="this.parentElement.style.display='none'; document.getElementById('logoFallback').style.display='flex';" />
            </div>
            <div class="logo-fallback" id="logoFallback" style="display:none;">
                <div class="brand">KUMARI</div>
                <div class="sub">Cinemas</div>
            </div>
            <div class="role-tag">Admin Panel</div>
        </div>

        <nav class="sidebar-nav">
            <div class="nav-section">Main</div>
            <a class="nav-item active" href="Dashboard.aspx"><span class="icon">📊</span> Dashboard</a>
            <div class="nav-section">Manage</div>
            <a class="nav-item" href="Movies.aspx"><span class="icon">🎥</span> Movies</a>
            <a class="nav-item" href="Theater.aspx"><span class="icon">🏛️</span> Theaters</a>
            <a class="nav-item" href="Halls.aspx"><span class="icon">🪑</span> Halls</a>
            <a class="nav-item" href="Shows.aspx"><span class="icon">📅</span> Shows</a>
            <a class="nav-item" href="Pricing.aspx"><span class="icon">💰</span> Pricing</a>
            <div class="nav-section">Reports</div>
            <a class="nav-item" href="Booking.aspx"><span class="icon">🎟️</span> Bookings</a>
            <a class="nav-item" href="Users.aspx"><span class="icon">👥</span> Users</a>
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

    <!-- MAIN -->
    <div class="main">
        <div class="topbar">
            <div>
                <div class="page-title">Dashboard</div>
                <div class="page-sub">Welcome back, <asp:Literal ID="litWelcome" runat="server" /></div>
            </div>
            <div class="topbar-right">
                <div class="date-badge"><asp:Literal ID="litDate" runat="server" /></div>
            </div>
        </div>

        <div class="content">

            <div class="stats-grid">
                <div class="stat-card">
                    <span class="stat-icon">🎥</span>
                    <div class="stat-value"><asp:Literal ID="litMovies" runat="server" Text="0" /></div>
                    <div class="stat-label">Total Movies</div>
                </div>
                <div class="stat-card">
                    <span class="stat-icon">🏛️</span>
                    <div class="stat-value"><asp:Literal ID="litTheaters" runat="server" Text="0" /></div>
                    <div class="stat-label">Theaters</div>
                </div>
                <div class="stat-card">
                    <span class="stat-icon">🎟️</span>
                    <div class="stat-value"><asp:Literal ID="litBookings" runat="server" Text="0" /></div>
                    <div class="stat-label">Total Bookings</div>
                </div>
                <div class="stat-card">
                    <span class="stat-icon">👥</span>
                    <div class="stat-value"><asp:Literal ID="litUsers" runat="server" Text="0" /></div>
                    <div class="stat-label">Registered Users</div>
                </div>
            </div>

            <div class="two-col">
                <div class="panel">
                    <div class="panel-header">
                        <div class="panel-title">🎟️ Recent Bookings</div>
                        <a class="panel-link" href="Bookings.aspx">View all →</a>
                    </div>
                    <asp:Repeater ID="rptBookings" runat="server">
                        <HeaderTemplate><table><tr><th>ID</th><th>User</th><th>Date</th><th>Status</th></tr></HeaderTemplate>
                        <ItemTemplate>
                            <tr>
                                <td>#<%# Eval("BOOKINGID") %></td>
                                <td><%# Eval("USERNAME") %></td>
                                <td><%# Eval("BOOKINGDATE", "{0:dd MMM}") %></td>
                                <td><span class='badge badge-<%# Eval("BOOKINGSTATUS").ToString().ToLower() %>'><%# Eval("BOOKINGSTATUS") %></span></td>
                            </tr>
                        </ItemTemplate>
                        <FooterTemplate></table></FooterTemplate>
                    </asp:Repeater>
                    <asp:Panel ID="pnlNoBookings" runat="server" CssClass="empty">No bookings yet.</asp:Panel>
                </div>

                <div class="panel">
                    <div class="panel-header">
                        <div class="panel-title">⚡ Quick Actions</div>
                    </div>
                    <div class="actions-grid">
                        <a class="action-btn" href="Movies.aspx"><span class="action-icon">🎥</span> Add Movie</a>
                        <a class="action-btn" href="Theaters.aspx"><span class="action-icon">🏛️</span> Add Theater</a>
                        <a class="action-btn" href="Halls.aspx"><span class="action-icon">🪑</span> Add Hall</a>
                        <a class="action-btn" href="Shows.aspx"><span class="action-icon">📅</span> Add Show</a>
                        <a class="action-btn" href="Pricing.aspx"><span class="action-icon">💰</span> Set Pricing</a>
                        <a class="action-btn" href="Users.aspx"><span class="action-icon">👥</span> View Users</a>
                    </div>
                </div>
            </div>

            <div class="panel full-panel">
                <div class="panel-header">
                    <div class="panel-title">🎬 Now Showing</div>
                    <a class="panel-link" href="Shows.aspx">Manage shows →</a>
                </div>
                <asp:Repeater ID="rptShows" runat="server">
                    <HeaderTemplate><table><tr><th>Movie</th><th>Theater</th><th>Hall</th><th>Date</th><th>Time</th><th>Pricing</th></tr></HeaderTemplate>
                    <ItemTemplate>
                        <tr>
                            <td><%# Eval("TITLE") %></td>
                            <td><%# Eval("THEATERNAME") %></td>
                            <td>Hall <%# Eval("HALLNO") %></td>
                            <td><%# Eval("SHOWDATE", "{0:dd MMM yyyy}") %></td>
                            <td><%# Eval("SHOWTIME", "{0:hh\\:mm}") %></td>
                            <td><span class="badge badge-pending"><%# Eval("PRICINGTYPE") %></span></td>
                        </tr>
                    </ItemTemplate>
                    <FooterTemplate></table></FooterTemplate>
                </asp:Repeater>
                <asp:Panel ID="pnlNoShows" runat="server" CssClass="empty">No shows scheduled.</asp:Panel>
            </div>

        </div>
    </div>

</form>
</body>
</html>
