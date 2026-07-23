import random
from datetime import datetime, timedelta
from faker import Faker

fake = Faker('pt_BR')
Faker.seed(42)
random.seed(42)

def clean_str(text: str) -> str:
    """Escapa aspas simples para evitar erro de sintaxe no SQL."""
    return str(text).replace("'", "''")

def generate_seed_sql():
    sql_lines = [
        "-- ARQUIVO GERADO AUTOMATICAMENTE VIA PYTHON",
        ""
    ]

    # 1. Categorias
    categorias = ['Eletrônicos', 'Informática', 'Roupas Masculinas', 'Roupas Femininas', 'Casa e Cozinha', 'Livros', 'Esporte e Lazer', 'Beleza']
    sql_lines.append("-- 1. Categorias")
    for cat in categorias:
        desc = clean_str(fake.sentence())
        sql_lines.append(f"INSERT INTO categorias (nome, descricao) VALUES ('{cat}', '{desc}');")
    sql_lines.append("")

    # 2. Clientes (500 clientes)
    sql_lines.append("-- 2. Clientes")
    num_clientes = 500
    for _ in range(num_clientes):
        nome = clean_str(fake.name())
        email = clean_str(fake.unique.email())
        cpf = fake.unique.cpf()
        telefone = clean_str(fake.phone_number())
        data_cad = fake.date_time_between(start_date='-2y', end_date='-1y').strftime('%Y-%m-%d %H:%M:%S')
        cidade = clean_str(fake.city())
        estado = fake.state_abbr()
        
        sql_lines.append(
            f"INSERT INTO clientes (nome, email, cpf, telefone, data_cadastro, cidade, estado) "
            f"VALUES ('{nome}', '{email}', '{cpf}', '{telefone}', '{data_cad}', '{cidade}', '{estado}');"
        )
    sql_lines.append("")

    # 3. Produtos (150 produtos) & 4. Estoque
    sql_lines.append("-- 3. Produtos e 4. Estoque")
    num_produtos = 150
    for i in range(1, num_produtos + 1):
        cat_id = random.randint(1, len(categorias))
        nome_prod = clean_str(f"Produto {fake.word().capitalize()} {fake.word().capitalize()}")
        desc_prod = clean_str(fake.sentence())
        preco = round(random.uniform(20.0, 2500.0), 2)
        data_cad = fake.date_time_between(start_date='-2y', end_date='-1y').strftime('%Y-%m-%d %H:%M:%S')
        
        sql_lines.append(
            f"INSERT INTO produtos (categoria_id, nome, descricao, preco, ativo, data_cadastro) "
            f"VALUES ({cat_id}, '{nome_prod}', '{desc_prod}', {preco}, TRUE, '{data_cad}');"
        )
        
        qtd_estoque = random.randint(5, 200)
        sql_lines.append(
            f"INSERT INTO estoque (produto_id, quantidade, nivel_minimo, ultima_atualizacao) "
            f"VALUES ({i}, {qtd_estoque}, 10, CURRENT_TIMESTAMP);"
        )
    sql_lines.append("")

    # 5. Pedidos, 6. Itens, 7. Pagamentos, 8. Movimentações
    sql_lines.append("-- 5. Pedidos, Itens, Pagamentos e Movimentações")
    num_pedidos = 1200
    
    status_opcoes = ['CONCLUIDO', 'CONCLUIDO', 'CONCLUIDO','CONCLUIDO', 'CONCLUIDO', 'CONCLUIDO','PENDENTE', 'PENDENTE', 'PENDENTE','CANCELADO', 'CANCELADO']
    metodos_pag = ['CARTAO_CREDITO', 'PIX', 'BOLETO']

    for pedido_id in range(1, num_pedidos + 1):
        cliente_id = random.randint(1, num_clientes)
        data_ped = fake.date_time_between(start_date='-1y', end_date='now')
        status = random.choice(status_opcoes)
        
        sql_lines.append(
            f"INSERT INTO pedidos (pedido_id, cliente_id, data_pedido, status, valor_total) "
            f"VALUES ({pedido_id}, {cliente_id}, '{data_ped.strftime('%Y-%m-%d %H:%M:%S')}', '{status}', 0.00);"
        )

        qtd_itens = random.randint(1, 4)
        produtos_sorteados = random.sample(range(1, num_produtos + 1), qtd_itens)
        val_total_pedido = 0.0

        for prod_id in produtos_sorteados:
            qtd = random.randint(1, 3)
            preco_unit = round(random.uniform(20.0, 500.0), 2)
            val_total_pedido += (qtd * preco_unit)

            sql_lines.append(
                f"INSERT INTO itens_pedido (pedido_id, produto_id, quantidade, preco_unitario) "
                f"VALUES ({pedido_id}, {prod_id}, {qtd}, {preco_unit});"
            )

            if status in ['CONCLUIDO']:
                sql_lines.append(
                    f"INSERT INTO movimentacoes_estoque (produto_id, tipo, quantidade, data_movimentacao, observacao) "
                    f"VALUES ({prod_id}, 'SAIDA', {qtd}, '{data_ped.strftime('%Y-%m-%d %H:%M:%S')}', 'Venda referente ao pedido #{pedido_id}');"
                )

        val_total_pedido = round(val_total_pedido, 2)
        sql_lines.append(f"UPDATE pedidos SET valor_total = {val_total_pedido} WHERE pedido_id = {pedido_id};")

        if status != 'CANCELADO':
            metodo = random.choice(metodos_pag)
            status_pag = 'APROVADO' if status == 'CONCLUIDO' else 'PENDENTE'
            data_pag = data_ped + timedelta(minutes=random.randint(5, 120))
            
            sql_lines.append(
                f"INSERT INTO pagamentos (pedido_id, metodo, status, data_pagamento, valor) "
                f"VALUES ({pedido_id}, '{metodo}', '{status_pag}', '{data_pag.strftime('%Y-%m-%d %H:%M:%S')}', {val_total_pedido});"
            )

    sql_lines.append("\n-- Sincronizar Sequências do Postgres")
    sql_lines.append("SELECT setval('categorias_categoria_id_seq', (SELECT MAX(categoria_id) FROM categorias));")
    sql_lines.append("SELECT setval('clientes_cliente_id_seq', (SELECT MAX(cliente_id) FROM clientes));")
    sql_lines.append("SELECT setval('produtos_produto_id_seq', (SELECT MAX(produto_id) FROM produtos));")
    sql_lines.append("SELECT setval('pedidos_pedido_id_seq', (SELECT MAX(pedido_id) FROM pedidos));")
    sql_lines.append("SELECT setval('itens_pedido_item_id_seq', (SELECT MAX(item_id) FROM itens_pedido));")
    sql_lines.append("SELECT setval('pagamentos_pagamento_id_seq', (SELECT MAX(pagamento_id) FROM pagamentos));")
    sql_lines.append("SELECT setval('movimentacoes_estoque_movimentacao_id_seq', (SELECT MAX(movimentacao_id) FROM movimentacoes_estoque));")

    with open("sql/02_seed.sql", "w", encoding="utf-8") as f:
        f.write("\n".join(sql_lines))

    print("Arquivo sql/02_seed.sql regerado com sucesso!")

if __name__ == "__main__":
    generate_seed_sql()