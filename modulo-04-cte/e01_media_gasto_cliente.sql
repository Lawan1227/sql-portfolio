-- =============================================================================
-- Exercício: E01 — Média de gasto por cliente
-- Módulo: 04 — CTEs (Common Table Expressions)
-- Banco: Nexus Omni (SQLite / portável para Teradata)
--
-- Problema de negócio:
--   Qual é a média de gasto total entre os clientes que já tiveram pagamento
--   aprovado?
--
-- Regras:
--   - Considerar apenas pagamentos com pagamentos.status = 'APROVADO'.
--   - Somar pagamentos.valor (não pedidos.total).
--
-- Conceito-chave:
--   Dupla agregação: SQL não permite AVG(SUM(valor)) na mesma consulta. A CTE
--   calcula o total por cliente primeiro e o SELECT externo calcula a média.
--
-- Resultado esperado:
--   1 linha -> media_total_pago = 11754.35
-- =============================================================================

-- Passo 1: Calcular o total aprovado por cliente (1 linha por cliente)
WITH total_cliente AS (
    SELECT
        p.cliente_id,
        SUM(p2.valor) AS total
    FROM pedidos p
    JOIN pagamentos p2
        ON p2.pedido_id = p.id
    WHERE p2.status = 'APROVADO'
    GROUP BY p.cliente_id
)
-- Passo 2: Calcular a média geral sobre os totais de cada cliente
SELECT
    ROUND(AVG(total), 2) AS media_total_pago
FROM total_cliente;
