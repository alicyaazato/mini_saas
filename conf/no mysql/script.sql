-- Banco de dados do sistema hospitalar (mini SaaS)
-- Executar uma única vez: sudo mysql < script.sql

SET NAMES utf8mb4;

-- Usuário usado pelo site (credenciais apenas para laboratório)
CREATE USER IF NOT EXISTS 'saas'@'localhost' IDENTIFIED BY 'saas';
CREATE DATABASE hospital CHARACTER SET utf8mb4;
GRANT ALL PRIVILEGES ON hospital.* TO 'saas'@'localhost';
FLUSH PRIVILEGES;

USE hospital;

-- =========================================================
-- DDL: estrutura das tabelas
-- =========================================================

CREATE TABLE especialidades (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE medicos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    crm VARCHAR(20) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    email VARCHAR(150) UNIQUE
);

-- Relaciona médico e especialidade (cada médico tem no máximo uma)
CREATE TABLE medico_especialidade (
    medico_id INT NOT NULL PRIMARY KEY,
    especialidade_id INT NOT NULL,
    FOREIGN KEY (medico_id) REFERENCES medicos(id) ON DELETE CASCADE,
    FOREIGN KEY (especialidade_id) REFERENCES especialidades(id) ON DELETE RESTRICT
);

CREATE TABLE pacientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    data_nascimento DATE NOT NULL,
    sexo CHAR(1) CHECK (sexo IN ('M', 'F', 'O')),
    telefone VARCHAR(20) NOT NULL,
    convenio VARCHAR(100) DEFAULT 'Particular',
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE consultas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    paciente_id INT NOT NULL,
    medico_id INT NOT NULL,
    data_hora DATETIME NOT NULL,
    status VARCHAR(20) DEFAULT 'Agendada' CHECK (status IN ('Agendada', 'Realizada', 'Cancelada', 'Ausente')),
    motivo VARCHAR(255),
    FOREIGN KEY (paciente_id) REFERENCES pacientes(id) ON DELETE CASCADE,
    FOREIGN KEY (medico_id) REFERENCES medicos(id) ON DELETE RESTRICT,
    INDEX idx_consultas_data (data_hora),
    INDEX idx_consultas_medico (medico_id),
    INDEX idx_consultas_paciente (paciente_id)
);

CREATE TABLE prontuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    consulta_id INT NOT NULL UNIQUE,
    sintomas TEXT,
    diagnostico TEXT NOT NULL,
    observacoes TEXT,
    data_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (consulta_id) REFERENCES consultas(id) ON DELETE CASCADE
);

CREATE TABLE prescricoes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    prontuario_id INT NOT NULL,
    medicamento_ou_exame VARCHAR(255) NOT NULL,
    posologia_ou_instrucao TEXT NOT NULL,
    FOREIGN KEY (prontuario_id) REFERENCES prontuarios(id) ON DELETE CASCADE
);

-- =========================================================
-- DML: dados de exemplo (fictícios)
-- =========================================================

INSERT INTO especialidades (nome) VALUES
('Cardiologia'), ('Pediatria'), ('Ortopedia'), ('Clínica Geral');

INSERT INTO medicos (nome, crm, telefone) VALUES
('Dra. Ana Costa', 'CRM/SP 123456', '(11) 90000-0001'),
('Dr. Bruno Lima', 'CRM/SP 234567', '(11) 90000-0002'),
('Dra. Carla Souza', 'CRM/SP 345678', '(11) 90000-0003');

-- Somente a Dra. Ana começa relacionada; os demais são relacionados pelo site
INSERT INTO medico_especialidade (medico_id, especialidade_id) VALUES (1, 1);

INSERT INTO pacientes (nome, cpf, data_nascimento, telefone) VALUES
('Carlos Eduardo', '123.456.789-00', '1985-06-15', '(11) 98765-4321');

INSERT INTO consultas (paciente_id, medico_id, data_hora, status, motivo) VALUES
(1, 1, '2026-10-05 14:00:00', 'Realizada', 'Check-up anual / Dor no peito'),
(1, 1, '2026-12-10 09:30:00', 'Agendada', 'Retorno');

INSERT INTO prontuarios (consulta_id, sintomas, diagnostico) VALUES
(1, 'Dor no peito ao esforço', 'Sem alterações no exame inicial');

INSERT INTO prescricoes (prontuario_id, medicamento_ou_exame, posologia_ou_instrucao) VALUES
(1, 'Eletrocardiograma', 'Realizar antes do retorno');

-- Consulta de exemplo: agenda da médica de id 1
SELECT
    c.id AS consulta_id,
    c.data_hora,
    p.nome AS paciente,
    p.telefone,
    p.convenio,
    c.status
FROM consultas c
JOIN pacientes p ON c.paciente_id = p.id
WHERE c.medico_id = 1 AND c.status = 'Agendada'
ORDER BY c.data_hora ASC;
