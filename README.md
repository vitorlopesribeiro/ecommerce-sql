# E-commerce SQL

Projeto de portfólio para modelagem de banco de dados, geração de dados fictícios e análise de dados de um e-commerce utilizando **PostgreSQL**, **Docker** e **Python (Faker)**.

## Visão Geral

O projeto simula um banco de dados relacional de um e-commerce, abordando:

- Modelagem relacional
- Criação de tabelas, constraints e índices
- Geração de massa de dados
- Consultas SQL analíticas
- SQL intermediário e avançado

---

## Estrutura do Projeto

```text
ecommerce-sql/
├── diagrams/
│   └── der.png
├── scripts/
│   └── generate_data.py
├── sql/
│   ├── 01_schema.sql
│   ├── 02_seed.sql
│   └── 03_queries/
│       └── vendas.sql
├── docker-compose.yml
└── README.md
```

---

## Modelagem

### Preço congelado em `itens_pedido`

A tabela `produtos` armazena o preço atual do catálogo, enquanto `itens_pedido.preco_unitario` registra o preço praticado no momento da compra.

Essa abordagem preserva o histórico financeiro dos pedidos mesmo após alterações de preço, garantindo consistência para auditorias e relatórios.

---

## Queries Implementadas

As consultas estão em `sql/03_queries/vendas.sql`.

| Query | Descrição |
|-------|-----------|
| Q1 | Faturamento mensal com crescimento mês a mês utilizando `LAG()` |
| Q2 | Top 10 produtos por quantidade vendida e receita |
| Q3 | Ticket médio por pedido e por cliente utilizando Common Table Expression `WITH` |
| Q7 | Faturamento por categoria de produtos |

---

## Tecnologias

- PostgreSQL 16
- Docker / Docker Compose
- Python
- Faker
- DBeaver
- VS Code

---

## Como Executar

### 1. Subir o banco

```bash
docker compose up -d
```

### 2. Criar a estrutura

Execute:

```text
sql/01_schema.sql
```

### 3. Popular o banco

Utilize o script SQL:

```text
sql/02_seed.sql
```

ou gere novos dados:

```bash
python scripts/generate_data.py
```

### 4. Executar as consultas

Abra:

```text
sql/03_queries/vendas.sql
```

e execute as queries no PostgreSQL.

---

## Conceitos Praticados

- Modelagem Relacional
- Chaves Primárias e Estrangeiras
- Constraints e Índices
- Joins
- GROUP BY e HAVING
- CTEs (`WITH`)
- Window Functions
- Agregações
- Análise de vendas

---

## Objetivo

Demonstrar conhecimentos em modelagem de banco de dados, PostgreSQL e SQL analítico por meio de um projeto que simula um cenário real de e-commerce.

---

## Autor

**Vitor Lopes**