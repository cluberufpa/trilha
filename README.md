# Trilha

A **Trilha** acompanha uma pesquisa inteira na mesma tela: planejar a coleta, importar e preparar a planilha,
explorar, analisar e levar tudo a um projeto R, que gera o Word. Ela roda no navegador, a partir do R, e foi feita
para estudantes, professores e pesquisadores da pesca, da aquicultura e das áreas vizinhas.

---

## O que ela tem de melhor

* **Planejamento antes do teste.** A tela ajuda a escolher o delineamento, sorteia, calcula quantas amostras coletar e
  entrega a planilha de coleta, que volta pela importação pronta para a análise.
* **Muitas formas de tratar os dados, sem mexer na planilha.** Cada etapa fica registrada, pode ser desligada ou
  mudada de lugar e vira código em R.
* **Um projeto só, com várias bases e várias análises.** As análises escolhidas saem num único projeto R, com um
  roteiro comentado (`R/analise.R`) e um relatório (`relatorios/relatorio.qmd`), que vira Word no RStudio.
* **O código fala português.** As análises usam a [ClaRa](https://github.com/cluberufpa/ClaRa), com o R comum à vista.

## O que está no menu

| Menu | O que se faz ali |
| --- | --- |
| **Planejando sua Pesquisa** | Conceitos, delineamentos observacionais e experimentais, quanto, como e onde amostrar |
| **Preparar Dados** | Importar, empilhar, alargar e separar colunas; Base Compartilhada e Bases Derivadas |
| **Explorar e Visualizar** | Retratos das variáveis, relações, descritiva e frequências, gráficos |
| **Frequências e Proporções** | Uma e duas proporções, qui-quadrado de aderência e de independência, McNemar |
| **Testes Paramétricos** | Teste t, ANOVA de um fator, doses, subamostras, medidas repetidas, fatorial, DBC, DQL, parcelas subdivididas, ANCOVA, variâncias |
| **Testes Não Paramétricos** | Mann-Whitney, Wilcoxon, Kruskal-Wallis, Friedman |
| **Regressões Lineares e MLG** | Correlação, regressão simples, múltipla e superfície de resposta, tendência no tempo, logística binária, Poisson e binomial negativa |
| **Regressão Não Linear** | Descobrindo o Modelo; potência, Von Bertalanffy, logística, exponencial, logarítmica e polinomial |
| **Estatística Multivariada** | PCA, PCoA e NMDS, agrupamento hierárquico e k-means, PERMANOVA |
| **Mapear e Analisar** | Mapa do Brasil por estado e mapa de bolhas |
| **Comunicação de Resultados** | Escolher as análises, ordenar, escrever e baixar o projeto R |
| **Laboratório de Conceitos** | Teorema do Limite Central, simulador de testes, um modelo para vários testes |

Os mapas têm um projeto R próprio e não entram no projeto com as outras análises.

---

## 🛠️ Instalação

**Alunos:** sigam o roteiro passo a passo em [como_instalar_trilha.qmd](como_instalar_trilha.qmd).
Para baixá-lo e abri-lo no RStudio (depois, clique em **Visual** no canto superior
esquerdo do editor), rode no Console:

```r
download.file("https://raw.githubusercontent.com/cluberufpa/trilha/main/como_instalar_trilha.qmd", "como_instalar_trilha.qmd", mode = "wb"); file.edit("como_instalar_trilha.qmd")
```

Antes de atualizar a Trilha, se ela já foi usada nesta sessão, reinicie o R
(no RStudio: **Session > Restart R**, ou **Ctrl+Shift+F10**). Se você já atualizou
sem reiniciar e aparece “objeto não encontrado” ao abrir, reinicie o R e execute
`trilha::run_app(launch.browser = TRUE)` novamente. A reinstalação atualiza os
arquivos no computador; uma sessão aberta pode continuar com o pacote antigo na memória.

A forma **recomendada para os alunos** instala a ClaRa, que traz os conjuntos de dados do curso, e a Trilha diretamente do código R, com dependências CRAN em **binário no Windows**, sem precisar de Rtools. O instalador apenas instala e mostra o comando de abertura. No console do R/RStudio, rode:

```r
source("https://raw.githubusercontent.com/cluberufpa/trilha/main/instalar_trilha.R")
```

Ou, pela interface do RStudio: baixe o arquivo `instalar_trilha.R`, abra-o e clique em **Source** (canto superior direito do editor). Pode rodar novamente quando quiser: o instalador atualiza a Trilha pela branch `main` e preserva os pacotes CRAN compatíveis. A instalação fica no computador. Para abrir a IDE quando quiser, execute:

```r
trilha::run_app(launch.browser = TRUE)
```

É necessário ter R >= 4.3 instalado (recomendado R 4.5 ou mais novo, porque o CRAN só publica pacotes novos para Windows nas duas versões mais recentes do R) e internet para a instalação. Não é necessário instalar Git. Se um download cair no meio, o instalador confere as dependências no fim e baixa de novo o que faltou.

### Alternativa: instalação manual com `remotes`

No Windows, use `build = FALSE` para instalar diretamente do código R, sem a etapa de construção do pacote:

```r
install.packages("remotes", type = "binary")
remotes::install_github(
  "cluberufpa/trilha",
  build = FALSE,
  upgrade = "never",
  type = "binary"
)
trilha::run_app(launch.browser = TRUE)
```

Para instalar também os extras opcionais (mapas, hexágonos, teste de Nemenyi), acrescente `dependencies = TRUE` à chamada de `install_github()`.

O caminho com `pak::pkg_install()` não é recomendado para os alunos: foi observado um erro de ferramentas de compilação na etapa de construção da Trilha no Windows com R 4.6.1, mesmo com `NeedsCompilation: no`. Se aparecer “Could not find tools necessary to compile a package”, reinicie o R e use o instalador recomendado acima.

A Trilha é escrita só em R e não precisa de Rtools. Se aparecer um aviso sobre o Rtools ao instalar a partir da pasta local (`install.packages(..., repos = NULL, type = "source")`), ele pode ser ignorado.

> **Menu Mapear e Analisar (opcional):** os mapas usam `sf`, `geobr` e `ggspatial`. No Windows e no macOS eles vêm em binário do CRAN; no Linux, `sf` pede bibliotecas do sistema (GDAL, GEOS, PROJ). As demais análises da Trilha **não** precisam desses pacotes.

---

## 💻 Como Executar

Após a instalação, para iniciar a IDE Científica diretamente no navegador
padrão:

```r
trilha::run_app(launch.browser = TRUE)
```

Para iniciar o servidor sem abrir o navegador automaticamente:

```r
trilha::run_app(launch.browser = FALSE)
```

Nesse caso, copie para o navegador o endereço local exibido no console.

---

## 📚 Documentação do projeto

Comece pelo [mapa da arquitetura](ARQUITETURA.md): ele localiza os módulos,
define os contratos entre telas e separa o que vale hoje do que é histórico.

O [índice da documentação](docs/README.md) reúne as decisões de cada análise,
os roteiros de teste e o histórico. A ordem do trabalho está no
[plano da V1](docs/PLANO_V1.md).

---

## ✅ Testes automatizados

A suíte roda cada arquivo `test_*.R` num processo R próprio, em filas
simultâneas, e termina com o resumo do que passou. A partir da raiz do pacote:

```r
Rscript inst/app/tests/run_tests.R
```

Leva uns 20 minutos. Opções: `--so="clara|estados"` roda só os testes com esses
nomes; `--filas=N` muda quantos correm juntos; `--diagnostico` só confere o
ambiente; `--estrito` faz a lacuna de ambiente virar falha. Teste novo na pasta
entra sozinho.

---

## 📄 Licença

Este projeto está licenciado sob a **Licença MIT** - consulte o arquivo [LICENSE.md](LICENSE.md) para obter mais detalhes.
