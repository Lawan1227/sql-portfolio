-- =============================================================================
-- Exercício: E04 — Participação (%) de cada canal no faturamento
-- Módulo: 04 — CTEs (Common Table Expressions)
-- Banco: Nexus Omni (SQLite / portável para Teradata)
--
-- Problema de negócio:
--   Mostrar o faturamento e o percentual que cada canal de venda (pedidos.canal)
--   representa no faturamento total da empresa, do maior percentual ao menor.
--
-- Regras:
--   - Considerar apenas pagamentos com pagamentos.status = 'APROVADO'.
--   - Somar pagamentos.valor (não pedidos.total).
--
-- Conceito-chave:
--   CTEs encadeadas + CROSS JOIN para dividir cada linha pelo total geral.
--   Uso de 100.0 (ponto flutuante) e ROUND apenas após multiplicar por 100.0
--   para evitar divisão inteira e perda de casas decimais.
--
-- Resultado esperado:
--   4 linhas -> SITE (34.3%), LOJA (33.64%), APP (22.06%), WHATSAPP (10.0%)
-- =============================================================================

-- Passo 1: Faturamento aprovado agrupado por canal
WITH fat_canal AS (
    SELECT
        p.canal,
        SUM(p2.valor) AS faturamento
    FROM pedidos p
    JOIN pagamentos p2
        ON p.id = p2.pedido_id
    WHERE p2.status = 'APROVADO'
    GROUP BY p.canal
),
-- Passo 2: Faturamento total da empresa (1 linha)
fat_total AS (
    SELECT
        SUM(faturamento) AS faturamento_total
    FROM fat_canal
)
-- Passo 3: Combinar cada canal ao total geral e calcular a participação (%)
SELECT
    fc.canal,
    ROUND(fc.faturamento, 2) AS faturamento,
    ROUND((fc.faturamento * 100.0) / ft.faturamento_total, 2) AS pct_faturamento
FROM fat_canal fc
CROSS JOIN fat_total ft
ORDER BY
    pct_faturamento DESC;
