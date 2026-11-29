<%@ page contentType="text/html;charset=utf-8" pageEncoding="utf-8" %>
<%@ page import="java.sql.*" %>
<%!
// evita que texto digitado ou vindo do banco seja interpretado como HTML
static String esc(String s) {
	if (s == null) return "";
	return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
}
%>
<%
request.setCharacterEncoding("UTF-8");
String nomeBusca = request.getParameter("nomeBusca");
if (nomeBusca == null) nomeBusca = "";

String sql = "SELECT medicos.nome AS medico, especialidades.nome AS especialidade, crm, telefone FROM especialidades "
	+ "INNER JOIN medico_especialidade ON especialidades.id = medico_especialidade.especialidade_id "
	+ "INNER JOIN medicos ON medico_especialidade.medico_id = medicos.id "
	+ "WHERE medicos.nome LIKE ? ORDER BY medicos.nome";
%>
<html>
	<head>
		<title>Sistema Hospitalar</title>
		<style>
			p {
				font-size: 18pt;
			}
			input {
				font-size: 16pt;
				color: green;
			}
		</style>
	</head>
	<body>

	<a href="searchFilled.jsp"><img src="imagens/button_insert.png" border="0" alt="INSERÇÃO"/></a>
	<a href="select.html"><img src="imagens/button_select.png" border="0" alt="SELEÇÃO"/></a>

	<form method="post" action="select.jsp">
		<p>Médico
		<input type="text" size="20" name="nomeBusca" value="<%=esc(nomeBusca)%>"/>
		<input type="submit" value="Encontrar" style="color:black"/>
		</p>
	</form>

<%
try {
	Class.forName("com.mysql.cj.jdbc.Driver");
	try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/hospital", "saas", "saas");
	     PreparedStatement stmt = conn.prepareStatement(sql)) {
		stmt.setString(1, "%" + nomeBusca + "%");
		try (ResultSet rs = stmt.executeQuery()) {
%>
	<table border="1">
		<tr style="background-color: darkgrey;">
			<td><p>Médico</p></td><td><p>Especialidade</p></td><td><p>CRM</p></td><td><p>Telefone</p></td>
		</tr>

	<% while (rs.next()) { %>

		<tr>
			<td><p style="color:green"><%=esc(rs.getString("medico"))%></p></td>
			<td><p><%=esc(rs.getString("especialidade"))%></p></td>
			<td><p><%=esc(rs.getString("crm"))%></p></td>
			<td><p><%=esc(rs.getString("telefone"))%></p></td>
		</tr>

	<% } %>

	</table>
<%
		}
	}
} catch (Exception e) {
	out.print(esc(e.getMessage()));
}
%>

	</body>
</html>
