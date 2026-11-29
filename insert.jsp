<%@ page contentType="text/html;charset=utf-8" pageEncoding="utf-8" %>
<%@ page import="java.sql.*" %>
<%
try {
	int medico = Integer.parseInt(request.getParameter("medico"));
	int id = Integer.parseInt(request.getParameter("id"));

	Class.forName("com.mysql.cj.jdbc.Driver");
	try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/hospital", "saas", "saas");
	     PreparedStatement stmt = conn.prepareStatement(
	         "INSERT INTO medico_especialidade (medico_id, especialidade_id) VALUES (?, ?)")) {
		stmt.setInt(1, medico);
		stmt.setInt(2, id);
		stmt.executeUpdate();
	}

	response.sendRedirect("searchFilled.jsp");

} catch (Exception e) {
	// texto simples, para que a mensagem não seja interpretada como HTML
	response.setContentType("text/plain;charset=utf-8");
	out.print("Não foi possível relacionar: " + e.getMessage());
}
%>
