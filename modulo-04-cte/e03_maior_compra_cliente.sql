-- =============================================================================
-- Exercício: E03 — Maior compra de cada cliente
-- Módulo: 04 — CTEs (Common Table Expressions)
-- Banco: Nexus Omni (SQLite / portável para Teradata)
--
-- Problema de negócio:
--   Qual foi o maior pedido (id, data e valor) de cada cliente?
--   Ordenar do maior valor para o menor (empate: data mais recente primeiro).
--
-- Regras:
--   - Considerar apenas pagamentos com pagamentos.status = 'APROVADO'.
--   - Usar pagamentos.valor (não pedidos.total).
--   - Resolver sem Window Function (apenas CTE + JOIN).
--
-- Conceito-chave:
--   A CTE isola apenas cliente_id e MAX(valor); o SELECT externo faz JOIN
--   em duas chaves (cliente_id e maior_valor) para recuperar pedido_id e data
--   sem violar o GROUP BY estrito (portável para Teradata).
--
-- Resultado esperado:
--   380 linhas (Top 1: Fábio Mendes Souza | 1414 | 2026-04-09 | 27962.21)
-- =============================================================================

-- Passo 1: Descobrir apenas o maior valor aprovado por cliente
WITH maior_por_cliente AS (
    SELECT
        p.cliente_id,
        MAX(p2.valor) AS maior_valor
    FROM pedidos p
    JOIN pagamentos p2
        ON p2.pedido_id = p.id
    WHERE p2.status = 'APROVADO'
    GROUP BY p.cliente_id
)
-- Passo 2: Voltar às tabelas de detalhe ligando por cliente_id e valor máximo
SELECT
    c.nome,
    p.id AS pedido_id,
    p.data_pedido,
    ROUND(p2.valor, 2) AS valor
FROM pedidos p
JOIN pagamentos p2
    ON p2.pedido_id = p.id
JOIN clientes c
    ON c.id = p.cliente_id
JOIN maior_por_cliente m
    ON m.cliente_id = p.cliente_id
   AND m.maior_valor = p2.valor
WHERE p2.status = 'APROVADO'
ORDER BY
    p2.valor DESC,
    p.data_pedido DESC;
