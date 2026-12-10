# Features Futuras

## Permitir execucao paralela de Build

O wrapper ja aceita `-OutputDirectory` e direciona os artefatos do projeto
para uma pasta separada por alvo e compilador. Os alvos ainda devem ser
executados em sequencia porque pacotes e outras dependencias podem compartilhar
diretorios de bibliotecas e arquivos `.compiled`.

As opcoes `-AllTargets` e `-AllCompilers` ja executam as combinacoes
selecionadas estritamente em sequencia. O paralelismo continua fora do escopo.

### Delphi

O script ja deriva uma raiz para cada combinacao de alvo e compilador:

```text
<OutputDirectory>\test-acbrdiversos\DELPHI29\
```

O `dcc32` ja recebe `-E` e `-N` para direcionar o executavel e as DCUs do
projeto. Para completar o isolamento:

- direcionar BPL e DCP com `-LE` e `-LN` nos alvos que geram pacotes;
- garantir que dependencias nao reutilizem DCUs produzidas por outra versao;
- manter os nomes de log unicos ja usados pelo wrapper.

O executavel de teste ja e localizado e executado na pasta controlada pelo
wrapper.

### Lazarus

O wrapper ja passa `--opt=-FE<diretorio>` ao `lazbuild`, direcionando o
executavel e os intermediarios do projeto para a pasta da combinacao de alvo e
compilador.

Para permitir paralelismo completo, os pacotes Lazarus ainda devem direcionar
seus arquivos de saida e `.compiled` para uma raiz exclusiva por execucao.

### Criterios de aceite

- Executar o DUnit com `DELPHI26` e `DELPHI29` simultaneamente sem disputa de
  DCUs, executaveis ou logs.
- Executar dois alvos Lazarus simultaneamente sem disputa de arquivos
  `.compiled`, DCUs ou executaveis.
- Preservar a execucao sequencial como comportamento padrao.

## Selecao de modo de build entregue

Cada runner de um alvo pode declarar `build_mode`. No Lazarus o script passa
`--build-mode=<modo>` ao `lazbuild`, sem depender do `.lps`; no `dcc32` aplica
os defines e as opcoes de `build_mode_options.<modo>`, cadastrados no alvo. Os
alvos de teste usam `ConsoleRelease`. Quando o MSBuild for suportado, ele
devera consumir o mesmo `build_mode` com `/p:Config=<modo>`.

## Suportar MSBuild para Delphi

Permitir MSBuild nas versoes modernas sem remover o fluxo direto pelo
`dcc32`, necessario para Delphi 7.

1. Configurar no ambiente local qual backend cada versao utiliza: `dcc32` ou
   `msbuild`.
2. Manter o caminho `.dpr` para `dcc32` e permitir um caminho `.dproj` para
   MSBuild.
3. Traduzir defines, modo, plataforma e diretorios de saida para propriedades
   MSBuild.
4. Continuar usando exclusivamente `dcc32` quando o compilador selecionado for
   Delphi 7 ou quando o alvo nao possuir `.dproj`.
5. Validar que um mesmo alvo produz resultado equivalente nos dois backends.

## Selecionar a plataforma

Adicionar uma propriedade ou parametro comum para selecionar plataformas como
`Win32` e `Win64`.

- Validar se a plataforma foi cadastrada para o alvo e compilador escolhido.
- No MSBuild, usar `/p:Platform=<plataforma>`.
- No `dcc32`, aplicar caminhos, units e opcoes correspondentes a plataforma.
- No Lazarus, traduzir a plataforma para o sistema operacional e CPU usados
  pelo projeto ou build mode.
- Incluir a plataforma nos diretorios de saida e nomes de logs.
- Preservar Win32 como comportamento atual quando nenhuma plataforma for
  informada.

## Execucao multipla entregue

O wrapper ja identifica os compiladores com ferramentas configuradas, aceita
um ou todos os alvos e um ou todos os compiladores, continua apos falhas
individuais e apresenta um resumo agregado. Uma evolucao futura pode permitir
paralelismo depois que dependencias e arquivos de estado tambem estiverem
isolados.

## Tratar combinacoes sem suporte

Atualmente o wrapper executa todas as combinacoes selecionadas e deixa o
compilador determinar se o projeto e compativel. Uma evolucao futura deve
permitir declarar ou detectar combinacoes de alvo e compilador que nao possuem
suporte.

Antes de implementar, deve ser definido se cada combinacao sem suporte sera:

- ignorada silenciosamente;
- exibida no resumo como nao aplicavel; ou
- tratada como falha de configuracao.

A solucao deve preservar a ordem dos alvos e compiladores, nao ocultar falhas
reais de configuracao e diferenciar claramente uma combinacao nao aplicavel de
um build que foi tentado e falhou.

### Criterios de aceite

- Representar o suporte sem duplicar desnecessariamente os cadastros de alvo
  ou compilador.
- Aplicar a mesma regra nas quatro formas de selecao.
- Exibir no resumo o estado definido para combinacoes nao aplicaveis.
- Documentar se combinacoes nao aplicaveis afetam o codigo agregado.
- Manter o comportamento atual quando nenhuma regra de compatibilidade estiver
  configurada.

## Diagnosticar compiladores ignorados com `-Verbose`

No modo `-AllCompilers`, entradas sem `compiler` e sem `lazbuild` preenchidos
continuam sendo ignoradas silenciosamente na execucao normal. Uma evolucao
futura pode usar o parametro comum `-Verbose` para explicar por que essas
entradas foram desconsideradas.

A mensagem de diagnostico deve identificar o compilador e informar que nenhuma
ferramenta foi configurada. Ela nao deve criar uma linha de resumo, gerar logs,
alterar o conjunto de combinacoes executadas ou mudar o codigo de saida.

### Criterios de aceite

- Sem `-Verbose`, manter a ausencia completa de mensagens para entradas vazias.
- Com `-Verbose`, emitir uma mensagem por entrada ignorada, na ordem do arquivo
  de ambiente.
- Nao emitir diagnostico para uma entrada que sera executada ou reportada como
  configuracao invalida.
- Preservar resumo, logs e codigo agregado independentemente do uso de
  `-Verbose`.
