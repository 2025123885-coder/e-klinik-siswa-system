<%-- 
    Document   : login
    Created on : Dec 27, 2026, 12:27:12 AM
    Author     : Admin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>E-Klinik Siswa - Campus Health &amp; Medical Leave Portal</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<%!
    private String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>
<%
String errMessage = (String) request.getAttribute("errMessage");
String notice = (String) request.getAttribute("notice");
%>

    <div class="container auth-wrapper">
        <header class="auth-header">
            <div class="logo-box">
                <img src="clinic_siswa.png" alt="E-Klinik Siswa Logo">
            </div>
            <div class="brand-title">
                <h1>E-Klinik Siswa</h1>
                <p>Campus Health &amp; Medical Leave Portal</p>
            </div>
        </header>

        <div class="content">
            <% if (notice != null && !notice.trim().isEmpty()) { %>
                <div class="notice-box"><span><%= esc(notice) %></span></div>
            <% } %>
            <% if (errMessage != null && !errMessage.trim().isEmpty()) { %>
                <div class="notice-box error"><span><%= esc(errMessage) %></span></div>
            <% } %>

            <form action="LoginServlet" method="post">
                <div class="form-group">
                    <label for="username">Email / ID Number</label>
                    <input type="text" id="username" name="username" required placeholder="e.g. alex.student@eklinik.edu.my or 2023881204">
                </div>
                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" required placeholder="Enter password">
                </div>
                <button type="submit" class="btn-full">Sign In</button>
            </form>

            <p class="auth-footer">
               New student? <a href="registration.jsp">Register Student Account</a>
            </p>
        </div>
    </div>
</body>
</html>