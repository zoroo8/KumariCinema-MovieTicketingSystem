<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Bookings.aspx.cs" Inherits="KumariCinema.Admin.Bookings" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Bookings</title>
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
        .sidebar::-webkit-scrollbar-thumb { background: #2a2a2a; border-radius: 2px; }
        .sidebar-logo { padding: 20px 20px 16px; border-bottom: 1px solid var(--border); display: flex; flex-direction: column; align-items: center; gap: 10px; }
        .logo-img-wrap { width: 140px; }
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
        .page-title { font-family: 'Bebas Neue', sans-serif; font-size: 1.8rem; letter-spacing: 2px; }
        .page-sub { font-size: 0.82rem; color: var(--muted); margin-top: 2px; }
        .content { padding: 32px; flex: 1; }

        /* IRL BOOKING FORM */
        .irl-toggle { display: flex; align-items: center; gap: 10px; padding: 13px 20px; background: rgba(232,180,0,0.06); border: 1px solid rgba(232,180,0,0.25); border-radius: 8px; cursor: pointer; margin-bottom: 24px; transition: background 0.15s; user-select: none; }
        .irl-toggle:hover { background: rgba(232,180,0,0.1); }
        .irl-toggle-icon { font-size: 1.1rem; }
        .irl-toggle-text { font-weight: 600; font-size: 0.9rem; color: var(--gold); flex: 1; }
        .irl-toggle-arrow { color: var(--gold); font-size: 0.8rem; transition: transform 0.2s; }
        .irl-toggle-arrow.open { transform: rotate(180deg); }

        .irl-form-panel { background: var(--surface); border: 1px solid rgba(232,180,0,0.2); border-radius: 10px; overflow: hidden; margin-bottom: 28px; display: none; }
        .irl-form-panel.visible { display: block; }
        .irl-form-header { padding: 14px 20px; background: rgba(232,180,0,0.05); border-bottom: 1px solid var(--border); }
        .irl-form-header h3 { font-family: 'Bebas Neue', sans-serif; font-size: 1.1rem; letter-spacing: 2px; color: var(--gold); }
        .irl-form-header p { font-size: 0.78rem; color: var(--muted); margin-top: 2px; }
        .irl-form-body { padding: 24px; }

        .form-row { display: grid; gap: 16px; margin-bottom: 16px; }
        .form-row.cols-3 { grid-template-columns: 1fr 1fr 1fr; }
        .form-row.cols-2 { grid-template-columns: 1fr 1fr; }
        .form-row.cols-4 { grid-template-columns: 1fr 1fr 1fr 1fr; }
        .field label { display: block; color: #aaa; font-size: 0.75rem; margin-bottom: 6px; letter-spacing: 0.5px; text-transform: uppercase; }
        .field label .opt { color: #555; font-size: 0.68rem; text-transform: none; letter-spacing: 0; }
        .field input[type="text"], .field select {
            width: 100%; padding: 10px 14px; background: #222; border: 1px solid #444;
            border-radius: 5px; color: #fff; font-size: 0.9rem; outline: none; font-family: 'DM Sans', sans-serif;
        }
        .field input[type="text"]:focus, .field select:focus { border-color: var(--gold); }
        .field select option { background: #222; }
        .field-hint { font-size: 0.72rem; color: var(--muted); margin-top: 5px; }
        .irl-actions { display: flex; align-items: center; gap: 12px; margin-top: 20px; }
        .btn-primary { padding: 10px 26px; background: var(--gold); color: #111; border: none; border-radius: 5px; font-size: 0.9rem; font-weight: 700; cursor: pointer; font-family: 'DM Sans', sans-serif; }
        .btn-primary:hover { background: var(--gold-dim); }
        .btn-secondary { padding: 10px 20px; background: transparent; color: var(--muted); border: 1px solid var(--border); border-radius: 5px; font-size: 0.88rem; cursor: pointer; font-family: 'DM Sans', sans-serif; }
        .btn-secondary:hover { color: var(--text); border-color: #555; }

        .msg-success { display: block; padding: 12px 16px; background: rgba(64,192,112,0.1); border: 1px solid rgba(64,192,112,0.3); border-radius: 6px; color: var(--success); font-size: 0.85rem; margin-bottom: 16px; }
        .msg-error   { display: block; padding: 12px 16px; background: rgba(232,64,64,0.1); border: 1px solid rgba(232,64,64,0.3); border-radius: 6px; color: var(--danger); font-size: 0.85rem; margin-bottom: 16px; }

        /* BOOKINGS TABLE */
        .panel { background: var(--surface); border: 1px solid var(--border); border-radius: 10px; overflow: hidden; margin-bottom: 28px; }
        .panel-header { padding: 16px 20px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; }
        .panel-title { font-size: 0.88rem; font-weight: 600; letter-spacing: 0.5px; }
        .total-badge { font-size: 0.78rem; color: var(--muted); background: var(--surface2); border: 1px solid var(--border); border-radius: 20px; padding: 3px 12px; }

        table { width: 100%; border-collapse: collapse; font-size: 0.84rem; }
        th { padding: 10px 16px; text-align: left; font-size: 0.72rem; color: var(--muted); text-transform: uppercase; letter-spacing: 1px; font-weight: 500; border-bottom: 1px solid var(--border); }
        td { padding: 11px 16px; border-bottom: 1px solid #1a1a1a; color: #ccc; vertical-align: middle; }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: var(--surface2); }
        .editing-row td { background: rgba(232,180,0,0.04) !important; border-bottom: 1px solid rgba(232,180,0,0.2) !important; }

        .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 0.72rem; font-weight: 600; }
        .badge-confirmed { background: rgba(64,192,112,0.15); color: var(--success); }
        .badge-pending   { background: rgba(232,180,0,0.15);  color: var(--gold); }
        .badge-cancelled { background: rgba(232,64,64,0.15);  color: var(--danger); }
        .badge-paid      { background: rgba(64,192,112,0.15); color: var(--success); }
        .badge-unpaid    { background: rgba(232,64,64,0.15);  color: var(--danger); }
        .badge-refunded  { background: rgba(160,125,0,0.15);  color: #cca800; }
        .badge-irl       { background: rgba(232,180,0,0.12); color: var(--gold); font-size: 0.65rem; padding: 2px 7px; border-radius: 4px; margin-left: 4px; vertical-align: middle; }

        .booking-id { font-family: 'Bebas Neue', sans-serif; font-size: 1rem; color: var(--gold); letter-spacing: 1px; }
        .user-name  { font-weight: 600; color: #fff; }
        .user-email { font-size: 0.75rem; color: var(--muted); margin-top: 1px; }

        select { background: #2a2a2a; border: 1px solid #555; border-radius: 5px; color: #fff; font-size: 0.82rem; padding: 5px 8px; font-family: 'DM Sans', sans-serif; outline: none; }
        select:focus { border-color: var(--gold); }
        select option { background: #222; }

        .td-actions { display: flex; gap: 8px; }
        .btn-edit   { padding: 5px 12px; background: transparent; color: var(--gold); border: 1px solid var(--gold-dim); border-radius: 5px; font-size: 0.75rem; cursor: pointer; font-family: 'DM Sans', sans-serif; }
        .btn-edit:hover { background: rgba(232,180,0,0.1); }
        .btn-save   { padding: 5px 12px; background: var(--success); color: #111; border: none; border-radius: 5px; font-size: 0.75rem; font-weight: 700; cursor: pointer; font-family: 'DM Sans', sans-serif; }
        .btn-cancel-row { padding: 5px 12px; background: transparent; color: var(--muted); border: 1px solid #444; border-radius: 5px; font-size: 0.75rem; cursor: pointer; font-family: 'DM Sans', sans-serif; }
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
            <a class="nav-item" href="Dashboard.aspx"><span class="icon"><i class="fa-solid fa-chart-line"></i></span> Dashboard</a>
            <div class="nav-section">Manage</div>
            <a class="nav-item" href="Movies.aspx"><span class="icon"><i class="fa-solid fa-film"></i></span> Movies</a>
            <a class="nav-item" href="Theater.aspx"><span class="icon"><i class="fa-solid fa-building"></i></span> Theaters</a>
            <a class="nav-item" href="Halls.aspx"><span class="icon"><i class="fa-solid fa-couch"></i></span> Halls</a>
            <a class="nav-item" href="Shows.aspx"><span class="icon"><i class="fa-solid fa-calendar"></i></span> Shows</a>
            <a class="nav-item" href="Pricing.aspx"><span class="icon"><i class="fa-solid fa-dollar-sign"></i></span> Pricing</a>
            <a class="nav-item" href="Tickets.aspx"><span class="icon"><i class="fa-solid fa-ticket"></i></span> Tickets</a>
            <div class="nav-section">Reports</div>
            <a class="nav-item active" href="Bookings.aspx"><span class="icon"><i class="fa-solid fa-receipt"></i></span> Bookings</a>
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
                <div class="page-title">Bookings</div>
                <div class="page-sub">Manage all bookings and create walk-in IRL bookings</div>
            </div>
        </div>

        <div class="content">

            <%-- GLOBAL MESSAGE --%>
            <asp:Label ID="lblMessage" runat="server" Visible="false" />

            <%-- IRL BOOKING TOGGLE --%>
            <div class="irl-toggle" onclick="toggleIrlForm(this)">
                <span class="irl-toggle-icon"><i class="fa-solid fa-ticket"></i></span>
                <span class="irl-toggle-text">New Walk-in / IRL Booking</span>
                <span class="irl-toggle-arrow" id="irlArrow">▼</span>
            </div>

            <%-- IRL BOOKING FORM --%>
            <div class="irl-form-panel" id="irlFormPanel">
                <div class="irl-form-header">
                    <h3>Create IRL Booking</h3>
                    <p>Walk-in customer · Payment collected in person · Booking confirmed immediately</p>
                </div>
                <div class="irl-form-body">

                    <%-- Customer info --%>
                    <div class="form-row cols-3">
                        <div class="field">
                            <label>First Name *</label>
                            <asp:TextBox ID="txtFirstName" runat="server" placeholder="e.g. Anita" />
                        </div>
                        <div class="field">
                            <label>Last Name <span class="opt">(optional)</span></label>
                            <asp:TextBox ID="txtLastName" runat="server" placeholder="e.g. Sharma" />
                        </div>
                        <div class="field">
                            <label>Email <span class="opt">(optional)</span></label>
                            <asp:TextBox ID="txtEmail" runat="server" placeholder="e.g. anita@gmail.com" />
                        </div>
                    </div>

                    <%-- Movie + Show --%>
                    <div class="form-row cols-2">
                        <div class="field">
                            <label>Movie *</label>
                            <asp:DropDownList ID="ddlMovie" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlMovie_SelectedIndexChanged">
                                <asp:ListItem Value="" Text="-- Select Movie --" />
                            </asp:DropDownList>
                        </div>
                        <div class="field">
                            <label>Show *</label>
                            <asp:DropDownList ID="ddlShow" runat="server">
                                <asp:ListItem Value="" Text="-- Select Movie first --" />
                            </asp:DropDownList>
                        </div>
                    </div>

                    <%-- Seats --%>
                    <div class="form-row cols-2">
                        <div class="field">
                            <label>Seat Number(s) *</label>
                            <asp:TextBox ID="txtSeats" runat="server" placeholder="e.g. A1, B2, C3" />
                            <div class="field-hint">Comma-separated for multiple seats. Each seat = 1 ticket.</div>
                        </div>
                        <div class="field">
                            <label>Phone <span class="opt">(optional)</span></label>
                            <asp:TextBox ID="txtPhone" runat="server" placeholder="e.g. 9800000000" />
                        </div>
                    </div>

                    <div class="irl-actions">
                        <asp:Button ID="btnCreateIRL" runat="server" Text="✔ Confirm &amp; Book (IRL)" CssClass="btn-primary" OnClick="btnCreateIRL_Click" />
                        <button type="button" class="btn-secondary" onclick="toggleIrlForm(document.querySelector('.irl-toggle'))">Cancel</button>
                    </div>

                </div>
            </div>

            <%-- BOOKINGS TABLE --%>
            <div class="panel">
                <div class="panel-header">
                    <div class="panel-title"><i class="fa-solid fa-receipt" style="margin-right:6px;"></i> All Bookings</div>
                    <span class="total-badge">Total: <asp:Literal ID="litTotal" runat="server" Text="0" /></span>
                </div>

                <asp:GridView ID="gvBookings" runat="server"
                    AutoGenerateColumns="false"
                    DataKeyNames="BOOKINGID"
                    OnRowEditing="gvBookings_RowEditing"
                    OnRowUpdating="gvBookings_RowUpdating"
                    OnRowCancelingEdit="gvBookings_RowCancelingEdit"
                    OnRowDataBound="gvBookings_RowDataBound"
                    GridLines="None">
                    <Columns>

                        <asp:TemplateField HeaderText="#">
                            <ItemTemplate>
                                <span class="booking-id">#<%# Eval("BOOKINGID") %></span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Customer">
                            <ItemTemplate>
                                <div class="user-name">
                                    <%# Eval("USERFIRSTNAME") %> <%# Eval("USERLASTNAME") %>
                                    <%# Eval("USERNAME") != null && Eval("USERNAME").ToString().StartsWith("guest_") ? "<span class='badge-irl'>IRL</span>" : "" %>
                                </div>
                                <div class="user-email"><%# Eval("USEREMAIL") %></div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Movie">
                            <ItemTemplate>
                                <strong style="color:#fff;"><%# Eval("TITLE") %></strong>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Theater / Hall">
                            <ItemTemplate>
                                <%# Eval("THEATERNAME") %><br/>
                                <span style="font-size:0.75rem;color:var(--muted);">Hall <%# Eval("HALLNO") %></span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Show">
                            <ItemTemplate>
                                <span style="font-size:0.82rem;"><%# Eval("SHOWDATE") != DBNull.Value ? Convert.ToDateTime(Eval("SHOWDATE")).ToString("dd MMM") : "—" %></span><br/>
                                <span style="font-size:0.75rem;color:var(--gold);"><%# Eval("SHOWTIME") %></span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Booked On">
                            <ItemTemplate>
                                <span style="font-size:0.8rem;"><%# Eval("BOOKINGDATE") != DBNull.Value ? Convert.ToDateTime(Eval("BOOKINGDATE")).ToString("dd MMM yyyy") : "—" %></span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Booking Status">
                            <ItemTemplate><%# GetBookingBadge(Eval("BOOKINGSTATUS")) %></ItemTemplate>
                            <EditItemTemplate>
                                <asp:DropDownList ID="ddlBookingStatus" runat="server">
                                    <asp:ListItem Value="Pending"   Text="Pending" />
                                    <asp:ListItem Value="Confirmed" Text="Confirmed" />
                                    <asp:ListItem Value="Cancelled" Text="Cancelled" />
                                </asp:DropDownList>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Payment">
                            <ItemTemplate><%# GetPaymentBadge(Eval("PAYMENTSTATUS")) %></ItemTemplate>
                            <EditItemTemplate>
                                <asp:DropDownList ID="ddlPaymentStatus" runat="server">
                                    <asp:ListItem Value="Unpaid"   Text="Unpaid" />
                                    <asp:ListItem Value="Paid"     Text="Paid" />
                                    <asp:ListItem Value="Refunded" Text="Refunded" />
                                </asp:DropDownList>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>
                                <div class="td-actions">
                                    <asp:LinkButton runat="server" CommandName="Edit" CssClass="btn-edit"><i class="fa-solid fa-pen" style="margin-right:4px;"></i> Edit</asp:LinkButton>
                                </div>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <div class="td-actions">
                                    <asp:LinkButton runat="server" CommandName="Update" CssClass="btn-save"><i class="fa-solid fa-check" style="margin-right:4px;"></i> Save</asp:LinkButton>
                                    <asp:LinkButton runat="server" CommandName="Cancel" CssClass="btn-cancel-row"><i class="fa-solid fa-xmark"></i></asp:LinkButton>
                                </div>
                            </EditItemTemplate>
                        </asp:TemplateField>

                    </Columns>
                </asp:GridView>

                <asp:Panel ID="pnlEmpty" runat="server" CssClass="empty">No bookings yet.</asp:Panel>
            </div>

        </div>
    </div>

</form>

<script>
    function toggleIrlForm(toggleEl) {
        var panel = document.getElementById('irlFormPanel');
        var arrow = document.getElementById('irlArrow');
        var isOpen = panel.classList.contains('visible');
        if (isOpen) {
            panel.classList.remove('visible');
            arrow.classList.remove('open');
        } else {
            panel.classList.add('visible');
            arrow.classList.add('open');
        }
    }

    // Keep form open on postback if there was a validation error or movie change
    window.addEventListener('load', function () {
        var keepOpen = '<asp:Literal ID="litKeepFormOpen" runat="server" />';
        if (keepOpen === 'true') {
            var panel = document.getElementById('irlFormPanel');
            var arrow = document.getElementById('irlArrow');
            if (panel) panel.classList.add('visible');
            if (arrow) arrow.classList.add('open');
        }
    });
</script>
</body>
</html>
