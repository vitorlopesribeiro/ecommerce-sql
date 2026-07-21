-- ============================================================================
-- Schema do Banco de Dados E-commerce
-- PostgreSQL 16+
-- ============================================================================

-- 1. Tabela de Categorias
CREATE TABLE categorias (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(60) NOT NULL UNIQUE,
    descricao VARCHAR(255) NULL
);

-- 2. Tabela de Clientes
CREATE TABLE clientes (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    cidade VARCHAR(80) NULL,
    estado CHAR(2) NULL,
    data_cadastro DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 3. Tabela de Produtos
CREATE TABLE produtos (
    id SERIAL PRIMARY KEY,
    sku VARCHAR(20) NOT NULL UNIQUE,
    nome VARCHAR(120) NOT NULL,
    categoria_id INTEGER NOT NULL,
    preco NUMERIC(10,2) NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    
    CONSTRAINT fk_produtos_categoria FOREIGN KEY (categoria_id) REFERENCES categorias(id),
    CONSTRAINT chk_produtos_preco CHECK (preco >= 0)
);

-- 4. Tabela de Estoque (Relacionamento 1:1 com Produtos)
CREATE TABLE estoque (
    produto_id INTEGER PRIMARY KEY,
    quantidade INTEGER NOT NULL DEFAULT 0,
    estoque_minimo INTEGER NOT NULL DEFAULT 5,
    
    CONSTRAINT fk_estoque_produto FOREIGN KEY (produto_id) REFERENCES produtos(id),
    CONSTRAINT chk_estoque_quantidade CHECK (quantidade >= 0),
    CONSTRAINT chk_estoque_minimo CHECK (estoque_minimo >= 0)
);

-- 5. Tabela de Movimentações de Estoque
CREATE TABLE movimentacoes_estoque (
    id SERIAL PRIMARY KEY,
    produto_id INTEGER NOT NULL,
    tipo VARCHAR(10) NOT NULL,
    quantidade INTEGER NOT NULL,
    data_mov TIMESTAMP NOT NULL DEFAULT NOW(),
    
    CONSTRAINT fk_movimentacoes_produto FOREIGN KEY (produto_id) REFERENCES produtos(id),
    CONSTRAINT chk_movimentacoes_tipo CHECK (tipo IN ('ENTRADA', 'SAIDA')),
    CONSTRAINT chk_movimentacoes_quantidade CHECK (quantidade > 0)
);

-- 6. Tabela de Pedidos
CREATE TABLE pedidos (
    id SERIAL PRIMARY KEY,
    cliente_id INTEGER NOT NULL,
    data_pedido TIMESTAMP NOT NULL DEFAULT NOW(),
    status VARCHAR(12) NOT NULL,
    
    CONSTRAINT fk_pedidos_cliente FOREIGN KEY (cliente_id) REFERENCES clientes(id),
    CONSTRAINT chk_pedidos_status CHECK (status IN ('PENDENTE', 'PAGO', 'ENVIADO', 'ENTREGUE', 'CANCELADO'))
);

-- 7. Tabela de Itens do Pedido (Relacionamento N:N entre Pedidos e Produtos)
CREATE TABLE itens_pedido (
    id SERIAL PRIMARY KEY,
    pedido_id INTEGER NOT NULL,
    produto_id INTEGER NOT NULL,
    quantidade INTEGER NOT NULL,
    preco_unitario NUMERIC(10,2) NOT NULL,
    
    CONSTRAINT fk_itens_pedido_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
    CONSTRAINT fk_itens_pedido_produto FOREIGN KEY (produto_id) REFERENCES produtos(id),
    CONSTRAINT chk_itens_quantidade CHECK (quantidade > 0),
    CONSTRAINT chk_itens_preco_unitario CHECK (preco_unitario >= 0),
    CONSTRAINT uq_pedido_produto UNIQUE (pedido_id, produto_id)
);

-- 8. Tabela de Pagamentos (Relacionamento 1:1 com Pedidos)
CREATE TABLE pagamentos (
    id SERIAL PRIMARY KEY,
    pedido_id INTEGER NOT NULL UNIQUE,
    forma VARCHAR(15) NOT NULL,
    valor NUMERIC(10,2) NOT NULL,
    status VARCHAR(12) NOT NULL,
    data_payment TIMESTAMP NULL,
    
    CONSTRAINT fk_pagamentos_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos(id),
    CONSTRAINT chk_pagamentos_forma CHECK (forma IN ('PIX', 'CARTAO', 'BOLETO')),
    CONSTRAINT chk_pagamentos_valor CHECK (valor >= 0),
    CONSTRAINT chk_pagamentos_status CHECK (status IN ('APROVADO', 'RECUSADO', 'PENDENTE'))
);

-- ============================================================================
-- CRIAÇÃO DOS ÍNDICES (Seção 4 da Spec)
-- ============================================================================

-- Acelera JOIN cliente -> pedidos e agregações por cliente
CREATE INDEX idx_pedidos_cliente ON pedidos(cliente_id);

-- Suporta queries de faturamento por período (agrupamento/filtro por data)
CREATE INDEX idx_pedidos_data ON pedidos(data_pedido);

-- Acelera o ranking e a busca de produtos mais vendidos
CREATE INDEX idx_itens_produto ON itens_pedido(produto_id);

-- Suporta agrupamento e filtros por categoria rápida de produtos
CREATE INDEX idx_produtos_categoria ON produtos(categoria_id);