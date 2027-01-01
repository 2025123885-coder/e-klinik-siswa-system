<%-- 
    Document   : registration
    Created on : Dec 27, 2026, 12:27:29 AM
    Author     : Admin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register Student Account - E-Klinik Siswa</title>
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
String errorMessage = (String) request.getAttribute("errorMessage");
%>

    <div class="container auth-wrapper">
        <header class="auth-header">
            <div class="logo-box">
                <img src="clinic_siswa.png" alt="E-Klinik Siswa Logo">
            </div>
            <div class="brand-title">
                <h1>E-Klinik Siswa</h1>
                <p>Student Account Registration</p>
            </div>
        </header>

        <div class="content">
            <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>
                <div class="notice-box error"><span><%= esc(errorMessage) %></span></div>
            <% } %>

            <form name="regForm" action="RegisterServlet" method="post" onsubmit="return validateForm();">
                <div class="form-group">
                    <label for="name">Full Name</label>
                    <input type="text" id="name" name="name" required placeholder="e.g. Alex Johnson">
                </div>
                <div class="form-group">
                    <label for="matricNo">Matric No</label>
                    <input type="text" id="matricNo" name="matricNo" required placeholder="e.g. 2023881204">
                </div>
                <div class="form-group">
                    <label for="email">Email</label>
                    <input type="email" id="email" name="email" required placeholder="e.g. student@eklinik.edu.my">
                </div>
                <div class="form-group">
                    <label for="gradYear">Graduation Year</label>
                    <input type="number" id="gradYear" name="gradYear" min="2028" max="2035" required placeholder="e.g. 2027">
                </div>
                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" required placeholder="Create password (min. 6 chars)">
                </div>
                <div class="form-group">
                    <label for="confirmPassword">Confirm Password</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" required placeholder="Re-enter password">
                </div>
                <button type="submit" class="btn-full">Confirm Registration</button>
            </form>

            <p class="auth-footer">
                Already registered? <a href="login.jsp">Back to Login</a>
            </p>
        </div>
    </div>

    <script>
        function validateForm() {
            var pass = document.getElementById('password').value;
            var confirmPass = document.getElementById('confirmPassword').value;
            if (pass.length < 6) {
                alert('Password must be at least 6 characters.');
                return false;
            }
            if (pass !== confirmPass) {
                alert('Passwords do not match.');
                return false;
            }
            return true;
        }
    </script>
</body>
</html>