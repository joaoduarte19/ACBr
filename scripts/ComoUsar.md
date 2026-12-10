# Como Usar os Scripts de Build

## Objetivo

O `Invoke-BuildTarget.ps1` oferece uma interface unica para compilar e,
quando configurado, executar alvos do ACBr com diferentes instalacoes do
Delphi e do Lazarus.

Os projetos ficam cadastrados em `scripts\build-targets.json`. Os caminhos e
as versoes dos compiladores instalados em cada maquina ficam separados em
`scripts\build-environment.local.json`.

Execute os comandos a partir da raiz do repositorio:

```powershell
.\scripts\Invoke-BuildTarget.ps1 `
  -TargetId test-acbrdiversos `
  -Compiler DELPHI29
```

O script requer Windows PowerShell 5.1 ou PowerShell 7 em Windows.

Ha quatro formas de selecao:

```powershell
.\scripts\Invoke-BuildTarget.ps1 -TargetId test-acbrdiversos -Compiler LAZARUS46
.\scripts\Invoke-BuildTarget.ps1 -TargetId test-acbrdiversos -AllCompilers
.\scripts\Invoke-BuildTarget.ps1 -AllTargets -Compiler LAZARUS46
.\scripts\Invoke-BuildTarget.ps1 -AllTargets -AllCompilers
```

Informe exatamente uma opcao de alvo (`-TargetId` ou `-AllTargets`) e uma
opcao de compilador (`-Compiler` ou `-AllCompilers`).

## Parametros

### `-TargetId`

Identifica um alvo cadastrado em `scripts\build-targets.json`,
por exemplo `test-acbrdiversos`, `test-acbrcomum` ou `smoke-validador`.
E mutuamente exclusivo com `-AllTargets`.

### `-AllTargets`

Seleciona todos os alvos, na ordem de `scripts\build-targets.json`. E
mutuamente exclusivo com `-TargetId`.

### `-Compiler`

Identifica exatamente uma entrada do objeto `compilers` em
`scripts\build-environment.local.json`, por exemplo `DELPHI26`, `DELPHI29`,
`LAZARUS44` ou `LAZARUS46`. E mutuamente exclusivo com `-AllCompilers`.

O script nao interpreta aliases, escolhe uma versao padrao ou valida a
compatibilidade entre compilador e projeto. O proprio compilador determina se
a combinacao e valida.

### `-AllCompilers`

Seleciona, na ordem do arquivo de ambiente, todas as entradas que possuem a
ferramenta do runner configurada: `compiler` para Delphi e `lazbuild` para
Lazarus. Entradas sem ferramenta sao ignoradas silenciosamente. Entradas com
ferramenta e runner invalido aparecem separadamente no resumo.

### `-TargetsFile`

Opcional. Substitui, somente na chamada atual, o arquivo de alvos padrao
`scripts\build-targets.json`.

### `-EnvironmentFile`

Opcional. Substitui, somente na chamada atual, o arquivo de ambiente padrao
`scripts\build-environment.local.json`.

### `-DelphiCompilerPath`

Opcional. Substitui o caminho do `dcc32.exe` configurado para o compilador
Delphi selecionado. As demais configuracoes, incluindo `rsvars`, continuam
vindo do arquivo de ambiente. Nao pode ser usado com `-AllCompilers`.

### `-LazbuildPath`

Opcional. Substitui o caminho do `lazbuild.exe` configurado para o compilador
Lazarus selecionado. Nao pode ser usado com `-AllCompilers`.

### `-OutputDirectory`

Opcional. Define a raiz dos artefatos de compilacao. O script cria abaixo
dela uma pasta para a combinacao de alvo e compilador:

```text
<OutputDirectory>\<TargetId>\<Compiler>
```

Quando omitido, a raiz padrao e `build-output` no repositorio. O script
direciona o executavel e os arquivos intermediarios do projeto para essa
pasta e executa o teste a partir dela.

Exemplo:

```powershell
.\scripts\Invoke-BuildTarget.ps1 `
  -TargetId test-acbrcomum `
  -Compiler LAZARUS46 `
  -OutputDirectory D:\Builds\ACBr
```

Nesse caso, a saida fica em
`D:\Builds\ACBr\test-acbrcomum\LAZARUS46`.

### `-SkipRun`

Opcional. Compila o alvo sem executar o programa, mesmo quando
`run_after_build` estiver habilitado.

```powershell
.\scripts\Invoke-BuildTarget.ps1 `
  -TargetId test-acbrdiversos `
  -Compiler DELPHI29 `
  -SkipRun
```

## Configurar os compiladores

O arquivo `scripts\build-environment.local.json` e local e esta ignorado pelo
Git. Copie `scripts\build-environment.example.json` como ponto de partida e
preencha somente as ferramentas instaladas na maquina.

O objeto `compilers` possui uma entrada para cada versao. Toda entrada declara
o `runner`, com o valor `delphi` ou `lazarus`. Esse valor seleciona a
configuracao correspondente dentro do alvo.

Uma entrada Delphi possui:

- `compiler`: caminho do `dcc32.exe`.
- `rsvars`: caminho do `rsvars.bat` da mesma instalacao Delphi. Opcional
  no Delphi 7, que nao possui esse arquivo. Se informado, o arquivo precisa
  existir.
- `includePaths`: caminhos de includes, relativos a raiz do repositorio ou
  absolutos.
- `unitPaths`: caminhos de units. Entradas iniciadas por `%`, como
  `%BDS%\lib\Win32\Debug`, sao expandidas depois de carregar `rsvars.bat`.
- `namespaces`: namespaces necessarios nas versoes Delphi atuais.

Uma entrada Lazarus possui `lazbuild`, com o caminho do `lazbuild.exe`. O
diretorio de configuracao primaria pode ser definido pelo `lazarus.cfg` da
propria instalacao.

Para cadastrar outra versao, adicione somente uma entrada ao objeto
`compilers` do arquivo local. Nao e necessario duplicar os alvos por versao.

## Cadastrar alvos

Cada entrada de `scripts\build-targets.json` possui um `id` e um objeto
`compilers`. Dentro de `compilers`, cadastre os projetos genericos dos runners
`delphi` e `lazarus` que o alvo suporta.

```json
{
  "id": "test-exemplo",
  "compilers": {
    "delphi": {
      "path": "Testes\\Dunit\\Exemplo\\Exemplo.dpr",
      "compiler_defines": ["NOGUI", "CI"],
      "build_mode": "ConsoleRelease",
      "build_mode_options": {
        "ConsoleRelease": {
          "compiler_defines": [],
          "compiler_options": ["-$O+", "-$D-", "-$L-", "-$Y-"]
        }
      },
      "run_after_build": true
    },
    "lazarus": {
      "path": "Testes\\FPCUnit\\Exemplo\\Exemplo.lpi",
      "build_mode": "ConsoleRelease",
      "run_after_build": true
    }
  }
}
```

Campos de cada runner:

- `path`: caminho do projeto relativo a raiz do repositorio.
- `compiler_defines`: defines enviados ao Delphi em qualquer modo. Omitir
  quando nao forem necessarios.
- `build_mode`: opcional. Nome do modo de compilacao. Sem ele, a linha de
  comando do compilador e a mesma de antes da existencia do campo.
- `build_mode_options`: usado somente pelo runner `delphi`. Veja abaixo.
- `run_after_build`: quando `true`, executa o programa depois de uma
  compilacao bem-sucedida; quando `false`, realiza somente o build.

### Modo de compilacao

O mesmo campo `build_mode` vale para os dois runners, mas cada backend o
aplica de forma diferente:

- **Lazarus:** o script passa `--build-mode=<modo>` ao `lazbuild`. O nome deve
  ser igual a um modo declarado no `.lpi`; caso contrario, o proprio
  `lazbuild` informa o erro. Sem `build_mode`, o `lazbuild` usa o modo ativo
  gravado no `.lps` (arquivo de sessao da IDE) ou o modo padrao do `.lpi`, e o
  resultado pode variar entre maquinas.
- **Delphi (`dcc32`):** o `dcc32` nao conhece os modos `Debug`/`Release` do
  `.dproj`. O modo e definido no proprio alvo, em `build_mode_options.<modo>`:
  - `compiler_defines`: defines acrescentados aos defines incondicionais.
    Valores repetidos sao enviados uma unica vez.
  - `compiler_options`: chaves enviadas ao `dcc32` antes do projeto. Sao
    aceitas somente diretivas `-$<letra>+`/`-$<letra>-` (por exemplo `-$O+`,
    `-$D-`, `-$R+`) e `-V`, disponiveis do Delphi 7 ao atual.

  Um `build_mode` sem entrada correspondente em `build_mode_options`, um
  array com item vazio ou uma opcao fora da lista sao erros de cadastro: a
  combinacao falha antes de iniciar o compilador, e nos modos multiplos as
  demais combinacoes continuam.

Nos alvos de teste, o modo `ConsoleRelease` do Delphi reproduz as opcoes do
modo de mesmo nome no `.lpi` correspondente:

| Opcao no `.lpi` | Chave no `dcc32` |
| --- | --- |
| Otimizacao padrao do FPC (`-O1`) | `-$O+` |
| Informacao de debug desligada | `-$D- -$L- -$Y-` |
| Informacao de debug no executavel | `-$D+ -$L+ -V` |
| `IncludeAssertionCode` | `-$C+` (ausente: `-$C-`) |
| `RangeChecks` | `-$R+` (ausente: `-$R-`) |
| `OverflowChecks` | `-$Q+` (ausente: `-$Q-`) |

## Alvos disponiveis

| Id | Runners cadastrados | Acao |
| --- | --- | --- |
| `test-acbrdiversos` | `delphi`, `lazarus` | Compila (`ConsoleRelease`) e executa os testes de ACBrDiversos. |
| `test-acbrcomum` | `delphi`, `lazarus` | Compila (`ConsoleRelease`) e executa os testes de ACBrComum. |
| `test-acbrnfe-atualizados` | `delphi`, `lazarus` | Compila (`ConsoleRelease`) e executa os testes atualizados de ACBrNFe. |
| `smoke-validador` | `delphi`, `lazarus` | Compila o exemplo ACBrValidador. |

## Exemplos

Executar os testes com Delphi 10.3:

```powershell
.\scripts\Invoke-BuildTarget.ps1 `
  -TargetId test-acbrdiversos `
  -Compiler DELPHI26
```

Executar os testes com Lazarus 4.4:

```powershell
.\scripts\Invoke-BuildTarget.ps1 `
  -TargetId test-acbrdiversos `
  -Compiler LAZARUS44
```

Executar o smoke do Validador com Delphi 12:

```powershell
.\scripts\Invoke-BuildTarget.ps1 `
  -TargetId smoke-validador `
  -Compiler DELPHI29
```

## Resultado e logs

O script informa `BUILD_OK` ou `BUILD_FAIL`. Para alvos executaveis, tambem
informa `TEST_OK` ou `TEST_FAIL`. Quando o alvo declara `build_mode`, a linha
`BUILD_MODE=<modo>` aparece antes da compilacao.

Nos modos com `-AllTargets` ou `-AllCompilers`, as combinacoes sao executadas
estritamente em sequencia, com alvos no laco externo e compiladores no
interno. Falhas individuais nao interrompem as combinacoes seguintes. Uma
linha `SUMMARY` por combinacao informa alvo, compilador, build, teste, codigo,
modo (`BUILD_MODE=-` quando nao ha modo) e motivo. `SKIPPED` distingue `-SkipRun` de `run_after_build = false`, e
`NOT_RUN` indica que uma falha anterior impediu o teste.

O codigo agregado e zero somente se houve execucao, todas as combinacoes
tiveram sucesso e nao houve configuracao invalida. Nos modos multiplos, uma
falha retorna `1`, preservando no resumo o codigo real do processo. A chamada
individual preserva seus marcadores e o codigo real do compilador ou teste.

Os logs de compilacao e execucao sao gravados em `logs\`, com nomes unicos
que identificam alvo e compilador. Executaveis e
arquivos intermediarios do projeto sao gravados na pasta de saida da
combinacao de alvo e compilador. Pacotes e outras dependencias ainda podem
usar os diretorios definidos nos respectivos projetos.

Nao execute invocacoes do script em paralelo. A selecao multipla e
propositalmente sequencial. A saida do projeto esta isolada, mas pacotes
e outras dependencias ainda podem compartilhar diretorios e arquivos de
estado. A proposta para completar esse isolamento esta em
`scripts\FeaturesFuturas.md`.
