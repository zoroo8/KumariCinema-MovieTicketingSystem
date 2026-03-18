<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="KumariCinema.User.Profile" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - My Profile</title>
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
    <style>
        * { margin:0; padding:0; box-sizing:border-box; }
        :root { --bg:#0d0d0d; --surface:#161616; --surface2:#1f1f1f; --border:#2a2a2a; --gold:#e8b400; --gold-dim:#a07d00; --text:#f0f0f0; --muted:#666; --danger:#e84040; --success:#40c070; }
        body { font-family:'DM Sans',sans-serif; background:var(--bg); color:var(--text); min-height:100vh; }
        .topbar { background:var(--surface); border-bottom:1px solid var(--border); padding:0 32px; display:flex; align-items:center; justify-content:space-between; height:60px; position:sticky; top:0; z-index:100; }
        .logo { font-family:'Bebas Neue',sans-serif; font-size:1.4rem; color:var(--gold); letter-spacing:3px; }
        .nav-links { display:flex; gap:24px; }
        .nav-links a { color:#999; text-decoration:none; font-size:0.88rem; font-weight:500; }
        .nav-links a:hover, .nav-links a.active { color:var(--gold); }
        .user-pill { display:flex; align-items:center; gap:10px; }
        .avatar { width:32px; height:32px; border-radius:50%; background:var(--gold); color:#111; display:flex; align-items:center; justify-content:center; font-weight:700; font-size:0.85rem; }
        .btn-logout { padding:6px 14px; background:transparent; border:1px solid #444; border-radius:5px; color:var(--muted); font-size:0.8rem; cursor:pointer; font-family:'DM Sans',sans-serif; }
        .btn-logout:hover { border-color:var(--danger); color:var(--danger); }
        .content { padding:36px 32px; max-width:560px; margin:0 auto; }
        .page-title { font-family:'Bebas Neue',sans-serif; font-size:1.8rem; letter-spacing:2px; margin-bottom:4px; }
        .page-sub { font-size:0.82rem; color:var(--muted); margin-bottom:28px; }
        .panel { background:var(--surface); border:1px solid var(--border); border-radius:10px; padding:28px; }
        .form-grid { display:grid; grid-template-columns:1fr 1fr; gap:16px; }
        .field { margin-bottom:16px; }
        .field.full { grid-column:1/-1; }
        label { display:block; color:#aaa; font-size:0.78rem; margin-bottom:6px; letter-spacing:0.5px; text-transform:uppercase; }
        input[type="text"], input[type="email"], input[type="password"] { width:100%; padding:10px 14px; background:#222; border:1px solid #444; border-radius:5px; color:#fff; font-size:0.9rem; outline:none; font-family:'DM Sans',sans-serif; }
        input:focus { border-color:var(--gold); }
        .divider { border:none; border-top:1px solid var(--border); margin:20px 0; }
        .btn-save { padding:11px 28px; background:var(--gold); color:#111; border:none; border-radius:5px; font-size:0.9rem; font-weight:700; cursor:pointer; font-family:'DM Sans',sans-serif; margin-top:8px; }
        .btn-save:hover { background:var(--gold-dim); }
        .msg-success { background:rgba(64,192,112,0.1); border:1px solid var(--success); color:var(--success); border-radius:8px; padding:12px 16px; margin-bottom:20px; font-size:0.85rem; }
        .msg-error { background:rgba(232,64,64,0.1); border:1px solid var(--danger); color:var(--danger); border-radius:8px; padding:12px 16px; margin-bottom:20px; font-size:0.85rem; }
        .section-label { font-size:0.75rem; color:var(--muted); text-transform:uppercase; letter-spacing:1px; margin-bottom:14px; }
    </style>
</head>
<body>
<form id="form1" runat="server">
    <div class="topbar">
        <div class="logo">KUMARI CINEMAS</div>
        <div class="nav-links">
            <a href="Userdashboard.aspx"><i class="fa-solid fa-clapperboard" style="margin-right:5px;"></i> Now Showing</a>
            <a href="MyBookings.aspx"><i class="fa-solid fa-receipt" style="margin-right:5px;"></i> My Bookings</a>
            <a href="Profile.aspx" class="active"><i class="fa-solid fa-user" style="margin-right:5px;"></i> Profile</a>
        </div>
        <div class="user-pill">
            <div class="avatar"><asp:Literal ID="litAvatar" runat="server" /></div>
            <span style="font-size:0.85rem;font-weight:500;"><asp:Literal ID="litName" runat="server" /></span>
            <asp:LinkButton ID="btnLogout" runat="server" CssClass="btn-logout" OnClick="btnLogout_Click" Text="Sign Out" />
        </div>
    </div>

    <div class="content">
        <div class="page-title">My Profile</div>
        <div class="page-sub">Update your personal details</div>

        <asp:Label ID="lblMessage" runat="server" Visible="false" />

        <div class="panel">
            <div class="section-label">Personal Info</div>
            <div class="form-grid">
                <div class="field">
                    <label>First Name</label>
                    <asp:TextBox ID="txtFirst" runat="server" />
                </div>
                <div class="field">
                    <label>Last Name</label>
                    <asp:TextBox ID="txtLast" runat="server" />
                </div>
                <div class="field full">
                    <label>Email</label>
                    <asp:TextBox ID="txtEmail" runat="server" TextMode="SingleLine" />
                </div>
                <div class="field">
                    <label>Phone</label>
                    <asp:TextBox ID="txtPhone" runat="server" />
                </div>
                <div class="field">
                    <label>Address</label>
                    <asp:TextBox ID="txtAddress" runat="server" />
                </div>
            </div>

            <hr class="divider" />
            <div class="section-label">Change Password <span style="color:var(--muted);font-size:0.7rem;">(leave blank to keep current)</span></div>
            <div class="field">
                <label>New Password</label>
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Enter new password" />
            </div>

            <asp:Button ID="btnSave" runat="server" Text="Save Changes" CssClass="btn-save" OnClick="btnSave_Click" />
        </div>
    </div>
</form>
</body>
</html>
