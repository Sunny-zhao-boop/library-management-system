package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import dbUtil.DBUtil;

@WebServlet("/BookQueryServlet")
public class BookQueryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession();
        if (session.getAttribute("user_id") == null) {
            request.setAttribute("message", "请先登录!");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        String queryType = request.getParameter("query_type");
        String keyword = request.getParameter("keyword");
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = "";

        try {
            conn = DBUtil.getConnection();

            switch (queryType) {
                case "bookName":
                    sql = "SELECT * FROM book WHERE book_name LIKE ? AND status='可借' ORDER BY book_id";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setString(1, "%" + keyword + "%");
                    break;
                case "author":
                    sql = "SELECT * FROM book WHERE author LIKE ? AND status='可借' ORDER BY book_id";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setString(1, "%" + keyword + "%");
                    break;
                case "category":
                    sql = "SELECT * FROM book WHERE category LIKE ? AND status='可借' ORDER BY book_id";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setString(1, "%" + keyword + "%");
                    break;
                case "isbn":
                    sql = "SELECT * FROM book WHERE isbn=? AND status='可借' ORDER BY book_id";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setString(1, keyword);
                    break;
                default:
                    request.setAttribute("message", "查询类型错误!");
                    request.getRequestDispatcher("book_query.jsp").forward(request, response);
                    return;
            }

            rs = pstmt.executeQuery();
            request.setAttribute("queryResult", rs);
            request.setAttribute("queryType", queryType);
            request.setAttribute("keyword", keyword);
            request.getRequestDispatcher("book_query.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("message", "查询失败:" + e.getMessage());
            request.getRequestDispatcher("error.jsp").forward(request, response);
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
        if (session.getAttribute("user_id") == null) {
            request.setAttribute("message", "请先登录!");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        request.getRequestDispatcher("book_query.jsp").forward(request, response);
    }
}
