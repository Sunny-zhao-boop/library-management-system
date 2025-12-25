<%@ page language="java" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.ResultSet" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>借阅统计</title>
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
            max-width: 1000px;
            margin: 0 auto;
            background-color: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
        }
        
        h2 {
            color: #2c3e50;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #3498db;
        }
        
        h3 {
            color: #34495e;
            margin: 25px 0 15px;
        }
        
        .message {
            color: #e74c3c;
            padding: 10px;
            background-color: #fef2f2;
            border-radius: 4px;
            margin-bottom: 20px;
            border-left: 4px solid #e74c3c;
        }
        
        .form-group {
            margin-bottom: 20px;
            display: flex;
            align-items: center;
        }
        
        .form-group label {
            font-weight: bold;
            margin-right: 10px;
            color: #34495e;
            min-width: 80px;
        }
        
        .form-group input[type="month"] {
            padding: 8px 12px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 14px;
            min-width: 200px;
        }
        
        .btn {
            padding: 8px 20px;
            background-color: #3498db;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            margin-left: 10px;
            transition: background-color 0.3s;
        }
        
        .btn:hover {
            background-color: #2980b9;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
            background-color: white;
        }
        
        table th {
            background-color: #3498db;
            color: white;
            padding: 12px;
            text-align: left;
            font-weight: normal;
        }
        
        table td {
            padding: 12px;
            border-bottom: 1px solid #eee;
            color: #34495e;
        }
        
        table tr:nth-child(even) {
            background-color: #f9f9f9;
        }
        
        table tr:hover {
            background-color: #f1f9ff;
        }
        
        .back-link {
            display: inline-block;
            margin-top: 25px;
            padding: 8px 15px;
            background-color: #2ecc71;
            color: white;
            text-decoration: none;
            border-radius: 4px;
            transition: background-color 0.3s;
        }
        
        .back-link:hover {
            background-color: #27ae60;
        }
        
        /* 响应式适配 */
        @media (max-width: 768px) {
            .container {
                padding: 15px;
            }
            
            .form-group {
                flex-direction: column;
                align-items: flex-start;
            }
            
            .form-group label {
                margin-bottom: 5px;
            }
            
            .form-group input[type="month"] {
                width: 100%;
                margin-bottom: 10px;
            }
            
            .btn {
                margin-left: 0;
                width: 100%;
            }
            
            table th, table td {
                padding: 8px;
                font-size: 14px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>借阅统计</h2>
        
        <% if (request.getAttribute("message") != null && !request.getAttribute("message").toString().isEmpty()) { %>
            <div class="message">${message}</div>
        <% } %>

        <!-- 统计查询表单 -->
        <form action="BorrowStatServlet" method="post">
            <div class="form-group">
                <label>统计月份：</label>
                <input type="month" name="stat_month" value="${currentMonth}">
                <button type="submit" class="btn">查询</button>
            </div>
        </form>

        <!-- 统计结果 -->
        <h3>月度统计数据</h3>
        <table>
            <tr>
                <th>统计月份</th>
                <th>总借阅次数</th>
                <th>总归还次数</th>
                <th>逾期次数</th>
            </tr>
            <%
                ResultSet rs = (ResultSet) request.getAttribute("statList");
                if (rs != null) {
                    boolean hasData = false;
                    while (rs.next()) {
                        hasData = true;
            %>
            <tr>
                <td><%= rs.getString("stat_month") %></td>
                <td><%= rs.getInt("total_borrow") %></td>
                <td><%= rs.getInt("total_return") %></td>
                <td><%= rs.getInt("overdue_count") %></td>
            </tr>
            <%
                    }
                    if (!hasData) {
            %>
            <tr>
                <td colspan="4" style="text-align: center; color: #999;">暂无统计数据</td>
            </tr>
            <%
                    }
                } else {
            %>
            <tr>
                <td colspan="4" style="text-align: center; color: #999;">暂无统计数据</td>
            </tr>
            <%
                }
            %>
        </table>
        
        <div>
            <a href="admin_index.jsp" class="back-link">返回首页</a>
        </div>
    </div>
</body>
</html>