# ecommerce-sql-portfolio

Projeto de banco de dados SQL para um sistema de e-commerce, desenvolvido como portfólio de engenharia de dados.

## Objetivo
Criar e documentar um schema PostgreSQL completo, normalizado e pronto para produção, com exemplos de consultas e scripts de automação.

## Decisões de Modelagem e Arquitetura de Dados

8 tabelas do schema (categorias, clientes, produtos, estoque, pedidos, itens_pedido, pagamentos, movimentacoes_estoque).

### Decisão de Design: Preço Histórico Congelado

Na tabela `itens_pedido`, a coluna `preco_unitario` armazena o valor do produto no exato momento da venda. Embora pareça uma redundância em relação a `produtos.preco`, essa abordagem é um requisito de negócio essencial que **não viola a 3FN(terceira forma normal)** pelos seguintes motivos:

* **Integridade Financeira:** O preço de um produto flutua com o tempo (descontos, inflação). Congelar o valor no item garante que o faturamento passado não mude retroativamente quando a tabela de produtos for atualizada.
* **Dependência Temporal:** O preço final praticado pertence ao contexto do fechamento da compra, sendo um atributo do relacionamento entre o pedido e o produto.
* **Auditabilidade:** Permite a reconstrução exata do carrinho de compras histórico para auditorias e relatórios analíticos confiáveis.