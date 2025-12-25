<%@ page language="java" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.ResultSet" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户管理</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: "Microsoft Yahei", Arial, sans-serif;
        }
        
        body {
            background-color: #f5f7fa;
            padding: 20px;
        }
        
        h2 {
            color: #2c3e50;
            margin-bottom: 20px;
            border-bottom: 2px solid #3498db;
            padding-bottom: 10px;
        }
        
        h3 {
            color: #34495e;
            margin: 25px 0 15px;
        }
        
        .message {
            color: #27ae60;
            background-color: #e8f5e9;
            padding: 10px 15px;
            border-radius: 4px;
            margin-bottom: 20px;
            border-left: 4px solid #27ae60;
        }
        
        /* 表单样式 */
        .form-container {
            background: white;
            padding: 25px;
            border-radius: 6px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
            margin-bottom: 30px;
        }
        
        form div {
            margin-bottom: 15px;
        }
        
        label {
            display: inline-block;
            width: 100px;
            text-align: right;
            margin-right: 10px;
            color: #34495e;
        }
        
        input[type="text"],
        input[type="password"],
        select {
            padding: 8px 12px;
            width: 250px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 14px;
        }
        
        input[type="text"]:focus,
        input[type="password"]:focus,
        select:focus {
            outline: none;
            border-color: #3498db;
            box-shadow: 0 0 0 2px rgba(52, 152, 219, 0.2);
        }
        
        button {
            background-color: #3498db;
            color: white;
            border: none;
            padding: 9px 18px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            transition: background-color 0.3s;
        }
        
        button:hover {
            background-color: #2980b9;
        }
        
        /* 表格样式 */
        .table-container {
            background: white;
            padding: 25px;
            border-radius: 6px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
        }
        
        th {
            background-color: #34495e;
            color: white;
            padding: 12px;
            text-align: left;
            font-weight: normal;
        }
        
        td {
            padding: 12px;
            border-bottom: 1px solid #eee;
            color: #34495e;
        }
        
        tr:hover {
            background-color: #f8f9fa;
        }
        
        .delete-btn {
            background-color: #e74c3c;
        }
        
        .delete-btn:hover {
            background-color: #c0392b;
        }
        
        /* 链接样式 */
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
        
        /* 响应式适配 */
        @media (max-width: 768px) {
            input[type="text"],
            input[type="password"],
            select {
                width: 100%;
            }
            
            label {
                width: 100%;
                text-align: left;
                margin-bottom: 5px;
            }
            
            .form-container,
            .table-container {
                padding: 15px;
            }
            
            table {
                font-size: 13px;
            }
            
            td, th {
                padding: 8px;
            }
        }
    </style>
</head>
<body>
    <h2>用户管理</h2>
    
    <% if (request.getAttribute("message") != null) { %>
        <div class="message">${message}</div>
    <% } %>

    <!-- 新增用户表单 -->
    <div class="form-container">
        <h3>新增用户</h3>
        <form action="UserManageServlet" method="post">
            <input type="hidden" name="action" value="add">
            <div>
                <label>登录用户名：</label>
                <input type="text" name="username" required>
            </div>
            <div>
                <label>密码：</label>
                <input type="password" name="password" required>
            </div>
            <div>
                <label>真实姓名：</label>
                <input type="text" name="real_name" required>
            </div>
            <div>
                <label>联系电话：</label>
                <input type="text" name="phone">
            </div>
            <div>
                <label>角色：</label>
                <select name="role" required>
                    <option value="普通用户">普通用户</option>
                    <option value="管理员">管理员</option>
                </select>
            </div>
            <div>
                <label>&nbsp;</label>
                <button type="submit">添加用户</button>
            </div>
        </form>
    </div>

    <!-- 用户列表 -->
    <div class="table-container">
        <h3>用户列表</h3>
        <table>
            <tr>
                <th>用户ID</th>
                <th>用户名</th>
                <th>真实姓名</th>
                <th>联系电话</th>
                <th>角色</th>
                <th>状态</th>
                <th>操作</th>
            </tr>
            <%
                ResultSet rs = (ResultSet) request.getAttribute("userList");
                if (rs != null) {
                    while (rs.next()) {
            %>
            <tr>
                <td><%= rs.getInt("user_id") %></td>
                <td><%= rs.getString("username") %></td>
                <td><%= rs.getString("real_name") %></td>
                <td><%= rs.getString("phone") != null ? rs.getString("phone") : "" %></td>
                <td><%= rs.getString("role") %></td>
                <td><%= rs.getString("status") %></td>
                <td>
                    <form action="UserManageServlet" method="post" style="display: inline;">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="user_id" value="<%= rs.getInt("user_id") %>">
                        <button type="submit" class="delete-btn" onclick="return confirm('确定要删除该用户吗？')">删除</button>
                    </form>
                </td>
            </tr>
            <%
                    }
                } else {
            %>
            <tr>
                <td colspan="7" style="text-align: center; color: #7f8c8d;">暂无用户数据</td>
            </tr>
            <%
                }
            %>
        </table>
    </div>
    
    <div>
        <a href="admin_index.jsp" class="back-link">返回首页</a>
    </div>
</body>
</html>