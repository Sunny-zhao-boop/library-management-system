<%@ page language="java" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.ResultSet" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>图书管理</title>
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
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
            background-color: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.08);
        }

        h2 {
            color: #2c3e50;
            margin-bottom: 30px;
            padding-bottom: 10px;
            border-bottom: 2px solid #3498db;
        }

        h3 {
            color: #34495e;
            margin: 25px 0 15px;
            font-size: 18px;
        }

        .success-msg {
            color: #27ae60;
            background-color: #eafaf1;
            padding: 10px 15px;
            border-radius: 4px;
            margin-bottom: 20px;
            border-left: 4px solid #27ae60;
        }

        /* 表单样式 */
        .book-form {
            background-color: #f9f9f9;
            padding: 20px;
            border-radius: 6px;
            margin-bottom: 30px;
        }

        .form-group {
            margin-bottom: 15px;
            display: flex;
            align-items: center;
        }

        .form-group label {
            width: 100px;
            color: #555;
            font-weight: 500;
        }

        .form-group input {
            flex: 1;
            padding: 8px 12px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 14px;
            transition: border-color 0.3s;
        }

        .form-group input:focus {
            outline: none;
            border-color: #3498db;
            box-shadow: 0 0 0 2px rgba(52, 152, 219, 0.1);
        }

        .submit-btn {
            background-color: #3498db;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            transition: background-color 0.3s;
            margin-left: 100px;
        }

        .submit-btn:hover {
            background-color: #2980b9;
        }

        /* 表格样式 */
        .book-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
        }

        .book-table th {
            background-color: #3498db;
            color: white;
            padding: 12px;
            text-align: left;
            font-weight: 500;
        }

        .book-table td {
            padding: 12px;
            border-bottom: 1px solid #eee;
            color: #333;
        }

        .book-table tr:hover {
            background-color: #f8f9fa;
        }

        /* 操作按钮 */
        .delete-btn {
            background-color: #e74c3c;
            color: white;
            border: none;
            padding: 6px 12px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 13px;
            transition: background-color 0.3s;
        }

        .delete-btn:hover {
            background-color: #c0392b;
        }

        /* 返回按钮 */
        .back-link {
            display: inline-block;
            margin-top: 20px;
            color: #3498db;
            text-decoration: none;
            padding: 8px 15px;
            border: 1px solid #3498db;
            border-radius: 4px;
            transition: all 0.3s;
        }

        .back-link:hover {
            background-color: #3498db;
            color: white;
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>图书管理</h2>
        
        <!-- 提示信息 -->
        <% if (request.getAttribute("message") != null && !request.getAttribute("message").toString().isEmpty()) { %>
            <div class="success-msg">${message}</div>
        <% } %>

        <!-- 新增图书表单 -->
        <h3>图书入库</h3>
        <form action="BookManageServlet" method="post" class="book-form">
            <input type="hidden" name="action" value="add">
            
            <div class="form-group">
                <label>图书名称：</label>
                <input type="text" name="book_name" required>
            </div>
            
            <div class="form-group">
                <label>作者：</label>
                <input type="text" name="author" required>
            </div>
            
            <div class="form-group">
                <label>出版社：</label>
                <input type="text" name="publisher" required>
            </div>
            
            <div class="form-group">
                <label>出版日期：</label>
                <input type="date" name="publish_date" required>
            </div>
            
            <div class="form-group">
                <label>ISBN：</label>
                <input type="text" name="isbn" required>
            </div>
            
            <div class="form-group">
                <label>分类：</label>
                <input type="text" name="category" required>
            </div>
            
            <div class="form-group">
                <label>库存数量：</label>
                <input type="number" name="stock" min="1" required>
            </div>
            
            <div class="form-group">
                <label>馆内位置：</label>
                <input type="text" name="location" required>
            </div>
            
            <div class="form-group">
                <button type="submit" class="submit-btn">确认入库</button>
            </div>
        </form>

        <!-- 图书列表 -->
        <h3>图书列表</h3>
        <table class="book-table">
            <tr>
                <th>图书ID</th>
                <th>图书名称</th>
                <th>作者</th>
                <th>出版社</th>
                <th>分类</th>
                <th>库存</th>
                <th>状态</th>
                <th>操作</th>
            </tr>
            <%
                ResultSet rs = (ResultSet) request.getAttribute("bookList");
                if (rs != null) {
                    while (rs.next()) {
            %>
            <tr>
                <td><%= rs.getInt("book_id") %></td>
                <td><%= rs.getString("book_name") %></td>
                <td><%= rs.getString("author") %></td>
                <td><%= rs.getString("publisher") %></td>
                <td><%= rs.getString("category") %></td>
                <td><%= rs.getInt("stock") %></td>
                <td><%= rs.getString("status") %></td>
                <td>
                    <form action="BookManageServlet" method="post" style="display: inline;">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="book_id" value="<%= rs.getInt("book_id") %>">
                        <button type="submit" class="delete-btn" onclick="return confirm('确定要删除该图书吗？')">删除</button>
                    </form>
                </td>
            </tr>
            <%
                    }
                }
            %>
        </table>
        
        <div style="margin-top: 20px;">
            <a href="admin_index.jsp" class="back-link">返回首页</a>
        </div>
    </div>
</body>
</html>