-- =============================================================================
-- Exercício: E05 — Clientes acima da média do próprio segmento
-- Módulo: 04 — CTEs (Common Table Expressions)
-- Banco: Nexus Omni (SQLite / portável para Teradata)
--
-- Problema de negócio:
--   Listar os clientes que gastaram mais do que a média de gasto dos clientes
--   do seu próprio segmento (Bronze, Prata, Ouro, Diamante), ordenados por
--   segmento (A-Z) e total_pago decrescente.
--
-- Regras:
--   - Considerar apenas pagamentos com pagamentos.status = 'APROVADO'.
--   - Somar pagamentos.valor (não pedidos.total).
--
-- Conceito-chave:
--   Duas CTEs em granularidades diferentes (cliente vs. segmento) ligadas por
--   JOIN na chave segmento (diferente de CROSS JOIN, que compararia com todos
--   os segmentos). GROUP BY completo com todas as colunas não agregadas.
--
-- Resultado esperado:
--   148 linhas (1ª linha: Bronze | Gabriela Marques Marques | 11586.90 | 1360.53)
-- =============================================================================

-- Passo 1: Total aprovado por cliente, já trazendo nome e segmento
WITH total_cliente AS (
    SELECT
        p.cliente_id,
        c.nome,
        c.segmento,
        SUM(p2.valor) AS total_pago
    FROM pedidos p
    JOIN pagamentos p2
        ON p.id = p2.pedido_id
    JOIN clientes c
        ON c.id = p.cliente_id
    WHERE p2.status = 'APROVADO'
    GROUP BY
        p.cliente_id,
        c.nome,
        c.segmento
),
-- Passo 2: Média de gasto por segmento reaproveitando a primeira CTE
media_segmento AS (
    SELECT
        segmento,
        AVG(total_pago) AS media
    FROM total_cliente
    GROUP BY segmento
)
-- Passo 3: Ligar cada cliente à média do próprio segmento e filtrar
SELECT
    tc.segmento,
    tc.nome,
    ROUND(tc.total_pago, 2) AS total_pago,
    ROUND(ms.media, 2) AS media_segmento
FROM total_cliente tc
JOIN media_segmento ms
    ON ms.segmento = tc.segmento
WHERE tc.total_pago > ms.media
ORDER BY
    tc.segmento ASC,
    tc.total_pago DESC;
