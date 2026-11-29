<%@ page contentType="text/html;charset=utf-8" pageEncoding="utf-8" %>
<%@ page import="java.sql.*" %>
<%!
static String esc(String s) {
	if (s == null) return "";
	return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
}
%>
<html>
	<head>
		<title>Sistema Hospitalar</title>
		<style>
			p {
				font-size: 18pt;
			}
			select {
				font-size: 16pt;
				color: green;
			}
		</style>
	</head>
	<body>

	<a href="searchFilled.jsp"><img src="imagens/button_insert.png" border="0" alt="INSERÇÃO"/></a>
	<a href="select.html"><img src="imagens/button_select.png" border="0" alt="SELEÇÃO"/></a>

<%
try {
	Class.forName("com.mysql.cj.jdbc.Driver");
	try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/hospital", "saas", "saas");
	     Statement stmt = conn.createStatement()) {
%>
	<form method="get" action="insert.jsp">
		<p>Médico <select name="medico">

<%
		int nr = 0;
		// somente médicos que ainda não têm especialidade
		try (ResultSet rsMedico = stmt.executeQuery("SELECT id, nome, crm FROM medicos "
				+ "WHERE id NOT IN (SELECT medico_id FROM medico_especialidade) ORDER BY nome")) {
			while (rsMedico.next()) {
				nr += 1;
%>
			<option value="<%=rsMedico.getInt("id")%>"><%=esc(rsMedico.getString("nome"))%> (<%=esc(rsMedico.getString("crm"))%>)</option>
<%
			}
		}
%>
		</select>

		Especialidade <select name="id">
<%
		try (ResultSet rsEspecialidade = stmt.executeQuery("SELECT id, nome FROM especialidades ORDER BY nome")) {
			while (rsEspecialidade.next()) {
%>
			<option value="<%=rsEspecialidade.getInt("id")%>"><%=esc(rsEspecialidade.getString("nome"))%></option>
<%
			}
		}
%>
		</select>

		<input type="submit" value="Relacionar" style="font-size:16pt" <%= nr == 0 ? "disabled" : "" %>/>
		</p>
	</form>
<%
	}
} catch (Exception e) {
	out.print(esc(e.getMessage()));
}
%>

	</body>
</html>
