# Instalação e configuração

Este guia explica como executar o **Sistema Hospitalar — Mini SaaS** em uma máquina virtual com Ubuntu Server, MySQL e Apache Tomcat.

> As credenciais deste projeto são exclusivas para um ambiente de laboratório. Não utilize esta configuração em servidores expostos à internet.

## Pré-requisitos

- Windows 10/11;
- VMware Workstation Pro ou Oracle VirtualBox;
- Ubuntu Server;
- Java JDK;
- Apache Tomcat;
- MySQL;
- Conector JDBC do MySQL;
- 2 processadores, 4 GB de RAM e 20 GB de disco na máquina virtual.

---

## 1. Instalar o programa de virtualização

### Opção A: VMware Workstation Pro

O VMware está disponível gratuitamente em determinados perfis de uso, mas o download exige uma conta no portal da Broadcom.

1. Acesse <https://support.broadcom.com>.
2. Entre na sua conta ou crie uma.
3. Abra **My Downloads** > **Free Software Downloads**.
4. Procure **VMware Workstation Pro**.
5. Baixe a versão para Windows, aceite os termos e execute o instalador como administrador.
6. Reinicie o computador caso seja solicitado.

Referência oficial: <https://knowledge.broadcom.com/external/article/368667/download-and-license-vmware-desktop-hype.html>

### Opção B: Oracle VirtualBox

Execute no PowerShell como administrador:

```powershell
winget install --id Oracle.VirtualBox --exact
```

Também é possível baixar o instalador em <https://www.virtualbox.org/wiki/Downloads>.

> Se o Windows estiver usando Hyper-V, WSL2 ou Docker, a máquina virtual pode apresentar lentidão.

---

## 2. Criar a máquina virtual

1. Baixe o Ubuntu Server 26.04 Live Server em <https://ubuntu.com/download/server>.
2. Crie uma nova máquina virtual com:
   - 2 processadores;
   - 4 GB de memória RAM;
   - 20 GB de disco;
   - a imagem ISO do Ubuntu Server.
3. Configure a rede:
   - **VMware:** mantenha o padrão NAT;
   - **VirtualBox:** configure o adaptador em modo Bridge, pois o NAT padrão pode impedir o acesso do Windows à VM.
4. Durante a instalação:
   - escolha **Ubuntu Server**;
   - use o disco inteiro;
   - preencha o nome do servidor, usuário e senha com `saas`;
   - marque **Install OpenSSH server**.
5. Remova a imagem de instalação e reinicie a máquina virtual.

Caso o teclado fique configurado incorretamente, execute:

```bash
sudo dpkg-reconfigure keyboard-configuration
```

---

## 3. Instalar Java, Tomcat e MySQL

Dentro da máquina virtual, execute:

```bash
sudo apt-get update
sudo apt-get install aptitude
sudo aptitude install openjdk-26-jdk
sudo aptitude install tomcat10 tomcat10-admin tomcat10-docs tomcat10-examples
sudo aptitude install mysql-server
ip address
```

Anote o endereço IP mostrado no final. Ele será utilizado para acessar o sistema pelo navegador do Windows.

---

## 4. Instalar o conector JDBC do MySQL

Sem o conector, o Tomcat não conseguirá acessar o banco de dados.

### Opção A: arquivo `.deb`

No Windows, baixe o Connector/J em <https://dev.mysql.com/downloads/connector/j/> e selecione a versão compatível com Ubuntu Linux.

Envie o arquivo para a máquina virtual. No PowerShell, substitua `IP_DA_VM` pelo endereço anotado:

```powershell
scp mysql-connector-j_*.deb saas@IP_DA_VM:/home/saas/
```

Na VM, instale o pacote e copie o arquivo JAR para o Tomcat:

```bash
sudo dpkg -i ~/mysql-connector-j_*.deb
sudo cp /usr/share/java/mysql-connector-j*.jar /usr/share/tomcat10/lib/
```

### Opção B: arquivo JAR direto

Caso não exista um pacote `.deb` compatível:

```bash
sudo wget -P /usr/share/tomcat10/lib/ \
  https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/9.4.0/mysql-connector-j-9.4.0.jar
```

---

## 5. Publicar o projeto

### 5.1. Enviar os arquivos pelo Windows

No PowerShell, dentro da pasta que contém o diretório `mini_saas`, execute:

```powershell
scp -r mini_saas saas@IP_DA_VM:/home/saas/
```

### 5.2. Criar o banco de dados

Na máquina virtual:

```bash
cd ~/mini_saas
sudo mysql < "conf/no mysql/script.sql"
```

O script cria o banco `hospital`, as tabelas, o usuário `saas` e os dados de exemplo.

### 5.3. Publicar os arquivos no Tomcat

```bash
sudo mkdir -p /opt/tomcat10/mini_saas
sudo cp -r index.html select.html select.jsp searchFilled.jsp insert.jsp imagens /opt/tomcat10/mini_saas/
sudo chmod -R a+rX /opt/tomcat10/mini_saas
sudo cp conf/tomcat/mini.xml /var/lib/tomcat10/conf/Catalina/localhost/
sudo systemctl restart tomcat10
```

### 5.4. Acessar a aplicação

No navegador do Windows, substitua `IP_DA_VM` pelo endereço da máquina virtual:

```text
http://IP_DA_VM:8080/mini
```

---

## 6. Configurar o usuário administrador do Tomcat

Essa etapa é opcional e permite acessar os painéis administrativos do Tomcat.

Edite o arquivo:

```bash
sudo nano /etc/tomcat10/tomcat-users.xml
```

Antes da tag `</tomcat-users>`, adicione:

```xml
<role rolename="manager-gui"/>
<role rolename="admin-gui"/>
<user username="admin" password="saas" roles="manager-gui,admin-gui"/>
```

Salve o arquivo e reinicie o Tomcat:

```bash
sudo systemctl restart tomcat10
```

---

## Problemas comuns

| Sintoma | Solução |
|---|---|
| A página não abre | Confira o serviço com `systemctl status tomcat10` e o IP da VM com `ip address`. |
| Erro `com.mysql.cj.jdbc.Driver` | Refaça a instalação do conector JDBC e reinicie o Tomcat. |
| `Access denied for user 'saas'` | Execute novamente o script SQL e confira as credenciais. |
| `Access denied for user 'saas'@'127.0.0.1'` | Verifique se existe `skip-name-resolve` no MySQL. Remova essa configuração e reinicie o serviço. |
| É necessário recriar o banco | Execute `sudo mysql -e "DROP DATABASE hospital"` e importe o script novamente. Isso apagará todos os dados. |
| Outro erro no servidor | Consulte os logs com `sudo journalctl -u tomcat10 -n 50`. |

## Comandos úteis

```bash
# Verificar o Tomcat
sudo systemctl status tomcat10

# Reiniciar o Tomcat
sudo systemctl restart tomcat10

# Verificar o MySQL
sudo systemctl status mysql

# Reiniciar o MySQL
sudo systemctl restart mysql

# Acessar o banco de dados
sudo mysql hospital
```
