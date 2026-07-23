-- ============================================================================
-- ARQUIVO: sql/03_queries/vendas.sql
-- TEMA: Análises Financeiras e Desempenho de Vendas (Parte 1)
-- ============================================================================

-------------------------------------------------------------------------------
-- Q1: Qual o faturamento mensal do e-commerce e a variação percentual mês a mês (MoM)?
--
-- Conceito Técnico:
-- 1. Relacionamento: ip.item_id aponta para p.pedido_id na tabela pedidos.
-- 2. date_trunc('month', p.data_pedido): Agrupa as datas por mês/ano.
-- 3. LAG(receita_total) OVER (ORDER BY mes): Window function para buscar o valor 
--    do mês anterior e calcular a variação percentual (MoM).
-------------------------------------------------------------------------------
WITH faturamento_mensal AS (
    SELECT 
        date_trunc('month', p.data_pedido)::date AS mes,
        SUM(ip.quantidade * ip.preco_unitario) AS receita_total
    FROM pedidos p
    JOIN itens_pedido ip ON ip.item_id = p.pedido_id
    WHERE p.status != 'CANCELADO'
    GROUP BY date_trunc('month', p.data_pedido)::date
)
SELECT 
    mes,
    receita_total,
    LAG(receita_total) OVER (ORDER BY mes) AS receita_mes_anterior,
    ROUND(
        (receita_total - LAG(receita_total) OVER (ORDER BY mes)) 
        / NULLIF(LAG(receita_total) OVER (ORDER BY mes), 0) * 100, 2
    ) AS variacao_percentual_mom
FROM faturamento_mensal
ORDER BY mes;


-------------------------------------------------------------------------------
-- Q2: Quais são os Top 10 produtos mais vendidos por quantidade e por receita?
--
-- Conceito Técnico:
-- 1. JOIN entre produtos, itens_pedido e pedidos usando ip.item_id = p.pedido_id.
-- 2. Agregação SUM() agrupada pelo produto_id, Nome e SKU do produto.
-------------------------------------------------------------------------------
SELECT 
    pr.produto_id,
    pr.nome AS produto,
    c.nome AS categoria,
    SUM(ip.quantidade) AS total_unidades_vendidas,
    SUM(ip.quantidade * ip.preco_unitario) AS receita_total
FROM itens_pedido ip
JOIN produtos pr ON ip.produto_id = pr.produto_id
JOIN categorias c ON pr.categoria_id = c.categoria_id
JOIN pedidos p ON ip.pedido_id = p.pedido_id
WHERE p.status = 'CONCLUIDO'
GROUP BY pr.produto_id, pr.nome, c.nome
ORDER BY receita_total DESC;

-------------------------------------------------------------------------------
-- Q3: Qual é o ticket médio por pedido e por cliente?
--
-- Conceito Técnico:
-- 1. CTE 1 (totais_por_pedido): Calcula o valor acumulado de cada pedido usando ip.item_id = p.pedido_id.
-- 2. CTE 2 (totais_por_cliente): Agrupa o gasto total e total de pedidos por cliente (p.cliente_id).
-- 3. SELECT final: Aplica a média AVG() sobre o valor dos pedidos e clientes.
-------------------------------------------------------------------------------
WITH totais_por_pedido AS (
    SELECT 
        p.pedido_id,
        p.cliente_id,
        SUM(ip.quantidade * ip.preco_unitario) AS valor_pedido
    FROM pedidos p
    JOIN itens_pedido ip ON ip.item_id = p.pedido_id
    WHERE p.status != 'CANCELADO'
    GROUP BY p.pedido_id, p.cliente_id
),
totais_por_cliente AS (
    SELECT 
        cliente_id,
        SUM(valor_pedido) AS gasto_total,
        COUNT(pedido_id) AS total_pedidos
    FROM totais_por_pedido
    GROUP BY cliente_id
)
SELECT 
    ROUND(AVG(valor_pedido), 2) AS ticket_medio_por_pedido,
    ROUND((SELECT AVG(gasto_total) FROM totais_por_cliente), 2) AS ticket_medio_por_cliente
FROM totais_por_pedido;


-------------------------------------------------------------------------------
-- Q7: Quais são as categorias de produtos mais lucrativas (maior faturamento)?
--
-- Conceito Técnico:
-- 1. JOIN em 4 tabelas conectando c.categoria_id, pr.produto_id e ip.item_id = p.pedido_id.
-- 2. COUNT(DISTINCT p.pedido_id) para contar os pedidos únicos da categoria.
-------------------------------------------------------------------------------
SELECT 
    c.categoria_id,
    c.nome AS categoria,
    COUNT(DISTINCT p.pedido_id) AS total_pedidos,
    SUM(ip.quantidade) AS itens_vendidos,
    SUM(ip.quantidade * ip.preco_unitario) AS receita_total
FROM categorias c
JOIN produtos pr ON pr.categoria_id = c.categoria_id
JOIN itens_pedido ip ON ip.produto_id = pr.produto_id
JOIN pedidos p ON p.pedido_id = ip.item_id
WHERE p.status != 'CANCELADO'
GROUP BY c.categoria_id, c.nome
ORDER BY receita_total DESC;