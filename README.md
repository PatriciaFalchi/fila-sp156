# Fila de SP

**Quanto a Prefeitura de São Paulo demora para finalizar pedidos de rua, lixo e meio ambiente?**

Análise de pedidos do SP156 (jul/2025 a jun/2026) com Python, PostgreSQL e Power BI.

![Dashboard](docs/dashboard.png)

## Pergunta

Em quais serviços de zeladoria a Prefeitura demora mais para finalizar um pedido, em quais distritos isso piora e que parcela dos pedidos continua aberta?

## Principais resultados

- **Meio Ambiente é o tema mais lento:** mediana de 25 dias e P90 de 107 dias, contra 8 e 79 dias em Rua e bairro e 1 e 4 dias em Lixo e limpeza.
- **A fila mais travada:** entre os pedidos do 2º semestre de 2025, 80,5% dos de "Denunciar invasão de áreas municipais" e 75,3% dos de "Árvore - Denunciar poda ou remoção não autorizada" ainda constam abertos.
- **O tempo varia por distrito:** em Tapa-buraco, a mediana é de 13 dias em Jaguaré e 11 em São Domingos, contra 8 dias em Saúde.

## Como foi feito

1. **Python (Google Colab):** download dos 4 arquivos trimestrais, limpeza e cálculo dos dias até a finalização. Notebook em `notebooks/`.
2. **PostgreSQL:** carga em tabela de staging, modelo estrela (1 fato e 5 dimensões), views e consultas com funções de janela (`RANK`, `LAG`, `SUM() OVER`) e percentis (`percentile_cont`). Scripts em `sql/`.
3. **Power BI:** dashboard de uma página com 3 views agregadas. Arquivo em `powerbi/`.

## Estrutura do repositório

```
notebooks/   limpeza dos dados (Python)
sql/         01_staging, 02_modelo_estrela, 03_views, 04_consultas_analiticas
powerbi/     fila-sp156.pbix
docs/        imagem e PDF do dashboard
```

## Decisões e limitações

- **Mediana e P90, não média:** poucos pedidos muito demorados distorcem a média.
- **"Finalizado" não é "resolvido":** o tempo vai da abertura à finalização do chamado. Isso não prova que o problema foi corrigido.
- **"Aberto" é o status que consta na base**, na data da extração (cerca de agosto/2026).
- **A fila usa só o 2º semestre de 2025**, porque pedidos recentes estão abertos por natureza. Pelo mesmo motivo, a mediana dos trimestres mais recentes parece menor do que será (os pedidos demorados ainda não entraram na conta).
- **Recorte:** temas Rua e bairro, Lixo e limpeza e Meio Ambiente, só pedidos com distrito informado (655.346 de 2.023.061 pedidos). Cerca de 39% dos pedidos não têm localização.
- **Distritos com código numérico** (0,27%) foram descartados.
- **Mínimos:** 30 pedidos finalizados por distrito e serviço, e 200 pedidos por serviço na fila.
- **4 pedidos sem classificação** de serviço ficam como "NÃO INFORMADO".
- **Privacidade:** logradouro, número, CEP e coordenadas não entram no modelo nem nas views.

## Fonte dos dados

[Portal de Dados Abertos da Prefeitura de São Paulo, dataset SP156](https://dados.prefeitura.sp.gov.br/dataset/dados-do-sp156). Os arquivos brutos não estão neste repositório.

## Como reproduzir

1. Rode o notebook em `notebooks/` (gera a base tratada).
2. No PostgreSQL, crie o banco, carregue a base em `stg_solicitacao` e execute os scripts de `sql/` na ordem numérica.
3. Abra `powerbi/fila-sp156.pbix` e atualize a conexão com o seu banco.