<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="KumariCinema.Admin.Dashboard" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Dashboard</title>
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.1/chart.umd.min.js"></script>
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
        .sidebar {
            width: 240px; min-height: 100vh; height: 100vh;
            background: var(--surface); border-right: 1px solid var(--border);
            display: flex; flex-direction: column;
            position: fixed; top: 0; left: 0; bottom: 0; overflow-y: auto;
        }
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
        .topbar { padding: 20px 32px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; background: var(--surface); }
        .welcome { font-family: 'Bebas Neue', sans-serif; font-size: 1.8rem; letter-spacing: 2px; }
        .date { font-size: 0.82rem; color: var(--muted); margin-top: 2px; }
        .content { padding: 32px; flex: 1; }
        .stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; margin-bottom: 28px; }
        .stat-card { background: var(--surface); border: 1px solid var(--border); border-radius: 10px; padding: 20px 24px; display: flex; flex-direction: column; gap: 8px; transition: border-color 0.2s; }
        .stat-card:hover { border-color: rgba(232,180,0,0.3); }
        .stat-icon { font-size: 1.4rem; color: var(--gold); }
        .stat-label { font-size: 0.72rem; color: var(--muted); letter-spacing: 1.5px; text-transform: uppercase; }
        .stat-value { font-family: 'Bebas Neue', sans-serif; font-size: 2.4rem; color: var(--gold); letter-spacing: 2px; line-height: 1; }
        .two-col { display: grid; grid-template-columns: 1fr 1fr; gap: 24px; margin-bottom: 28px; }
        .panel { background: var(--surface); border: 1px solid var(--border); border-radius: 10px; overflow: hidden; margin-bottom: 28px; }
        .panel-header { padding: 16px 20px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; }
        .panel-title { font-size: 0.88rem; font-weight: 600; letter-spacing: 0.5px; }
        .panel-body { padding: 20px; }
        .chart-wrap { position: relative; height: 220px; }
        table { width: 100%; border-collapse: collapse; font-size: 0.84rem; }
        th { padding: 10px 16px; text-align: left; font-size: 0.72rem; color: var(--muted); text-transform: uppercase; letter-spacing: 1px; font-weight: 500; border-bottom: 1px solid var(--border); }
        td { padding: 10px 16px; border-bottom: 1px solid #1a1a1a; color: #ccc; vertical-align: middle; }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: var(--surface2); }
        .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 0.72rem; font-weight: 600; }
        .badge-confirmed { background: rgba(64,192,112,0.12); color: var(--success); }
        .badge-cancelled { background: rgba(232,64,64,0.12); color: var(--danger); }
        .badge-pending   { background: rgba(232,180,0,0.12); color: var(--gold); }
        .badge-movie { background: rgba(232,180,0,0.10); color: var(--gold); border-radius: 4px; padding: 2px 8px; font-size: 0.75rem; }
        .badge-hall  { background: rgba(255,255,255,0.06); color: #aaa; border-radius: 4px; padding: 2px 8px; font-size: 0.75rem; }
        .empty { padding: 32px 20px; text-align: center; color: var(--muted); font-size: 0.85rem; }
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
            <a class="nav-item active" href="Dashboard.aspx"><span class="icon"><i class="fa-solid fa-chart-line"></i></span> Dashboard</a>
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
            <a class="nav-item" href="ComplexOccupancy.aspx"><span class="icon"><i class="fa-solid fa-chart-pie"></i></span> Occupancy</a>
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
                <div class="welcome">Welcome back, <asp:Literal ID="litWelcome" runat="server" /></div>
                <div class="date"><asp:Literal ID="litDate" runat="server" /></div>
            </div>
        </div>

        <div class="content">

            <!-- STAT CARDS -->
            <div class="stats-grid">
                <div class="stat-card">
                    <span class="stat-icon"><i class="fa-solid fa-film"></i></span>
                    <div class="stat-label">Movies</div>
                    <div class="stat-value"><asp:Literal ID="litMovies" runat="server" Text="0" /></div>
                </div>
                <div class="stat-card">
                    <span class="stat-icon"><i class="fa-solid fa-building"></i></span>
                    <div class="stat-label">Theaters</div>
                    <div class="stat-value"><asp:Literal ID="litTheaters" runat="server" Text="0" /></div>
                </div>
                <div class="stat-card">
                    <span class="stat-icon"><i class="fa-solid fa-receipt"></i></span>
                    <div class="stat-label">Total Bookings</div>
                    <div class="stat-value"><asp:Literal ID="litBookings" runat="server" Text="0" /></div>
                </div>
                <div class="stat-card">
                    <span class="stat-icon"><i class="fa-solid fa-users"></i></span>
                    <div class="stat-label">Customers</div>
                    <div class="stat-value"><asp:Literal ID="litUsers" runat="server" Text="0" /></div>
                </div>
            </div>

            <!-- CHART + UPCOMING SHOWS -->
            <div class="two-col">
                <div class="panel">
                    <div class="panel-header">
                        <div class="panel-title"><i class="fa-solid fa-chart-bar" style="margin-right:6px;"></i> Bookings by Status</div>
                    </div>
                    <div class="panel-body">
                        <div class="chart-wrap">
                            <canvas id="bookingsChart"></canvas>
                        </div>
                    </div>
                </div>

                <div class="panel" style="margin-bottom:0;">
                    <div class="panel-header">
                        <div class="panel-title"><i class="fa-solid fa-calendar" style="margin-right:6px;"></i> Upcoming Shows</div>
                    </div>
                    <asp:Repeater ID="rptShows" runat="server">
                        <HeaderTemplate>
                            <table>
                                <tr><th>Movie</th><th>Venue</th><th>Date</th><th>Time</th></tr>
                        </HeaderTemplate>
                        <ItemTemplate>
                            <tr>
                                <td><span class="badge-movie"><%# Eval("TITLE") %></span></td>
                                <td><span class="badge-hall"><%# Eval("THEATERNAME") %> H<%# Eval("HALLNO") %></span></td>
                                <td style="font-size:0.8rem;"><%# Eval("SHOWDATE", "{0:dd MMM}") %></td>
                                <td style="font-size:0.8rem;color:var(--gold);"><%# Eval("SHOWTIME") %></td>
                            </tr>
                        </ItemTemplate>
                        <FooterTemplate></table></FooterTemplate>
                    </asp:Repeater>
                    <asp:Panel ID="pnlNoShows" runat="server" CssClass="empty">No upcoming shows.</asp:Panel>
                </div>
            </div>

            <!-- RECENT BOOKINGS -->
            <div class="panel">
                <div class="panel-header">
                    <div class="panel-title"><i class="fa-solid fa-clock-rotate-left" style="margin-right:6px;"></i> Recent Bookings</div>
                    <a href="Bookings.aspx" style="font-size:0.78rem;color:var(--gold);text-decoration:none;">View all →</a>
                </div>
                <asp:Repeater ID="rptBookings" runat="server">
                    <HeaderTemplate>
                        <table>
                            <tr><th>#</th><th>Customer</th><th>Date</th><th>Status</th></tr>
                    </HeaderTemplate>
                    <ItemTemplate>
                        <tr>
                            <td style="color:var(--muted);font-size:0.78rem;">#<%# Eval("BOOKINGID") %></td>
                            <td><strong style="color:#fff;"><%# Eval("USERNAME") %></strong></td>
                            <td style="font-size:0.82rem;"><%# Eval("BOOKINGDATE", "{0:dd MMM yyyy}") %></td>
                            <td><%# GetBookingBadge(Eval("BOOKINGSTATUS")) %></td>
                        </tr>
                    </ItemTemplate>
                    <FooterTemplate></table></FooterTemplate>
                </asp:Repeater>
                <asp:Panel ID="pnlNoBookings" runat="server" CssClass="empty">No bookings yet.</asp:Panel>
            </div>

        </div>
    </div>
</form>

<%-- Chart data injected server-side --%>
<asp:Literal ID="litChartScript" runat="server" />

<script>
    (function () {
        var ctx = document.getElementById('bookingsChart');
        if (!ctx || typeof _chartData === 'undefined') return;
        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: _chartData.labels,
                datasets: [{
                    label: 'Bookings',
                    data: _chartData.values,
                    backgroundColor: ['rgba(232,180,0,0.65)', 'rgba(64,192,112,0.65)', 'rgba(232,64,64,0.65)'],
                    borderColor:     ['rgba(232,180,0,1)',    'rgba(64,192,112,1)',    'rgba(232,64,64,1)'],
                    borderWidth: 1,
                    borderRadius: 6
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: {
                    x: {
                        ticks: { color: '#888', font: { family: 'DM Sans', size: 12 } },
                        grid:  { color: 'rgba(255,255,255,0.04)' }
                    },
                    y: {
                        beginAtZero: true,
                        ticks: { color: '#888', font: { family: 'DM Sans', size: 12 }, stepSize: 1 },
                        grid:  { color: 'rgba(255,255,255,0.04)' }
                    }
                }
            }
        });
    })();
</script>
</body>
</html>
