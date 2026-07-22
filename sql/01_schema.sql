-- Limpa tabelas antigas caso existam (ordem inversa de dependência)
DROP TABLE IF EXISTS movimentacoes_estoque CASCADE;
DROP TABLE IF EXISTS pagamentos CASCADE;
DROP TABLE IF EXISTS itens_pedido CASCADE;
DROP TABLE IF EXISTS pedidos CASCADE;
DROP TABLE IF EXISTS estoque CASCADE;
DROP TABLE IF EXISTS produtos CASCADE;
DROP TABLE IF EXISTS clientes CASCADE;
DROP TABLE IF EXISTS categorias CASCADE;

-- 1. Categorias
CREATE TABLE categorias (
    categoria_id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT
);

-- 2. Clientes
CREATE TABLE clientes (
    cliente_id SERIAL PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    estado VARCHAR(2) NOT NULL
);

-- 3. Produtos
CREATE TABLE produtos (
    produto_id SERIAL PRIMARY KEY,
    categoria_id INT NOT NULL REFERENCES categorias(categoria_id),
    nome VARCHAR(150) NOT NULL,
    descricao TEXT,
    preco DECIMAL(10, 2) NOT NULL CHECK (preco > 0),
    ativo BOOLEAN DEFAULT TRUE NOT NULL,
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- 4. Estoque
CREATE TABLE estoque (
    produto_id INT PRIMARY KEY REFERENCES produtos(produto_id) ON DELETE CASCADE,
    quantidade INT NOT NULL CHECK (quantidade >= 0),
    nivel_minimo INT DEFAULT 10 NOT NULL CHECK (nivel_minimo >= 0),
    ultima_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- 5. Pedidos
CREATE TABLE pedidos (
    pedido_id SERIAL PRIMARY KEY,
    cliente_id INT NOT NULL CONSTRAINT fk_pedidos_cliente REFERENCES clientes(cliente_id),
    data_pedido TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('PENDENTE', 'PAGO', 'ENVIADO', 'ENTREGUE', 'CANCELADO')),
    valor_total DECIMAL(10, 2) DEFAULT 0.00 NOT NULL CHECK (valor_total >= 0)
);

-- 6. Itens do Pedido
CREATE TABLE itens_pedido (
    item_id SERIAL PRIMARY KEY,
    pedido_id INT NOT NULL REFERENCES pedidos(pedido_id) ON DELETE CASCADE,
    produto_id INT NOT NULL REFERENCES produtos(produto_id),
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario DECIMAL(10, 2) NOT NULL CHECK (preco_unitario > 0),
    subtotal DECIMAL(10, 2) GENERATED ALWAYS AS (quantidade * preco_unitario) STORED
);

-- 7. Pagamentos (Atente-se aos nomes das colunas)
CREATE TABLE pagamentos (
    pagamento_id SERIAL PRIMARY KEY,
    pedido_id INT NOT NULL UNIQUE REFERENCES pedidos(pedido_id) ON DELETE CASCADE,
    metodo VARCHAR(30) NOT NULL CHECK (metodo IN ('CARTAO_CREDITO', 'PIX', 'BOLETO')),
    status VARCHAR(20) NOT NULL CHECK (status IN ('PENDENTE', 'APROVADO', 'RECUSADO', 'ESTORNADO')),
    data_pagamento TIMESTAMP,
    valor DECIMAL(10, 2) NOT NULL CHECK (valor > 0)
);

-- 8. Movimentações de Estoque
CREATE TABLE movimentacoes_estoque (
    movimentacao_id SERIAL PRIMARY KEY,
    produto_id INT NOT NULL REFERENCES produtos(produto_id),
    tipo VARCHAR(10) NOT NULL CHECK (tipo IN ('ENTRADA', 'SAIDA')),
    quantidade INT NOT NULL CHECK (quantidade > 0),
    data_movimentacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observacao VARCHAR(255)
);

-- Índices
CREATE INDEX idx_pedidos_cliente ON pedidos(cliente_id);
CREATE INDEX idx_pedidos_data ON pedidos(data_pedido);
CREATE INDEX idx_produtos_categoria ON produtos(categoria_id);
CREATE INDEX idx_itens_pedido_pedido ON itens_pedido(pedido_id);