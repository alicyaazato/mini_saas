# Hospital Management System — Mini SaaS

Sistema hospitalar simplificado para estudo de integração entre Java JSP, JDBC, MySQL e Apache Tomcat.

![Status](https://img.shields.io/badge/status-accepted-success)
![Java](https://img.shields.io/badge/Java-JSP%20%2F%20JDBC-orange)
![Banco](https://img.shields.io/badge/Banco-MySQL-blue)
![Servidor](https://img.shields.io/badge/Servidor-Apache%20Tomcat-yellow)

## Sobre o projeto

Este projeto demonstra um fluxo básico de gerenciamento hospitalar em ambiente acadêmico ou de laboratório:

- cadastro de médicos e especialidades;
- relacionamento entre médicos e especialidades;
- busca de médicos por nome;
- estrutura preparada para pacientes, consultas, prontuários e prescrições;
- integração de páginas JSP com banco MySQL por JDBC.

## Funcionalidades

- apresentar o menu inicial do sistema;
- listar médicos ainda sem especialidade;
- relacionar um médico a uma especialidade;
- buscar médicos pelo nome;
- consultar CRM, telefone e especialidade;
- fornecer dados de exemplo para testes.

## Tecnologias

| Tecnologia | Uso |
|---|---|
| Java JSP | Interface e lógica das páginas web |
| JDBC | Comunicação com o banco de dados |
| MySQL | Armazenamento das informações |
| Apache Tomcat | Hospedagem da aplicação |
| HTML e CSS | Estrutura e apresentação das páginas |
| Ubuntu Server | Ambiente da máquina virtual |

## Estrutura do projeto

| Arquivo ou diretório | Descrição |
|---|---|
| `index.html` | Página inicial com acesso às operações |
| `searchFilled.jsp` | Lista médicos sem especialidade e permite o relacionamento |
| `insert.jsp` | Grava o relacionamento médico/especialidade |
| `select.html` | Formulário de busca de médicos |
| `select.jsp` | Executa a busca e apresenta os resultados |
| `imagens/` | Botões e recursos visuais |
| `conf/no mysql/script.sql` | Criação do banco, das tabelas e dos dados de exemplo |
| `conf/tomcat/mini.xml` | Configuração do contexto `/mini` no Tomcat |

## Modelo do banco de dados

O banco `hospital` contém as seguintes tabelas:

- `especialidades`;
- `medicos`;
- `medico_especialidade`;
- `pacientes`;
- `consultas`;
- `prontuarios`;
- `prescricoes`.

O script SQL possui instruções DDL para criar a estrutura e instruções DML para inserir registros fictícios.

## Instalação

Consulte o guia completo em [INSTALACAO.md](INSTALACAO.md). Ele cobre:

- instalação do VMware ou VirtualBox;
- criação da máquina virtual com Ubuntu Server;
- instalação de Java, Tomcat e MySQL;
- configuração do conector JDBC;
- criação do banco de dados;
- publicação da aplicação;
- configuração opcional do administrador do Tomcat;
- solução de problemas comuns.

### Credenciais de laboratório

| Serviço | Usuário | Senha |
|---|---|---|
| Máquina virtual | `saas` | `saas` |
| Banco de dados | `saas` | `saas` |
| Administrador do Tomcat | `admin` | `saas` |

> Estas credenciais são vulneráveis e devem ser usadas apenas em ambiente isolado de estudos.

## Uso rápido

Depois da instalação, acesse:

```text
http://IP_DA_MAQUINA_VIRTUAL:8080/mini
```

Na página inicial:

1. clique em **Inserção** para relacionar um médico a uma especialidade;
2. clique em **Seleção** para pesquisar médicos pelo nome;
3. utilize o botão **Encontrar** para exibir os resultados.

## Autores

- Alicya
- Monique

## Aviso

Projeto educacional desenvolvido para ambiente controlado. Não é recomendado utilizar as credenciais padrão ou expor a configuração atual diretamente à internet.
