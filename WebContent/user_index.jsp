<%@ page language="java" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%
    if (session.getAttribute("user_id") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户首页 - 图书管理系统</title>
    <style>
        /* 全局样式重置 */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: "Microsoft YaHei", Arial, sans-serif;
        }

        /* 页面背景与整体容器 */
        body {
            background-color: #f5f7fa;
            color: #333;
            line-height: 1.6;
        }

        .container {
            max-width: 1000px;
            margin: 0 auto;
            padding: 20px;
        }

        /* 头部欢迎区域 */
        .header {
            background-color: #409eff;
            color: white;
            padding: 20px 30px;
            border-radius: 8px;
            margin-bottom: 30px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
        }

        .header h2 {
            font-size: 24px;
            font-weight: normal;
        }

        /* 导航栏样式 */
        .nav {
            background-color: white;
            padding: 15px 30px;
            border-radius: 8px;
            margin-bottom: 30px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }

        .nav a {
            color: #409eff;
            text-decoration: none;
            margin: 0 15px;
            font-size: 16px;
            transition: color 0.3s;
        }

        .nav a:hover {
            color: #1989fa;
            text-decoration: underline;
        }

        .nav a:last-child {
            color: #f56c6c;
        }

        .nav a:last-child:hover {
            color: #e64949;
        }

        /* 功能导航区域 */
        .function-nav {
            background-color: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
        }

        .function-nav h3 {
            color: #333;
            font-size: 18px;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 1px solid #eee;
        }

        .function-nav ul {
            list-style: none;
            padding-left: 20px;
        }

        .function-nav li {
            margin-bottom: 15px;
            font-size: 16px;
            position: relative;
        }

        .function-nav li::before {
            content: "📚";
            position: absolute;
            left: -20px;
            top: 2px;
        }

        /* 响应式适配 */
        @media (max-width: 768px) {
            .container {
                padding: 10px;
            }

            .nav a {
                display: inline-block;
                margin: 5px 10px;
            }

            .header, .nav, .function-nav {
                padding: 15px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- 欢迎头部 -->
        <div class="header">
            <h2>欢迎您，${real_name}（普通用户）</h2>
        </div>

        <!-- 导航链接 -->
        <div class="nav">
            <a href="BookQueryServlet">图书查询</a> |
            <a href="BorrowManageServlet">借阅记录</a> |
            <a href="login.jsp">退出登录</a>
        </div>

        <!-- 功能说明 -->
        <div class="function-nav">
            <h3>用户功能导航</h3>
            <ul>
                <li>图书查询：查询可借图书并进行借阅</li>
                <li>借阅记录：查看个人借阅历史，办理图书归还</li>
            </ul>
        </div>
    </div>
</body>
</html>