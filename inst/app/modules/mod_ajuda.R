# Ajuda e Sobre: os textos e o navegador que os mostra.
# ---------------------------------------------------------------------------
# Cada tópico é uma entrada de ajuda_topicos() ou de sobre_topicos(): título,
# palavras para a busca e o texto, em HTML. Tópico novo é uma entrada a mais.
#
# Uma tela do menu se cita entre colchetes duplos, com o caminho escrito como no
# menu: [[Preparar dados > Importar dados]]. O teste test_nomes_e_menus.R confere
# cada caminho contra o app.R: se uma tela mudar de nome e a Ajuda não, ele falha.

ajuda_caminho_padrao <- "\\[\\[([^]]+)\\]\\]"

# Os caminhos citados num texto, sem os colchetes.
ajuda_caminhos <- function(html) {
  achados <- unlist(regmatches(html, gregexpr(ajuda_caminho_padrao, html)))
  gsub("^\\[\\[|\\]\\]$", "", achados)
}

ajuda_html <- function(texto) {
  passos <- gsub(ajuda_caminho_padrao, "<b class='ajuda-caminho'>\\1</b>", texto)
  HTML(gsub("(<b class='ajuda-caminho'>[^<]*?) > ", "\\1 › ", passos, perl = TRUE))
}

ajuda_topico <- function(titulo, palavras, texto) list(titulo = titulo, palavras = palavras, texto = texto)

ajuda_topicos <- function() list(
  caminho = ajuda_topico("1. O caminho na Trilha", "fluxo trabalho começar passos ordem início primeiro uso", r"---(
    <p>O menu segue a ordem de uma pesquisa. Você não precisa passar por todas as telas: entre onde o seu trabalho está.</p>
    <ol>
      <li><b>Planejar a coleta.</b> Em [[Planejando sua pesquisa]], escolha o delineamento, o número de repetições e baixe a planilha de coleta. Quem já tem os dados começa no passo 2.</li>
      <li><b>Importar e conferir.</b> Em [[Preparar dados > Importar dados]], carregue a planilha e leia os avisos da conferência.</li>
      <li><b>Preparar a base.</b> Em [[Preparar dados > Preparar base compartilhada]], arrume o que vale para todas as análises.</li>
      <li><b>Explorar.</b> Em [[Explorar e visualizar]], conheça as variáveis e as relações antes de escolher um teste.</li>
      <li><b>Analisar.</b> Na tela da análise, escolha a base e as variáveis e clique em <b>Executar análise</b>. Se o resultado interessa, clique em <b>Adicionar ao Projeto R</b>.</li>
      <li><b>Comunicar.</b> Em [[Comunicação de resultados > Montar o Projeto R]], reúna as análises e baixe o Projeto R. O Word nasce no RStudio.</li>
    </ol>
    <div class='alert alert-info'><b>Um único projeto reúne várias bases e várias análises.</b> Você pode comparar médias numa base, ajustar uma regressão em outra e levar tudo para o mesmo roteiro e o mesmo relatório.</div>
  )---"),

  planejar = ajuda_topico("2. Planejar a pesquisa", "planejamento amostra experimento delineamento réplica repetição pseudorreplicação tamanho amostral sorteio ficha", r"---(
    <p>Planejar a coleta já é escolher a análise. O menu [[Planejando sua pesquisa]] ajuda antes de ir a campo ou montar os tanques.</p>
    <ul>
      <li>[[Planejando sua pesquisa > Conceitos antes da coleta]]: população, unidade, réplica e pseudorreplicação, com figuras.</li>
      <li><b>Delineamentos observacionais:</b> para quem mede o que já existe, como peixes de vários rios ou uma praia ao longo dos meses.</li>
      <li><b>Delineamentos experimentais:</b> para quem aplica tratamentos. A tela sorteia os tratamentos e entrega a planilha de coleta.</li>
      <li><b>Montagem da amostra:</b> [[Planejando sua pesquisa > Quanto amostrar]], [[Planejando sua pesquisa > Como amostrar]] e [[Planejando sua pesquisa > Onde amostrar]].</li>
    </ul>
    <p>Cada delineamento diz que análise vem depois, com o nome da tela. A planilha de coleta preenchida volta pela importação sem precisar de ajustes.</p>
  )---"),

  importar = ajuda_topico("3. Importar a planilha", "carregar ler csv excel xlsx clara exemplos conjunto dados planilha suja aba cabeçalho vírgula decimal duas tabelas", r"---(
    <p>Em [[Preparar dados > Importar dados]], escolha a origem:</p>
    <ul>
      <li><b>Arquivo do seu computador:</b> Excel (.xlsx, .xls) ou CSV. No Excel, escolha a aba. No CSV, a Trilha sugere o separador e a vírgula decimal, e você pode mudar.</li>
      <li><b>Conjuntos de exemplo:</b> os conjuntos do curso, que vêm com a ClaRa, e alguns de outros pacotes.</li>
    </ul>
    <p>A planilha ideal tem os nomes das colunas na primeira linha, uma observação por linha e uma variável por coluna. Quando algo foge disso, a tela lista o que conferir, diz onde está e o que fazer. Ela não muda nenhum valor sozinha.</p>
    <p>Tipos de coluna, filtros, nomes e categorias se ajustam depois, em [[Preparar dados > Preparar base compartilhada]].</p>
    <h4>Duas tabelas na mesma aba do Excel</h4>
    <p>Dá para trabalhar com as duas num projeto só. Deixe uma coluna vazia entre elas, com os nomes das colunas das duas na mesma linha. A Trilha lê tudo como uma planilha larga. Depois:</p>
    <ol>
      <li>Em [[Preparar dados > Preparar bases derivadas]], crie uma base para cada tabela.</li>
      <li>Em cada base, use <b>Variáveis e categorias</b> e <b>Escolher colunas</b>, e marque só as colunas daquela tabela.</li>
      <li>A tabela mais curta fica com linhas vazias no fim. Na base dela, use <b>Tratar dados faltantes</b>, escolha uma coluna que está sempre preenchida e remova as linhas.</li>
      <li>Finalize cada base e escolha a certa em cada análise.</li>
    </ol>
    <p>Três cuidados:</p>
    <ul>
      <li><b>Não cruze as tabelas.</b> A linha 5 de uma não tem nada a ver com a linha 5 da outra. Não calcule, compare nem correlacione colunas das duas.</li>
      <li><b>Filtre só nas bases derivadas.</b> Um filtro na Base Compartilhada apaga a linha inteira, com os dados das duas tabelas. O mesmo vale para remover duplicatas e dados faltantes.</li>
      <li><b>Use nomes de colunas diferentes.</b> Duas colunas chamadas <i>peso</i> confundem. Prefira <i>peso_tanque</i> e <i>peso_mercado</i>.</li>
    </ul>
    <p>Se puder, ponha cada tabela na sua aba. É mais seguro, mas a Trilha importa uma aba por vez.</p>
    <div class='alert alert-warning'><b>Trocar de planilha recomeça o trabalho.</b> O preparo e as análises guardadas pertencem à planilha atual. A tela avisa antes de apagar.</div>
  )---"),

  preparar = ajuda_topico("4. Preparar os dados", "tratamento filtro tipo recodificar calcular faltantes duplicatas texto classes empilhar alargar separar trilha preparo etapas ordenar ordem categorias níveis legenda escolher colunas", r"---(
    <p>Há muitas formas de tratar os dados, e todas viram etapas de uma receita. Você pode mudar a ordem, retirar uma etapa ou voltar atrás: a base é refeita na hora, e a planilha original não muda.</p>
    <ul>
      <li><b>Mudar o formato da planilha:</b> [[Preparar dados > Empilhar colunas]], [[Preparar dados > Alargar planilha]] e [[Preparar dados > Separar colunas]].</li>
      <li><b>Organizar as variáveis:</b> escolher colunas, trocar nomes, tipos e categorias.</li>
      <li><b>Tratar os valores:</b> dados faltantes, duplicatas, textos escritos de formas diferentes, filtros.</li>
      <li><b>Criar variáveis:</b> cálculos, mudança de escala, 0 e 1, padronização, classes de tamanho.</li>
      <li><b>Resumir:</b> agrupar e calcular um valor por unidade, como a média de cada tanque.</li>
    </ul>
    <h4>A ordem das categorias</h4>
    <p>Sem outra indicação, o R põe as categorias em ordem alfabética: Alta, Baixa, Média. Em <b>Ordenar categorias</b>, você escolhe a variável e põe as categorias na ordem que quer: Baixa, Média, Alta. O botão existe na Base Compartilhada e nas derivadas.</p>
    <ul>
      <li>A ordem vale para as tabelas, as figuras, as legendas e o Word. No projeto, é uma linha, com <code>factor(levels = )</code>.</li>
      <li>Ela não muda as médias, o F nem o <i>p</i> da comparação entre os grupos. Com dois grupos, porém, a diferença é a primeira categoria menos a segunda, e a hipótese “maior” quer dizer maior na primeira.</li>
      <li>Ordene depois de corrigir os textos e de recodificar. Se uma etapa posterior desfizer a ordem, a receita avisa.</li>
      <li>Filtrar depois não atrapalha: as categorias que ficam seguem na ordem.</li>
      <li>Números e datas já têm a sua ordem e não aparecem na lista.</li>
    </ul>
    <p>As etapas ficam em [[Preparar dados > Preparar base compartilhada]], quando valem para todas as análises, e em [[Preparar dados > Preparar bases derivadas]], quando servem só a uma. A receita sai escrita em R no projeto.</p>
  )---"),

  bases = ajuda_topico("5. Base Compartilhada e Bases Derivadas", "base compartilhada derivada receita massa pizza preparo agrupar sumarizar várias bases", r"---(
    <p>Pense nos dados importados como os ingredientes que chegam à cozinha. O preparo comum produz uma <b>massa</b> confiável: a <b>Base Compartilhada</b>.</p>
    <p>Quando uma análise pede algo próprio, separamos uma porção dessa massa: a <b>Base Derivada</b>. Um filtro ou uma padronização feitos nela não mudam a massa nem as outras porções.</p>
    <div class='alert alert-info'><b>A pergunta que decide:</b> todas as análises deveriam receber esta mudança? Se sim, ela pertence à Base Compartilhada. Se serve só a uma análise, crie uma Base Derivada.</div>
    <ol>
      <li>Registre os tratamentos comuns em [[Preparar dados > Preparar base compartilhada]].</li>
      <li>Abra [[Preparar dados > Preparar bases derivadas]] e crie uma base para cada finalidade.</li>
      <li>Ordene a receita, clique em <b>Recalcular</b> e confira a prévia.</li>
      <li>Clique em <b>Finalizar preparo</b>.</li>
      <li>Na tela da análise, escolha essa base.</li>
    </ol>
    <p>Toda Base Derivada nasce da Base Compartilhada, nunca de outra derivada. Assim, dá para dizer em uma frase de onde veio cada resultado.</p>
  )---"),

  explorar = ajuda_topico("6. Explorar antes de testar", "média mediana desvio padrão histograma boxplot gráfico dispersão descritiva frequências pressupostos explorar", r"---(
    <p>Cada resumo e cada gráfico é o rascunho de uma análise que vem depois. Em [[Explorar e visualizar]]:</p>
    <ul>
      <li>[[Explorar e visualizar > Explorar os dados]] mostra as colunas, os tipos e os dados faltantes.</li>
      <li>[[Explorar e visualizar > Conhecer as variáveis]] olha uma variável por vez: centro, dispersão e forma.</li>
      <li>[[Explorar e visualizar > Encontrar relações]] compara grupos e procura associações.</li>
      <li>[[Explorar e visualizar > Avaliar pressupostos]] ajuda a decidir se um teste serve. Um ponto distante merece investigação, não exclusão automática.</li>
      <li>[[Explorar e visualizar > Transformar variáveis]] compara alternativas sem mudar a base.</li>
      <li>[[Explorar e visualizar > Descritiva e frequências]] monta a tabela do relatório.</li>
    </ul>
    <p>Os gráficos do fim do menu servem para ver e apresentar. O que você quiser guardar vai ao Projeto R pelo botão da própria tela.</p>
  )---"),

  escolher = ajuda_topico("7. Que análise usar?", "escolher teste análise qual comparar grupos relação associação proporção contagem várias variáveis t anova regressão", r"---(
    <p>Comece pela pergunta e pelo tipo da resposta. Esta tabela traz as escolhas mais comuns.</p>
    <table class='table table-sm table-bordered'>
      <thead><tr><th>A pergunta</th><th>A tela</th></tr></thead>
      <tbody>
        <tr><td>A média difere entre dois grupos, ou entre antes e depois?</td><td>[[Testes paramétricos > Teste t de Student]]</td></tr>
        <tr><td>A média difere entre três ou mais grupos?</td><td>[[Testes paramétricos > ANOVA de um fator]]</td></tr>
        <tr><td>Há dois fatores, ou blocos?</td><td>[[Testes paramétricos > ANOVA fatorial, DBC e DQL]]</td></tr>
        <tr><td>Medi vários peixes em cada tanque, e o tratamento foi dado ao tanque?</td><td>[[Testes paramétricos > ANOVA com subamostras]]</td></tr>
        <tr><td>Os tratamentos são doses?</td><td>[[Testes paramétricos > Doses (polinômios ortogonais)]]</td></tr>
        <tr><td>Medi os mesmos indivíduos em vários momentos?</td><td>[[Testes paramétricos > ANOVA de medidas repetidas]]</td></tr>
        <tr><td>A resposta é uma nota, ou é muito assimétrica?</td><td>[[Testes não paramétricos]]</td></tr>
        <tr><td>A resposta é uma categoria, como macho ou fêmea?</td><td>[[Frequências e proporções]]</td></tr>
        <tr><td>Duas medidas variam juntas?</td><td>[[Correlação e regressões > Correlação]]</td></tr>
        <tr><td>Quanto a resposta muda quando o preditor muda?</td><td>[[Correlação e regressões > Linear simples]]</td></tr>
        <tr><td>A relação faz curva?</td><td>[[Regressão não linear > Comparar curvas]]</td></tr>
        <tr><td>A resposta é uma contagem?</td><td>[[Correlação e regressões > Poisson e binomial negativa]]</td></tr>
        <tr><td>Quero olhar várias medidas ou espécies ao mesmo tempo?</td><td>[[Estatística multivariada]]</td></tr>
      </tbody>
    </table>
    <p>Quem ainda vai coletar encontra a mesma ligação, delineamento por delineamento, em [[Planejando sua pesquisa]].</p>
  )---"),

  tela = ajuda_topico("8. Como usar uma tela de análise", "executar adicionar projeto registrar como ler resultado prévia base resposta grupos clara código", r"---(
    <p>As telas de análise têm o mesmo desenho: as escolhas de um lado, os resultados no meio e o quadro <b>Como ler</b> do outro. Em janela estreita, os três ficam um embaixo do outro.</p>
    <ol>
      <li><b>Escolha a base:</b> a compartilhada ou uma derivada já finalizada.</li>
      <li><b>Escolha a resposta</b> (o que você mediu) e os grupos ou o preditor (o que pode explicar a resposta).</li>
      <li><b>Clique em Executar análise.</b> Nada é calculado antes disso. Se você mudar uma escolha, a tela pede para executar de novo.</li>
      <li><b>Leia o resultado</b> e confira os pressupostos.</li>
      <li><b>Clique em Adicionar ao Projeto R</b> para guardar. Dê um título que diga a resposta e os grupos.</li>
    </ol>
    <p>A mesma tela pode guardar várias análises: mude as escolhas, execute e adicione de novo.</p>
    <p>A aba <b>Script</b> mostra a chamada em <b>ClaRa</b>, o R escrito em português, e o R comum que roda por baixo. É a mesma chamada que vai para o seu projeto.</p>
  )---"),

  projeto = ajuda_topico("9. O Projeto R e o Word", "exportar zip comunicação resultados projeto rproj quarto qmd download word relatório render várias análises pastas", r"---(
    <p>Em [[Comunicação de resultados > Montar o Projeto R]], escolha a ordem das análises, preencha o que já souber do texto e clique em <b>Baixar Projeto R (.zip)</b>.</p>
    <div class='alert alert-info'><b>Tudo num projeto só.</b> As análises de todas as bases saem no mesmo roteiro e no mesmo relatório. A planilha e cada base aparecem uma vez.</div>
    <pre>dados/                    a sua planilha, como você a importou
R/analise.R               o roteiro: preparo, exploração, análises e diagnósticos
relatorios/relatorio.qmd  o relatório, que vira Word
imagens/                  as suas fotos e esquemas
saida/                    tabelas, figuras e o Word, criados quando o projeto roda</pre>
    <ol>
      <li>Descompacte o arquivo .zip numa pasta sua.</li>
      <li>Abra o arquivo <code>.Rproj</code>: o RStudio já abre na pasta certa.</li>
      <li>Leia o <code>README.md</code>. Ele traz o comando que instala os pacotes, uma vez só.</li>
      <li>Rode o <code>R/analise.R</code> linha por linha, para estudar.</li>
      <li>Abra o <code>relatorios/relatorio.qmd</code> e clique em <b>Render</b>. O Word sai em <code>saida/relatorios/</code>.</li>
    </ol>
    <p>O Word nasce no seu RStudio, e não na Trilha: assim você vê de onde vem cada número. Os mapas não entram neste projeto: cada tela de mapa tem o seu próprio botão de baixar.</p>
  )---"),

  problemas = ajuda_topico("10. Quando algo não funciona", "erro mensagem problema apagado botão desativado instalar atualizar reiniciar pacote", r"---(
    <ul>
      <li><b>A coluna que eu quero não aparece na lista.</b> Ela está com outro tipo. Um número lido como texto, por exemplo, não entra em análises que pedem número. Corrija em [[Preparar dados > Preparar base compartilhada]].</li>
      <li><b>A Base Derivada não aparece na tela da análise.</b> Falta finalizar o preparo dela, em [[Preparar dados > Preparar bases derivadas]].</li>
      <li><b>O botão Adicionar ao Projeto R está desativado.</b> Clique antes em Executar análise. Se você mudou uma escolha, execute de novo.</li>
      <li><b>A Comunicação de resultados pede para atualizar uma análise.</b> A base mudou depois dela. Abra a tela da análise, execute e clique em Atualizar Resultado Anterior.</li>
      <li><b>O Render para com aviso de pacote ausente.</b> Rode os comandos de instalação do README do projeto.</li>
      <li><b>A Trilha não abre depois de atualizada.</b> No RStudio, reinicie o R com Ctrl+Shift+F10 e rode <code>trilha::run_app()</code> outra vez.</li>
    </ul>
    <p>A Trilha guarda o trabalho só enquanto está aberta. Antes de fechar, baixe o Projeto R.</p>
  )---")
)

sobre_topicos <- function() list(
  trilha = ajuda_topico("1. O que é a Trilha", "trilha nome origem ufpa ide estúdio objetivo", r"---(
    <p>A <b>Trilha</b> é uma ferramenta de análise de dados em R, feita na Universidade Federal do Pará (UFPA) para quem pesquisa e estuda pesca, aquicultura e áreas próximas.</p>
    <p>O nome diz o que ela é: uma trilha de análise, da pergunta ao relatório. Você planeja a coleta, prepara os dados, explora, analisa e comunica. Cada passo fica escrito em R.</p>
    <p>As contas rodam no R do seu computador, e os seus dados não saem dele.</p>
    <p class='text-center fst-italic'>Da pergunta ao relatório, uma só trilha de análise.</p>
  )---"),

  diferenca = ajuda_topico("2. O que ela tem de diferente", "diferencial ponto forte várias bases análises planejamento tratamento reprodutível", r"---(
    <ul>
      <li><b>Começa antes dos dados.</b> O planejamento da pesquisa está no menu, com delineamentos de campo e de experimento, tamanho da amostra, sorteio e planilha de coleta. Cada delineamento aponta a análise que vem depois.</li>
      <li><b>Trata os dados de muitas formas, sem perder o caminho.</b> Cada tratamento é uma etapa que se pode reordenar ou retirar, e a receita inteira sai escrita no projeto.</li>
      <li><b>Reúne várias bases e várias análises num projeto só.</b> De uma base comum nascem as bases de cada análise, e tudo termina num único roteiro e num único relatório.</li>
      <li><b>Mostra o código.</b> A chamada que roda na tela é a mesma que vai para o projeto.</li>
      <li><b>Escreve as frases em português</b> e avisa quando um número não permite a conclusão desejada.</li>
    </ul>
  )---"),

  codigo = ajuda_topico("3. Do mouse ao código", "clara código programação aprender r mouse estudar linguagem", r"---(
    <p>A Trilha é um convite à programação. O aluno começa no mouse e termina lendo, e escrevendo, código com texto em volta.</p>
    <ol>
      <li><b>Na tela</b>, você escolhe a análise e vê o resultado sem se preocupar com a escrita do código.</li>
      <li><b>No Projeto R</b>, lê o roteiro da mesma análise, em <b>ClaRa</b>: funções em português, uma por pergunta da pesquisa, como <code>comparar_medias()</code> e <code>escrever_resultados()</code>.</li>
      <li><b>No RStudio</b>, muda o código e vê o que acontece. Com <code>mostrar_codigo = TRUE</code>, a função mostra o R comum que roda por baixo.</li>
    </ol>
    <p>O projeto exportado não depende da Trilha: roda com pacotes do CRAN e com o pacote <code>clara</code>.</p>
  )---"),

  conceitos = ajuda_topico("4. O Laboratório de conceitos", "laboratório distribuição t p-valor região crítica hipótese simulação teorema conceito", r"---(
    <p>Muita gente decora que “p menor que 0,05 rejeita H0” sem ver de onde isso vem. O [[Laboratório de conceitos]] serve para ver: você muda um valor e acompanha o que acontece com a média, com o erro e com o teste.</p>
    <p>A tela do [[Testes paramétricos > Teste t de Student]] também desenha a distribuição t com a região crítica e o valor obtido com os seus dados.</p>
    <p>O Laboratório é para estudar. Ele não usa a sua planilha e nada dele vai ao Projeto R.</p>
  )---"),

  instalar = ajuda_topico("5. Instalar e atualizar", "instalar atualizar rodar abrir pacote rstudio github instalador", r"---(
    <p>A Trilha é um pacote do R. O mesmo comando instala e atualiza:</p>
    <pre>source("https://raw.githubusercontent.com/cluberufpa/trilha/main/instalar_trilha.R")</pre>
    <p>Antes de atualizar, reinicie o R (no RStudio, Ctrl+Shift+F10). Para abrir a Trilha:</p>
    <pre>trilha::run_app()</pre>
    <p>É preciso ter o R 4.3 ou mais novo. A internet serve para instalar e para os mapas; as análises funcionam sem ela.</p>
  )---"),

  creditos = ajuda_topico("6. Créditos e licença", "autor licença mit versão pacotes citar créditos ggplot2 shiny", r"---(
    <p>Autor: Evaldo Silva, Universidade Federal do Pará (UFPA). Licença MIT: pode usar, copiar e modificar, com a citação da autoria.</p>
    <p>Feita com <a href='https://www.r-project.org/' target='_blank' rel='noopener'>R</a>, <a href='https://shiny.posit.co/' target='_blank' rel='noopener'>Shiny</a>, <a href='https://ggplot2.tidyverse.org/' target='_blank' rel='noopener'>ggplot2</a> e outros pacotes livres. As análises usam a <a href='https://github.com/cluberufpa/ClaRa' target='_blank' rel='noopener'>ClaRa</a>, do mesmo projeto.</p>
    <p>O código está em <a href='https://github.com/cluberufpa/trilha' target='_blank' rel='noopener'>github.com/cluberufpa/trilha</a>.</p>
  )---")
)

# ---- O navegador: lista de tópicos com busca, e o texto ao lado -----------------
mod_ajuda_ui <- function(id, titulo) {
  ns <- NS(id)
  layout_sidebar(
    sidebar = sidebar(title = titulo, width = 300,
      textInput(ns("busca"), "Buscar um assunto:", placeholder = "Ex.: boxplot, Word, base", width = "100%"),
      uiOutput(ns("lista"))),
    uiOutput(ns("texto")))
}

# A busca ignora maiúsculas e acentos, e procura também dentro do texto.
ajuda_normalizar <- function(x) tolower(iconv(x, from = "UTF-8", to = "ASCII//TRANSLIT"))

ajuda_buscar <- function(topicos, busca) {
  busca <- trimws(ajuda_normalizar(busca %||% ""))
  if (is.na(busca) || !nzchar(busca)) return(topicos)
  achou <- vapply(topicos, function(t) {
    alvo <- ajuda_normalizar(paste(t$titulo, t$palavras, gsub("<[^>]+>", " ", t$texto)))
    grepl(busca, alvo, fixed = TRUE)
  }, logical(1))
  topicos[achou]
}

mod_ajuda_server <- function(id, topicos) {
  moduleServer(id, function(input, output, session) {
    escolhido <- reactiveVal(names(topicos)[1])
    achados <- reactive(ajuda_buscar(topicos, input$busca))
    # Se o tópico aberto saiu da busca, abre o primeiro que ficou.
    atual <- reactive(if (escolhido() %in% names(achados()) || !length(achados())) escolhido() else names(achados())[1])
    lapply(names(topicos), function(nome)
      observeEvent(input[[paste0("topico_", nome)]], escolhido(nome)))

    output$lista <- renderUI({
      if (!length(achados()))
        return(p(class = "small text-muted", "Nenhum assunto com essa palavra. Tente uma palavra mais curta."))
      div(class = "list-group ajuda-lista", lapply(names(achados()), function(nome)
        actionButton(session$ns(paste0("topico_", nome)), topicos[[nome]]$titulo,
          class = paste("list-group-item list-group-item-action text-start",
                        if (identical(nome, atual())) "active"))))
    })
    output$texto <- renderUI({
      topico <- topicos[[atual()]]
      card(card_header(topico$titulo), card_body(class = "ajuda-texto", ajuda_html(topico$texto)))
    })
  })
}
