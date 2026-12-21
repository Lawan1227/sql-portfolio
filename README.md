# SQL Portfolio — Análise de Dados

Portfólio prático de **SQL para Análise de Dados**, organizado por módulos progressivos com foco em clareza, legibilidade e **portabilidade entre SQLite e Teradata**.

> **Nota sobre os dados:** Todas as consultas deste repositório foram desenvolvidas sobre a base **Nexus Omni**, um banco de dados **100% fictício/sintético** de varejo omnichannel (35 tabelas). Nenhum dado real ou corporativo é utilizado ou versionado aqui.

---

## Trilha e Progresso dos Módulos

| Módulo | Tema | Status | Pasta |
| :--- | :--- | :---: | :--- |
| **Módulo 04** | CTEs (`WITH`, CTEs encadeadas, `CROSS JOIN` com métricas) | ✅ Concluído (5/5) | [modulo-04-cte/](./modulo-04-cte/) |
| **Módulo 05** | Window Functions (`ROW_NUMBER`, `RANK`, `SUM OVER`, `LAG`) | 🔄 Em andamento | *Em breve* |
| **Módulo 06** | Refatoração de Scripts Longos e `UNION ALL` | ⏳ Planejado | *Em breve* |
| **Projeto Final** | Análise End-to-End com Dataset Público | ⏳ Planejado | *Em breve* |

---

## Conceitos e Boas Práticas Aplicadas

- **Quebra de complexidade com CTEs (`WITH`):** separação de granularidades diferentes (ex.: total por cliente vs. média por segmento) sem subqueries aninhadas difíceis de manter.
- **Dupla agregação:** cálculo de agregações em dois níveis (como `AVG` sobre um `SUM` pré-agregado).
- **`CROSS JOIN` com métrica escalar:** combinação de uma tabela analítica com uma métrica global de 1 linha (média geral ou faturamento total) sem hardcode.
- **`JOIN` em múltiplas chaves:** recuperação de atributos de detalhe (`pedido_id`, `data_pedido`) a partir de agregados máximos sem violar o `GROUP BY` estrito.
- **Portabilidade para Teradata:** `GROUP BY` completo (todas as colunas não agregadas listadas), ausência de aliases em `HAVING`, qualificação explícita de colunas (`tabela.coluna`) e prevenção de divisão inteira (`* 100.0`).
- **Precisão numérica:** `ROUND(..., 2)` aplicado apenas na projeção final (`SELECT` externo), preservando precisão nas comparações intermediárias.

---

## Estrutura do Repositório

```text
sql-portfolio/
├── .gitignore
├── README.md
├── database/
│   └── schema_nexus_omni.sql
└── modulo-04-cte/
    ├── README.md
    ├── e01_media_gasto_cliente.sql
    ├── e02_clientes_acima_media.sql
    ├── e03_maior_compra_cliente.sql
    ├── e04_participacao_canal.sql
    └── e05_acima_media_segmento.sql
```

---

## Como Reproduzir no DBeaver

1. Crie uma conexão **SQLite** no DBeaver (banco local novo ou utilizando o arquivo `nexus_omni.db`).
2. Caso queira recriar apenas a estrutura das 35 tabelas, execute o script [database/schema_nexus_omni.sql](./database/schema_nexus_omni.sql).
3. Abra e execute qualquer arquivo `.sql` dentro de [modulo-04-cte/](./modulo-04-cte/) para conferir as consultas formatadas e comentadas.
