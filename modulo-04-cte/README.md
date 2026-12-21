# Módulo 04 — CTEs (Common Table Expressions)

Este módulo reúne **5 problemas de negócio** resolvidos sobre a base fictícia **Nexus Omni** (tabelas `clientes`, `pedidos` e `pagamentos`), escolhidos especificamente por exigirem quebra de lógica em etapas com `WITH` — situações em que uma consulta simples não resolve sem perder clareza ou portabilidade.

> **Regra de negócio comum aos 5 exercícios:** considerar apenas pagamentos com `pagamentos.status = 'APROVADO'` e somar/utilizar `pagamentos.valor` (e não `pedidos.total`, que representa o valor do pedido no carrinho antes de eventuais divergências de pagamento).

---

## Exercícios Resolvidos

| Exercício | Arquivo | Problema de Negócio | Conceito / Aprendizado Principal | Resultado Esperado |
| :---: | :--- | :--- | :--- | :--- |
| **E01** | [e01_media_gasto_cliente.sql](./e01_media_gasto_cliente.sql) | Média de gasto total entre clientes com pagamento aprovado | Dupla agregação: `SUM` por cliente na CTE e `AVG` no `SELECT` externo | `11754.35` *(1 linha)* |
| **E02** | [e02_clientes_acima_media.sql](./e02_clientes_acima_media.sql) | Clientes que gastaram acima da média geral | CTEs encadeadas + `CROSS JOIN` com métrica escalar de 1 linha | `124 linhas` |
| **E03** | [e03_maior_compra_cliente.sql](./e03_maior_compra_cliente.sql) | Maior pedido (id, data e valor) de cada cliente sem Window Function | CTE com `MAX(valor)` + `JOIN` de volta em 2 chaves (`cliente_id` e `valor`) | `380 linhas` |
| **E04** | [e04_participacao_canal.sql](./e04_participacao_canal.sql) | Participação (%) de cada canal no faturamento total | `CROSS JOIN` para dividir cada linha pelo total geral usando `* 100.0` | `4 linhas` (`SITE 34.3%`) |
| **E05** | [e05_acima_media_segmento.sql](./e05_acima_media_segmento.sql) | Clientes que gastaram acima da média do próprio segmento | Duas CTEs em granularidades diferentes ligadas por `JOIN` na chave `segmento` | `148 linhas` |

---

## Boas Práticas e Armadilhas Evitadas (SQLite ↔ Teradata)

- **`GROUP BY` completo:** no SQLite, omitir colunas não agregadas no `GROUP BY` pode até rodar, mas no **Teradata** gera erro de compilação e risco de misturar registros. Todas as queries aqui agrupam pelas chaves e colunas completas.
- **`ROUND` só no final:** arredondar médias ou totais dentro de CTEs intermediárias distorce comparações de borda no `WHERE`.
- **Ordem entre multiplicação e `ROUND`:** em percentuais (E04), multiplicar por `100.0` antes de arredondar evita truncar casas decimais e evita divisão inteira (`0`).
- **`JOIN` vs. `CROSS JOIN`:** `CROSS JOIN` funciona para colar uma métrica global de 1 linha (E02 e E04), mas quando a comparação é por categoria/segmento (E05), é obrigatório usar `JOIN` na chave correspondente (`ms.segmento = tc.segmento`).
- **Filtro repetido na volta ao detalhe (E03):** ao fazer `JOIN` de uma CTE agregada de volta às tabelas transacionais, repetir `WHERE p2.status = 'APROVADO'` garante que pedidos recusados/estornados com mesmo valor não entrem no resultado.
