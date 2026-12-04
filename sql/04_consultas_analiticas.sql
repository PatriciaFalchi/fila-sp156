-- 04_consultas_analiticas.sql
-- Consultas que respondem à pergunta central: onde e em quais serviços
-- a Prefeitura demora mais para finalizar pedidos de zeladoria.
-- Tempo = da abertura à finalização do chamado (não prova que o problema foi resolvido).

-- 1) Visão geral por tema: volume, abertos, mediana e P90 de dias.
SELECT *
FROM vw_pbi_tema
ORDER BY pedidos DESC;

-- 2) Fila: serviços com maior % de pedidos do 2S2025 ainda abertos.
--    RANK() numera os serviços do pior para o melhor.
SELECT tema,
       servico,
       pedidos_2s2025,
       abertos,
       pct_aberto,
       RANK() OVER (ORDER BY pct_aberto DESC) AS posicao
FROM vw_pbi_fila_servico
ORDER BY posicao
LIMIT 10;

-- 3) Distritos mais lentos para um serviço (exemplo: Tapa-buraco).
SELECT distrito,
       pedidos_finalizados,
       mediana_dias,
       p90_dias,
       RANK() OVER (ORDER BY mediana_dias DESC) AS posicao
FROM vw_pbi_distrito_servico
WHERE servico = 'Tapa-buraco'
ORDER BY posicao
LIMIT 10;

-- 4) Evolução trimestral da mediana por tema, com variação sobre o trimestre anterior (LAG).
--    Atenção: nos trimestres mais recentes só aparecem pedidos finalizados rápido,
--    então a mediana tende a parecer menor do que será (censura).
WITH trimestral AS (
    SELECT trimestre,
           tema,
           COUNT(*) AS finalizados,
           ROUND((percentile_cont(0.5) WITHIN GROUP (ORDER BY dias_ate_finalizar))::numeric, 1) AS mediana_dias
    FROM vw_zeladoria
    WHERE tem_tempo
    GROUP BY trimestre, tema
)
SELECT trimestre,
       tema,
       finalizados,
       mediana_dias,
       mediana_dias - LAG(mediana_dias) OVER (PARTITION BY tema ORDER BY trimestre) AS variacao_vs_anterior
FROM trimestral
ORDER BY tema, trimestre;

-- 5) Os 5 serviços mais pedidos de cada tema e sua fatia no tema (SUM OVER).
WITH por_servico AS (
    SELECT tema,
           servico,
           COUNT(*) AS pedidos,
           ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY tema), 1) AS pct_do_tema,
           ROW_NUMBER() OVER (PARTITION BY tema ORDER BY COUNT(*) DESC) AS posicao
    FROM vw_zeladoria
    GROUP BY tema, servico
)
SELECT tema, servico, pedidos, pct_do_tema
FROM por_servico
WHERE posicao <= 5
ORDER BY tema, posicao;