<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Bookings.aspx.cs" Inherits="KumariCinema.Admin.Bookings" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Bookings</title>
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet"/>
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

        .sidebar { width: 240px; min-height: 100vh; background: var(--surface); border-right: 1px solid var(--border); display: flex; flex-direction: column; position: fixed; top: 0; left: 0; bottom: 0; }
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
        .nav-item .icon { font-size: 1rem; width: 18px; text-align: center; }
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
        .panel-title { font-size: 0.88rem; font-weight: 600; letter-spacing: 0.5px; }
        .total-badge { font-size: 0.78rem; color: var(--muted); background: var(--surface2); border: 1px solid var(--border); border-radius: 20px; padding: 3px 12px; }

        table { width: 100%; border-collapse: collapse; font-size: 0.84rem; }
        th { padding: 10px 16px; text-align: left; font-size: 0.72rem; color: var(--muted); text-transform: uppercase; letter-spacing: 1px; font-weight: 500; border-bottom: 1px solid var(--border); }
        td { padding: 11px 16px; border-bottom: 1px solid #1a1a1a; color: #ccc; vertical-align: middle; }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: var(--surface2); }

        .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 0.72rem; font-weight: 600; }
        .badge-confirmed  { background: rgba(64,192,112,0.15); color: var(--success); }
        .badge-pending    { background: rgba(232,180,0,0.15);  color: var(--gold); }
        .badge-cancelled  { background: rgba(232,64,64,0.15);  color: var(--danger); }
        .badge-paid       { background: rgba(64,192,112,0.15); color: var(--success); }
        .badge-unpaid     { background: rgba(232,64,64,0.15);  color: var(--danger); }

        .booking-id { font-family: 'Bebas Neue', sans-serif; font-size: 1rem; color: var(--gold); letter-spacing: 1px; }
        .user-name  { font-weight: 600; color: #fff; }
        .user-email { font-size: 0.75rem; color: var(--muted); margin-top: 1px; }

        .empty { padding: 40px 20px; text-align: center; color: var(--muted); font-size: 0.85rem; }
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
            <a class="nav-item" href="Dashboard.aspx"><span class="icon">📊</span> Dashboard</a>
            <div class="nav-section">Manage</div>
            <a class="nav-item" href="Movies.aspx"><span class="icon">🎥</span> Movies</a>
            <a class="nav-item" href="Theaters.aspx"><span class="icon">🏛️</span> Theaters</a>
            <a class="nav-item" href="Halls.aspx"><span class="icon">🪑</span> Halls</a>
            <a class="nav-item" href="Shows.aspx"><span class="icon">📅</span> Shows</a>
            <a class="nav-item" href="Pricing.aspx"><span class="icon">💰</span> Pricing</a>
            <div class="nav-section">Reports</div>
            <a class="nav-item active" href="Bookings.aspx"><span class="icon">🎟️</span> Bookings</a>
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

    <div class="main">
        <div class="topbar">
            <div>
                <div class="page-title">Bookings</div>
                <div class="page-sub">All customer bookings across all shows</div>
            </div>
        </div>

        <div class="content">
            <div class="panel">
                <div class="panel-header">
                    <div class="panel-title">🎟️ All Bookings</div>
                    <span class="total-badge">Total: <asp:Literal ID="litTotal" runat="server" Text="0" /></span>
                </div>

                <asp:Repeater ID="rptBookings" runat="server">
                    <HeaderTemplate>
                        <table>
                            <tr>
                                <th>#</th>
                                <th>Customer</th>
                                <th>Movie</th>
                                <th>Theater / Hall</th>
                                <th>Show Date</th>
                                <th>Show Time</th>
                                <th>Booked On</th>
                                <th>Status</th>
                                <th>Payment</th>
                            </tr>
                    </HeaderTemplate>
                    <ItemTemplate>
                        <tr>
                            <td><span class="booking-id">#<%# Eval("BOOKINGID") %></span></td>
                            <td>
                                <div class="user-name"><%# Eval("USERFIRSTNAME") %> <%# Eval("USERLASTNAME") %></div>
                                <div class="user-email"><%# Eval("USEREMAIL") %></div>
                            </td>
                            <td><strong style="color:#fff;"><%# Eval("TITLE") %></strong></td>
                            <td>
                                <%# Eval("THEATERNAME") %><br/>
                                <span style="font-size:0.75rem;color:var(--muted);">Hall <%# Eval("HALLNO") %></span>
                            </td>
                            <td><%# Eval("SHOWDATE", "{0:dd MMM yyyy}") %></td>
                            <td><%# Eval("SHOWTIME") %></td>
                            <td><%# Eval("BOOKINGDATE", "{0:dd MMM yyyy}") %></td>
                            <td>
                                <span class='badge badge-<%# Eval("BOOKINGSTATUS").ToString().ToLower() %>'>
                                    <%# Eval("BOOKINGSTATUS") %>
                                </span>
                            </td>
                            <td>
                                <span class='badge <%# Eval("PAYMENTSTATUS").ToString().ToLower() == "paid" ? "badge-paid" : "badge-unpaid" %>'>
                                    <%# Eval("PAYMENTSTATUS") %>
                                </span>
                            </td>
                        </tr>
                    </ItemTemplate>
                    <FooterTemplate></table></FooterTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlEmpty" runat="server" CssClass="empty">No bookings yet.</asp:Panel>
            </div>
        </div>
    </div>

</form>
</body>
</html>
