# Trilha

<div style="display:flex;align-items:center;margin-bottom:1em">
<p style="font-size:1.2em;line-height:1.4;">
<strong>Trilha</strong> é uma IDE R Científica baseada em Shiny desenvolvida para facilitar a análise de dados estatísticos de forma interativa e visual. O aplicativo foi projetado para apoiar estudantes, professores e pesquisadores na aplicação de métodos bioestatísticos e análises multivariadas.
</p>
</div>

---

## 🚀 Funcionalidades Principais

A plataforma é dividida em módulos analíticos completos e independentes:

* **Estatística Descritiva:** Sumarização e exploração de variáveis, tabelas de frequência e geração de gráficos descritivos.
* **Testes Paramétricos:** Comparação de médias usando testes de hipótese (como o Teste t de Student).
* **Análise de Variância (ANOVA):** ANOVA de um fator e ANOVA de dois fatores com interação, comparações múltiplas de Tukey, tamanho de efeito e diagnósticos.
* **Regressão Linear:** Ajuste de modelos de regressão, diagnósticos de resíduos e visualização gráfica de ajuste.
* **Regressão Linear Múltipla:** vários preditores juntos, numéricos e de categorias, com o que cada um acrescenta, a colinearidade e a observação que mais pesa.
* **Superfície de Resposta:** dois preditores numéricos com curva e interação, o mapa de contornos e o ponto de máximo ou de mínimo, só quando os dados permitem relatá-lo.
* **Doses (polinômios ortogonais):** um fator com níveis numéricos (doses, densidades, temperaturas), com o efeito dividido em linear, quadrático e cúbico, a curva escolhida e a dose de máxima ou de mínima, quando há.
* **Tendência no tempo:** um ou poucos pontos acompanhados mês a mês, com a mudança por ano, descontada a época do ano e a semelhança entre meses vizinhos.
* **Técnicas de Amostragem:** Ferramentas para determinação de tamanho amostral e seleção de amostras.
* **Análise Multivariada (PCA e agrupamentos):**
  * **PCA:** Análise de componentes principais, com o mapa das observações e das variáveis, as cargas e a variação explicada.
  * **Agrupamento hierárquico:** dendrograma, número de grupos pela silhueta e comparação com um grupo conhecido.
  * **Agrupamento por k-means:** divisão em grupos pelo centro mais próximo, com o mapa, o número de grupos pela silhueta e a comparação com o hierárquico.
  * **PCoA e NMDS:** o mapa das distâncias entre observações, com medidas (euclidiana, Manhattan) ou espécies (Bray-Curtis, Jaccard).
  * **PERMANOVA:** comparação de grupos por várias variáveis juntas, com o teste da dispersão, os pares e a unidade independente.
* **Tabelas de Contingência:** Testes de independência e medidas de associação (como o Teste Qui-Quadrado).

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

No caderno HTML do teste t e da regressão linear, a exploração e a avaliação dos pressupostos aparecem antes dos resultados finais. O artigo Word conserva os componentes de resultados escolhidos, sem os gráficos de diagnóstico exclusivos do caderno.

Comece pelo [mapa da arquitetura](ARQUITETURA.md): ele localiza os módulos,
define os contratos entre telas e identifica as rotas de exportação legadas.

O [índice da documentação](docs/README.md) reúne as decisões vigentes, o
pipeline canônico, os roteiros de homologação, o histórico e a skill usada para
refinar duas análises por ciclo.

---

## ✅ Testes automatizados

A suíte oficial roda cada arquivo de teste em um processo R próprio e termina
com o resumo `X/Y OK`. Comando (a partir da raiz do pacote):

```r
Rscript inst/app/tests/run_tests.R
```

Opções: `--diagnostico` (só confere o ambiente) e `--estrito` (lacuna de
ambiente vira falha). A lista de arquivos vive no próprio `run_tests.R`; o
contrato do molde de Projeto R (CONTRATO_MOLDE_PROJETO_R.md, seção 9) descreve
o que a suíte cobre.

---

## 📄 Licença

Este projeto está licenciado sob a **Licença MIT** - consulte o arquivo [LICENSE.md](LICENSE.md) para obter mais detalhes.
