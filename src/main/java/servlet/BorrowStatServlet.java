package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Date;
import java.text.SimpleDateFormat;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import dbUtil.DBUtil;

@WebServlet("/BorrowStatServlet")
public class BorrowStatServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final SimpleDateFormat MONTH_FORMAT = new SimpleDateFormat("yyyy-MM");

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession();
        if (!"管理员".equals(session.getAttribute("role"))) {
            request.setAttribute("message", "无权限操作!仅管理员可查看借阅统计");
            request.getRequestDispatcher("error.jsp").forward(request, response);
            return;
        }

        String statMonth = request.getParameter("stat_month");
        if (statMonth == null || statMonth.isEmpty()) {
            statMonth = MONTH_FORMAT.format(new Date());
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            // 统计当月借阅数据
            String statSql = "SELECT "
                    + "(SELECT COUNT(*) FROM borrow_record WHERE DATE_FORMAT(borrow_date, '%Y-%m')=? AND status IN ('借出','已还','逾期')) AS total_borrow, "
                    + "(SELECT COUNT(*) FROM borrow_record WHERE DATE_FORMAT(return_date, '%Y-%m')=? AND status IN ('已还','逾期')) AS total_return, "
                    + "(SELECT COUNT(*) FROM borrow_record WHERE DATE_FORMAT(borrow_date, '%Y-%m')=? AND status='逾期') AS overdue_count";
            pstmt = conn.prepareStatement(statSql);
            pstmt.setString(1, statMonth);
            pstmt.setString(2, statMonth);
            pstmt.setString(3, statMonth);
            rs = pstmt.executeQuery();
            rs.next();

            int totalBorrow = rs.getInt("total_borrow");
            int totalReturn = rs.getInt("total_return");
            int overdueCount = rs.getInt("overdue_count");

            // 检查统计记录是否已存在，不存在则新增
            String checkStatSql = "SELECT stat_id FROM borrow_statistics WHERE stat_month=?";
            pstmt = conn.prepareStatement(checkStatSql);
            pstmt.setString(1, statMonth);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                // 更新现有统计记录
                String updateStatSql = "UPDATE borrow_statistics SET total_borrow=?, total_return=?, overdue_count=?, create_time=? WHERE stat_month=?";
                pstmt = conn.prepareStatement(updateStatSql);
                pstmt.setInt(1, totalBorrow);
                pstmt.setInt(2, totalReturn);
                pstmt.setInt(3, overdueCount);
                pstmt.setTimestamp(4, new java.sql.Timestamp(new Date().getTime()));
                pstmt.setString(5, statMonth);
                pstmt.executeUpdate();
            } else {
                // 新增统计记录
                String addStatSql = "INSERT INTO borrow_statistics(stat_month, total_borrow, total_return, overdue_count, create_time) "
                        + "VALUES(?, ?, ?, ?, ?)";
                pstmt = conn.prepareStatement(addStatSql);
                pstmt.setString(1, statMonth);
                pstmt.setInt(2, totalBorrow);
                pstmt.setInt(3, totalReturn);
                pstmt.setInt(4, overdueCount);
                pstmt.setTimestamp(5, new java.sql.Timestamp(new Date().getTime()));
                pstmt.executeUpdate();
            }

            // 获取统计列表（近6个月）
            String listSql = "SELECT stat_month, total_borrow, total_return, overdue_count "
                    + "FROM borrow_statistics "
                    + "WHERE stat_month <= ? "
                    + "ORDER BY stat_month DESC LIMIT 6";
            pstmt = conn.prepareStatement(listSql);
            pstmt.setString(1, statMonth);
            rs = pstmt.executeQuery();

            request.setAttribute("currentMonth", statMonth);
            request.setAttribute("statList", rs);
            request.getRequestDispatcher("borrow_stat.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("message", "统计失败:" + e.getMessage());
            request.getRequestDispatcher("error.jsp").forward(request, response);
        } finally {
            DBUtil.closeResultSet(rs);
            DBUtil.closePreparedStatement(pstmt);
            DBUtil.closeConnection(conn);
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }
}