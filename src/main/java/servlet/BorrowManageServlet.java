package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Calendar;
import java.util.Date;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import dbUtil.DBUtil;

@WebServlet("/BorrowManageServlet")
public class BorrowManageServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    // 借阅有效期：30天
    private static final int BORROW_DAYS = 30;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("user_id");
        if (userId == null) {
            request.setAttribute("message", "请先登录!");
            request.getRequestDispatcher("login.jsp").forward(request, response);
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
                case "borrow":
                    int borrowBookId = Integer.parseInt(request.getParameter("book_id"));

                    // 检查图书库存和状态
                    String checkBookSql = "SELECT stock, status FROM book WHERE book_id=?";
                    pstmt = conn.prepareStatement(checkBookSql);
                    pstmt.setInt(1, borrowBookId);
                    rs = pstmt.executeQuery();
                    if (!rs.next() || !"可借".equals(rs.getString("status")) || rs.getInt("stock") <= 0) {
                        conn.rollback();
                        request.setAttribute("message", "借阅失败:图书不可借或库存不足!");
                        break;
                    }

                    // 检查用户是否已借阅该图书（未归还）
                    String checkBorrowSql = "SELECT record_id FROM borrow_record WHERE user_id=? AND book_id=? AND status='借出'";
                    pstmt = conn.prepareStatement(checkBorrowSql);
                    pstmt.setInt(1, userId);
                    pstmt.setInt(2, borrowBookId);
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        conn.rollback();
                        request.setAttribute("message", "借阅失败:您已借阅该图书，未归还前不可重复借阅!");
                        break;
                    }

                    // 计算应还日期（当前日期+30天）
                    Calendar calendar = Calendar.getInstance();
                    calendar.setTime(new Date());
                    calendar.add(Calendar.DAY_OF_MONTH, BORROW_DAYS);
                    java.sql.Date dueDate = new java.sql.Date(calendar.getTimeInMillis());

                    // 添加借阅记录
                    String borrowSql = "INSERT INTO borrow_record(user_id, book_id, borrow_date, due_date, status) "
                            + "VALUES(?, ?, ?, ?, '借出')";
                    pstmt = conn.prepareStatement(borrowSql);
                    pstmt.setInt(1, userId);
                    pstmt.setInt(2, borrowBookId);
                    pstmt.setTimestamp(3, new java.sql.Timestamp(new Date().getTime()));
                    pstmt.setDate(4, dueDate);
                    pstmt.executeUpdate();

                    // 更新图书库存
                    String updateStockSql = "UPDATE book SET stock=stock-1 WHERE book_id=?";
                    pstmt = conn.prepareStatement(updateStockSql);
                    pstmt.setInt(1, borrowBookId);
                    pstmt.executeUpdate();

                    conn.commit();
                    request.setAttribute("message", "图书借阅成功!应还日期:" + dueDate);
                    break;

                case "return":
                    int returnRecordId = Integer.parseInt(request.getParameter("record_id"));
                    int returnBookId = Integer.parseInt(request.getParameter("book_id"));

                    // 检查借阅记录状态
                    String checkRecordSql = "SELECT status FROM borrow_record WHERE record_id=? AND user_id=?";
                    pstmt = conn.prepareStatement(checkRecordSql);
                    pstmt.setInt(1, returnRecordId);
                    pstmt.setInt(2, userId);
                    rs = pstmt.executeQuery();
                    if (!rs.next() || !"借出".equals(rs.getString("status"))) {
                        conn.rollback();
                        request.setAttribute("message", "归还失败:该借阅记录不存在或已归还!");
                        break;
                    }

                    // 更新借阅记录（设置归还日期和状态）
                    String returnSql = "UPDATE borrow_record SET return_date=?, status=? WHERE record_id=?";
                    pstmt = conn.prepareStatement(returnSql);
                    pstmt.setTimestamp(1, new java.sql.Timestamp(new Date().getTime()));

                    // 检查是否逾期
                    String checkDueSql = "SELECT due_date FROM borrow_record WHERE record_id=?";
                    pstmt = conn.prepareStatement(checkDueSql);
                    pstmt.setInt(1, returnRecordId);
                    rs = pstmt.executeQuery();
                    rs.next();
                    Date dueDateDb = rs.getDate("due_date");
                    String status = new Date().after(dueDateDb) ? "逾期" : "已还";
                    pstmt = conn.prepareStatement(returnSql);
                    pstmt.setTimestamp(1, new java.sql.Timestamp(new Date().getTime()));
                    pstmt.setString(2, status);
                    pstmt.setInt(3, returnRecordId);
                    pstmt.executeUpdate();

                    // 更新图书库存
                    String addStockSql = "UPDATE book SET stock=stock+1 WHERE book_id=?";
                    pstmt = conn.prepareStatement(addStockSql);
                    pstmt.setInt(1, returnBookId);
                    pstmt.executeUpdate();

                    conn.commit();
                    request.setAttribute("message", "图书归还成功!状态:" + status);
                    break;

                default:
                    request.setAttribute("message", "操作类型错误!");
            }

            // 重新加载借阅记录列表
            String recordListSql = "SELECT br.record_id, b.book_id, b.book_name, b.author, br.borrow_date, br.due_date, br.return_date, br.status "
                    + "FROM borrow_record br JOIN book b ON br.book_id=b.book_id WHERE br.user_id=? ORDER BY br.borrow_date DESC";
            pstmt = conn.prepareStatement(recordListSql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            request.setAttribute("borrowRecordList", rs);
            request.getRequestDispatcher("borrow_record.jsp").forward(request, response);

        } catch (SQLException e) {
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            request.setAttribute("message", "操作失败:" + e.getMessage());
            request.getRequestDispatcher("borrow_record.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            request.setAttribute("message", "参数格式错误!请检查输入数据");
            request.getRequestDispatcher("borrow_record.jsp").forward(request, response);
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
        Integer userId = (Integer) session.getAttribute("user_id");
        if (userId == null) {
            request.setAttribute("message", "请先登录!");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT br.record_id, b.book_id, b.book_name, b.author, br.borrow_date, br.due_date, br.return_date, br.status "
                    + "FROM borrow_record br JOIN book b ON br.book_id=b.book_id WHERE br.user_id=? ORDER BY br.borrow_date DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            request.setAttribute("borrowRecordList", rs);
            request.getRequestDispatcher("borrow_record.jsp").forward(request, response);
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("message", "加载借阅记录失败:" + e.getMessage());
            request.getRequestDispatcher("error.jsp").forward(request, response);
        } finally {
            DBUtil.closeResultSet(rs);
            DBUtil.closePreparedStatement(pstmt);
            DBUtil.closeConnection(conn);
        }
    }
}
