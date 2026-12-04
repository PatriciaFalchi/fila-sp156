-- 01_staging.sql
-- Tabela de staging: cópia fiel da base tratada no Colab (sp156_base.csv).
-- A carga foi feita pelo assistente Import/Export do pgAdmin
-- (CSV, delimitador ",", cabeçalho, codificação UTF8).

CREATE TABLE stg_solicitacao (
    id_solicitacao         integer,
    meio                   text,
    tema                   text,
    assunto                text,
    servico                text,
    status                 text,
    orgao                  text,
    logradouro             text,
    numero                 text,
    cep                    text,
    latitude               double precision,
    longitude              double precision,
    prefeitura_operacional text,
    distrito               text,
    abertura               date,
    finalizacao            date,
    tem_tempo              boolean,
    dias_ate_finalizar     integer,
    trimestre_abertura     text
);