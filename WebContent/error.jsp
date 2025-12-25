<%@ page language="java" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>操作失败</title>
</head>
<body>
    <h2>操作失败</h2>
    <div style="color: red; font-size: 18px;">${message}</div>
    <div style="margin-top: 20px;">
        <a href="javascript:history.back()">返回上一页</a> |
        <a href="${pageContext.request.contextPath}/login.jsp">返回首页</a>
    </div>
</body>
</html>