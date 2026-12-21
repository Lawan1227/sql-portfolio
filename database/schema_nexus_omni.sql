-- =============================================================================
-- Schema: Nexus Omni (Base Fictícia de Varejo Omnichannel)
-- Descrição: Estrutura DDL completa (35 tabelas) utilizada para prática de
--            SQL voltada para Análise de Dados (portável entre SQLite e Teradata).
-- Nota: Apenas a estrutura (CREATE TABLE) é versionada neste repositório.
--       Todos os dados são 100% sintéticos/fictícios.
-- =============================================================================

PRAGMA foreign_keys = ON;

-- -----------------------------------------------------------------------------
-- 1. Estrutura Corporativa
-- -----------------------------------------------------------------------------

CREATE TABLE empresa (
    id INTEGER PRIMARY KEY,
    razao_social TEXT NOT NULL,
    nome_fantasia TEXT NOT NULL,
    cnpj TEXT NOT NULL UNIQUE,
    fundacao DATE NOT NULL,
    site TEXT
);

CREATE TABLE filiais (
    id INTEGER PRIMARY KEY,
    empresa_id INTEGER NOT NULL REFERENCES empresa(id),
    nome TEXT NOT NULL UNIQUE,
    tipo TEXT NOT NULL CHECK(tipo IN('MATRIZ','LOJA','CD','ECOMMERCE')),
    cidade TEXT NOT NULL,
    uf TEXT NOT NULL,
    cnpj TEXT NOT NULL UNIQUE,
    inauguracao DATE NOT NULL,
    ativa INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE departamentos (
    id INTEGER PRIMARY KEY,
    nome TEXT NOT NULL UNIQUE
);

CREATE TABLE cargos (
    id INTEGER PRIMARY KEY,
    departamento_id INTEGER NOT NULL REFERENCES departamentos(id),
    nome TEXT NOT NULL,
    salario_base REAL NOT NULL CHECK(salario_base>0)
);

CREATE TABLE funcionarios (
    id INTEGER PRIMARY KEY,
    nome TEXT NOT NULL,
    cpf TEXT NOT NULL UNIQUE,
    email TEXT NOT NULL UNIQUE,
    cargo_id INTEGER NOT NULL REFERENCES cargos(id),
    filial_id INTEGER NOT NULL REFERENCES filiais(id),
    gerente_id INTEGER REFERENCES funcionarios(id),
    salario REAL NOT NULL,
    data_admissao DATE NOT NULL,
    ativo INTEGER NOT NULL DEFAULT 1
);

-- -----------------------------------------------------------------------------
-- 2. Fornecedores e Catálogo de Produtos
-- -----------------------------------------------------------------------------

CREATE TABLE fornecedores (
    id INTEGER PRIMARY KEY,
    razao_social TEXT NOT NULL,
    cnpj TEXT NOT NULL UNIQUE,
    cidade TEXT,
    uf TEXT,
    pais TEXT NOT NULL DEFAULT 'Brasil',
    prazo_entrega_dias INTEGER NOT NULL,
    avaliacao REAL CHECK(avaliacao BETWEEN 0 AND 5),
    ativo INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE categorias (
    id INTEGER PRIMARY KEY,
    nome TEXT NOT NULL,
    descricao TEXT,
    categoria_pai_id INTEGER REFERENCES categorias(id),
    UNIQUE(nome,categoria_pai_id)
);

CREATE TABLE produtos (
    id INTEGER PRIMARY KEY,
    sku TEXT NOT NULL UNIQUE,
    nome TEXT NOT NULL,
    descricao TEXT,
    categoria_id INTEGER NOT NULL REFERENCES categorias(id),
    fornecedor_id INTEGER NOT NULL REFERENCES fornecedores(id),
    marca TEXT NOT NULL,
    preco_custo REAL NOT NULL CHECK(preco_custo>0),
    preco_venda REAL NOT NULL CHECK(preco_venda>0),
    peso_kg REAL,
    ativo INTEGER NOT NULL DEFAULT 1,
    data_cadastro DATE NOT NULL
);

CREATE TABLE historico_precos (
    id INTEGER PRIMARY KEY,
    produto_id INTEGER NOT NULL REFERENCES produtos(id),
    preco_anterior REAL,
    preco_novo REAL NOT NULL,
    data_alteracao DATE NOT NULL,
    origem TEXT DEFAULT 'CARGA'
);

CREATE TABLE prod_eletronicos (
    produto_id INTEGER PRIMARY KEY REFERENCES produtos(id),
    processador TEXT,
    ram_gb INTEGER,
    armazenamento_gb INTEGER,
    tela_polegadas REAL,
    bateria_mah INTEGER,
    garantia_meses INTEGER,
    voltagem TEXT
);

CREATE TABLE prod_alimentos (
    produto_id INTEGER PRIMARY KEY REFERENCES produtos(id),
    validade_dias INTEGER,
    conservacao TEXT,
    calorias_100g INTEGER,
    contem_gluten INTEGER,
    vegano INTEGER,
    origem TEXT,
    peso_liquido_g INTEGER
);

CREATE TABLE prod_moda (
    produto_id INTEGER PRIMARY KEY REFERENCES produtos(id),
    genero TEXT,
    material TEXT,
    tamanho TEXT,
    cor TEXT,
    estacao TEXT,
    instrucao_lavagem TEXT
);

CREATE TABLE prod_livros (
    produto_id INTEGER PRIMARY KEY REFERENCES produtos(id),
    isbn TEXT UNIQUE,
    autor TEXT,
    editora TEXT,
    paginas INTEGER,
    idioma TEXT,
    ano_publicacao INTEGER,
    genero TEXT
);

CREATE TABLE prod_ferramentas (
    produto_id INTEGER PRIMARY KEY REFERENCES produtos(id),
    potencia_w INTEGER,
    voltagem TEXT,
    tipo_energia TEXT,
    material TEXT,
    garantia_meses INTEGER,
    uso_profissional INTEGER
);

CREATE TABLE prod_cosmeticos (
    produto_id INTEGER PRIMARY KEY REFERENCES produtos(id),
    tipo_pele TEXT,
    volume_ml INTEGER,
    fps INTEGER,
    dermatologicamente_testado INTEGER,
    vegano INTEGER,
    validade_meses INTEGER
);

CREATE TABLE prod_pet (
    produto_id INTEGER PRIMARY KEY REFERENCES produtos(id),
    especie TEXT,
    porte TEXT,
    faixa_etaria TEXT,
    sabor TEXT,
    peso_pacote_kg REAL
);

CREATE TABLE prod_instrumentos (
    produto_id INTEGER PRIMARY KEY REFERENCES produtos(id),
    tipo TEXT,
    qtd_cordas_teclas INTEGER,
    material_corpo TEXT,
    pais_origem TEXT,
    nivel TEXT
);

CREATE TABLE prod_vinhos (
    produto_id INTEGER PRIMARY KEY REFERENCES produtos(id),
    tipo TEXT,
    uva TEXT,
    safra INTEGER,
    pais TEXT,
    regiao TEXT,
    teor_alcoolico REAL,
    volume_ml INTEGER,
    harmonizacao TEXT
);

CREATE TABLE prod_games (
    produto_id INTEGER PRIMARY KEY REFERENCES produtos(id),
    plataforma TEXT,
    genero TEXT,
    classificacao_indicativa TEXT,
    desenvolvedora TEXT,
    ano_lancamento INTEGER,
    multiplayer INTEGER
);

CREATE TABLE prod_esportes (
    produto_id INTEGER PRIMARY KEY REFERENCES produtos(id),
    esporte TEXT,
    material TEXT,
    tamanho TEXT,
    nivel_indicado TEXT,
    impermeavel INTEGER
);

-- -----------------------------------------------------------------------------
-- 3. Estoque e Compras
-- -----------------------------------------------------------------------------

CREATE TABLE estoque (
    produto_id INTEGER NOT NULL REFERENCES produtos(id),
    filial_id INTEGER NOT NULL REFERENCES filiais(id),
    quantidade INTEGER NOT NULL DEFAULT 0 CHECK(quantidade>=0),
    estoque_minimo INTEGER NOT NULL DEFAULT 10,
    localizacao TEXT,
    PRIMARY KEY(produto_id,filial_id)
);

CREATE TABLE movimentacoes_estoque (
    id INTEGER PRIMARY KEY,
    produto_id INTEGER NOT NULL REFERENCES produtos(id),
    filial_id INTEGER NOT NULL REFERENCES filiais(id),
    tipo TEXT NOT NULL CHECK(tipo IN('ENTRADA','SAIDA')),
    motivo TEXT NOT NULL CHECK(motivo IN('INVENTARIO_INICIAL','COMPRA','VENDA','TRANSFERENCIA','AJUSTE_PERDA','DEVOLUCAO')),
    quantidade INTEGER NOT NULL CHECK(quantidade>0),
    data_mov DATE NOT NULL,
    referencia_tipo TEXT,
    referencia_id INTEGER
);

CREATE TABLE compras (
    id INTEGER PRIMARY KEY,
    fornecedor_id INTEGER NOT NULL REFERENCES fornecedores(id),
    filial_id INTEGER NOT NULL REFERENCES filiais(id),
    comprador_id INTEGER REFERENCES funcionarios(id),
    data_pedido DATE NOT NULL,
    data_recebimento DATE,
    status TEXT NOT NULL CHECK(status IN('PENDENTE','RECEBIDA','CANCELADA')),
    total REAL NOT NULL DEFAULT 0
);

CREATE TABLE itens_compra (
    id INTEGER PRIMARY KEY,
    compra_id INTEGER NOT NULL REFERENCES compras(id) ON DELETE CASCADE,
    produto_id INTEGER NOT NULL REFERENCES produtos(id),
    quantidade INTEGER NOT NULL CHECK(quantidade>0),
    custo_unitario REAL NOT NULL
);

-- -----------------------------------------------------------------------------
-- 4. Clientes, Promoções e Logística
-- -----------------------------------------------------------------------------

CREATE TABLE clientes (
    id INTEGER PRIMARY KEY,
    nome TEXT NOT NULL,
    cpf TEXT NOT NULL UNIQUE,
    email TEXT NOT NULL UNIQUE,
    telefone TEXT,
    data_nascimento DATE,
    data_cadastro DATE NOT NULL,
    segmento TEXT NOT NULL DEFAULT 'Bronze' CHECK(segmento IN('Bronze','Prata','Ouro','Diamante')),
    aceita_marketing INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE enderecos (
    id INTEGER PRIMARY KEY,
    cliente_id INTEGER NOT NULL REFERENCES clientes(id) ON DELETE CASCADE,
    logradouro TEXT,
    numero TEXT,
    bairro TEXT,
    cidade TEXT NOT NULL,
    uf TEXT NOT NULL,
    cep TEXT,
    principal INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE promocoes (
    id INTEGER PRIMARY KEY,
    nome TEXT NOT NULL,
    categoria_id INTEGER REFERENCES categorias(id),
    percentual REAL NOT NULL CHECK(percentual BETWEEN 1 AND 90),
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL
);

CREATE TABLE cupons (
    id INTEGER PRIMARY KEY,
    codigo TEXT NOT NULL UNIQUE,
    tipo TEXT NOT NULL CHECK(tipo IN('PERCENTUAL','VALOR_FIXO')),
    valor REAL NOT NULL,
    valor_minimo REAL NOT NULL DEFAULT 0,
    validade_inicio DATE NOT NULL,
    validade_fim DATE NOT NULL
);

CREATE TABLE transportadoras (
    id INTEGER PRIMARY KEY,
    nome TEXT NOT NULL UNIQUE,
    cnpj TEXT NOT NULL UNIQUE,
    prazo_medio_dias INTEGER NOT NULL,
    custo_base REAL NOT NULL
);

-- -----------------------------------------------------------------------------
-- 5. Pedidos, Pagamentos, Entregas e Avaliações
-- -----------------------------------------------------------------------------

CREATE TABLE pedidos (
    id INTEGER PRIMARY KEY,
    numero TEXT NOT NULL UNIQUE,
    cliente_id INTEGER NOT NULL REFERENCES clientes(id),
    filial_id INTEGER NOT NULL REFERENCES filiais(id),
    vendedor_id INTEGER REFERENCES funcionarios(id),
    endereco_entrega_id INTEGER REFERENCES enderecos(id),
    cupom_id INTEGER REFERENCES cupons(id),
    data_pedido DATE NOT NULL,
    canal TEXT NOT NULL CHECK(canal IN('LOJA','SITE','APP','WHATSAPP')),
    status TEXT NOT NULL CHECK(status IN('PENDENTE','PAGO','EM_TRANSPORTE','ENTREGUE','CANCELADO')),
    subtotal REAL NOT NULL,
    desconto REAL NOT NULL DEFAULT 0,
    frete REAL NOT NULL DEFAULT 0,
    total REAL NOT NULL
);

CREATE TABLE itens_pedido (
    id INTEGER PRIMARY KEY,
    pedido_id INTEGER NOT NULL REFERENCES pedidos(id) ON DELETE CASCADE,
    produto_id INTEGER NOT NULL REFERENCES produtos(id),
    quantidade INTEGER NOT NULL CHECK(quantidade>0),
    preco_unitario REAL NOT NULL,
    desconto_item REAL NOT NULL DEFAULT 0,
    total_item REAL NOT NULL
);

CREATE TABLE pagamentos (
    id INTEGER PRIMARY KEY,
    pedido_id INTEGER NOT NULL REFERENCES pedidos(id) ON DELETE CASCADE,
    metodo TEXT NOT NULL CHECK(metodo IN('PIX','CARTAO_CREDITO','CARTAO_DEBITO','BOLETO')),
    parcelas INTEGER NOT NULL DEFAULT 1,
    valor REAL NOT NULL,
    status TEXT NOT NULL CHECK(status IN('APROVADO','RECUSADO','ESTORNADO','PENDENTE')),
    data_pagamento DATE
);

CREATE TABLE entregas (
    id INTEGER PRIMARY KEY,
    pedido_id INTEGER NOT NULL UNIQUE REFERENCES pedidos(id) ON DELETE CASCADE,
    transportadora_id INTEGER NOT NULL REFERENCES transportadoras(id),
    codigo_rastreio TEXT NOT NULL UNIQUE,
    data_envio DATE,
    data_prevista DATE,
    data_entrega DATE,
    status TEXT NOT NULL CHECK(status IN('AGUARDANDO_ENVIO','EM_TRANSITO','ENTREGUE','DEVOLVIDA'))
);

CREATE TABLE avaliacoes (
    id INTEGER PRIMARY KEY,
    produto_id INTEGER NOT NULL REFERENCES produtos(id),
    cliente_id INTEGER NOT NULL REFERENCES clientes(id),
    pedido_id INTEGER NOT NULL REFERENCES pedidos(id),
    nota INTEGER NOT NULL CHECK(nota BETWEEN 1 AND 5),
    titulo TEXT,
    comentario TEXT,
    data_avaliacao DATE NOT NULL,
    UNIQUE(produto_id,pedido_id)
);

-- -----------------------------------------------------------------------------
-- 6. Auditoria
-- -----------------------------------------------------------------------------

CREATE TABLE auditoria_log (
    id INTEGER PRIMARY KEY,
    tabela TEXT NOT NULL,
    registro_id INTEGER NOT NULL,
    acao TEXT NOT NULL,
    detalhe TEXT,
    data_hora TEXT NOT NULL DEFAULT (datetime('now'))
);
