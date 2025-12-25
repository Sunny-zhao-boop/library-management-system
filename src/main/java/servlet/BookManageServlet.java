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

@WebServlet("/BookManageServlet")
public class BookManageServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession();
        if (!"管理员".equals(session.getAttribute("role"))) {
            request.setAttribute("message", "无权限操作!仅管理员可管理图书信息");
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
                    String bookName = request.getParameter("book_name");
                    String author = request.getParameter("author");
                    String publisher = request.getParameter("publisher");
                    String publishDate = request.getParameter("publish_date");
                    String isbn = request.getParameter("isbn");
                    String category = request.getParameter("category");
                    int stock = Integer.parseInt(request.getParameter("stock"));
                    String location = request.getParameter("location");

                    String addSql = "INSERT INTO book(book_name, author, publisher, publish_date, isbn, category, stock, location, status) "
                            + "VALUES(?, ?, ?, ?, ?, ?, ?, ?, '可借')";
                    pstmt = conn.prepareStatement(addSql);
                    pstmt.setString(1, bookName);
                    pstmt.setString(2, author);
                    pstmt.setString(3, publisher);
                    pstmt.setDate(4, java.sql.Date.valueOf(publishDate));
                    pstmt.setString(5, isbn);
                    pstmt.setString(6, category);
                    pstmt.setInt(7, stock);
                    pstmt.setString(8, location);

                    int addRows = pstmt.executeUpdate();
                    if (addRows > 0) {
                        conn.commit();
                        request.setAttribute("message", "图书入库成功!");
                    } else {
                        conn.rollback();
                        request.setAttribute("message", "图书入库失败!");
                    }
                    break;

                case "edit":
                    int bookId = Integer.parseInt(request.getParameter("book_id"));
                    String newBookName = request.getParameter("book_name");
                    String newAuthor = request.getParameter("author");
                    String newCategory = request.getParameter("category");
                    int newStock = Integer.parseInt(request.getParameter("stock"));
                    String newStatus = request.getParameter("status");

                    String editSql = "UPDATE book SET book_name=?, author=?, category=?, stock=?, status=? WHERE book_id=?";
                    pstmt = conn.prepareStatement(editSql);
                    pstmt.setString(1, newBookName);
                    pstmt.setString(2, newAuthor);
                    pstmt.setString(3, newCategory);
                    pstmt.setInt(4, newStock);
                    pstmt.setString(5, newStatus);
                    pstmt.setInt(6, bookId);

                    int editRows = pstmt.executeUpdate();
                    if (editRows > 0) {
                        conn.commit();
                        request.setAttribute("message", "图书信息修改成功!");
                    } else {
                        conn.rollback();
                        request.setAttribute("message", "图书信息修改失败!");
                    }
                    break;

                case "delete":
                    int delBookId = Integer.parseInt(request.getParameter("book_id"));
                    String checkSql = "SELECT record_id FROM borrow_record WHERE book_id=? AND status='借出'";
                    pstmt = conn.prepareStatement(checkSql);
                    pstmt.setInt(1, delBookId);
                    rs = pstmt.executeQuery();

                    if (rs.next()) {
                        conn.rollback();
                        request.setAttribute("message", "删除失败:该图书存在未归还的借阅记录!");
                        break;
                    }

                    String deleteSql = "DELETE FROM book WHERE book_id=?";
                    pstmt = conn.prepareStatement(deleteSql);
                    pstmt.setInt(1, delBookId);

                    int delRows = pstmt.executeUpdate();
                    if (delRows > 0) {
                        conn.commit();
                        request.setAttribute("message", "图书删除成功!");
                    } else {
                        conn.rollback();
                        request.setAttribute("message", "图书删除失败!");
                    }
                    break;

                default:
                    request.setAttribute("message", "操作类型错误!");
            }

            // 重新加载图书列表
            String listSql = "SELECT * FROM book ORDER BY book_id";
            pstmt = conn.prepareStatement(listSql);
            rs = pstmt.executeQuery();
            request.setAttribute("bookList", rs);
            request.getRequestDispatcher("book_manage.jsp").forward(request, response);

        } catch (SQLException e) {
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            request.setAttribute("message", "操作失败:" + e.getMessage());
            request.getRequestDispatcher("book_manage.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            request.setAttribute("message", "参数格式错误!请检查输入数据");
            request.getRequestDispatcher("book_manage.jsp").forward(request, response);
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
            request.setAttribute("message", "无权限访问!仅管理员可管理图书信息");
            request.getRequestDispatcher("error.jsp").forward(request, response);
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM book ORDER BY book_id";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            request.setAttribute("bookList", rs);
            request.getRequestDispatcher("book_manage.jsp").forward(request, response);
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("message", "加载图书列表失败:" + e.getMessage());
            request.getRequestDispatcher("error.jsp").forward(request, response);
        } finally {
            DBUtil.closeResultSet(rs);
            DBUtil.closePreparedStatement(pstmt);
            DBUtil.closeConnection(conn);
        }
    }
}
