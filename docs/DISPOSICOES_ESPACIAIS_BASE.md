# Disposição espacial — Prompt 1 (base compartilhada)

> Ligação concluída no Prompt 2: consulte [a documentação atual](DISPOSICOES_ESPACIAIS_LIGACAO.md).
> A descrição abaixo registra o escopo e a conferência da etapa inicial.

A camada física está em `inst/app/modules/disposicao_unidades.R`; a interface
reutilizável está em `mod_disposicao_unidades.R`. Nenhuma função dessa camada
chama os geradores ou usa o RNG global. O sorteio atual dos cinco delineamentos
continua em `templates/funcoes_experimental_design.R`.

## Escopo desta etapa

O anexo separa a base (Prompt 1) da ligação dos cinco planejamentos (Prompt 2).
Esta etapa entrega o motor, os controles, a ficha/Excel compartilhados e uma
prévia isolada. Não injeta regras provisórias nos cinco delineamentos e não
substitui o croqui padrão da aplicação. A posição dos controles entre fatores
e repetições será composta no Prompt 2 com os componentes descritos abaixo.

## Executar e conferir

Na raiz do repositório:

~~~powershell
C:/R/R-4.6.1/bin/Rscript.exe --vanilla tools/previa_disposicoes.R
~~~

A prévia abre em http://127.0.0.1:4683. Recebe o DBC real (semente 42,
tratamentos A/B/C e quatro blocos) e três tabelas explícitas de demonstração:
sem grupos, 10 grupos × 8 UEs e parcelas principais com subparcelas.
"Demonstrar estados" fornece alerta e bloqueio genéricos; esses estados não
são recomendações para nenhum delineamento.

~~~powershell
C:/R/R-4.6.1/bin/Rscript.exe --vanilla inst/app/tests/test_disposicao_unidades.R
node inst/app/tests/test_disposicao_unidades.cjs
~~~

O teste de navegador requer a prévia em execução. As evidências ficam em
`outputs/disposicoes-base/` (capturas, croquis e planilhas locais).

## Contrato do motor

`dispor_unidades(unidades, disposicao, metadados, parametros)` devolve:

- `dados`: colunas originais na ordem de entrada, mais `ue`, `x`, `y` e `posicao`.
- `auxiliares`: tabelas de contornos, rótulos e segmentos das estruturas.
- `caminho`: centros ordenados pela coleta, somente na serpentina.
- `metadados`, `parametros`, `disposicao` e `aviso`: reprodução e apresentação.

A entrada tem uma linha por UE, com `ordem_no_grupo` numérica e única dentro do
grupo, `tratamento` e `cor`. `grupo` é obrigatório se `tem_grupos = TRUE`.
`parcela` e `coluna` são opcionais; outras colunas são conservadas. A ordem de
grupo é a de sua primeira ocorrência. Dentro dele, usa-se `ordem_no_grupo`.
Parcelas devem ocupar posições consecutivas no grupo; a base não reorganiza
subparcelas para reparar contratos inadequados.

Metadados: `nome`, `tem_grupos`, `rotulo_grupo`, `texto`, `cores` (vetor nomeado
pelas chaves de `cor`), `semente` e `estados`. Exemplo dos estados:

~~~r
list(linear = list(estado = "alerta", mensagem = "Texto do delineamento"),
     radial = list(estado = "indisponivel", mensagem = "Motivo"))
~~~

Estados omitidos são disponíveis. Grade deve ser disponível. Alertas e bloqueios
exigem mensagem. As regras específicas dos cinco delineamentos serão fornecidas
no Prompt 2; a base não tenta adivinhá-las.

Parâmetros: `linhas`, `colunas`, `canto` (superior/inferior), `prateleira_1`
(topo/base), `n_estruturas`, `gradiente`, `sentido` (direita/esquerda),
`nomes_grupos` (texto separado por vírgula), `fonte` e `semente`.
Grupos estatísticos fixam as quantidades. Sem grupos, o restante da divisão
fica nos primeiros conjuntos; estruturas vazias são evitadas limitando a
quantidade ao número de UEs. Grades insuficientes produzem erro explícito.

A serpentina conserva coordenadas e tratamentos da grade, alterando apenas
`ue` e o percurso. A fila quebra antes de exceder 24 UEs sem dividir grupos
ou parcelas; um grupo com mais de 24 UEs permanece inteiro.

`plotar_disposicao(resultado, cores, largura)` devolve um ggplot com símbolos
em coordenadas do desenho e proporção fixa. A largura dimensiona as fontes.
`ficha_disposicao(resultado, respostas)` devolve `coleta` e `metadados`:
a coleta segue `ue`, respostas ficam vazias e o cabeçalho registra
delineamento/disposição/semente. O Excel usa essas duas abas sem inserir linhas
extras na tabela tidy.

## Componentes Shiny para o Prompt 2

- `mod_disposicao_unidades_ui(id)`: cartões e parâmetros, para inserir abaixo
  dos fatores e acima das repetições/blocos.
- `mod_disposicao_unidades_croqui_ui(id)`: desenho no painel direito.
- `mod_disposicao_unidades_ficha_ui(id)`: ficha, cabeçalho e Excel.
- `mod_disposicao_unidades_server(id, unidades, metadados, respostas,
  parametros_iniciais)`: recebe funções reativas e devolve `disposicao`,
  `geometria` e `ficha` reativas.

Cartões indisponíveis usam `aria-disabled` e permitem uma tentativa de clique
para explicar o motivo, preservando a seleção. Metadados novos retornam à Grade
quando necessário. Quantidades físicas são preservadas nas trocas. A ficha
mantém dez registros por página. A prévia usa 40/60 e empilha abaixo de 900 px.

## Resultado da conferência nesta máquina

Os testes de navegador passaram, incluindo download real, conservação de
quantidades, estados e largura de 780 px. As asserções R passaram para as seis
geometrias e 378 combinações de tamanhos, preservação do RNG, ficha/Excel,
serpentina, parcelas e estados Shiny.

O R 4.6.1 instalado retorna 0xC0000005 no encerramento após carregar pacotes,
mesmo ao executar somente `library(shiny); cat("ok")`. Um script básico sem
pacotes encerra normalmente. O teste R chega à mensagem final de sucesso,
mas seu código de saída não está limpo neste ambiente. A reprodução mínima e
os resultados estão em `outputs/disposicoes-base/verificacao-runtime.json`.

A conferência isolada do motor e da herança da semente encerrou com código 0,
sem carregar os pacotes de interface. A prévia final conferida nesta sessão
está em http://127.0.0.1:4684 (o script aceita a porta como primeiro argumento).

## Arquivos desta etapa

- `inst/app/modules/disposicao_unidades.R`: catálogo, posições, fundos, croqui e ficha.
- `inst/app/modules/mod_disposicao_unidades.R`: controles e servidor Shiny.
- `inst/app/www/disposicao-unidades.css`: apresentação local dos cartões.
- `tools/previa_disposicoes.R`: prévia isolada para revisão.
- `inst/app/tests/test_disposicao_unidades.R`: contrato, geometria e estados reativos.
- `inst/app/tests/test_disposicao_unidades.cjs`: interface e download no navegador.
- `docs/DISPOSICOES_ESPACIAIS_BASE.md`: contrato e resultados.
- `ARQUITETURA.md`: localização da nova camada e escopo do Prompt 2.
