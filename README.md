**Title:** Hospital Management System Database Infrastructure — A Mini Version

**Date:** 09/2026

**Status:** Accepted

**Owner:** Alicya e Monique

**Context:** Uma infraestrutura relacional projetada para suprir com eficiência as demandas de um sistema hospitalar/clínico (médicos, especialidades, pacientes, consultas, prontuários e prescrições), apresentada de forma simplificada e modular.

**Decision:** Opta-se por disponibilizar o ambiente pré-configurado para execução e estudo. Na branch do repositório/máquina virtual, inclui-se o Linux configurado com banco de dados para gerenciamento das tabelas hospitalares, pronto para execução de scripts DDL/DML e consultas integradas. O script foi documentado em Bloco de Notas e executado diretamente via prompt de comando (terminal). As credenciais padrão para ambiente de testes são:

Acesso à VM: saas / saas

Acesso ao Banco de Dados: saas / saas

Servidor Web/Aplicação: admin / saas

O banco de dados está liberado para conexões e execuções via prompt de comando da máquina.

**Consequences:** O utilizador dispõe de uma estrutura de dados relacional pronta para gerenciar fluxos médicos, realizar consultas parametrizadas e migrar a base para novos ambientes conforme a necessidade.


---

# Instalação

> Credenciais simples (`saas`) servem apenas para laboratório. Não use esta configuração em um servidor exposto à internet.

## Estrutura do projeto

| Arquivo | Função |
|---|---|
| `index.html` | Menu inicial (Inserção e Seleção) |
| `searchFilled.jsp` | Lista os médicos sem especialidade e as especialidades |
| `insert.jsp` | Grava a relação médico/especialidade e volta para `searchFilled.jsp` |
| `select.html` / `select.jsp` | Busca médicos pelo nome |
| `conf/no mysql/script.sql` | Cria o usuário, o banco `hospital`, as tabelas (DDL) e os dados de exemplo (DML) |
| `conf/tomcat/mini.xml` | Publica o site em `/mini` no Tomcat |

## 1. Programa de máquina virtual (no Windows)

Basta **um** dos dois.

### Opção A: VMware Workstation Pro (usado como referência)

O uso é gratuito, mas o download exige uma conta no portal da Broadcom.

1. Crie a conta ou entre em <https://support.broadcom.com>.
2. Abra **My Downloads** > **Free Software Downloads** e procure **VMware Workstation Pro**.
3. Escolha a versão para Windows (17.5.2 ou mais recente), marque o aceite dos termos e baixe.
4. Execute o instalador como administrador, siga as telas com as opções padrão e reinicie o computador se for pedido.

Referência: <https://knowledge.broadcom.com/external/article/368667/download-and-license-vmware-desktop-hype.html>

### Opção B: Oracle VirtualBox

No PowerShell, como administrador:

```powershell
winget install --id Oracle.VirtualBox --exact
```

Ou baixe o instalador em <https://www.virtualbox.org/wiki/Downloads>.

> Se o Windows estiver com Hyper-V, WSL2 ou Docker ativos, a máquina virtual pode ficar mais lenta.

## 2. Criar a máquina virtual com Ubuntu Server

1. Baixe a imagem `ubuntu-26.04-live-server-amd64.iso` em <https://ubuntu.com/download/server>.
2. Crie uma máquina virtual nova usando essa imagem, com 2 processadores, 4 GB de RAM e disco de 20 GB.
3. Rede:
   - **VMware:** mantenha o padrão (NAT).
   - **VirtualBox:** troque para **Placa em modo Bridge** (*Bridged Adapter*). Com o NAT padrão, o Windows não acessa a máquina virtual.
4. No instalador do Ubuntu:
   - escolha **Ubuntu Server**;
   - use o disco inteiro;
   - preencha nome, servidor, usuário e senha com `saas`;
   - marque **Install OpenSSH server**.
5. Ao terminar, remova a imagem de instalação e reinicie.

Se o teclado ficar trocado, execute `sudo dpkg-reconfigure keyboard-configuration`.

## 3. Instalar Java, Tomcat e MySQL (dentro da VM)

```bash
sudo apt-get update
sudo apt-get install aptitude
sudo aptitude install openjdk-26-jdk
sudo aptitude install tomcat10 tomcat10-admin tomcat10-docs tomcat10-examples
sudo aptitude install mysql-server
ip address        # anote o IP da máquina virtual
```

## 4. Conector JDBC do MySQL

Sem o conector, o site não acessa o banco.

1. No Windows, baixe o **Connector/J** em <https://dev.mysql.com/downloads/connector/j/>, escolhendo *Ubuntu Linux* (arquivo `.deb`).
2. Envie o arquivo para a VM (PowerShell, na pasta do download; troque `IP_DA_VM`):

```powershell
scp mysql-connector-j_*.deb saas@IP_DA_VM:/home/saas/
```

Se o PowerShell não expandir o `*`, digite o nome completo do arquivo.

3. Na VM:

```bash
sudo dpkg -i ~/mysql-connector-j_*.deb
sudo cp /usr/share/java/mysql-connector-j*.jar /usr/share/tomcat10/lib/
```

**Alternativa**, caso não haja `.deb` para a sua versão do Ubuntu: baixe o `.jar` direto na VM.

```bash
sudo wget -P /usr/share/tomcat10/lib/ https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/9.4.0/mysql-connector-j-9.4.0.jar
```

## 5. Publicar o projeto

No PowerShell do Windows, na pasta que **contém** a pasta `mini_saas`:

```powershell
scp -r mini_saas saas@IP_DA_VM:/home/saas/
```

Na VM (ou por `ssh saas@IP_DA_VM`):

```bash
cd ~/mini_saas

# banco de dados
sudo mysql < "conf/no mysql/script.sql"

# arquivos do site
sudo mkdir -p /opt/tomcat10/mini_saas
sudo cp -r index.html select.html select.jsp searchFilled.jsp insert.jsp imagens /opt/tomcat10/mini_saas/
sudo chmod -R a+rX /opt/tomcat10/mini_saas

# contexto do Tomcat
sudo cp conf/tomcat/mini.xml /var/lib/tomcat10/conf/Catalina/localhost/

sudo systemctl restart tomcat10
```

No navegador do Windows, abra `http://IP_DA_VM:8080/mini`.

## 6. Usuário administrador do Tomcat (opcional)

Edite `sudo nano /etc/tomcat10/tomcat-users.xml` e acrescente, antes de `</tomcat-users>`:

```xml
<role rolename="manager-gui"/>
<role rolename="admin-gui"/>
<user username="admin" password="saas" roles="manager-gui,admin-gui"/>
```

Depois, execute `sudo systemctl restart tomcat10`.

## Problemas comuns

| Sintoma | O que fazer |
|---|---|
| A página não abre | `systemctl status tomcat10` e confira o IP com `ip address` |
| Erro `com.mysql.cj.jdbc.Driver` | Refaça o passo 4 e reinicie o Tomcat |
| `Access denied for user 'saas'` | Confira se o script do banco foi executado sem erros |
| `Access denied for user 'saas'@'127.0.0.1'` | Verifique se há `skip-name-resolve` na configuração do MySQL; remova a linha e execute `sudo systemctl restart mysql` |
| Preciso recriar o banco | `sudo mysql -e "DROP DATABASE hospital"` e execute o script de novo (**apaga os dados**) |
| Outros erros | `sudo journalctl -u tomcat10 -n 50` |
