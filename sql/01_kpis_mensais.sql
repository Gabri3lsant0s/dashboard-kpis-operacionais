-- ============================================================
-- KPIs operacionais mensais
-- Fonte: bigquery-public-data.thelook_ecommerce.orders (dados fictícios)
-- Período: 2024-01-01 a 2025-12-31
-- Granularidade: 1 linha por mês
-- ============================================================
-- Definições:
--   pedidos                 = quantidade de pedidos criados no mês
--   itens_vendidos          = soma de num_of_item dos pedidos do mês
--   cancelados / devolvidos = pedidos com status 'cancelled' / 'returned'
--   pct_cancelamento        = cancelados / pedidos (valor de 0 a 1)
--   horas_medias_ate_envio  = média de horas entre created_at e shipped_at,
--                             considerando só pedidos que já foram enviados
-- ============================================================

SELECT
  DATE_TRUNC(DATE(created_at), MONTH)                                AS mes_referencia,
  COUNT(*)                                                           AS pedidos,
  SUM(num_of_item)                                                   AS itens_vendidos,
  COUNTIF(LOWER(status) = 'cancelled')                               AS cancelados,
  COUNTIF(LOWER(status) = 'returned')                                AS devolvidos,
  ROUND(SAFE_DIVIDE(COUNTIF(LOWER(status) = 'cancelled'), COUNT(*)), 4) AS pct_cancelamento,
  ROUND(AVG(TIMESTAMP_DIFF(shipped_at, created_at, HOUR)), 1)        AS horas_medias_ate_envio
FROM `bigquery-public-data.thelook_ecommerce.orders`
WHERE DATE(created_at) BETWEEN '2024-01-01' AND '2025-12-31'
GROUP BY mes_referencia
ORDER BY mes_referencia;