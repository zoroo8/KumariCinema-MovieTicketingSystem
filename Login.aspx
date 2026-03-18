<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="KumariCinema.Login" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>KumariCinemas - Login</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: Arial, sans-serif;
            background: #111;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .box {
            background: #1a1a1a;
            border: 1px solid #333;
            border-radius: 8px;
            padding: 40px;
            width: 400px;
        }
        h2 { color: #fff; text-align: center; margin-bottom: 4px; }
        .sub { color: #888; text-align: center; font-size: 0.85rem; margin-bottom: 28px; }
        .field { margin-bottom: 16px; }
        label { display: block; color: #aaa; font-size: 0.8rem; margin-bottom: 6px; }
        input[type="text"], input[type="password"] {
            width: 100%;
            padding: 10px 14px;
            background: #222;
            border: 1px solid #444;
            border-radius: 5px;
            color: #fff;
            font-size: 0.9rem;
            outline: none;
        }
        input:focus { border-color: #e8b400; }
        .btn {
            width: 100%;
            padding: 11px;
            background: #e8b400;
            color: #111;
            border: none;
            border-radius: 5px;
            font-size: 1rem;
            font-weight: bold;
            cursor: pointer;
            margin-top: 6px;
        }
        .btn:hover { background: #d4a500; }
        .error { color: #ff5555; font-size: 0.83rem; text-align: center; margin-top: 10px; }
        .link { text-align: center; margin-top: 18px; color: #888; font-size: 0.83rem; }
        .link a { color: #e8b400; text-decoration: none; }
    </style>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
</head>
<body>
    <form id="form1" runat="server">
        <div class="box">
            <h2><i class="fa-solid fa-clapperboard" style="color:#e8b400; margin-right:8px;"></i>KumariCinemas</h2>
            <div class="sub">Sign in to your account</div>

            <div class="field">
                <label>Email</label>
                <asp:TextBox ID="txtEmail" runat="server" 
                    placeholder="Enter your email" />
            </div>

            <div class="field">
                <label>Password</label>
                <asp:TextBox ID="txtPassword" runat="server"
                    TextMode="Password"
                    placeholder="Enter your password" />
            </div>

            <asp:Button ID="btnLogin" runat="server"
                Text="Sign In" CssClass="btn"
                OnClick="btnLogin_Click" />

            <asp:Label ID="lblError" runat="server"
                CssClass="error" Visible="false" />

            <div class="link">
                No account? <a href="Register.aspx">Register here</a>
            </div>
        </div>
    </form>
</body>
</html>