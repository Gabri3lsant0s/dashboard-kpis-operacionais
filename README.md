# 📊 Painel de KPIs Operacionais: BigQuery, Google Sheets e Looker Studio

Projeto de aprendizado que reproduz, em pequena escala, o fluxo de trabalho de uma área de **métricas e controles**: extrair dados com SQL, calcular indicadores, **validar os números** em planilha e entregar um **dashboard** claro para quem toma decisão.

> ⚠️ **Dados fictícios.** Todos os números vêm do dataset público `thelook_ecommerce` (e-commerce de mentira do Google). Nenhum dado de empresa, cliente ou pessoa real foi usado.

🔗 **Dashboard online:**[[(https://datastudio.google.com/reporting/05242f2d-5714-4a71-946f-9d7ece537d4f)](https://datastudio.google.com/reporting/05242f2d-5714-4a71-946f-9d7ece537d4f)
📅 **Consulta executada em:** [20/12/2026]

---

## 📑 Índice

1. [Visão geral](#-visão-geral)
2. [Fluxo do projeto](#-fluxo-do-projeto)
3. [Tecnologias](#-tecnologias)
4. [Estrutura do repositório](#-estrutura-do-repositório)
5. [Dados](#-dados)
6. [Dicionário de KPIs](#-dicionário-de-kpis)
7. [Como reproduzir](#-como-reproduzir)
8. [A consulta SQL explicada](#-a-consulta-sql-explicada)
9. [Como validei os números](#-como-validei-os-números)
10. [O dashboard](#-o-dashboard)
11. [Decisões de projeto](#-decisões-de-projeto)
12. [Resultados observados](#-resultados-observados)
13. [Limitações](#-limitações)
14. [Próximos passos](#-próximos-passos)
15. [O que aprendi](#-o-que-aprendi)
16. [Sobre o projeto e o autor](#-sobre-o-projeto-e-o-autor)

---

## 🎯 Visão geral

**Problema simulado:** uma diretoria de operações quer acompanhar, mês a mês, o volume de pedidos, a taxa de cancelamento, as devoluções e o prazo de envio, de forma simples e confiável.

**O que este projeto entrega:**

- Uma **consulta SQL** que transforma ~125 mil pedidos brutos em um resumo mensal de KPIs.
- Uma **etapa de validação** no Google Sheets, que confere se os números do SQL estão corretos antes de chegarem ao painel.
- Um **dashboard em duas páginas** no Looker Studio: visão executiva e visão operacional.
- **Documentação** das definições de cada indicador, para que qualquer pessoa entenda o que cada número significa.

**Objetivo de aprendizagem:** praticar o ciclo completo de um analista de indicadores: *extrair → tratar → calcular → validar → visualizar → documentar*.

---

## 🔄 Fluxo do projeto

```mermaid
flowchart LR
    A[(BigQuery<br/>thelook_ecommerce.orders)] -->|SQL: filtrar, agrupar e calcular| B[Resumo mensal<br/>24 linhas]
    B -->|Salvar resultados| C[Google Sheets<br/>aba kpis_mes]
    C -->|SOMASES, QUERY,<br/>formatação condicional| D{Números<br/>conferem?}
    D -->|Sim| E[Looker Studio<br/>2 páginas]
    D -->|Não| F[Investigar e corrigir]
    F --> B
    E --> G[Link compartilhável<br/>+ documentação no GitHub]
```

| Etapa | O que acontece | Ferramenta |
|---|---|---|
| 1. Extração | Lê a tabela de pedidos e filtra 2024–2025 | BigQuery (SQL) |
| 2. Cálculo | Agrupa por mês e calcula os KPIs | BigQuery (SQL) |
| 3. Validação | Recalcula totais e percentuais por outro caminho | Google Sheets |
| 4. Visualização | Monta painéis com filtro de período e comparações | Looker Studio |
| 5. Documentação | Registra definições, decisões e limitações | GitHub |

---

## 🛠️ Tecnologias

| Ferramenta | Para que foi usada |
|---|---|
| **Google BigQuery** (sandbox gratuito) | Armazém de dados na nuvem onde a consulta SQL é executada |
| **SQL** (dialeto GoogleSQL) | Extração, filtro, agrupamento e cálculo dos KPIs |
| **Google Sheets** | Validação dos números e base de dados do dashboard |
| **Looker Studio** | Criação do painel e dos campos calculados |
| **GitHub** | Versionamento e documentação |

**Funções de SQL usadas:** `DATE_TRUNC`, `COUNT`, `SUM`, `COUNTIF`, `AVG`, `ROUND`, `SAFE_DIVIDE`, `TIMESTAMP_DIFF`, `LOWER`, `GROUP BY`, `ORDER BY`.
**Funções de Sheets usadas:** `SOMA`, `SOMASES`, `SEERRO`, `ARRED`, `CONT.SE`, `QUERY`, formatação condicional.

---

## 📁 Estrutura do repositório

```
dashboard-kpis-operacionais/
├── README.md
├── sql/
│   └── 01_kpis_mensais.sql        # consulta que gera o resumo mensal
└── docs/
    └── img/
        ├── pagina1_visao_executiva.png
        ├── pagina2_operacao.png
        ├── resultado_bigquery1.png
        ├── resultado_bigquery.png
        └── validacao_sheets.png
```

---

## 🗂️ Dados

- **Fonte:** `bigquery-public-data.thelook_ecommerce.orders`
- **Natureza:** dados **fictícios e gerados por programa**, mantidos pelo Google como exemplo.
- **Granularidade original:** uma linha por pedido.
- **Período analisado:** 01/01/2024 a 31/12/2025.
- **Colunas utilizadas:**

| Coluna | Significado |
|---|---|
| `created_at` | Data e hora de criação do pedido |
| `shipped_at` | Data e hora do envio (vazia se ainda não enviado) |
| `status` | Situação do pedido (por exemplo, cancelled, returned) |
| `num_of_item` | Quantidade de itens do pedido |

> O dataset é mantido pelo Google e pode mudar com o tempo. Por isso os números aqui refletem a data em que a consulta foi executada (informada no topo deste documento).

---

## 📖 Dicionário de KPIs

| KPI | O que mede | Como é calculado | Melhor quando |
|---|---|---|---|
| **Pedidos** | Volume de vendas | Quantidade de pedidos criados no mês | Maior |
| **Itens vendidos** | Volume de produtos | Soma de `num_of_item` no mês | Maior |
| **Cancelados** | Vendas perdidas | Pedidos com status `cancelled` | Menor |
| **Devolvidos** | Insatisfação ou problema pós-venda | Pedidos com status `returned` | Menor |
| **% de cancelamento** | Qualidade do processo | Cancelados ÷ Pedidos | Menor |
| **Horas médias até o envio** | Velocidade da operação | Média de horas entre `created_at` e `shipped_at`, apenas pedidos já enviados | Menor |

**Meta de referência:** `% de cancelamento ≤ 15%`. O valor foi definido com base na média histórica do período (cerca de 15%) e serve para praticar a lógica de acompanhamento de metas. Não é uma meta de negócio real.

---

## 🚀 Como reproduzir

### Pré-requisitos

- Uma conta Google pessoal (Gmail).
- Acesso ao [BigQuery](https://console.cloud.google.com/bigquery) em modo **sandbox**, sem necessidade de cartão de crédito.
- Acesso ao [Looker Studio](https://lookerstudio.google.com).

### Passo a passo

**1. Executar a consulta no BigQuery**

1. Abra o BigQuery e selecione (ou crie) um projeto.
2. Cole o conteúdo de [`sql/01_kpis_mensais.sql`](sql/01_kpis_mensais.sql) no editor.
3. Clique em **Executar**. O resultado deve ter **24 linhas** (uma por mês).

**2. Levar o resultado para o Google Sheets**

1. Acima do resultado, clique em **Salvar resultados > Planilhas Google**.
2. Na planilha criada, renomeie a aba para `kpis_mes`.
3. Confira que os números estão alinhados à direita (formato numérico) e que `mes_referencia` é uma data.

**3. Validar os números**

Siga a seção [Como validei os números](#-como-validei-os-números).

**4. Montar o dashboard**

1. No Looker Studio, crie um relatório e conecte a planilha, aba `kpis_mes`.
2. Confira os tipos dos campos (`mes_referencia` como **Data**, os demais como **Número**).
3. Crie os campos calculados descritos em [O dashboard](#-o-dashboard).
4. Monte as páginas **Visão executiva** e **Operação**.
5. Compartilhe por link, com permissão de leitura, e teste em uma janela anônima.

---

## 🔍 A consulta SQL explicada

Arquivo: [`sql/01_kpis_mensais.sql`](sql/01_kpis_mensais.sql)

```sql
-- ============================================================
-- KPIs operacionais mensais
-- Fonte: bigquery-public-data.thelook_ecommerce.orders (dados fictícios)
-- Período: 2024-01-01 a 2025-12-31
-- Granularidade: 1 linha por mês
-- ============================================================

SELECT
  DATE_TRUNC(DATE(created_at), MONTH)                                   AS mes_referencia,
  COUNT(*)                                                              AS pedidos,
  SUM(num_of_item)                                                      AS itens_vendidos,
  COUNTIF(LOWER(status) = 'cancelled')                                  AS cancelados,
  COUNTIF(LOWER(status) = 'returned')                                   AS devolvidos,
  ROUND(SAFE_DIVIDE(COUNTIF(LOWER(status) = 'cancelled'), COUNT(*)), 4) AS pct_cancelamento,
  ROUND(AVG(TIMESTAMP_DIFF(shipped_at, created_at, HOUR)), 1)           AS horas_medias_ate_envio
FROM `bigquery-public-data.thelook_ecommerce.orders`
WHERE DATE(created_at) BETWEEN '2024-01-01' AND '2025-12-31'
GROUP BY mes_referencia
ORDER BY mes_referencia;
```

| Trecho | O que faz |
|---|---|
| `WHERE ... BETWEEN` | Filtra só os pedidos de 2024 e 2025. O período fixo evita que um mês incompleto distorça a tendência |
| `DATE_TRUNC(..., MONTH)` | Leva qualquer data ao primeiro dia do mês, criando a chave de agrupamento |
| `GROUP BY mes_referencia` | Reúne todos os pedidos do mesmo mês em uma única linha |
| `COUNTIF(...)` | Conta apenas as linhas que atendem à condição, como os cancelados |
| `LOWER(status)` | Padroniza o texto em minúsculas antes de comparar, evitando erro por diferença de capitalização |
| `SAFE_DIVIDE` | Divide sem gerar erro caso o denominador seja zero |
| `TIMESTAMP_DIFF(..., HOUR)` | Calcula as horas entre a criação e o envio. Pedidos ainda não enviados ficam de fora da média |
| `AS` | Dá nomes claros às colunas do resultado |

---

## ✅ Como validei os números

Antes de colocar os dados no painel, conferi o resultado do SQL por outro caminho, no Google Sheets (aba `validacao`):

| Conferência | Como foi feita | Resultado |
|---|---|---|
| Total de pedidos | Comparei a soma da coluna `pedidos` na planilha com um `COUNT(*)` direto na tabela original, no mesmo período | [OK / descreva] |
| % de cancelamento | Recalculei `cancelados ÷ pedidos` na planilha (`=SEERRO(D2/B2; 0)`) e comparei com a coluna calculada pelo SQL, usando `ARRED` com 4 casas | [OK / descreva] |
| Totais por ano | Calculei os totais de 2024 e 2025 de duas formas, com `SOMASES` e com `QUERY`, e comparei | [OK / descreva] |
| Meses fora do padrão | Formatação condicional destacando os meses com cancelamento acima da média | Aplicada |

> **Por que validar?** Um indicador errado em um dashboard destrói a confiança em todo o painel. Conferir o número por um caminho independente é o que garante a confiabilidade.

📸 Evidência: [`docs/img/validacao_sheets.png`](docs/img/validacao_sheets.png)

**Problemas encontrados e como resolvi:** [Escreva aqui qualquer divergência ou erro que você teve, como um campo lido como texto, e como corrigiu. Se nada divergiu, escreva isso.]

---

## 📈 O dashboard

🔗 **Acesse:** [https://datastudio.google.com/reporting/05242f2d-5714-4a71-946f-9d7ece537d4f]

### Página 1: Visão executiva

Responde à pergunta **"como estamos?"**.

- **Controle de período** válido para todo o relatório.
- **Cartões de KPI** com comparação com o período anterior: Pedidos, Itens vendidos, % de cancelamento, Horas médias até o envio e Status vs. meta.
- **Gráfico de linhas:** pedidos por mês.
- **Gráfico de linhas:** % de cancelamento por mês.

![Página 1](docs/img/pagina1_visao_executiva.png)

### Página 2: Operação

Responde à pergunta **"onde está o problema?"**.

- **Colunas agrupadas:** cancelados vs. devolvidos por mês.
- **Gráfico de linhas:** horas médias até o envio por mês.
- **Tabela de detalhe** com destaque, via formatação condicional, nos meses com cancelamento acima da meta.

![Página 2](docs/img/pagina2_operacao.png)

### Campos calculados (Looker Studio)

```
% de cancelamento no período
SUM(cancelados) / SUM(pedidos)
```
```
Status vs. meta
CASE
  WHEN SUM(cancelados) / SUM(pedidos) <= 0.15 THEN "Dentro da meta"
  ELSE "Acima da meta"
END
```
```
Devolvidos (força a leitura numérica da coluna)
SUM(CAST(devolvidos AS NUMBER))
```

---

## 🧠 Decisões de projeto

**1. Taxa de cancelamento recalculada a partir dos totais.**
A coluna `pct_cancelamento` do SQL é correta *por mês*, mas, ao filtrar vários meses, o Looker Studio tiraria a **média dos percentuais mensais**. Isso não é a taxa real do período, porque meses com mais pedidos pesam mais. O campo calculado `SUM(cancelados) / SUM(pedidos)` resolve o problema.

**2. Horas até o envio com agregação de média, e não de soma.**
Somar as médias mensais gera um número sem sentido (por exemplo, 24 meses × ~35 h). A agregação correta no cartão é a **média**.

**3. Datas em ordem cronológica nos gráficos de linha.**
Ordenar pelo valor da métrica, e não pela data, cria uma "tendência" que não existe. Os gráficos usam o mês em ordem crescente.

**4. O status da meta mede o período inteiro; a tabela mede mês a mês.**
Os dois podem divergir (a média geral pode estar dentro da meta enquanto alguns meses ficam acima). Isso não é contradição, são níveis de análise diferentes, e o rótulo do cartão deixa claro que se trata do período selecionado.

**5. Paleta sóbria e cores de alerta só quando há alerta.**
Azul e cinza para o conteúdo, vermelho apenas para o que passa da meta.

---

## 📌 Resultados observados

Valores do período completo (01/2024 a 12/2025), conforme o painel:

| Indicador | Valor |
|---|---|
| Pedidos | 44.375 |
| Itens vendidos | 64.533 |
| % de cancelamento | 14,96% |
| Horas médias até o envio | 35.61 |

**Leituras possíveis (preencha com o que você observou nos gráficos):**

- [Ex.: o volume de pedidos mensal ao longo do período.]
- [Ex.: se o cancelamento oscila perto da meta ou tem meses fora do padrão.]
- [Ex.: se o prazo de envio varia pouco ao longo do tempo.]

---

## ⚠️ Limitações

- **O painel não atualiza sozinho.** A fonte é uma planilha com o resultado exportado do BigQuery, ou seja, uma "foto" do momento da exportação.
- **Os dados são fictícios.** As conclusões servem para treinar o raciocínio, não para decisões reais.
- **Escopo reduzido.** O projeto usa apenas a tabela `orders`. Não há análise por país, categoria ou valor de venda, que exigiriam cruzar `users`, `order_items` e `products`.
- **A meta de 15% é ilustrativa**, definida com base no histórico e sem relação com um objetivo de negócio.
- **Sem controle de versão dos dados.** Como o dataset público pode mudar, uma nova execução pode gerar números diferentes.

---

## 🔭 Próximos passos

- [ ] **Automatizar a atualização:** criar uma consulta agendada no BigQuery que grava o resultado em uma tabela, e conectar o Looker Studio diretamente a ela, eliminando a etapa manual de exportação.
- [ ] **Cruzar tabelas com `JOIN`:** acrescentar `users` (país) e `order_items` (receita) para analisar por região e por valor.
- [ ] **Criar uma base analítica padronizada:** tabela com colunas nomeadas e documentadas, seguindo boas práticas de organização.
- [ ] **Adicionar OKRs:** definir objetivos trimestrais e resultados-chave, e acompanhar o progresso no painel.
- [ ] **Replicar no Power BI:** recriar o painel e aprender a modelagem e o DAX.
- [ ] **Indicadores de qualidade dos dados:** acompanhar pedidos sem data de envio e registros inconsistentes.

---

## 💡 O que aprendi

- Como transformar uma tabela de milhares de linhas em **indicadores mensais** com `GROUP BY` e funções condicionais.
- Por que **conferir os números por um segundo caminho** é parte do trabalho, e não um extra.
- A diferença entre **calcular um percentual por mês** e **calcular o percentual do período**, e como isso muda a leitura.
- Como o **tipo dos campos** (data, número, texto) afeta o comportamento de um dashboard.
- Como **organizar um painel** para que seja entendido em poucos segundos: hierarquia, poucas cores, títulos claros.
- A importância de **documentar definições**, para que o mesmo número tenha o mesmo significado para todos.

---

## 👤 Sobre o projeto e o autor

Projeto desenvolvido por **Gabriel Sá** para estudar e praticar o fluxo de trabalho de análise de indicadores operacionais.

> 🤖 **Transparência:** este projeto foi construído com o apoio de uma IA (Claude, da Anthropic), usada como ferramenta de aprendizado para entender cada etapa do processo. As decisões sobre os KPIs, a meta, a validação e o design foram minhas, e consigo explicar cada parte do fluxo.

- 💼 LinkedIn: www.linkedin.com/in/gabrielsa28
- 🐙 GitHub: https://github.com/Gabri3lsant0s

---

📄 *Dados: dataset público `thelook_ecommerce` do Google BigQuery. Uso educacional.*