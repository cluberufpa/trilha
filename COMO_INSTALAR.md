# Como instalar a Trilha

Roteiro para os alunos. Leva de 5 a 15 minutos, conforme a internet.
**Não é preciso desinstalar nada**, nem instalar Rtools, Git ou outro programa.

## 1. Tenha o R e o RStudio

- **R 4.5 ou mais novo** (de preferência o mais recente):
  <https://cran.r-project.org/bin/windows/base/>. Baixe, abra e vá clicando em
  "Avançar".
- **RStudio Desktop**: <https://posit.co/download/rstudio-desktop/>.

Já tem o R? No Console do RStudio, digite `R.version.string` e tecle Enter.
Se aparecer uma versão menor que 4.5, instale o R novo por cima; não precisa
apagar o antigo. Depois, no RStudio, confira em
**Tools > Global Options > General > R version** se ele está usando o R novo.

## 2. Comece com o R limpo

Abra o RStudio e reinicie o R: menu **Session > Restart R** (ou
**Ctrl+Shift+F10**). Se a Trilha estiver aberta no navegador, feche-a antes.

## 3. Rode o instalador

Copie a linha abaixo, cole no **Console** do RStudio e tecle Enter:

```r
source("https://raw.githubusercontent.com/cluberufpa/trilha/main/instalar_trilha.R")
```

Espere. O instalador baixa os pacotes do R (são mais de 200), os dados do
curso (EAPADados), a ClaRa e a Trilha. Muitas linhas passam pela tela, algumas
em vermelho: é normal. O que vale é o **Resumo**, no fim.

## 4. Leia o Resumo

- **"✓ Tudo pronto!"**: está instalado. Vá para o passo 5.
- **"✗ Não foi possível instalar: ..."**: rode o mesmo comando do passo 3 de
  novo. Ele aproveita o que já baixou e tenta só o que faltou.

## 5. Abra a Trilha

```r
trilha::run_app()
```

A Trilha abre no navegador. Para fechá-la, feche a aba e, no RStudio, clique no
botão vermelho **Stop** do Console (ou tecle Esc). Nas próximas aulas, basta
o passo 5.

## Se aparecer uma destas mensagens

| Mensagem | O que fazer |
|---|---|
| "Updating Loaded Packages" ou "Do you want to restart R prior to install?" | Clique em **Yes**. Quando o R reiniciar, rode de novo o comando do passo 3. |
| "Rtools is required to build R packages" | Ignore. A Trilha não precisa do Rtools; **não instale nada**. |
| "Would you like to use a personal library instead?" | Clique em **Yes** (e em **Yes** de novo, se perguntar se pode criar a pasta). |
| "cannot remove prior installation", "Permission denied" ou "Estes pacotes estão abertos nesta sessão" | Feche o RStudio por completo, abra de novo e rode o passo 3. |
| "Failure when receiving data from the peer" ou "Timeout" | A internet caiu no meio. Rode o passo 3 de novo. |
| "não há nenhum pacote chamado 'trilha'" (ao abrir) | A instalação não terminou. Rode o passo 3 e espere o "Tudo pronto!". |

Se nada disso resolver, tire uma foto do **Resumo** (o fim do que apareceu no
Console) e mande ao professor.
