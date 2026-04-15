-- ============================================================
--  NoMe Oficina -- Script de Criação do Banco de Dados
--  Versão : 1.0.0
--  SGBD    : MySQL 8.x
--  Charset : utf8mb4
-- ============================================================

CREATE DATABASE IF NOT EXISTS nome_oficina
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE nome_oficina;

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================
-- 1. CONFIGURAÇÕES DO SISTEMA
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_config (
  id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  chave       VARCHAR(100) NOT NULL UNIQUE,
  valor       TEXT,
  descricao   VARCHAR(255),
  dt_alter    DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO tb_config (chave, valor, descricao) VALUES
  ('oficina_nome',       'NoMe Oficina',         'Nome da oficina'),
  ('oficina_cnpj',       '',                     'CNPJ da oficina'),
  ('oficina_fone',       '',                     'Telefone principal'),
  ('oficina_endereco',   '',                     'Endereço completo'),
  ('oficina_cidade',     '',                     'Cidade'),
  ('oficina_estado',     '',                     'Estado (UF)'),
  ('oficina_cep',        '',                     'CEP'),
  ('garantia_padrao',    '90',                   'Dias de garantia padrão dos serviços'),
  ('os_prefixo',         'OS',                   'Prefixo do número da OS'),
  ('estoque_alerta',     '5',                    'Qtd mínima para alerta de estoque'),
  ('versao_sistema',     '1.0.0',                'Versão do sistema');

-- ============================================================
-- 2. USUÁRIOS E PERMISSÕES
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_perfil (
  id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome        VARCHAR(50)  NOT NULL,
  descricao   VARCHAR(255),
  ativo       TINYINT(1)   DEFAULT 1
) ENGINE=InnoDB;

INSERT INTO tb_perfil (nome, descricao) VALUES
  ('Administrador', 'Acesso total ao sistema'),
  ('Gerente',       'Acesso a relatórios e financeiro'),
  ('Atendente',     'Cadastros e OS'),
  ('Mecânico',      'Visualização e execução de OS'),
  ('Caixa',         'Módulo financeiro');

CREATE TABLE IF NOT EXISTS tb_usuario (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome          VARCHAR(100) NOT NULL,
  login         VARCHAR(50)  NOT NULL UNIQUE,
  senha_hash    VARCHAR(255) NOT NULL,
  email         VARCHAR(150),
  id_perfil     INT UNSIGNED NOT NULL,
  ativo         TINYINT(1)   DEFAULT 1,
  ultimo_acesso DATETIME,
  dt_criacao    DATETIME     DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_usuario_perfil FOREIGN KEY (id_perfil) REFERENCES tb_perfil(id)
) ENGINE=InnoDB;

-- Usuário admin padrão (senha: admin123 — SHA256)
INSERT INTO tb_usuario (nome, login, senha_hash, id_perfil)
VALUES ('Administrador', 'admin',
  SHA2('admin123', 256), 1);

-- ============================================================
-- 3. CADASTRO DE CLIENTES
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_cliente (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  tipo_pessoa   ENUM('F','J')  NOT NULL DEFAULT 'F',
  nome          VARCHAR(150)   NOT NULL,
  cpf_cnpj      VARCHAR(18)    UNIQUE,
  rg_ie         VARCHAR(20),
  nascimento    DATE,
  sexo          ENUM('M','F','O'),
  email         VARCHAR(150),
  fone          VARCHAR(20),
  celular       VARCHAR(20),
  cep           VARCHAR(10),
  logradouro    VARCHAR(200),
  numero        VARCHAR(20),
  complemento   VARCHAR(100),
  bairro        VARCHAR(100),
  cidade        VARCHAR(100),
  estado        CHAR(2),
  observacao    TEXT,
  ativo         TINYINT(1)     DEFAULT 1,
  dt_criacao    DATETIME       DEFAULT CURRENT_TIMESTAMP,
  dt_alter      DATETIME       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_cliente_nome    (nome),
  INDEX idx_cliente_cpfcnpj (cpf_cnpj),
  INDEX idx_cliente_fone    (fone)
) ENGINE=InnoDB;

-- ============================================================
-- 4. CADASTRO DE VEÍCULOS
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_veiculo (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_cliente    INT UNSIGNED   NOT NULL,
  placa         VARCHAR(10)    NOT NULL UNIQUE,
  marca         VARCHAR(60)    NOT NULL,
  modelo        VARCHAR(100)   NOT NULL,
  ano_fab       SMALLINT       UNSIGNED,
  ano_mod       SMALLINT       UNSIGNED,
  cor           VARCHAR(40),
  combustivel   ENUM('GASOLINA','ETANOL','FLEX','DIESEL','GNVV','ELETRICO','HIBRIDO') DEFAULT 'FLEX',
  chassi        VARCHAR(30),
  renavam       VARCHAR(20),
  km_atual      INT UNSIGNED   DEFAULT 0,
  observacao    TEXT,
  ativo         TINYINT(1)     DEFAULT 1,
  dt_criacao    DATETIME       DEFAULT CURRENT_TIMESTAMP,
  dt_alter      DATETIME       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_veiculo_cliente FOREIGN KEY (id_cliente) REFERENCES tb_cliente(id),
  INDEX idx_veiculo_placa    (placa),
  INDEX idx_veiculo_cliente  (id_cliente)
) ENGINE=InnoDB;

-- ============================================================
-- 5. CATEGORIAS DE SERVIÇOS E PEÇAS
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_categoria (
  id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  tipo        ENUM('SERVICO','PECA') NOT NULL DEFAULT 'SERVICO',
  nome        VARCHAR(100) NOT NULL,
  descricao   VARCHAR(255),
  ativo       TINYINT(1)   DEFAULT 1
) ENGINE=InnoDB;

INSERT INTO tb_categoria (tipo, nome) VALUES
  ('SERVICO','Revisão'),
  ('SERVICO','Freios'),
  ('SERVICO','Motor'),
  ('SERVICO','Suspensão'),
  ('SERVICO','Elétrica'),
  ('SERVICO','Funilaria'),
  ('SERVICO','Alinhamento / Balanceamento'),
  ('PECA',   'Filtros'),
  ('PECA',   'Freios'),
  ('PECA',   'Suspensão'),
  ('PECA',   'Motor'),
  ('PECA',   'Lubrificantes'),
  ('PECA',   'Elétrica');

-- ============================================================
-- 6. SERVIÇOS
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_servico (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_categoria  INT UNSIGNED,
  codigo        VARCHAR(30)   UNIQUE,
  nome          VARCHAR(150)  NOT NULL,
  descricao     TEXT,
  valor         DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  tempo_minutos SMALLINT      UNSIGNED DEFAULT 0,
  garantia_dias SMALLINT      UNSIGNED DEFAULT 90,
  ativo         TINYINT(1)    DEFAULT 1,
  dt_criacao    DATETIME      DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_servico_categoria FOREIGN KEY (id_categoria) REFERENCES tb_categoria(id),
  INDEX idx_servico_nome (nome)
) ENGINE=InnoDB;

-- ============================================================
-- 7. UNIDADES DE MEDIDA
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_unidade (
  id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  sigla   VARCHAR(10)  NOT NULL UNIQUE,
  nome    VARCHAR(50)  NOT NULL
) ENGINE=InnoDB;

INSERT INTO tb_unidade (sigla, nome) VALUES
  ('UN',  'Unidade'),
  ('PC',  'Peça'),
  ('LT',  'Litro'),
  ('MT',  'Metro'),
  ('KG',  'Quilograma'),
  ('CX',  'Caixa'),
  ('PR',  'Par'),
  ('JG',  'Jogo');

-- ============================================================
-- 8. FORNECEDORES
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_fornecedor (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  razao_social  VARCHAR(150)  NOT NULL,
  nome_fantasia VARCHAR(150),
  cnpj          VARCHAR(18)   UNIQUE,
  ie            VARCHAR(30),
  email         VARCHAR(150),
  fone          VARCHAR(20),
  celular       VARCHAR(20),
  contato       VARCHAR(100),
  cep           VARCHAR(10),
  logradouro    VARCHAR(200),
  numero        VARCHAR(20),
  complemento   VARCHAR(100),
  bairro        VARCHAR(100),
  cidade        VARCHAR(100),
  estado        CHAR(2),
  observacao    TEXT,
  ativo         TINYINT(1)    DEFAULT 1,
  dt_criacao    DATETIME      DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_fornecedor_razao (razao_social),
  INDEX idx_fornecedor_cnpj  (cnpj)
) ENGINE=InnoDB;

-- ============================================================
-- 9. PEÇAS / ESTOQUE
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_peca (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_categoria    INT UNSIGNED,
  id_fornecedor   INT UNSIGNED,
  id_unidade      INT UNSIGNED,
  codigo          VARCHAR(50)   UNIQUE,
  referencia      VARCHAR(50),
  nome            VARCHAR(150)  NOT NULL,
  descricao       TEXT,
  localizacao     VARCHAR(50),
  qtd_estoque     DECIMAL(12,3) DEFAULT 0,
  qtd_minima      DECIMAL(12,3) DEFAULT 0,
  qtd_maxima      DECIMAL(12,3) DEFAULT 0,
  custo_medio     DECIMAL(12,4) DEFAULT 0,
  preco_venda     DECIMAL(12,2) DEFAULT 0,
  margem_lucro    DECIMAL(5,2)  DEFAULT 0,
  ativo           TINYINT(1)    DEFAULT 1,
  dt_criacao      DATETIME      DEFAULT CURRENT_TIMESTAMP,
  dt_alter        DATETIME      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_peca_categoria  FOREIGN KEY (id_categoria)  REFERENCES tb_categoria(id),
  CONSTRAINT fk_peca_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES tb_fornecedor(id),
  CONSTRAINT fk_peca_unidade    FOREIGN KEY (id_unidade)    REFERENCES tb_unidade(id),
  INDEX idx_peca_codigo (codigo),
  INDEX idx_peca_nome   (nome)
) ENGINE=InnoDB;

-- ============================================================
-- 10. MOVIMENTAÇÃO DE ESTOQUE
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_estoque_movto (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_peca       INT UNSIGNED   NOT NULL,
  id_usuario    INT UNSIGNED,
  tipo          ENUM('E','S','A') NOT NULL COMMENT 'E=Entrada, S=Saída, A=Ajuste',
  origem        ENUM('COMPRA','OS','AJUSTE','DEVOLUCAO','INVENTARIO') NOT NULL DEFAULT 'AJUSTE',
  id_referencia INT UNSIGNED   COMMENT 'ID da OS ou Compra de origem',
  quantidade    DECIMAL(12,3)  NOT NULL,
  custo_unit    DECIMAL(12,4),
  preco_unit    DECIMAL(12,4),
  saldo_apos    DECIMAL(12,3),
  observacao    VARCHAR(255),
  dt_movto      DATETIME       DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_movto_peca    FOREIGN KEY (id_peca)    REFERENCES tb_peca(id),
  CONSTRAINT fk_movto_usuario FOREIGN KEY (id_usuario) REFERENCES tb_usuario(id),
  INDEX idx_movto_peca    (id_peca),
  INDEX idx_movto_dt      (dt_movto)
) ENGINE=InnoDB;

-- ============================================================
-- 11. FUNCIONÁRIOS / MECÂNICOS
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_funcionario (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usuario    INT UNSIGNED,
  nome          VARCHAR(150)   NOT NULL,
  cpf           VARCHAR(14)    UNIQUE,
  rg            VARCHAR(20),
  nascimento    DATE,
  cargo         VARCHAR(80),
  especialidade VARCHAR(100),
  email         VARCHAR(150),
  fone          VARCHAR(20),
  celular       VARCHAR(20),
  cep           VARCHAR(10),
  logradouro    VARCHAR(200),
  numero        VARCHAR(20),
  complemento   VARCHAR(100),
  bairro        VARCHAR(100),
  cidade        VARCHAR(100),
  estado        CHAR(2),
  salario       DECIMAL(12,2)  DEFAULT 0,
  comissao_pct  DECIMAL(5,2)   DEFAULT 0 COMMENT 'Percentual de comissão',
  dt_admissao   DATE,
  dt_demissao   DATE,
  ativo         TINYINT(1)     DEFAULT 1,
  dt_criacao    DATETIME       DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_func_usuario FOREIGN KEY (id_usuario) REFERENCES tb_usuario(id),
  INDEX idx_func_nome (nome),
  INDEX idx_func_cpf  (cpf)
) ENGINE=InnoDB;

-- ============================================================
-- 12. ORDENS DE SERVIÇO
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_os (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  numero          VARCHAR(20)    NOT NULL UNIQUE,
  id_cliente      INT UNSIGNED   NOT NULL,
  id_veiculo      INT UNSIGNED   NOT NULL,
  id_atendente    INT UNSIGNED,
  status          ENUM('ABERTA','EM_ANDAMENTO','AGUARDANDO_PECA','AGUARDANDO_APROVACAO',
                       'PRONTA','ENTREGUE','CANCELADA')
                  NOT NULL DEFAULT 'ABERTA',
  prioridade      ENUM('BAIXA','NORMAL','ALTA','URGENTE') DEFAULT 'NORMAL',
  km_entrada      INT UNSIGNED   DEFAULT 0,
  km_saida        INT UNSIGNED,
  defeito_relatado TEXT,
  diagnostico     TEXT,
  observacao_interna TEXT,
  observacao_cliente TEXT,
  previsao_entrega DATETIME,
  dt_abertura     DATETIME       DEFAULT CURRENT_TIMESTAMP,
  dt_inicio       DATETIME,
  dt_conclusao    DATETIME,
  dt_entrega      DATETIME,
  valor_servicos  DECIMAL(12,2)  DEFAULT 0,
  valor_pecas     DECIMAL(12,2)  DEFAULT 0,
  valor_desconto  DECIMAL(12,2)  DEFAULT 0,
  valor_total     DECIMAL(12,2)  GENERATED ALWAYS AS
                    (valor_servicos + valor_pecas - valor_desconto) STORED,
  dt_alter        DATETIME       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_os_cliente    FOREIGN KEY (id_cliente)   REFERENCES tb_cliente(id),
  CONSTRAINT fk_os_veiculo    FOREIGN KEY (id_veiculo)   REFERENCES tb_veiculo(id),
  CONSTRAINT fk_os_atendente  FOREIGN KEY (id_atendente) REFERENCES tb_usuario(id),
  INDEX idx_os_numero  (numero),
  INDEX idx_os_status  (status),
  INDEX idx_os_cliente (id_cliente),
  INDEX idx_os_dt      (dt_abertura)
) ENGINE=InnoDB;

-- ============================================================
-- 13. ITENS DE SERVIÇO DA OS
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_os_servico (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_os           INT UNSIGNED   NOT NULL,
  id_servico      INT UNSIGNED,
  id_mecanico     INT UNSIGNED,
  descricao       VARCHAR(255)   NOT NULL,
  quantidade      DECIMAL(8,2)   DEFAULT 1,
  valor_unit      DECIMAL(12,2)  NOT NULL,
  desconto_pct    DECIMAL(5,2)   DEFAULT 0,
  valor_total     DECIMAL(12,2)  GENERATED ALWAYS AS
                    (quantidade * valor_unit * (1 - desconto_pct/100)) STORED,
  status          ENUM('PENDENTE','EM_ANDAMENTO','CONCLUIDO','CANCELADO') DEFAULT 'PENDENTE',
  garantia_dias   SMALLINT UNSIGNED DEFAULT 90,
  dt_inicio       DATETIME,
  dt_conclusao    DATETIME,
  observacao      VARCHAR(255),
  CONSTRAINT fk_osserv_os       FOREIGN KEY (id_os)       REFERENCES tb_os(id) ON DELETE CASCADE,
  CONSTRAINT fk_osserv_servico  FOREIGN KEY (id_servico)  REFERENCES tb_servico(id),
  CONSTRAINT fk_osserv_mecanico FOREIGN KEY (id_mecanico) REFERENCES tb_funcionario(id)
) ENGINE=InnoDB;

-- ============================================================
-- 14. ITENS DE PEÇA DA OS
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_os_peca (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_os           INT UNSIGNED   NOT NULL,
  id_peca         INT UNSIGNED,
  descricao       VARCHAR(255)   NOT NULL,
  quantidade      DECIMAL(8,3)   NOT NULL,
  valor_custo     DECIMAL(12,4)  DEFAULT 0,
  valor_unit      DECIMAL(12,2)  NOT NULL,
  desconto_pct    DECIMAL(5,2)   DEFAULT 0,
  valor_total     DECIMAL(12,2)  GENERATED ALWAYS AS
                    (quantidade * valor_unit * (1 - desconto_pct/100)) STORED,
  CONSTRAINT fk_ospeca_os   FOREIGN KEY (id_os)   REFERENCES tb_os(id) ON DELETE CASCADE,
  CONSTRAINT fk_ospeca_peca FOREIGN KEY (id_peca) REFERENCES tb_peca(id)
) ENGINE=InnoDB;

-- ============================================================
-- 15. CHECKLIST DE RECEPÇÃO DO VEÍCULO
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_checklist_item (
  id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  grupo   VARCHAR(60)  NOT NULL,
  item    VARCHAR(100) NOT NULL,
  ordem   TINYINT UNSIGNED DEFAULT 0,
  ativo   TINYINT(1)   DEFAULT 1
) ENGINE=InnoDB;

INSERT INTO tb_checklist_item (grupo, item, ordem) VALUES
  ('Documentação','Documento do veículo',1),
  ('Documentação','Manual do proprietário',2),
  ('Equipamentos','Estepe',1),
  ('Equipamentos','Macaco',2),
  ('Equipamentos','Chave de roda',3),
  ('Equipamentos','Triângulo de sinalização',4),
  ('Equipamentos','Extintor',5),
  ('Carroceria','Amassados / riscos',1),
  ('Carroceria','Para-choque dianteiro',2),
  ('Carroceria','Para-choque traseiro',3),
  ('Carroceria','Retrovisores',4),
  ('Interior','Rádio / Tela multimídia',1),
  ('Interior','Tapetes',2),
  ('Interior','Estepe sobressalente no porta-malas',3),
  ('Fluidos','Nível de óleo',1),
  ('Fluidos','Nível do radiador',2),
  ('Fluidos','Nível do freio',3);

CREATE TABLE IF NOT EXISTS tb_checklist_os (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_os           INT UNSIGNED NOT NULL,
  id_item         INT UNSIGNED NOT NULL,
  status          ENUM('OK','NOK','NA') DEFAULT 'NA' COMMENT 'OK=Bom, NOK=Com defeito, NA=Não avaliado',
  observacao      VARCHAR(255),
  CONSTRAINT fk_check_os   FOREIGN KEY (id_os)   REFERENCES tb_os(id) ON DELETE CASCADE,
  CONSTRAINT fk_check_item FOREIGN KEY (id_item) REFERENCES tb_checklist_item(id)
) ENGINE=InnoDB;

-- ============================================================
-- 16. AGENDAMENTOS
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_agendamento (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_cliente      INT UNSIGNED,
  id_veiculo      INT UNSIGNED,
  id_funcionario  INT UNSIGNED,
  id_os           INT UNSIGNED,
  titulo          VARCHAR(150)  NOT NULL,
  descricao       TEXT,
  dt_inicio       DATETIME      NOT NULL,
  dt_fim          DATETIME,
  status          ENUM('AGENDADO','CONFIRMADO','EXECUTADO','CANCELADO') DEFAULT 'AGENDADO',
  observacao      VARCHAR(255),
  dt_criacao      DATETIME      DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_agenda_cliente    FOREIGN KEY (id_cliente)     REFERENCES tb_cliente(id),
  CONSTRAINT fk_agenda_veiculo    FOREIGN KEY (id_veiculo)     REFERENCES tb_veiculo(id),
  CONSTRAINT fk_agenda_func       FOREIGN KEY (id_funcionario) REFERENCES tb_funcionario(id),
  CONSTRAINT fk_agenda_os         FOREIGN KEY (id_os)          REFERENCES tb_os(id),
  INDEX idx_agenda_dt (dt_inicio)
) ENGINE=InnoDB;

-- ============================================================
-- 17. CONTAS A RECEBER
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_conta_receber (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_os           INT UNSIGNED,
  id_cliente      INT UNSIGNED,
  descricao       VARCHAR(255)  NOT NULL,
  valor           DECIMAL(12,2) NOT NULL,
  valor_desconto  DECIMAL(12,2) DEFAULT 0,
  valor_juros     DECIMAL(12,2) DEFAULT 0,
  valor_pago      DECIMAL(12,2) DEFAULT 0,
  dt_emissao      DATE          NOT NULL,
  dt_vencimento   DATE          NOT NULL,
  dt_pagamento    DATE,
  forma_pagto     ENUM('DINHEIRO','CARTAO_DEBITO','CARTAO_CREDITO','PIX','TRANSFERENCIA','BOLETO','CHEQUE'),
  parcela_atual   TINYINT UNSIGNED DEFAULT 1,
  total_parcelas  TINYINT UNSIGNED DEFAULT 1,
  status          ENUM('ABERTO','PAGO_PARCIAL','PAGO','VENCIDO','CANCELADO') DEFAULT 'ABERTO',
  observacao      VARCHAR(255),
  dt_criacao      DATETIME      DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_receber_os      FOREIGN KEY (id_os)      REFERENCES tb_os(id),
  CONSTRAINT fk_receber_cliente FOREIGN KEY (id_cliente) REFERENCES tb_cliente(id),
  INDEX idx_receber_venc   (dt_vencimento),
  INDEX idx_receber_status (status),
  INDEX idx_receber_cliente(id_cliente)
) ENGINE=InnoDB;

-- ============================================================
-- 18. CONTAS A PAGAR
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_conta_pagar (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_fornecedor   INT UNSIGNED,
  descricao       VARCHAR(255)  NOT NULL,
  categoria       VARCHAR(80),
  valor           DECIMAL(12,2) NOT NULL,
  valor_desconto  DECIMAL(12,2) DEFAULT 0,
  valor_juros     DECIMAL(12,2) DEFAULT 0,
  valor_pago      DECIMAL(12,2) DEFAULT 0,
  dt_emissao      DATE          NOT NULL,
  dt_vencimento   DATE          NOT NULL,
  dt_pagamento    DATE,
  forma_pagto     ENUM('DINHEIRO','CARTAO_DEBITO','CARTAO_CREDITO','PIX','TRANSFERENCIA','BOLETO','CHEQUE'),
  parcela_atual   TINYINT UNSIGNED DEFAULT 1,
  total_parcelas  TINYINT UNSIGNED DEFAULT 1,
  status          ENUM('ABERTO','PAGO_PARCIAL','PAGO','VENCIDO','CANCELADO') DEFAULT 'ABERTO',
  observacao      VARCHAR(255),
  dt_criacao      DATETIME      DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pagar_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES tb_fornecedor(id),
  INDEX idx_pagar_venc   (dt_vencimento),
  INDEX idx_pagar_status (status)
) ENGINE=InnoDB;

-- ============================================================
-- 19. CAIXA / MOVIMENTAÇÕES FINANCEIRAS
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_caixa (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usuario      INT UNSIGNED,
  tipo            ENUM('ENTRADA','SAIDA') NOT NULL,
  categoria       VARCHAR(80),
  descricao       VARCHAR(255)  NOT NULL,
  valor           DECIMAL(12,2) NOT NULL,
  forma_pagto     ENUM('DINHEIRO','CARTAO_DEBITO','CARTAO_CREDITO','PIX','TRANSFERENCIA','BOLETO','CHEQUE'),
  id_receber      INT UNSIGNED,
  id_pagar        INT UNSIGNED,
  dt_movto        DATETIME      DEFAULT CURRENT_TIMESTAMP,
  observacao      VARCHAR(255),
  CONSTRAINT fk_caixa_usuario  FOREIGN KEY (id_usuario)  REFERENCES tb_usuario(id),
  CONSTRAINT fk_caixa_receber  FOREIGN KEY (id_receber)  REFERENCES tb_conta_receber(id),
  CONSTRAINT fk_caixa_pagar    FOREIGN KEY (id_pagar)    REFERENCES tb_conta_pagar(id),
  INDEX idx_caixa_dt (dt_movto)
) ENGINE=InnoDB;

-- ============================================================
-- 20. LOG DE AUDITORIA
-- ============================================================
CREATE TABLE IF NOT EXISTS tb_log (
  id          BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usuario  INT UNSIGNED,
  acao        VARCHAR(50)   NOT NULL,
  tabela      VARCHAR(60),
  id_registro INT UNSIGNED,
  dados_ant   JSON,
  dados_nov   JSON,
  ip          VARCHAR(45),
  dt_log      DATETIME      DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_log_usuario (id_usuario),
  INDEX idx_log_dt      (dt_log),
  INDEX idx_log_tabela  (tabela)
) ENGINE=InnoDB;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- VIEWS ÚTEIS
-- ============================================================

CREATE OR REPLACE VIEW vw_os_resumo AS
SELECT
  o.id,
  o.numero,
  o.status,
  o.prioridade,
  c.nome              AS cliente,
  c.celular           AS cliente_cel,
  CONCAT(v.marca,' ',v.modelo) AS veiculo,
  v.placa,
  o.km_entrada,
  o.defeito_relatado,
  o.valor_servicos,
  o.valor_pecas,
  o.valor_desconto,
  o.valor_total,
  o.previsao_entrega,
  o.dt_abertura,
  o.dt_conclusao,
  u.nome              AS atendente
FROM tb_os o
JOIN tb_cliente    c ON c.id = o.id_cliente
JOIN tb_veiculo    v ON v.id = o.id_veiculo
LEFT JOIN tb_usuario u ON u.id = o.id_atendente;

CREATE OR REPLACE VIEW vw_estoque_critico AS
SELECT
  p.id,
  p.codigo,
  p.nome,
  p.qtd_estoque,
  p.qtd_minima,
  (p.qtd_minima - p.qtd_estoque) AS qtd_necessaria,
  p.preco_venda,
  f.razao_social AS fornecedor
FROM tb_peca p
LEFT JOIN tb_fornecedor f ON f.id = p.id_fornecedor
WHERE p.qtd_estoque <= p.qtd_minima
  AND p.ativo = 1;

CREATE OR REPLACE VIEW vw_contas_vencer AS
SELECT
  'RECEBER' AS tipo,
  r.id,
  c.nome     AS nome_parte,
  r.descricao,
  r.valor,
  r.valor_pago,
  (r.valor - r.valor_pago) AS saldo,
  r.dt_vencimento,
  DATEDIFF(r.dt_vencimento, CURDATE()) AS dias_venc,
  r.status
FROM tb_conta_receber r
JOIN tb_cliente c ON c.id = r.id_cliente
WHERE r.status IN ('ABERTO','PAGO_PARCIAL')
UNION ALL
SELECT
  'PAGAR' AS tipo,
  p.id,
  COALESCE(f.razao_social, 'Sem fornecedor') AS nome_parte,
  p.descricao,
  p.valor,
  p.valor_pago,
  (p.valor - p.valor_pago) AS saldo,
  p.dt_vencimento,
  DATEDIFF(p.dt_vencimento, CURDATE()) AS dias_venc,
  p.status
FROM tb_conta_pagar p
LEFT JOIN tb_fornecedor f ON f.id = p.id_fornecedor
WHERE p.status IN ('ABERTO','PAGO_PARCIAL')
ORDER BY dt_vencimento;

-- ============================================================
-- STORED PROCEDURES
-- ============================================================

DELIMITER $$

-- Gera o número da próxima OS
CREATE PROCEDURE sp_proximo_numero_os(OUT p_numero VARCHAR(20))
BEGIN
  DECLARE v_prefixo VARCHAR(10);
  DECLARE v_ultimo  INT;
  SELECT valor INTO v_prefixo FROM tb_config WHERE chave = 'os_prefixo';
  SELECT COALESCE(MAX(CAST(SUBSTRING(numero, LENGTH(v_prefixo)+2) AS UNSIGNED)), 0)
    INTO v_ultimo FROM tb_os;
  SET p_numero = CONCAT(v_prefixo, '-', LPAD(v_ultimo + 1, 6, '0'));
END$$

-- Fecha a OS: atualiza totais e gera conta a receber
CREATE PROCEDURE sp_fechar_os(IN p_id_os INT, IN p_id_usuario INT)
BEGIN
  DECLARE v_total   DECIMAL(12,2);
  DECLARE v_cliente INT UNSIGNED;
  DECLARE v_numero  VARCHAR(20);

  UPDATE tb_os
    SET valor_servicos = (
          SELECT COALESCE(SUM(valor_total), 0)
          FROM tb_os_servico WHERE id_os = p_id_os AND status <> 'CANCELADO'),
        valor_pecas = (
          SELECT COALESCE(SUM(valor_total), 0)
          FROM tb_os_peca WHERE id_os = p_id_os)
  WHERE id = p_id_os;

  SELECT valor_total, id_cliente, numero
    INTO v_total, v_cliente, v_numero
  FROM tb_os WHERE id = p_id_os;

  IF v_total > 0 THEN
    INSERT INTO tb_conta_receber
      (id_os, id_cliente, descricao, valor, dt_emissao, dt_vencimento, status)
    VALUES
      (p_id_os, v_cliente,
       CONCAT('OS ', v_numero), v_total,
       CURDATE(), CURDATE(), 'ABERTO');
  END IF;

  UPDATE tb_os
    SET status = 'PRONTA', dt_conclusao = NOW()
  WHERE id = p_id_os;

  INSERT INTO tb_log (id_usuario, acao, tabela, id_registro)
  VALUES (p_id_usuario, 'FECHAR_OS', 'tb_os', p_id_os);
END$$

DELIMITER ;
