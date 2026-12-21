-- =============================================================================
-- Exercício: E02 — Clientes acima da média geral
-- Módulo: 04 — CTEs (Common Table Expressions)
-- Banco: Nexus Omni (SQLite / portável para Teradata)
--
-- Problema de negócio:
--   Quais clientes gastaram mais que a média geral calculada no E01?
--   Ordenar do maior gasto para o menor (empate: nome de A a Z).
--
-- Regras:
--   - Considerar apenas pagamentos com pagamentos.status = 'APROVADO'.
--   - Somar pagamentos.valor (não pedidos.total).
--
-- Conceito-chave:
--   CTEs encadeadas + CROSS JOIN com métrica escalar (1 linha) para comparar
--   cada cliente com a média geral dinamicamente, sem hardcode.
--   ROUND aplicado apenas no SELECT final para preservar precisão na comparação.
--
-- Resultado esperado:
--   124 linhas (Top 1: 20 | Thiago Lima Souza | 371026.33)
-- =============================================================================

-- Passo 1: Total aprovado por cliente
WITH total_cliente AS (
    SELECT
        p.cliente_id,
        SUM(p2.valor) AS total_pago
    FROM pedidos p
    JOIN pagamentos p2
        ON p2.pedido_id = p.id
    WHERE p2.status = 'APROVADO'
    GROUP BY p.cliente_id
),
-- Passo 2: Média geral dos clientes (retorna exatamente 1 linha)
media_geral AS (
    SELECT
        AVG(total_pago) AS media_total_pago
    FROM total_cliente
)
-- Passo 3: Colar a média geral em cada cliente com CROSS JOIN e filtrar
SELECT
    tc.cliente_id,
    c.nome,
    ROUND(tc.total_pago, 2) AS total_pago
FROM total_cliente tc
JOIN clientes c
    ON tc.cliente_id = c.id
CROSS JOIN media_geral mg
WHERE tc.total_pago > mg.media_total_pago
ORDER BY
    tc.total_pago DESC,
    c.nome ASC;
