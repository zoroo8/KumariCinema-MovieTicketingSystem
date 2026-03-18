<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ComplexUserTicket.aspx.cs" Inherits="KumariCinema.Admin.ComplexUserTicket" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - User Tickets Report</title>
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
        .panel-title { font-size: 0.88rem; font-weight: 600; letter-spacing: 0.5px; }
        .panel-body { padding: 24px; }

        .selector-row { display: flex; align-items: flex-end; gap: 16px; }
        .selector-row .field { flex: 1; }
        label { display: block; color: #aaa; font-size: 0.78rem; margin-bottom: 6px; letter-spacing: 0.5px; text-transform: uppercase; }
        select { width: 100%; padding: 10px 14px; background: #222; border: 1px solid #444; border-radius: 5px; color: #fff; font-size: 0.9rem; outline: none; font-family: 'DM Sans', sans-serif; }
        select:focus { border-color: var(--gold); }
        select option { background: #222; }
        .btn-primary { padding: 10px 24px; background: var(--gold); color: #111; border: none; border-radius: 5px; font-size: 0.9rem; font-weight: 700; cursor: pointer; font-family: 'DM Sans', sans-serif; white-space: nowrap; }
        .btn-primary:hover { background: var(--gold-dim); }

        .user-card { background: var(--surface2); border: 1px solid var(--border); border-radius: 10px; padding: 20px 24px; margin-bottom: 24px; display: flex; align-items: center; gap: 20px; }
        .user-avatar-lg { width: 52px; height: 52px; border-radius: 50%; background: var(--gold); color: #111; display: flex; align-items: center; justify-content: center; font-family: 'Bebas Neue', sans-serif; font-size: 1.5rem; flex-shrink: 0; }
        .user-details { flex: 1; }
        .user-fullname { font-size: 1.1rem; font-weight: 600; margin-bottom: 4px; }
        .user-meta { font-size: 0.8rem; color: var(--muted); display: flex; gap: 16px; flex-wrap: wrap; }
        .stat-pills { display: flex; gap: 12px; flex-shrink: 0; }
        .stat-pill { background: rgba(232,180,0,0.08); border: 1px solid rgba(232,180,0,0.2); border-radius: 8px; padding: 8px 16px; text-align: center; }
        .stat-pill .num { font-family: 'Bebas Neue', sans-serif; font-size: 1.4rem; color: var(--gold); line-height: 1; }
        .stat-pill .lbl { font-size: 0.65rem; color: var(--muted); text-transform: uppercase; letter-spacing: 1px; margin-top: 2px; }

        .date-range-badge { display: inline-flex; align-items: center; gap: 8px; background: rgba(232,180,0,0.06); border: 1px solid rgba(232,180,0,0.15); border-radius: 20px; padding: 4px 14px; font-size: 0.75rem; color: #bbb; }
        .total-badge { font-size: 0.78rem; color: var(--muted); background: var(--surface2); border: 1px solid var(--border); border-radius: 20px; padding: 3px 12px; }

        table { width: 100%; border-collapse: collapse; font-size: 0.84rem; }
        th { padding: 10px 16px; text-align: left; font-size: 0.72rem; color: var(--muted); text-transform: uppercase; letter-spacing: 1px; font-weight: 500; border-bottom: 1px solid var(--border); }
        td { padding: 12px 16px; border-bottom: 1px solid #1a1a1a; color: #ccc; vertical-align: middle; }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: var(--surface2); }

        .seat-badge { display: inline-block; background: rgba(232,180,0,0.1); color: var(--gold); border-radius: 6px; padding: 3px 10px; font-family: 'Bebas Neue', sans-serif; font-size: 1rem; letter-spacing: 1px; }
        .movie-title { font-weight: 600; color: var(--text); }
        .movie-sub { font-size: 0.75rem; color: var(--muted); margin-top: 2px; }
        .venue-name { color: var(--text); }
        .venue-sub { font-size: 0.75rem; color: var(--muted); margin-top: 2px; }
        .hall-badge { display: inline-block; background: rgba(255,255,255,0.06); color: #bbb; border-radius: 4px; padding: 2px 8px; font-size: 0.72rem; }

        .status-paid      { display:inline-block; background:rgba(64,192,112,0.12); color:var(--success); border-radius:20px; padding:3px 10px; font-size:0.75rem; font-weight:600; }
        .status-pending   { display:inline-block; background:rgba(232,180,0,0.12);  color:var(--gold);    border-radius:20px; padding:3px 10px; font-size:0.75rem; font-weight:600; }
        .status-cancelled { display:inline-block; background:rgba(232,64,64,0.12);  color:var(--danger);  border-radius:20px; padding:3px 10px; font-size:0.75rem; font-weight:600; }
        .status-confirmed { display:inline-block; background:rgba(64,192,112,0.12); color:var(--success); border-radius:20px; padding:3px 10px; font-size:0.75rem; font-weight:600; }

        .empty { padding: 48px 20px; text-align: center; color: var(--muted); font-size: 0.88rem; }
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
            <a class="nav-item active" href="ComplexUserTicket.aspx"><span class="icon"><i class="fa-solid fa-user"></i></span> User Tickets</a>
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
                <div class="page-title">User Tickets Report</div>
                <div class="page-sub">View all tickets purchased by a user in the last 6 months</div>
            </div>
        </div>

        <div class="content">

            <div class="panel">
                <div class="panel-header">
                    <div class="panel-title"><i class="fa-solid fa-user" style="margin-right:6px;"></i> Select a User</div>
                </div>
                <div class="panel-body">
                    <div class="selector-row">
                        <div class="field">
                            <label>Customer</label>
                            <asp:DropDownList ID="ddlUsers" runat="server">
                                <asp:ListItem Value="" Text="-- Select a customer --" />
                            </asp:DropDownList>
                        </div>
                        <asp:Button ID="btnSearch" runat="server" Text="View Tickets" CssClass="btn-primary" OnClick="btnSearch_Click" />
                    </div>
                    <asp:Label ID="lblError" runat="server" CssClass="msg-error" Visible="false" />
                </div>
            </div>

            <asp:Panel ID="pnlResults" runat="server" Visible="false">

                <div class="user-card">
                    <div class="user-avatar-lg">
                        <asp:Literal ID="litUserInitial" runat="server" />
                    </div>
                    <div class="user-details">
                        <div class="user-fullname"><asp:Literal ID="litUserFullName" runat="server" /></div>
                        <div class="user-meta">
                            <span><i class="fa-solid fa-envelope" style="margin-right:4px;"></i><asp:Literal ID="litUserEmail" runat="server" /></span>
                            <span><i class="fa-solid fa-phone" style="margin-right:4px;"></i><asp:Literal ID="litUserPhone" runat="server" /></span>
                            <span><i class="fa-solid fa-location-dot" style="margin-right:4px;"></i><asp:Literal ID="litUserAddress" runat="server" /></span>
                        </div>
                    </div>
                    <div class="stat-pills">
                        <div class="stat-pill">
                            <div class="num"><asp:Literal ID="litTicketCount" runat="server" /></div>
                            <div class="lbl">Tickets</div>
                        </div>
                        <div class="stat-pill">
                            <div class="num"><asp:Literal ID="litTotalSpent" runat="server" /></div>
                            <div class="lbl">Rs. Spent</div>
                        </div>
                    </div>
                </div>

                <div class="panel">
                    <div class="panel-header">
                        <div class="panel-title">🎫 Tickets — Last 6 Months</div>
                        <div style="display:flex;align-items:center;gap:12px;">
                            <span class="date-range-badge"><i class="fa-solid fa-calendar" style="margin-right:6px;"></i><asp:Literal ID="litDateRange" runat="server" /></span>
                            <span class="total-badge">Total: <asp:Literal ID="litTotal" runat="server" Text="0" /></span>
                        </div>
                    </div>

                    <%-- Panel wrapping the repeater so we can show/hide it --%>
                    <asp:Panel ID="pnlTickets" runat="server" Visible="false">
                        <asp:Repeater ID="rptTickets" runat="server">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <th>Ticket #</th>
                                        <th>Seat</th>
                                        <th>Movie</th>
                                        <th>Venue</th>
                                        <th>Show Date</th>
                                        <th>Time</th>
                                        <th>Booked On</th>
                                        <th>Booking Status</th>
                                        <th>Payment</th>
                                    </tr>
                            </HeaderTemplate>
                            <ItemTemplate>
                                <tr>
                                    <td style="color:var(--muted);font-size:0.8rem;">#<%# Eval("TICKETID") %></td>
                                    <td><span class="seat-badge"><%# Eval("SEATNO") %></span></td>
                                    <td>
                                        <div class="movie-title"><%# Eval("TITLE") %></div>
                                        <div class="movie-sub"><%# Eval("GENRE") %> · <%# Eval("LANGUAGE") %></div>
                                    </td>
                                    <td>
                                        <div class="venue-name"><%# Eval("THEATERNAME") %></div>
                                        <div class="venue-sub">
                                            <span class="hall-badge">Hall <%# Eval("HALLNO") %></span>
                                            &nbsp;<%# Eval("THEATERCITY") %>
                                        </div>
                                    </td>
                                    <td><%# Eval("SHOWDATE") != DBNull.Value ? Convert.ToDateTime(Eval("SHOWDATE")).ToString("dd MMM yyyy") : "—" %></td>
                                    <td><%# Eval("SHOWTIME") %></td>
                                    <td style="font-size:0.78rem;color:var(--muted);"><%# Eval("BOOKINGDATE") != DBNull.Value ? Convert.ToDateTime(Eval("BOOKINGDATE")).ToString("dd MMM yyyy") : "—" %></td>
                                    <td><%# GetBookingStatusBadge(Eval("BOOKINGSTATUS")) %></td>
                                    <td><%# GetPaymentStatusBadge(Eval("PAYMENTSTATUS")) %></td>
                                </tr>
                            </ItemTemplate>
                            <FooterTemplate></table></FooterTemplate>
                        </asp:Repeater>
                    </asp:Panel>

                    <asp:Panel ID="pnlEmpty" runat="server" CssClass="empty" Visible="false">
                        <div class="empty-icon"><i class="fa-solid fa-ticket" style="font-size:2.5rem; color:var(--muted);"></i></div>
                        <div>No tickets found for this user in the last 6 months.</div>
                    </asp:Panel>
                </div>

            </asp:Panel>

            <asp:Panel ID="pnlPrompt" runat="server" Visible="true">
                <div class="prompt-msg">
                    <div class="prompt-icon"><i class="fa-solid fa-arrow-pointer" style="font-size:2.5rem; color:var(--muted);"></i></div>
                    <div>Select a customer above and click <strong style="color:var(--gold);">View Tickets</strong> to see their booking history.</div>
                </div>
            </asp:Panel>

        </div>
    </div>

</form>
</body>
</html>
