<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Halls.aspx.cs" Inherits="KumariCinema.Admin.Halls" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Manage Halls</title>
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

        .sidebar {
            width: 240px;
            min-height: 100vh;
            height: 100vh;
            background: var(--surface);
            border-right: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            position: fixed;
            top: 0;
            left: 0;
            bottom: 0;
            overflow-y: auto;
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
        .topbar { padding: 20px 32px; border-bottom: 1px solid var(--border); display: flex; align-items: center; background: var(--surface); }
        .page-title { font-family: 'Bebas Neue', sans-serif; font-size: 1.8rem; letter-spacing: 2px; }
        .page-sub { font-size: 0.82rem; color: var(--muted); margin-top: 2px; }
        .content { padding: 32px; flex: 1; }

        .panel { background: var(--surface); border: 1px solid var(--border); border-radius: 10px; overflow: hidden; margin-bottom: 28px; }
        .panel-header { padding: 16px 20px; border-bottom: 1px solid var(--border); }
        .panel-title { font-size: 0.88rem; font-weight: 600; letter-spacing: 0.5px; }
        .panel-body { padding: 24px; }

        .form-grid-3 { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 16px; }
        .field { margin-bottom: 0; }
        label { display: block; color: #aaa; font-size: 0.78rem; margin-bottom: 6px; letter-spacing: 0.5px; text-transform: uppercase; }

        input[type="text"], input[type="number"], select {
            width: 100%; padding: 10px 14px; background: #222; border: 1px solid #444;
            border-radius: 5px; color: #fff; font-size: 0.9rem; outline: none; font-family: 'DM Sans', sans-serif;
        }
        input[type="text"]:focus, input[type="number"]:focus, select:focus { border-color: var(--gold); }
        select option { background: #222; }

        .btn-primary { padding: 10px 24px; background: var(--gold); color: #111; border: none; border-radius: 5px; font-size: 0.9rem; font-weight: 700; cursor: pointer; font-family: 'DM Sans', sans-serif; }
        .btn-primary:hover { background: var(--gold-dim); }
        .btn-danger { padding: 6px 14px; background: transparent; color: var(--danger); border: 1px solid var(--danger); border-radius: 5px; font-size: 0.78rem; cursor: pointer; font-family: 'DM Sans', sans-serif; }
        .btn-danger:hover { background: rgba(232,64,64,0.1); }
        .btn-edit { padding: 6px 14px; background: transparent; color: var(--gold); border: 1px solid var(--gold-dim); border-radius: 5px; font-size: 0.78rem; cursor: pointer; font-family: 'DM Sans', sans-serif; }
        .btn-edit:hover { background: rgba(232,180,0,0.1); }
        .btn-save { padding: 6px 14px; background: var(--success); color: #111; border: none; border-radius: 5px; font-size: 0.78rem; font-weight: 700; cursor: pointer; font-family: 'DM Sans', sans-serif; }
        .btn-cancel { padding: 6px 14px; background: transparent; color: var(--muted); border: 1px solid #444; border-radius: 5px; font-size: 0.78rem; cursor: pointer; font-family: 'DM Sans', sans-serif; }
        .form-actions { margin-top: 20px; display: flex; align-items: center; gap: 12px; }
        .td-actions { display: flex; gap: 8px; }

        .msg-success { color: var(--success); font-size: 0.85rem; }
        .msg-error { color: var(--danger); font-size: 0.85rem; }

        table { width: 100%; border-collapse: collapse; font-size: 0.84rem; }
        th { padding: 10px 16px; text-align: left; font-size: 0.72rem; color: var(--muted); text-transform: uppercase; letter-spacing: 1px; font-weight: 500; border-bottom: 1px solid var(--border); }
        td { padding: 10px 16px; border-bottom: 1px solid #1a1a1a; color: #ccc; vertical-align: middle; }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: var(--surface2); }
        td input[type="number"] { padding: 6px 10px; font-size: 0.82rem; background: #2a2a2a; border: 1px solid #555; width: 90px; }
        td input[type="number"]:focus { border-color: var(--gold); }
        td select { padding: 6px 10px; font-size: 0.82rem; background: #2a2a2a; border: 1px solid #555; }
        td select:focus { border-color: var(--gold); }

        .empty { padding: 40px 20px; text-align: center; color: var(--muted); font-size: 0.85rem; }
        .editing-row td { background: rgba(232,180,0,0.04) !important; border-bottom: 1px solid rgba(232,180,0,0.2) !important; }

        .badge-theater { display: inline-block; background: rgba(232,180,0,0.1); color: var(--gold); border-radius: 20px; padding: 3px 10px; font-size: 0.75rem; font-weight: 600; }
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
                <div class="page-title">Halls</div>
                <div class="page-sub">Add and manage halls inside theaters</div>
            </div>
        </div>

        <div class="content">

            <!-- ADD HALL -->
            <div class="panel">
                <div class="panel-header">
                    <div class="panel-title"><i class="fa-solid fa-couch" style="margin-right:6px;"></i> Add New Hall</div>
                </div>
                <div class="panel-body">
                    <div class="form-grid-3" style="margin-bottom:16px;">
                        <div class="field">
                            <label>Theater *</label>
                            <asp:DropDownList ID="ddlTheater" runat="server">
                                <asp:ListItem Value="" Text="-- Select Theater --" />
                            </asp:DropDownList>
                        </div>
                        <div class="field">
                            <label>Hall No *</label>
                            <asp:TextBox ID="txtHallNo" runat="server" TextMode="Number" placeholder="e.g. 1" />
                        </div>
                        <div class="field">
                            <label>Capacity (seats)</label>
                            <asp:TextBox ID="txtCapacity" runat="server" TextMode="Number" placeholder="e.g. 120" />
                        </div>
                    </div>
                    <div class="form-actions">
                        <asp:Button ID="btnAdd" runat="server" Text="Add Hall" CssClass="btn-primary" OnClick="btnAdd_Click" />
                        <asp:Label ID="lblMessage" runat="server" Visible="false" />
                    </div>
                </div>
            </div>

            <!-- ALL HALLS -->
            <div class="panel">
                <div class="panel-header">
                    <div class="panel-title"><i class="fa-solid fa-list" style="margin-right:6px;"></i> All Halls</div>
                </div>

                <asp:GridView ID="gvHalls" runat="server"
                    AutoGenerateColumns="false"
                    DataKeyNames="HALLID"
                    OnRowEditing="gvHalls_RowEditing"
                    OnRowUpdating="gvHalls_RowUpdating"
                    OnRowCancelingEdit="gvHalls_RowCancelingEdit"
                    OnRowDeleting="gvHalls_RowDeleting"
                    OnRowDataBound="gvHalls_RowDataBound"
                    GridLines="None">
                    <Columns>

                        <asp:BoundField DataField="HALLID" HeaderText="ID" ReadOnly="true" />

                        <asp:TemplateField HeaderText="Theater">
                            <ItemTemplate>
                                <span class="badge-theater"><i class="fa-solid fa-building" style="margin-right:4px;"></i><%# Eval("THEATERNAME") %></span>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:DropDownList ID="ddlEditTheater" runat="server" />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Hall No">
                            <ItemTemplate><strong style="color:#fff;">Hall <%# Eval("HALLNO") %></strong></ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEditHallNo" runat="server" Text='<%# Eval("HALLNO") %>' TextMode="Number" />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Capacity">
                            <ItemTemplate><%# Eval("HALLCAPACITY") %> seats</ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEditCapacity" runat="server" Text='<%# Eval("HALLCAPACITY") %>' TextMode="Number" />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>
                                <div class="td-actions">
                                    <asp:LinkButton runat="server" CommandName="Edit" CssClass="btn-edit"><i class="fa-solid fa-pen" style="margin-right:4px;"></i> Edit</asp:LinkButton>
                                    <asp:LinkButton runat="server" CommandName="Delete" CssClass="btn-danger"
                                        OnClientClick="return confirm('Delete this hall?');"><i class="fa-solid fa-trash" style="margin-right:4px;"></i> Delete</asp:LinkButton>
                                </div>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <div class="td-actions">
                                    <asp:LinkButton runat="server" CommandName="Update" CssClass="btn-save"><i class="fa-solid fa-check" style="margin-right:4px;"></i> Save</asp:LinkButton>
                                    <asp:LinkButton runat="server" CommandName="Cancel" CssClass="btn-cancel"><i class="fa-solid fa-xmark" style="margin-right:4px;"></i> Cancel</asp:LinkButton>
                                </div>
                            </EditItemTemplate>
                        </asp:TemplateField>

                    </Columns>
                </asp:GridView>

                <asp:Panel ID="pnlEmpty" runat="server" CssClass="empty">No halls added yet. Add a theater first, then add halls to it.</asp:Panel>
            </div>

        </div>
    </div>

</form>
</body>
</html>
