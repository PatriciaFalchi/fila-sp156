-- 03_views.sql
-- Views: recorte de zeladoria e as três tabelas que alimentam o Power BI.
-- Mediana e P90 (não média): poucos pedidos muito demorados distorcem a média.

-- Base analítica: temas de zeladoria, só pedidos com distrito informado.
CREATE VIEW vw_zeladoria AS
SELECT f.id_solicitacao,
       f.abertura,
       DATE_TRUNC('quarter', f.abertura)::date AS trimestre,
       f.finalizacao,
       f.tem_tempo,
       f.dias_ate_finalizar,
       s.tema,
       s.assunto,
       s.servico,
       l.distrito,
       st.status,
       m.meio
FROM fato_solicitacao f
JOIN dim_servico s ON s.id_servico = f.id_servico
JOIN dim_local   l ON l.id_local   = f.id_local
JOIN dim_status st ON st.id_status = f.id_status
JOIN dim_meio    m ON m.id_meio    = f.id_meio
WHERE s.tema IN ('Rua e bairro', 'Lixo e limpeza', 'Meio Ambiente')
  AND l.distrito <> 'NÃO INFORMADO';

-- Tempo por distrito e serviço (mínimo de 30 pedidos finalizados).
CREATE VIEW vw_pbi_distrito_servico AS
SELECT tema,
       servico,
       distrito,
       COUNT(*) AS pedidos_finalizados,
       ROUND((percentile_cont(0.5) WITHIN GROUP (ORDER BY dias_ate_finalizar))::numeric, 1) AS mediana_dias,
       ROUND((percentile_cont(0.9) WITHIN GROUP (ORDER BY dias_ate_finalizar))::numeric, 1) AS p90_dias
FROM vw_zeladoria
WHERE tem_tempo
GROUP BY tema, servico, distrito
HAVING COUNT(*) >= 30;

-- Fila: pedidos do 2º semestre de 2025 que ainda constam abertos.
-- Só 2S2025, porque pedidos recentes estão abertos por natureza.
CREATE VIEW vw_pbi_fila_servico AS
SELECT tema,
       servico,
       COUNT(*) AS pedidos_2s2025,
       COUNT(*) FILTER (WHERE status = 'Aberto') AS abertos,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'Aberto') / COUNT(*), 1) AS pct_aberto
FROM vw_zeladoria
WHERE trimestre < DATE '2026-01-01'
GROUP BY tema, servico
HAVING COUNT(*) >= 200;

-- Visão por tema.
CREATE VIEW vw_pbi_tema AS
SELECT tema,
       COUNT(*) AS pedidos,
       COUNT(*) FILTER (WHERE tem_tempo) AS finalizados,
       COUNT(*) FILTER (WHERE status = 'Aberto') AS abertos,
       ROUND((percentile_cont(0.5) WITHIN GROUP (ORDER BY dias_ate_finalizar))::numeric, 1) AS mediana_dias,
       ROUND((percentile_cont(0.9) WITHIN GROUP (ORDER BY dias_ate_finalizar))::numeric, 1) AS p90_dias
FROM vw_zeladoria
GROUP BY tema;