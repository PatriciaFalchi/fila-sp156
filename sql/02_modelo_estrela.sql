-- 02_modelo_estrela.sql
-- Modelo estrela a partir de stg_solicitacao.
-- Privacidade: logradouro, número, CEP, latitude e longitude NÃO entram
-- no modelo (repositório público, sem endereços).

-- ---------- Dimensões ----------
CREATE TABLE dim_servico AS
SELECT ROW_NUMBER() OVER (ORDER BY tema, assunto, servico) AS id_servico,
       tema, assunto, servico
FROM (
    SELECT DISTINCT
           COALESCE(tema,    'NÃO INFORMADO') AS tema,
           COALESCE(assunto, 'NÃO INFORMADO') AS assunto,
           COALESCE(servico, 'NÃO INFORMADO') AS servico
    FROM stg_solicitacao
) s;

CREATE TABLE dim_orgao AS
SELECT ROW_NUMBER() OVER (ORDER BY orgao) AS id_orgao, orgao
FROM (SELECT DISTINCT orgao FROM stg_solicitacao) s;

CREATE TABLE dim_meio AS
SELECT ROW_NUMBER() OVER (ORDER BY meio) AS id_meio, meio
FROM (SELECT DISTINCT meio FROM stg_solicitacao) s;

CREATE TABLE dim_status AS
SELECT ROW_NUMBER() OVER (ORDER BY status) AS id_status, status
FROM (SELECT DISTINCT status FROM stg_solicitacao) s;

CREATE TABLE dim_local AS
SELECT ROW_NUMBER() OVER (ORDER BY prefeitura_operacional, distrito) AS id_local,
       prefeitura_operacional, distrito
FROM (
    SELECT DISTINCT
           COALESCE(prefeitura_operacional, 'NÃO INFORMADO') AS prefeitura_operacional,
           COALESCE(distrito,               'NÃO INFORMADO') AS distrito
    FROM stg_solicitacao
) s;

ALTER TABLE dim_servico ADD PRIMARY KEY (id_servico);
ALTER TABLE dim_orgao   ADD PRIMARY KEY (id_orgao);
ALTER TABLE dim_meio    ADD PRIMARY KEY (id_meio);
ALTER TABLE dim_status  ADD PRIMARY KEY (id_status);
ALTER TABLE dim_local   ADD PRIMARY KEY (id_local);

-- ---------- Fato ----------
CREATE TABLE fato_solicitacao AS
SELECT s.id_solicitacao,
       ds.id_servico,
       dor.id_orgao,
       dm.id_meio,
       dst.id_status,
       dl.id_local,
       s.abertura,
       s.finalizacao,
       s.tem_tempo,
       s.dias_ate_finalizar
FROM stg_solicitacao s
JOIN dim_servico ds
  ON ds.tema    = COALESCE(s.tema,    'NÃO INFORMADO')
 AND ds.assunto = COALESCE(s.assunto, 'NÃO INFORMADO')
 AND ds.servico = COALESCE(s.servico, 'NÃO INFORMADO')
JOIN dim_orgao dor ON dor.orgao  = s.orgao
JOIN dim_meio dm   ON dm.meio    = s.meio
JOIN dim_status dst ON dst.status = s.status
JOIN dim_local dl
  ON dl.prefeitura_operacional = COALESCE(s.prefeitura_operacional, 'NÃO INFORMADO')
 AND dl.distrito               = COALESCE(s.distrito,               'NÃO INFORMADO');

ALTER TABLE fato_solicitacao ADD PRIMARY KEY (id_solicitacao);

-- ---------- Chaves