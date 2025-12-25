<%@ page language="java" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%
    if (session.getAttribute("user_id") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>借阅记录</title>
    <style>
        /* 全局样式重置 */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: "Microsoft YaHei", Arial, sans-serif;
        }

        body {
            background-color: #f5f7fa;
            padding: 30px;
        }

        /* 标题样式 */
        h2 {
            color: #2c3e50;
            margin-bottom: 20px;
            font-weight: 600;
            border-bottom: 2px solid #3498db;
            padding-bottom: 10px;
            display: inline-block;
        }

        /* 提示信息样式 */
        .message {
            color: #27ae60;
            margin-bottom: 15px;
            font-size: 14px;
        }

        /* 表格样式 */
        .record-table {
            width: 100%;
            border-collapse: collapse;
            background-color: #fff;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            border-radius: 8px;
            overflow: hidden;
        }

        .record-table th {
            background-color: #3498db;
            color: #fff;
            padding: 12px 15px;
            text-align: left;
            font-weight: 500;
        }

        .record-table td {
            padding: 12px 15px;
            border-bottom: 1px solid #ecf0f1;
            color: #34495e;
        }

        .record-table tr:hover {
            background-color: #f8f9fa;
        }

        /* 最后一行去掉下边框 */
        .record-table tr:last-child td {
            border-bottom: none;
        }

        /* 按钮样式 */
        .return-btn {
            background-color: #2ecc71;
            color: #fff;
            border: none;
            padding: 6px 12px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 13px;
            transition: background-color 0.3s;
        }

        .return-btn:hover {
            background-color: #27ae60;
        }

        /* 返回按钮样式 */
        .back-link {
            display: inline-block;
            margin-top: 20px;
            padding: 8px 15px;
            background-color: #95a5a6;
            color: #fff;
            text-decoration: none;
            border-radius: 4px;
            transition: background-color 0.3s;
        }

        .back-link:hover {
            background-color: #7f8c8d;
        }

        /* 状态文字样式 */
        .status {
            padding: 3px 8px;
            border-radius: 4px;
            font-size: 12px;
        }
    </style>
</head>
<body>
    <h2>我的借阅记录</h2>
    <div class="message">${message}</div>

    <table class="record-table">
        <tr>
            <th>记录ID</th>
            <th>图书名称</th>
            <th>作者</th>
            <th>借阅日期</th>
            <th>应还日期</th>
            <th>归还日期</th>
            <th>状态</th>
            <th>操作</th>
        </tr>
        <%
            ResultSet rs = (ResultSet) request.getAttribute("borrowRecordList");
            if (rs != null) {
                while (rs.next()) {
                    String status = rs.getString("status");
        %>
        <tr>
            <td><%= rs.getInt("record_id") %></td>
            <td><%= rs.getString("book_name") %></td>
            <td><%= rs.getString("author") %></td>
            <td><%= rs.getTimestamp("borrow_date") %></td>
            <td><%= rs.getDate("due_date") %></td>
            <td><%= rs.getTimestamp("return_date") != null ? rs.getTimestamp("return_date") : "未归还" %></td>
            <td>
                <% 
                    if ("借出".equals(status)) {
                        out.print("<span style='background-color:#f1c40f;color:#fff;' class='status'>借出</span>");
                    } else if ("已归还".equals(status)) {
                        out.print("<span style='background-color:#27ae60;color:#fff;' class='status'>已归还</span>");
                    } else {
                        out.print("<span style='background-color:#e74c3c;color:#fff;' class='status'>" + status + "</span>");
                    }
                %>
            </td>
            <td>
                <% if ("借出".equals(status)) { %>
                <form action="BorrowManageServlet" method="post" style="margin:0;">
                    <input type="hidden" name="action" value="return">
                    <input type="hidden" name="record_id" value="<%= rs.getInt("record_id") %>">
                    <input type="hidden" name="book_id" value="<%= rs.getInt("book_id") %>">
                    <button type="submit" class="return-btn">归还</button>
                </form>
                <% } else { %>
                    -
                <% } %>
            </td>
        </tr>
        <%
                }
            } else {
        %>
        <tr>
            <td colspan="8" style="text-align:center; color:#7f8c8d;">暂无借阅记录</td>
        </tr>
        <%
            }
        %>
    </table>
    
    <div style="margin-top: 20px;">
        <a href="user_index.jsp" class="back-link">返回首页</a>
    </div>
</body>
</html>