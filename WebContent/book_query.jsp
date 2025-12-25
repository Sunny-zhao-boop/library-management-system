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
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书查询</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: "Microsoft YaHei", Arial, sans-serif;
        }
        
        body {
            background-color: #f5f7fa;
            padding: 20px;
            line-height: 1.6;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.08);
        }
        
        h2 {
            color: #2c3e50;
            margin-bottom: 25px;
            padding-bottom: 10px;
            border-bottom: 2px solid #3498db;
            font-size: 24px;
        }
        
        h3 {
            color: #34495e;
            margin: 30px 0 15px;
            font-size: 18px;
        }
        
        .message {
            color: #e74c3c;
            padding: 10px 15px;
            background-color: #fef2f2;
            border-radius: 4px;
            margin-bottom: 20px;
            border-left: 4px solid #e74c3c;
        }
        
        .query-form {
            background-color: #f8f9fa;
            padding: 25px;
            border-radius: 6px;
            margin-bottom: 30px;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        label {
            display: inline-block;
            width: 100px;
            font-weight: 500;
            color: #34495e;
            margin-right: 10px;
        }
        
        select, input[type="text"] {
            padding: 8px 12px;
            border: 1px solid #ddd;
            border-radius: 4px;
            width: 300px;
            font-size: 14px;
            transition: border-color 0.3s;
        }
        
        select:focus, input[type="text"]:focus {
            outline: none;
            border-color: #3498db;
            box-shadow: 0 0 0 2px rgba(52, 152, 219, 0.2);
        }
        
        button {
            background-color: #3498db;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            transition: background-color 0.3s;
        }
        
        button:hover {
            background-color: #2980b9;
        }
        
        button:disabled {
            background-color: #bdc3c7;
            cursor: not-allowed;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            border-radius: 6px;
            overflow: hidden;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
        }
        
        th {
            background-color: #3498db;
            color: white;
            padding: 12px 15px;
            text-align: left;
            font-weight: 500;
        }
        
        td {
            padding: 12px 15px;
            border-bottom: 1px solid #ecf0f1;
            color: #2c3e50;
        }
        
        tr:nth-child(even) {
            background-color: #f8f9fa;
        }
        
        tr:hover {
            background-color: #e8f4fd;
        }
        
        .borrow-btn {
            background-color: #2ecc71;
            padding: 6px 12px;
            font-size: 13px;
        }
        
        .borrow-btn:hover {
            background-color: #27ae60;
        }
        
        .borrow-btn:disabled {
            background-color: #bdc3c7;
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .container {
                padding: 15px;
            }
            
            select, input[type="text"] {
                width: 100%;
                margin-top: 5px;
            }
            
            label {
                width: 100%;
                margin-bottom: 5px;
            }
            
            td, th {
                padding: 8px 10px;
                font-size: 13px;
            }
            
            .query-form {
                padding: 15px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>图书查询</h2>
        
        <% if (request.getAttribute("message") != null && !request.getAttribute("message").toString().isEmpty()) { %>
            <div class="message">${message}</div>
        <% } %>

        <!-- 查询表单 -->
        <div class="query-form">
            <form action="BookQueryServlet" method="post">
                <div class="form-group">
                    <label>查询类型：</label>
                    <select name="query_type" required>
                        <option value="bookName">按图书名称</option>
                        <option value="author">按作者</option>
                        <option value="category">按分类</option>
                        <option value="isbn">按ISBN</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>关键词：</label>
                    <input type="text" name="keyword" placeholder="请输入查询关键词" required>
                </div>
                <div class="form-group">
                    <button type="submit">查询</button>
                </div>
            </form>
        </div>

        <!-- 查询结果 -->
        <h3>查询结果（仅显示可借图书）</h3>
        <table>
            <tr>
                <th>图书ID</th>
                <th>图书名称</th>
                <th>作者</th>
                <th>出版社</th>
                <th>分类</th>
                <th>库存</th>
                <th>馆内位置</th>
                <th>操作</th>
            </tr>
            <%
                ResultSet rs = (ResultSet) request.getAttribute("queryResult");
                if (rs != null) {
                    boolean hasData = false;
                    while (rs.next()) {
                        hasData = true;
            %>
            <tr>
                <td><%= rs.getInt("book_id") %></td>
                <td><%= rs.getString("book_name") %></td>
                <td><%= rs.getString("author") %></td>
                <td><%= rs.getString("publisher") %></td>
                <td><%= rs.getString("category") %></td>
                <td><%= rs.getInt("stock") %></td>
                <td><%= rs.getString("location") %></td>
                <td>
                    <form action="BorrowManageServlet" method="post" style="display: inline;">
                        <input type="hidden" name="action" value="borrow">
                        <input type="hidden" name="book_id" value="<%= rs.getInt("book_id") %>">
                        <button type="submit" class="borrow-btn" <%= rs.getInt("stock") <= 0 ? "disabled" : "" %>>
                            <%= rs.getInt("stock") <= 0 ? "库存不足" : "借阅" %>
                        </button>
                    </form>
                </td>
            </tr>
            <%
                    }
                    if (!hasData) {
            %>
            <tr>
                <td colspan="8" style="text-align: center; color: #7f8c8d; padding: 20px;">
                    暂无符合条件的图书信息
                </td>
            </tr>
            <%
                    }
                } else {
            %>
            <tr>
                <td colspan="8" style="text-align: center; color: #7f8c8d; padding: 20px;">
                    请输入关键词进行查询
                </td>
            </tr>
            <%
                }
            %>
        </table>
    </div>
</body>
</html>