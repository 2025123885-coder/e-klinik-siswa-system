/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 *
 * @author Admin
 */
public class LoginServlet extends HttpServlet {

    private static final String DB_URL = "jdbc:derby://localhost:1527/eklinik";
    private static final String DB_USER = "app";
    private static final String DB_PASS = "app";
    
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        
String username = request.getParameter("username");
        String password = request.getParameter("password");

        if (username == null || username.trim().isEmpty()
                || password == null || password.trim().isEmpty()) {
            request.setAttribute("errMessage", "Please enter both Email / ID Number and Password.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        String u = username.trim();
        String resolvedId = u;
        String resolvedName = u;
        String resolvedRole = null;
        boolean studentArchived = false;

        String adminSql = "SELECT ADMIN_ID, ADMIN_NAME FROM APP.CLINIC_ADMIN "
                + "WHERE (ADMIN_ID = ? OR ADMIN_EMAIL = ?) AND ADMIN_PASSWORD = ?";
        String moSql = "SELECT MED_OFFICER_ID, MED_OFFICER_NAME FROM APP.MEDICAL_OFFICER "
                + "WHERE (MED_OFFICER_ID = ? OR MED_OFFICER_EMAIL = ?) AND MED_OFFICER_PASSWORD = ?";
        String studentSql = "SELECT STUDENT_ID, STUDENT_NAME, STUDENT_IS_ARCHIVED FROM APP.STUDENT "
                + "WHERE (STUDENT_ID = ? OR STUDENT_EMAIL = ?) AND STUDENT_PASSWORD = ?";

        try {
            Class.forName("org.apache.derby.jdbc.ClientDriver");
            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {

                // 1) Admin
                try (PreparedStatement ps = conn.prepareStatement(adminSql)) {
                    ps.setString(1, u);
                    ps.setString(2, u);
                    ps.setString(3, password);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            resolvedId = rs.getString("ADMIN_ID");
                            resolvedName = rs.getString("ADMIN_NAME");
                            resolvedRole = "admin";
                        }
                    }
                }

                // 2) Medical Officer (MO)
                if (resolvedRole == null) {
                    try (PreparedStatement ps = conn.prepareStatement(moSql)) {
                        ps.setString(1, u);
                        ps.setString(2, u);
                        ps.setString(3, password);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next()) {
                                resolvedId = rs.getString("MED_OFFICER_ID");
                                resolvedName = rs.getString("MED_OFFICER_NAME");
                                resolvedRole = "mo";
                            }
                        }
                    }
                }

                // 3) Student
                if (resolvedRole == null) {
                    try (PreparedStatement ps = conn.prepareStatement(studentSql)) {
                        ps.setString(1, u);
                        ps.setString(2, u);
                        ps.setString(3, password);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next()) {
                                int isArchived = 0;
                                try {
                                    isArchived = rs.getInt("STUDENT_IS_ARCHIVED");
                                } catch (Exception ignored) {
                                }
                                studentArchived = (isArchived == 1);
                                resolvedId = rs.getString("STUDENT_ID");
                                resolvedName = rs.getString("STUDENT_NAME");
                                resolvedRole = "student";
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            request.setAttribute("errMessage", "Login database error: " + e.getMessage());
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        if (resolvedRole == null) {
            request.setAttribute("errMessage", "Invalid ID/email or password.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        HttpSession session = request.getSession(true);
        session.setAttribute("userName", (resolvedName != null && !resolvedName.trim().isEmpty())
                ? resolvedName.trim()
                : resolvedId);
        session.setAttribute("userId", resolvedId);
        session.setAttribute("role", resolvedRole);
        session.setAttribute("isArchived", "student".equals(resolvedRole) && studentArchived);

        if ("admin".equals(resolvedRole)) {
            response.sendRedirect(request.getContextPath() + "/AdminServlet?tab=overview");
        } else if ("mo".equals(resolvedRole)) {
            response.sendRedirect(request.getContextPath() + "/MoServlet?tab=overview");
        } else {
            response.sendRedirect(request.getContextPath() + "/StudentServlet?tab=overview");
        }
    }

    // <editor-fold defaultstate="collapsed" desc="HttpServlet methods. Click on the + sign on the left to edit the code.">
    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    /**
     * Handles the HTTP <code>POST</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
