<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Movies.aspx.cs" Inherits="KumariCinema.Admin.Movies" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Manage Movies</title>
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
        .topbar { padding: 20px 32px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; background: var(--surface); }
        .page-title { font-family: 'Bebas Neue', sans-serif; font-size: 1.8rem; letter-spacing: 2px; }
        .page-sub { font-size: 0.82rem; color: var(--muted); margin-top: 2px; }
        .content { padding: 32px; flex: 1; }

        .panel { background: var(--surface); border: 1px solid var(--border); border-radius: 10px; overflow: hidden; margin-bottom: 28px; }
        .panel-header { padding: 16px 20px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; }
        .panel-title { font-size: 0.88rem; font-weight: 600; letter-spacing: 0.5px; }
        .panel-body { padding: 24px; }

        .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
        .form-grid-3 { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 16px; }
        .field { margin-bottom: 0; }
        label { display: block; color: #aaa; font-size: 0.78rem; margin-bottom: 6px; letter-spacing: 0.5px; text-transform: uppercase; }

        input[type="text"], input[type="number"] {
            width: 100%; padding: 10px 14px; background: #222;
            border: 1px solid #444; border-radius: 5px; color: #fff;
            font-size: 0.9rem; outline: none; font-family: 'DM Sans', sans-serif;
        }
        input[type="text"]:focus, input[type="number"]:focus { border-color: var(--gold); }

        .file-upload-area { border: 2px dashed #444; border-radius: 8px; padding: 20px; text-align: center; cursor: pointer; transition: border-color 0.2s; background: #1a1a1a; }
        .file-upload-area:hover { border-color: var(--gold); }
        .file-upload-area .upload-icon { font-size: 2rem; margin-bottom: 8px; display: block; }
        .file-upload-area p { color: var(--muted); font-size: 0.82rem; }
        .file-upload-area .upload-note { font-size: 0.75rem; color: #555; margin-top: 4px; }
        .file-input-wrapper { position: relative; }
        .file-input-wrapper input[type="file"] { position: absolute; top: 0; left: 0; width: 100%; height: 100%; opacity: 0; cursor: pointer; }
        #posterPreview { width: 80px; height: 110px; object-fit: cover; border-radius: 6px; border: 1px solid var(--border); margin-top: 10px; display: none; }

        .btn-primary { padding: 10px 24px; background: var(--gold); color: #111; border: none; border-radius: 5px; font-size: 0.9rem; font-weight: 700; cursor: pointer; font-family: 'DM Sans', sans-serif; transition: background 0.15s; }
        .btn-primary:hover { background: var(--gold-dim); }
        .btn-danger { padding: 6px 14px; background: transparent; color: var(--danger); border: 1px solid var(--danger); border-radius: 5px; font-size: 0.78rem; cursor: pointer; font-family: 'DM Sans', sans-serif; transition: all 0.15s; }
        .btn-danger:hover { background: rgba(232,64,64,0.1); }
        .btn-edit { padding: 6px 14px; background: transparent; color: var(--gold); border: 1px solid var(--gold-dim); border-radius: 5px; font-size: 0.78rem; cursor: pointer; font-family: 'DM Sans', sans-serif; transition: all 0.15s; }
        .btn-edit:hover { background: rgba(232,180,0,0.1); }
        .btn-save { padding: 6px 14px; background: var(--success); color: #111; border: none; border-radius: 5px; font-size: 0.78rem; font-weight: 700; cursor: pointer; font-family: 'DM Sans', sans-serif; }
        .btn-cancel { padding: 6px 14px; background: transparent; color: var(--muted); border: 1px solid #444; border-radius: 5px; font-size: 0.78rem; cursor: pointer; font-family: 'DM Sans', sans-serif; }
        .btn-cancel:hover { color: var(--text); }
        .form-actions { margin-top: 20px; display: flex; align-items: center; gap: 12px; }
        .td-actions { display: flex; gap: 8px; }

        .msg-success { color: var(--success); font-size: 0.85rem; }
        .msg-error { color: var(--danger); font-size: 0.85rem; }

        /* TABLE */
        table { width: 100%; border-collapse: collapse; font-size: 0.84rem; }
        th { padding: 10px 16px; text-align: left; font-size: 0.72rem; color: var(--muted); text-transform: uppercase; letter-spacing: 1px; font-weight: 500; border-bottom: 1px solid var(--border); }
        td { padding: 10px 16px; border-bottom: 1px solid #1a1a1a; color: #ccc; vertical-align: middle; }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: var(--surface2); }

        /* inline edit inputs inside table */
        td input[type="text"], td input[type="number"] {
            padding: 6px 10px; font-size: 0.82rem;
            background: #2a2a2a; border: 1px solid #555;
        }
        td input[type="text"]:focus, td input[type="number"]:focus { border-color: var(--gold); }

        .poster-thumb { width: 40px; height: 56px; object-fit: cover; border-radius: 4px; border: 1px solid var(--border); }
        .poster-placeholder { width: 40px; height: 56px; background: var(--surface2); border-radius: 4px; border: 1px solid var(--border); display: flex; align-items: center; justify-content: center; font-size: 1rem; color: var(--muted); }
        .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 0.72rem; font-weight: 600; }
        .badge-genre { background: rgba(232,180,0,0.12); color: var(--gold); }
        .empty { padding: 40px 20px; text-align: center; color: var(--muted); font-size: 0.85rem; }

        /* highlight the row being edited */
        .editing-row td { background: rgba(232,180,0,0.04) !important; border-bottom: 1px solid rgba(232,180,0,0.2) !important; }
    </style>
</head>
<body>
<form id="form1" runat="server" enctype="multipart/form-data">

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
            <a class="nav-item active" href="Movies.aspx"><span class="icon"><i class="fa-solid fa-film"></i></span> Movies</a>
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
                <div class="page-title">Movies</div>
                <div class="page-sub">Add and manage movies in the system</div>
            </div>
        </div>

        <div class="content">

            <!-- ADD MOVIE -->
            <div class="panel">
                <div class="panel-header">
                    <div class="panel-title"><i class="fa-solid fa-film" style="margin-right:6px;"></i> Add New Movie</div>
                </div>
                <div class="panel-body">
                    <div class="form-grid" style="margin-bottom:16px;">
                        <div class="field">
                            <label>Title *</label>
                            <asp:TextBox ID="txtTitle" runat="server" placeholder="Movie title" />
                        </div>
                        <div class="field">
                            <label>Genre</label>
                            <asp:TextBox ID="txtGenre" runat="server" placeholder="e.g. Action, Drama" />
                        </div>
                    </div>
                    <div class="form-grid-3" style="margin-bottom:16px;">
                        <div class="field">
                            <label>Duration (minutes)</label>
                            <asp:TextBox ID="txtDuration" runat="server" TextMode="Number" placeholder="120" />
                        </div>
                        <div class="field">
                            <label>Language</label>
                            <asp:TextBox ID="txtLanguage" runat="server" placeholder="e.g. English, Nepali" />
                        </div>
                        <div class="field">
                            <label>Release Date</label>
                            <asp:TextBox ID="txtReleaseDate" runat="server" placeholder="DD-MM-YYYY" />
                        </div>
                    </div>
                    <div class="field" style="margin-bottom:20px;">
                        <label>Movie Poster</label>
                        <div class="file-input-wrapper">
                            <div class="file-upload-area" id="uploadArea">
                                <span class="upload-icon"><i class="fa-solid fa-image" style="font-size:2rem; color:var(--muted);"></i></span>
                                <p>Click to upload poster image</p>
                                <p class="upload-note">JPG, PNG (max 2MB)</p>
                            </div>
                            <asp:FileUpload ID="fuPoster" runat="server" />
                        </div>
                        <img id="posterPreview" src="#" alt="Preview" />
                    </div>
                    <div class="form-actions">
                        <asp:Button ID="btnAdd" runat="server" Text="Add Movie" CssClass="btn-primary" OnClick="btnAdd_Click" />
                        <asp:Label ID="lblMessage" runat="server" Visible="false" />
                    </div>
                </div>
            </div>

            <!-- ALL MOVIES — GridView with built-in EditIndex -->
            <div class="panel">
                <div class="panel-header">
                    <div class="panel-title"><i class="fa-solid fa-list" style="margin-right:6px;"></i> All Movies</div>
                </div>

                <asp:GridView ID="gvMovies" runat="server"
                    AutoGenerateColumns="false"
                    DataKeyNames="MOVIEID"
                    OnRowEditing="gvMovies_RowEditing"
                    OnRowUpdating="gvMovies_RowUpdating"
                    OnRowCancelingEdit="gvMovies_RowCancelingEdit"
                    OnRowDeleting="gvMovies_RowDeleting"
                    OnRowDataBound="gvMovies_RowDataBound"
                    GridLines="None"
                    CssClass="movies-grid">

                    <Columns>

                        <asp:TemplateField HeaderText="Poster">
                            <ItemTemplate>
                                <%# string.IsNullOrEmpty(Eval("POSTERIMAGE").ToString())
                                    ? "<div class=\"poster-placeholder\"><i class='fa-solid fa-film'></i></div>"
                                    : "<img class=\"poster-thumb\" src=\"../Image/Movies/" + Eval("POSTERIMAGE") + "\" alt=\"poster\" />" %>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <%# string.IsNullOrEmpty(Eval("POSTERIMAGE").ToString())
                                    ? "<div class=\"poster-placeholder\"><i class='fa-solid fa-film'></i></div>"
                                    : "<img class=\"poster-thumb\" src=\"../Image/Movies/" + Eval("POSTERIMAGE") + "\" alt=\"poster\" />" %>
                                <div style="font-size:0.72rem;color:var(--muted);margin-top:4px;">Poster unchanged</div>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Title">
                            <ItemTemplate>
                                <strong style="color:#fff;"><%# Eval("TITLE") %></strong>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEditTitle" runat="server" Text='<%# Eval("TITLE") %>' />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Genre">
                            <ItemTemplate>
                                <span class="badge badge-genre"><%# Eval("GENRE") %></span>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEditGenre" runat="server" Text='<%# Eval("GENRE") %>' />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Duration">
                            <ItemTemplate><%# Eval("DURATION") %> min</ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEditDuration" runat="server" Text='<%# Eval("DURATION") %>' TextMode="Number" style="width:80px;" />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Language">
                            <ItemTemplate><%# Eval("LANGUAGE") %></ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEditLanguage" runat="server" Text='<%# Eval("LANGUAGE") %>' />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Release Date">
                            <ItemTemplate><%# Eval("RELEASEDATE", "{0:dd MMM yyyy}") %></ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEditDate" runat="server"
                                    Text='<%# Eval("RELEASEDATE") == DBNull.Value ? "" : ((DateTime)Eval("RELEASEDATE")).ToString("dd-MM-yyyy") %>'
                                    placeholder="DD-MM-YYYY" />
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>
                                <div class="td-actions">
                                    <asp:LinkButton runat="server" CommandName="Edit" CssClass="btn-edit"><i class="fa-solid fa-pen" style="margin-right:4px;"></i> Edit</asp:LinkButton>
                                    <asp:LinkButton runat="server" CommandName="Delete" CssClass="btn-danger"
                                        OnClientClick="return confirm('Delete this movie?');"><i class="fa-solid fa-trash" style="margin-right:4px;"></i> Delete</asp:LinkButton>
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

                <asp:Panel ID="pnlEmpty" runat="server" CssClass="empty">No movies added yet.</asp:Panel>
            </div>

        </div>
    </div>

</form>

<script>
    document.getElementById('<%= fuPoster.ClientID %>').addEventListener('change', function () {
        var file = this.files[0];
        if (file) {
            document.querySelector('#uploadArea p').textContent = file.name;
            var reader = new FileReader();
            reader.onload = function (e) {
                var img = document.getElementById('posterPreview');
                img.src = e.target.result; img.style.display = 'block';
            };
            reader.readAsDataURL(file);
        }
    });
</script>
</body>
</html>
