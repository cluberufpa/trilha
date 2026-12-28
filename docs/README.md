# Documentação da Trilha

**Última revisão:** 28/12/2026, Trilha 0.3.58.

Quando um documento contradiz o código, valem o código e os testes.

## Comece por aqui

1. [Plano da V1](PLANO_V1.md): a fila de trabalho, sessão por sessão, e o que está anotado para o balanço.
2. [Arquitetura](../ARQUITETURA.md): onde fica cada coisa e o que toda tela segue.
3. [Importar e preparar](IMPORTAR_E_PREPARAR.md): da planilha suja à base.
4. [Projeto R com várias análises](PROJETO_VARIAS_ANALISES.md): o que sai no zip e por quê.
5. [Planejar e Laboratório](PLANEJAR_E_LABORATORIO.md): delineamentos, planilha de coleta e conceitos.
6. [Rotina de teste](ROTINA_DE_TESTE.md) e [instalação do ambiente](INSTALACAO_AMBIENTE.md).

## Decisões por análise

[Subamostras](ANOVA_MISTA_SUBAMOSTRAS.md) ·
[Parcelas subdivididas](PARCELAS_SUBDIVIDIDAS.md) ·
[Doses](POLINOMIOS_ORTOGONAIS.md) ·
[Variâncias](VARIANCIAS.md) ·
[Regressão múltipla](REGRESSAO_MULTIPLA.md) ·
[Superfície de resposta](SUPERFICIE_DE_RESPOSTA.md) ·
[Tendência no tempo](TENDENCIA_NO_TEMPO.md) ·
[Contagens](CONTAGENS.md) ·
[PCA](PCA.md) ·
[PCoA e NMDS](ESCALONAMENTOS.md) ·
[Agrupamentos](AGRUPAMENTOS.md) ·
[PERMANOVA](PERMANOVA.md)

As outras análises estão descritas na ajuda da [ClaRa](https://github.com/cluberufpa/ClaRa).

## Guias

- [Prepare seu Excel para a Trilha](../GUIA_PLANILHA_TIDY.md)
- [Base Compartilhada e Bases Derivadas](TUTORIAL_BASE_COMPARTILHADA_E_DERIVADAS.md)
- [Que conjunto de exemplo serve a cada tela](MATRIZ_TELAS_DADOS.md)
- [Padrão dos gráficos de médias](PADRAO_GRAFICOS_MEDIAS.md)
- [Decisões pedagógicas](DECISOES_PEDAGOGICAS_E_REFINAMENTO.md)
- [Laboratório de Conceitos](../MODULO_LABORATORIO_CONCEITOS.md)

## Roteiros de teste do professor

Em [testes/](testes/), os arquivos `TESTE_*.md`: um por sessão, para o fim da fila.

## Histórico

Contam como se chegou até aqui e não orientam trabalho novo. Usam o nome antigo, CatalyseR:

- na raiz: `CONTRATO_MOLDE_PROJETO_R.md`, `MODULO_COMUNICACAO_RESULTADOS.md`, `PIPELINE_DADOS_E_RELATORIOS.md`,
  `PLANO_GERACAO_PROJETO_R_V1.md`, `APRENDIZADOS_PREPARO_E_EXPORTACAO_2026-09-11.md`;
- aqui: os `REVISAO_*.md`, os `PLANO_*.md` que não são o da V1, `ROTEIRO_FOCUS_V1.md` e a pasta
  [historico/](historico/README.md);
- em `testes/`, os registros de outubro de 2026 e a pasta `fases-3/`;
- em `skills/`, as duas pastas `refinar-*-catalyser`, com o nome que os agentes já conhecem.

Não apague nem mova documentos da raiz sem conferir quem os cita.
