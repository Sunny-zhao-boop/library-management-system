package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Date;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import dbUtil.DBUtil;

@WebServlet("/UserManageServlet")
public class UserManageServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession();
        if (!"管理员".equals(session.getAttribute("role"))) {
            request.setAttribute("message", "无权限操作!仅管理员可管理用户信息");
            request.getRequestDispatcher("error.jsp").forward(request, response);
            return;
        }

        String action = request.getParameter("action");
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            switch (action) {
                case "add":
                    String username = request.getParameter("username");
                    String password = request.getParameter("password");
                    String realName = request.getParameter("real_name");
                    String phone = request.getParameter("phone");
                    String role = request.getParameter("role");

                    // 检查用户名是否已存在
                    String checkUserSql = "SELECT user_id FROM user WHERE username=?";
                    pstmt = conn.prepareStatement(checkUserSql);
                    pstmt.setString(1, username);
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        conn.rollback();
                        request.setAttribute("message", "添加失败:用户名已存在!");
                        break;
                    }

                    String addSql = "INSERT INTO user(username, password, real_name, role, status, phone, create_time) "
                            + "VALUES(?, ?, ?, ?, '正常', ?, ?)";
                    pstmt = conn.prepareStatement(addSql);
                    pstmt.setString(1, username);
                    pstmt.setString(2, password);
                    pstmt.setString(3, realName);
                    pstmt.setString(4, role);
                    pstmt.setString(5, phone);
                    pstmt.setTimestamp(6, new java.sql.Timestamp(new Date().getTime()));

                    int addRows = pstmt.executeUpdate();
                    if (addRows > 0) {
                        conn.commit();
                        request.setAttribute("message", "用户添加成功!");
                    } else {
                        conn.rollback();
                        request.setAttribute("message", "用户添加失败!");
                    }
                    break;

                case "edit":
                    int userId = Integer.parseInt(request.getParameter("user_id"));
                    String newRealName = request.getParameter("real_name");
                    String newPhone = request.getParameter("phone");
                    String newStatus = request.getParameter("status");
                    String newRole = request.getParameter("role");

                    String editSql = "UPDATE user SET real_name=?, phone=?, status=?, role=? WHERE user_id=?";
                    pstmt = conn.prepareStatement(editSql);
                    pstmt.setString(1, newRealName);
                    pstmt.setString(2, newPhone);
                    pstmt.setString(3, newStatus);
                    pstmt.setString(4, newRole);
                    pstmt.setInt(5, userId);

                    int editRows = pstmt.executeUpdate();
                    if (editRows > 0) {
                        conn.commit();
                        request.setAttribute("message", "用户信息修改成功!");
                    } else {
                        conn.rollback();
                        request.setAttribute("message", "用户信息修改失败!");
                    }
                    break;

                case "delete":
                    int delUserId = Integer.parseInt(request.getParameter("user_id"));
                    String checkBorrowSql = "SELECT record_id FROM borrow_record WHERE user_id=? AND status='借出'";
                    pstmt = conn.prepareStatement(checkBorrowSql);
                    pstmt.setInt(1, delUserId);
                    rs = pstmt.executeQuery();

                    if (rs.next()) {
                        conn.rollback();
                        request.setAttribute("message", "删除失败:该用户存在未归还的借阅记录!");
                        break;
                    }

                    String deleteSql = "DELETE FROM user WHERE user_id=?";
                    pstmt = conn.prepareStatement(deleteSql);
                    pstmt.setInt(1, delUserId);

                    int delRows = pstmt.executeUpdate();
                    if (delRows > 0) {
                        conn.commit();
                        request.setAttribute("message", "用户删除成功!");
                    } else {
                        conn.rollback();
                        request.setAttribute("message", "用户删除失败!");
                    }
                    break;

                default:
                    request.setAttribute("message", "操作类型错误!");
            }

            // 重新加载用户列表
            String listSql = "SELECT * FROM user ORDER BY user_id";
            pstmt = conn.prepareStatement(listSql);
            rs = pstmt.executeQuery();
            request.setAttribute("userList", rs);
            request.getRequestDispatcher("user_manage.jsp").forward(request, response);

        } catch (SQLException e) {
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            request.setAttribute("message", "操作失败:" + e.getMessage());
            request.getRequestDispatcher("user_manage.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            request.setAttribute("message", "参数格式错误!请检查输入数据");
            request.getRequestDispatcher("user_manage.jsp").forward(request, response);
        } finally {
            DBUtil.closeResultSet(rs);
            DBUtil.closePreparedStatement(pstmt);
            DBUtil.closeConnection(conn);
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession();
        if (!"管理员".equals(session.getAttribute("role"))) {
            request.setAttribute("message", "无权限访问!仅管理员可管理用户信息");
            request.getRequestDispatcher("error.jsp").forward(request, response);
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM user ORDER BY user_id";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            request.setAttribute("userList", rs);
            request.getRequestDispatcher("user_manage.jsp").forward(request, response);
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("message", "加载用户列表失败:" + e.getMessage());
            request.getRequestDispatcher("error.jsp").forward(request, response);
        } finally {
            DBUtil.closeResultSet(rs);
            DBUtil.closePreparedStatement(pstmt);
            DBUtil.closeConnection(conn);
        }
    }
}