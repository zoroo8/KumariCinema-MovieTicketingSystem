<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Users.aspx.cs" Inherits="KumariCinema.Admin.Users" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Users</title>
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
        .panel-header { padding: 16px 20px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; }
        .panel-title { font-size: 0.88rem; font-weight: 600; }
        .total-badge { font-size: 0.78rem; color: var(--muted); background: var(--surface2); border: 1px solid var(--border); border-radius: 20px; padding: 3px 12px; }

        table { width: 100%; border-collapse: collapse; font-size: 0.83rem; }
        th { padding: 10px 14px; text-align: left; font-size: 0.7rem; color: var(--muted); text-transform: uppercase; letter-spacing: 1px; font-weight: 500; border-bottom: 1px solid var(--border); white-space: nowrap; }
        td { padding: 9px 14px; border-bottom: 1px solid #1a1a1a; color: #ccc; vertical-align: middle; }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: var(--surface2); }

        td input[type="text"], td select {
            width: 100%; padding: 5px 8px; background: #2a2a2a; border: 1px solid #555;
            border-radius: 4px; color: #fff; font-size: 0.8rem; font-family: 'DM Sans', sans-serif; outline: none;
        }
        td input[type="text"]:focus, td select:focus { border-color: var(--gold); }
        td select option { background: #222; }

        .btn-edit   { padding: 5px 12px; background: transparent; color: var(--gold); border: 1px solid var(--gold-dim); border-radius: 4px; font-size: 0.75rem; cursor: pointer; font-family: 'DM Sans', sans-serif; text-decoration: none; display: inline-block; }
        .btn-edit:hover { background: rgba(232,180,0,0.1); }
        .btn-delete { padding: 5px 12px; background: transparent; color: var(--danger); border: 1px solid var(--danger); border-radius: 4px; font-size: 0.75rem; cursor: pointer; font-family: 'DM Sans', sans-serif; text-decoration: none; display: inline-block; }
        .btn-delete:hover { background: rgba(232,64,64,0.1); }
        .btn-save   { padding: 5px 12px; background: var(--success); color: #111; border: none; border-radius: 4px; font-size: 0.75rem; font-weight: 700; cursor: pointer; font-family: 'DM Sans', sans-serif; text-decoration: none; display: inline-block; }
        .btn-cancel { padding: 5px 12px; background: transparent; color: var(--muted); border: 1px solid #444; border-radius: 4px; font-size: 0.75rem; cursor: pointer; font-family: 'DM Sans', sans-serif; text-decoration: none; display: inline-block; }
        .btn-actions { display: flex; gap: 6px; }

        .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 0.72rem; font-weight: 600; }
        .badge-admin { background: rgba(232,180,0,0.15); color: var(--gold); }
        .badge-user  { background: rgba(255,255,255,0.06); color: #999; }

        .user-avatar { width: 30px; height: 30px; border-radius: 50%; background: var(--surface2); border: 1px solid var(--border); display: inline-flex; align-items: center; justify-content: center; font-size: 0.75rem; font-weight: 700; color: var(--gold); margin-right: 8px; vertical-align: middle; text-transform: uppercase; }
        .user-name { font-weight: 600; color: #fff; vertical-align: middle; }

        .editing-row td { background: rgba(232,180,0,0.04) !important; border-bottom: 1px solid rgba(232,180,0,0.15) !important; }
        .empty { padding: 40px; text-align: center; color: var(--muted); font-size: 0.85rem; }
        .msg-success { color: var(--success); font-size: 0.85rem; padding: 12px 20px; display: block; }
        .msg-error   { color: var(--danger);  font-size: 0.85rem; padding: 12px 20px; display: block; }

        .two-line { display: flex; flex-direction: column; gap: 4px; }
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
            <a class="nav-item active" href="Users.aspx"><span class="icon"><i class="fa-solid fa-users"></i></span> Users</a>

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
                <div class="page-title">Users</div>
                <div class="page-sub">Edit details, passwords and roles for all users</div>
            </div>
        </div>

        <div class="content">

            <asp:Label ID="lblMessage" runat="server" Visible="false" />

            <div class="panel">
                <div class="panel-header">
                    <div class="panel-title"><i class="fa-solid fa-users" style="margin-right:6px;"></i> All Users</div>
                    <span class="total-badge">Total: <asp:Literal ID="litTotal" runat="server" Text="0" /></span>
                </div>

                <asp:GridView ID="gvUsers" runat="server"
                    AutoGenerateColumns="false"
                    DataKeyNames="USERID"
                    OnRowEditing="gvUsers_RowEditing"
                    OnRowUpdating="gvUsers_RowUpdating"
                    OnRowCancelingEdit="gvUsers_RowCancelingEdit"
                    OnRowDeleting="gvUsers_RowDeleting"
                    OnRowDataBound="gvUsers_RowDataBound"
                    GridLines="None">
                    <Columns>

                        <asp:TemplateField HeaderText="Name">
                            <ItemTemplate>
                                <span class="user-avatar"><%# Eval("USERFIRSTNAME").ToString().Length > 0 ? Eval("USERFIRSTNAME").ToString().Substring(0,1) : "?" %></span>
                                <span class="user-name"><%# Eval("USERFIRSTNAME") %> <%# Eval("USERLASTNAME") %></span>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <div class="two-line">
                                    <asp:TextBox ID="txtFirstName" runat="server" Text='<%# Eval("USERFIRSTNAME") %>' placeholder="First name" />
                                    <asp:TextBox ID="txtLastName"  runat="server" Text='<%# Eval("USERLASTNAME") %>'  placeholder="Last name" />
                                </div>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Username">
                            <ItemTemplate><%# Eval("USERNAME") %></ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtUsername" runat="server" Text='<%# Eval("USERNAME") %>' />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Email">
                            <ItemTemplate><%# Eval("USEREMAIL") %></ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEmail" runat="server" Text='<%# Eval("USEREMAIL") %>' />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Password">
                            <ItemTemplate>
                                <span style="color:var(--muted);letter-spacing:3px;">••••••••</span>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <%-- Shows current password in plain text so admin can see/change it --%>
                                <asp:TextBox ID="txtPassword" runat="server" Text='<%# Eval("USERPASSWORD") %>' />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Phone">
                            <ItemTemplate><%# Eval("USERPHONENO") %></ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtPhone" runat="server" Text='<%# Eval("USERPHONENO") %>' />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Address">
                            <ItemTemplate><%# Eval("ADDRESS") %></ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtAddress" runat="server" Text='<%# Eval("ADDRESS") %>' />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Role">
                            <ItemTemplate>
                                <span class='badge <%# Convert.ToInt32(Eval("ISADMIN")) == 1 ? "badge-admin" : "badge-user" %>'>
                                    <%# Convert.ToInt32(Eval("ISADMIN")) == 1 ? "Admin" : "Customer" %>
                                </span>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:DropDownList ID="ddlRole" runat="server">
                                    <asp:ListItem Value="0" Text="Customer" />
                                    <asp:ListItem Value="1" Text="Admin" />
                                </asp:DropDownList>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>
                                <div class="btn-actions">
                                    <asp:LinkButton runat="server" CommandName="Edit" CssClass="btn-edit"><i class="fa-solid fa-pen" style="margin-right:4px;"></i> Edit</asp:LinkButton>
                                    <asp:LinkButton runat="server" CommandName="Delete" CssClass="btn-delete"
                                        OnClientClick="return confirm('Delete this user?');">Delete</asp:LinkButton>
                                </div>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <div class="btn-actions">
                                    <asp:LinkButton runat="server" CommandName="Update" CssClass="btn-save"><i class="fa-solid fa-check" style="margin-right:4px;"></i> Save</asp:LinkButton>
                                    <asp:LinkButton runat="server" CommandName="Cancel" CssClass="btn-cancel">✕</asp:LinkButton>
                                </div>
                            </EditItemTemplate>
                        </asp:TemplateField>

                    </Columns>
                </asp:GridView>

                <asp:Panel ID="pnlEmpty" runat="server" CssClass="empty">No users registered yet.</asp:Panel>
            </div>
        </div>
    </div>

</form>
</body>
</html>
