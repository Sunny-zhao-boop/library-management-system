<%@ page language="java" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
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
    <title>管理员首页</title>
    <style>
        /* 全局样式重置 */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: "Microsoft YaHei", Arial, sans-serif;
        }
        
        /* 页面背景和整体布局 */
        body {
            background-color: #f5f7fa;
            color: #333;
            line-height: 1.6;
            padding: 20px;
        }
        
        /* 容器样式 */
        .container {
            max-width: 1000px;
            margin: 0 auto;
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
            padding: 30px;
        }
        
        /* 欢迎标题样式 */
        .welcome-header {
            color: #2c3e50;
            margin-bottom: 25px;
            padding-bottom: 15px;
            border-bottom: 2px solid #3498db;
            font-size: 24px;
        }
        
        /* 导航栏样式 */
        .nav-bar {
            background-color: #3498db;
            border-radius: 6px;
            padding: 15px 20px;
            margin-bottom: 30px;
        }
        
        .nav-bar a {
            color: white;
            text-decoration: none;
            padding: 8px 15px;
            margin: 0 5px;
            border-radius: 4px;
            transition: background-color 0.3s;
        }
        
        .nav-bar a:hover {
            background-color: #2980b9;
        }
        
        /* 功能导航样式 */
        .function-nav {
            background-color: #f8f9fa;
            border-radius: 6px;
            padding: 20px;
        }
        
        .function-nav h3 {
            color: #2c3e50;
            margin-bottom: 15px;
            font-size: 18px;
            border-left: 4px solid #3498db;
            padding-left: 10px;
        }
        
        .function-nav ul {
            list-style: none;
        }
        
        .function-nav li {
            padding: 8px 0;
            border-bottom: 1px dashed #e9ecef;
            position: relative;
            padding-left: 20px;
        }
        
        .function-nav li:before {
            content: "•";
            color: #3498db;
            font-size: 20px;
            position: absolute;
            left: 0;
            top: 5px;
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .container {
                padding: 15px;
            }
            
            .nav-bar {
                text-align: center;
            }
            
            .nav-bar a {
                display: inline-block;
                margin: 5px 0;
                width: 100%;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <h2 class="welcome-header">欢迎您，${real_name}（管理员）</h2>
        
        <div class="nav-bar">
            <a href="BookManageServlet">图书管理</a> |
            <a href="UserManageServlet">用户管理</a> |
            <a href="BookQueryServlet">图书查询</a> |
            <a href="BorrowStatServlet">借阅统计</a> |
            <a href="login.jsp">退出登录</a>
        </div>
        
        <div class="function-nav">
            <h3>管理员功能导航</h3>
            <ul>
                <li>图书管理：实现图书入库、删除功能</li>
                <li>用户管理：管理系统用户信息，包括添加、删除</li>
                <li>图书查询：查询可借图书信息</li>
                <li>借阅统计：查看月度借阅、归还、逾期数据统计</li>
            </ul>
        </div>
    </div>
</body>
</html>