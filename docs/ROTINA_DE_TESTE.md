# Rotina de teste da Trilha

Vale para o Windows 11 do autor. Na pasta `TRILHA`:

```powershell
& "C:\R\R-4.6.1\bin\Rscript.exe" inst\app\tests\run_tests.R
```

| Quando | Comando |
|---|---|
| Antes de um commit | a suíte inteira (uns 20 minutos, em filas simultâneas) |
| No meio do trabalho | `--so="clara\|estados"`: só os testes com esses nomes |
| Máquina nova, ou quando algo sumiu | `--diagnostico`: confere R, pacotes, Quarto e dados |
| Antes de marcar uma versão | `--estrito`: lacuna de ambiente vira falha |

Todo `test_*.R` da pasta entra sozinho. Uma falha não para os outros, e o resumo lista quem falhou. Não gere Word
à parte enquanto a suíte roda: dois Render ao mesmo tempo podem apagar a pasta temporária um do outro.

Pelo RStudio, não use `source()` no Console: rode o comando no Terminal.

O atalho `APOIO/scripts/rodar-testes-catalyser.bat`, da pasta-mãe, aponta para a CatalyseR, já encerrada. Não serve
para testar a Trilha.

## Os testes de navegador

Os `.cjs` da mesma pasta pedem Node, `playwright` e a Trilha aberta num endereço, dado no comando. Servem para
conferir layout e não entram na suíte.

## O que a suíte não cobre

Ela protege contra regressões nossas, numa máquina em que tudo já está instalado. A instalação do zero se confere
de vez em quando, num R limpo. Ver `INSTALACAO_AMBIENTE.md`.
