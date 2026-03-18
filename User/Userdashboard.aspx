<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Userdashboard.aspx.cs" Inherits="KumariCinema.User.Userdashboard" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Now Showing</title>
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        :root {
            --bg: #0d0d0d; --surface: #161616; --surface2: #1f1f1f;
            --border: #2a2a2a; --gold: #e8b400; --gold-dim: #a07d00;
            --text: #f0f0f0; --muted: #666; --danger: #e84040; --success: #40c070;
        }
        body { font-family: 'DM Sans', sans-serif; background: var(--bg); color: var(--text); min-height: 100vh; }

        /* TOPBAR */
        .topbar { background: var(--surface); border-bottom: 1px solid var(--border); padding: 0 32px; display: flex; align-items: center; justify-content: space-between; height: 60px; position: sticky; top: 0; z-index: 100; }
        .logo { font-family: 'Bebas Neue', sans-serif; font-size: 1.4rem; color: var(--gold); letter-spacing: 3px; }
        .nav-links { display: flex; align-items: center; gap: 24px; }
        .nav-links a { color: #999; text-decoration: none; font-size: 0.88rem; font-weight: 500; transition: color 0.15s; }
        .nav-links a:hover, .nav-links a.active { color: var(--gold); }
        .user-pill { display: flex; align-items: center; gap: 10px; }
        .avatar { width: 32px; height: 32px; border-radius: 50%; background: var(--gold); color: #111; display: flex; align-items: center; justify-content: center; font-weight: 700; font-size: 0.85rem; }
        .username { font-size: 0.85rem; font-weight: 500; }
        .btn-logout { padding: 6px 14px; background: transparent; border: 1px solid #444; border-radius: 5px; color: var(--muted); font-size: 0.8rem; cursor: pointer; font-family: 'DM Sans', sans-serif; text-decoration: none; transition: all 0.15s; }
        .btn-logout:hover { border-color: var(--danger); color: var(--danger); }

        /* CONTENT */
        .content { padding: 36px 32px; max-width: 1200px; margin: 0 auto; }
        .section-title { font-family: 'Bebas Neue', sans-serif; font-size: 1.6rem; letter-spacing: 2px; margin-bottom: 4px; }
        .section-sub { font-size: 0.82rem; color: var(--muted); margin-bottom: 28px; }

        /* MOVIE GRID */
        .movie-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(180px, 1fr)); gap: 20px; }
        .movie-card { background: var(--surface); border: 1px solid var(--border); border-radius: 10px; overflow: hidden; text-decoration: none; color: inherit; display: block; transition: transform 0.15s, border-color 0.15s; }
        .movie-card:hover { transform: translateY(-4px); border-color: var(--gold-dim); }
        .movie-poster { width: 100%; aspect-ratio: 2/3; object-fit: cover; background: #1a1a1a; display: block; }
        .poster-placeholder { width: 100%; aspect-ratio: 2/3; background: #1a1a1a; display: flex; align-items: center; justify-content: center; font-size: 1.5rem; color: var(--muted); }
        .movie-info { padding: 12px; }
        .movie-title { font-weight: 600; font-size: 0.88rem; color: var(--text); margin-bottom: 4px; line-height: 1.3; }
        .movie-genre { font-size: 0.72rem; color: var(--muted); margin-bottom: 8px; }
        .movie-lang { display: inline-block; font-size: 0.68rem; background: rgba(232,180,0,0.1); color: var(--gold); border-radius: 20px; padding: 2px 8px; margin-bottom: 10px; }
        .btn-book { display: block; width: 100%; padding: 8px; background: var(--gold); color: #111; border: none; border-radius: 5px; font-size: 0.8rem; font-weight: 700; text-align: center; cursor: pointer; font-family: 'DM Sans', sans-serif; text-decoration: none; transition: background 0.15s; }
        .btn-book:hover { background: var(--gold-dim); }

        .empty { padding: 60px 20px; text-align: center; color: var(--muted); }
        .empty-icon { font-size: 3rem; margin-bottom: 12px; }
    </style>
</head>
<body>
<form id="form1" runat="server">

    <div class="topbar">
        <div class="logo">KUMARI CINEMAS</div>
        <div class="nav-links">
            <a href="Userdashboard.aspx" class="active"><i class="fa-solid fa-clapperboard" style="margin-right:5px;"></i> Now Showing</a>
            <a href="MyBookings.aspx"><i class="fa-solid fa-receipt" style="margin-right:5px;"></i> My Bookings</a>
            <a href="Profile.aspx"><i class="fa-solid fa-user" style="margin-right:5px;"></i> Profile</a>
        </div>
        <div class="user-pill">
            <div class="avatar"><asp:Literal ID="litAvatar" runat="server" /></div>
            <span class="username"><asp:Literal ID="litName" runat="server" /></span>
            <asp:LinkButton ID="btnLogout" runat="server" CssClass="btn-logout" OnClick="btnLogout_Click" Text="Sign Out" />
        </div>
    </div>

    <div class="content">
        <div class="section-title">Now Showing</div>
        <div class="section-sub">Select a movie to view showtimes and book your seat</div>

        <div class="movie-grid">
            <asp:Repeater ID="rptMovies" runat="server">
                <ItemTemplate>
                    <a class="movie-card" href='MovieDetail.aspx?mid=<%# Eval("MovieID") %>'>
                        <%# Eval("PosterImage") != DBNull.Value && !string.IsNullOrEmpty(Eval("PosterImage").ToString())
                            ? "<img class='movie-poster' src='../Image/Movies/" + Eval("PosterImage") + "' onerror=\"this.style.display='none'\" />"
                            : "<div class='poster-placeholder'><i class='fa-solid fa-film'></i></div>" %>
                        <div class="movie-info">
                            <div class="movie-title"><%# Eval("Title") %></div>
                            <div class="movie-genre"><%# Eval("Genre") %> · <%# Eval("Duration") %> min</div>
                            <span class="movie-lang"><%# Eval("Language") %></span>
                            <span class="btn-book">Book Now</span>
                        </div>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <asp:Panel ID="pnlEmpty" runat="server" CssClass="empty" Visible="false">
            <div class="empty-icon"><i class="fa-solid fa-film"></i></div>
            <div>No movies currently showing. Check back soon!</div>
        </asp:Panel>
    </div>

</form>
</body>
</html>
