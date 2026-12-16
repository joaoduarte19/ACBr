# Testes NFe atualizados (padrão ACBrTests)

Porte da suíte DUnitX `Testes/Dunit/ACBrNFe/Testes Gerais NFe` (commit 1bdef4033,
296 testes do `TACBrNFe`) para o padrão `ACBrTests.Util` / `ACBrTests.Runner`.
O mesmo código compila em:

- **Delphi 7** e Delphi moderno, com DUnit ou DUnitX (define `DUNITX`)
- **FPC/Lazarus**, com FPCUnit

A suíte original foi removida do repositório na ACBR-10378. O roteiro de cada
caso de teste está em `ROTEIRO.md`, nesta pasta.

## Estrutura

```
Testes/FPCUnit/ACBrNFe/Testes NFe atualizados/
  ACBrNFeAtualizadosTestCases.lpi/.lpr   projeto Lazarus
  Base/
    NFeXmlTesteHelpers.pas    classificação de bytes UTF-8/CP1252, log, pastas, DLLs
    NFeSefazMock.pas          SEFAZ simulada (OnTransmit)
    NFeTesteBase.pas          TNFeTestCase, fábrica do componente, cenários, PreencherNFe
    NFeCoberturaTypInfo.pas   cobertura de propriedades published (todos os compiladores)
    NFeCoberturaRTTI.pas      cobertura via RTTI estendida (somente Delphi 2010+)
  Testes/                     uma unit por fixture da suíte original
Testes/Dunit/ACBrNFe/Testes NFe atualizados/
  ACBrNFeAtualizadosTestCases.dpr        projeto Delphi (usa as mesmas units)
Testes/Recursos/NFe/TestesAtualizados/
  cert_teste.pfx              certificado autoassinado de teste (senha 1234)
  nfeProc_correto.xml         nfeProc assinado com cert_teste.pfx (dados fictícios)
  nfeProc_corrompido.xml      idem, com natOp/xProd em dupla codificação após assinar
```

| Suíte original (DUnitX)              | Unit nova                       |
|--------------------------------------|---------------------------------|
| uTestNFe01Componente                 | NFeComponenteTests              |
| uTestNFe02GeracaoXML                 | NFeGeracaoXMLTests              |
| uTestNFe03ManipulacaoXML             | NFeManipulacaoXMLTests          |
| uTestNFe04WebServices                | NFeWebServicesTests             |
| uTestNFe05Impressao                  | NFeImpressaoTests               |
| uTestNFe06ProtocoloMensagem          | NFeProtocoloMensagemTests       |
| uTestNFe07CoberturaPropriedades      | NFeCoberturaPropriedadesTests   |
| uTestNFe08FusoHorario                | NFeFusoHorarioTests             |
| uTestConversoes                      | NFeConversoesTests              |
| uTestXmlDocument                     | NFeXmlDocumentTests             |
| uTestFluxoNFe                        | NFeFluxoTests                   |

## Como executar

**Lazarus:** abra `ACBrNFeAtualizadosTestCases.lpi`. Pacotes requeridos:
`ACBrComum`, `ACBrDFeComum`, `ACBr_NFe`, `ACBr_NFe_DanfeFPDF`,
`ACBr_NFe_DanfeESCPOS` e `FPCUnitTestRunner`.

- Modo `Debug` (padrão): runner gráfico.
- Modo `ConsoleRelease`: define `NOGUI` e `CI`, para linha de comando.

```
lazbuild --bm=ConsoleRelease ACBrNFeAtualizadosTestCases.lpi
ACBrNFeAtualizadosTestCases.exe --all --format=plain
ACBrNFeAtualizadosTestCases.exe --suite=TTestNFeGeracaoXML --format=plain
```

**Delphi:** abra `Testes/Dunit/ACBrNFe/Testes NFe atualizados/ACBrNFeAtualizadosTestCases.dpr`.
Os fontes do ACBr precisam estar no Library Path. Os defines `NOGUI`, `CI`,
`DUNITX` e `TESTINSIGHT` funcionam como nos demais projetos ACBrTests (veja
`Testes/ACBrTests.Runner.pas`). O `.res` é versionado (mínimo, exigido pelo
`{$R *.RES}` no build por linha de comando). O `.dproj` é gerado pela IDE ao
abrir o projeto.

**Pastas e DLLs:**

- A raiz do ACBr vem da variável de ambiente `ACBR_DIR`. Sem ela, os testes
  sobem a partir da pasta do executável até encontrar `Fontes\ACBrComum\ACBr.inc`.
- O OpenSSL 3.1.3 e a LibXml2 do próprio ACBr (`DLLs\OpenSSL\3.1.3\<arq>` e
  `DLLs\LibXml2\<arq>`) são colocados no `PATH` do processo na inicialização,
  na arquitetura do executável (x86/x64). Nada é copiado.
- As saídas vão para `saida\` e `rastreio_etapas.log`, ao lado do executável.

## Conversão DUnitX → ACBrTests

| DUnitX                                      | Aqui                                                                 |
|---------------------------------------------|----------------------------------------------------------------------|
| `[TestFixture]` + `[Test]` em `public`      | `class(TTestCase)` com testes em `published` + `_RegisterTest`      |
| `[Setup]` / `[TearDown]`                    | `SetUp` / `TearDown` com `override`                                  |
| `[TestCase('nome', 'p1,p2')]`               | um método published por caso (`Metodo_p1_p2`), chamando o método parametrizado (protected) |
| `Assert.AreEqual/IsTrue/IsFalse/AreNotEqual`| `CheckEquals/CheckTrue/CheckFalse/CheckNotEquals`                   |
| `Assert.WillRaiseAny(procedure ...)`        | `VerificarExcecao(MetodoSemParametros)` (`TNFeTestCase`)            |
| `Assert.WillRaiseWithMessage(...)`          | `VerificarExcecao(Metodo, TrechoDaMensagem)`; verifica que a mensagem **contém** o trecho |
| `[Ignore]` (impressora do Windows)          | `{$IFDEF TESTE_IMPRESSORA}`                                          |
| `TEncoding`, `RawByteString`, `TBytes`      | bytes em `AnsiString` + conversões CP1252/UTF-8 próprias (`NFeXmlTesteHelpers`) |
| Literais acentuados (fonte UTF-8)           | fonte em CP1252 + `ACBrStr(...)`, como no restante do ACBr          |

Na DUnitX, uma instância da fixture serve todos os testes. Em DUnit e FPCUnit,
cada método tem a própria instância. No FPC os resultados batem com os da suíte
original, e não apareceu dependência de estado entre testes.

## Diferenças por compilador

**Quantidade de testes:**

| Compilador            | Testes | Fora da contagem                                              |
|-----------------------|-------:|---------------------------------------------------------------|
| Delphi 2010+          | 295    | 1: impressora (`TESTE_IMPRESSORA`)                            |
| Delphi 2009           | 290    | + 5: cobertura RTTI da NF-e (exige RTTI estendida)            |
| FPC/Lazarus           | 290    | idem Delphi 2009                                              |
| Delphi 7              | 289    | + 1: grupo 15 (texto fora do CP1252)                          |

- **Cobertura de propriedades (fixture 07).** As classes de dados da NF-e
  (`TNFe`, `TIde`...) só têm propriedades `public`, que a RTTI clássica
  (TypInfo) não enxerga.
  - `Configuracoes_GravarIni_LerIni` usa TypInfo em todos os compiladores e
    só cobre propriedades `published` (65 no FPC). Na suíte original, a RTTI
    estendida cobria também as `public`. Por isso a perda de
    `WebServices.ResourceName` (`public`) no `GravarIni`, registrada no
    ROTEIRO.md §4, não é detectada: o teste passa aqui e falha na suíte
    original. Na ACBR-10380 decidiu-se não persistir ResourceName: é parâmetro
    do código (nome do recurso embutido), não configuração do usuário.
  - `NFe_GerarNFeIni_*` e `NFe_GerarJSON_*` só existem no Delphi 2010+.
  - `NFref_PorTipo` usa RTTI estendida no Delphi 2010+ e, nos demais
    compiladores, uma lista explícita dos campos de `TNFrefCollectionItem`
    (atualize `ListarNFref` se a classe ganhar campos).
  - Correção em relação à suíte original: o filtro RTTI do `NFref_PorTipo`
    também ignorava o caminho pai `NFe.Ide`. A varredura não chegava ao NFref,
    a lista esperada saía vazia e o teste passava sem comparar nada. Agora o
    filtro deixa `NFe.Ide` passar, e o teste falha se a lista vier vazia.
- **FPC (`USE_UTF8`):** a string nativa já é UTF-8, então algumas limitações do
  Delphi não existem e o resultado esperado muda:
  - `NativeStringToUTF8` aplicado duas vezes não gera dupla codificação.
  - `ConverteXMLtoUTF8` com UTF-8 sem declaração não corrompe o texto.
  - `ConverteXMLtoNativeString` mantém a declaração XML
    (`{$IfNDef FPC}` em `ACBrUtil.XMLHTML`).
  - O anti-padrão "memo Unicode" (E7) não duplica a codificação.
  - O grupo 15 (texto fora do CP1252) é preservado no XML.
- **Delphi 7:** o grupo 15 não é compilado, porque a string nativa é CP1252.

## Falhas esperadas

**Defeitos do ACBr já documentados no ROTEIRO.md (§4).** Falham até a correção:
Os 4 testes de
fuso (`Regerar_*`, `Assinar_NotaCarregadaDeOutroFuso_*`, `IdaEVolta_PreservaOffset_INI/JSON`), em reavaliação na ACBR-10385; ver ROTEIRO.md.

`Autorizacao_ComMensagemSEFAZ_Acentuada_120_C`, também listado no ROTEIRO.md,
já passa: a correção "ACBr 10300" incluiu o cStat 120 em `ACBrNFe.RetConsSit.pas`.
`DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo_120/150` também passam desde a
ACBR-10384 (`ManterProtocolo` passou a aceitar os cStat 120 e 150).
`GravarStream_Evento` passa desde a ACBR-10383 (`GravarStream` aplica as opções e a versão do
serviço de evento e grava o XML em UTF-8).
`M10`/`M11` e os 3 `NFe_GerarNFeIni_*` passam desde a ACBR-10380 (INI passou a gravar
`Retirada` completa, `vAFRMM` fora da via marítima, `refDFeAnt`, `gMono` e `gTribCompraGov`).

**Cobertura RTTI dos dados da NF-e (somente Delphi 2010+).** Os 5 testes
`NFe_GerarNFeIni_*` e `NFe_GerarJSON_*` passam desde as ACBR-10380 (INI) e ACBR-10381 (JSON).
A cobertura não preenche os dois lados de um choice do schema: ignora `vCredPresCondSus`
em `gCredPresOper` (choice com `vCredPres`) e `qBCProd`/`vAliqProd` em `PISST`/`COFINSST`
(choice com `vBC` + alíquota).

**Defeitos do ACBr no NFref, corrigidos na ACBR-10382.** Ficaram visíveis depois da
correção do falso positivo, não dependiam do compilador e os 3 testes passam desde então:

- `NFref_PorTipo_*_RefNFP`: `ACBrNFe.XmlReader` lê `RefNFP.modelo` (string)
  como inteiro, e `'04'` vira `'4'`.
- `NFref_PorTipo_INI_RefECF`: `ACBrNFe.IniWriter` grava `modelo`, mas o
  `IniReader` lê `mod`/`ModECF`.

**Corrigido (ACBR-10386):** `F03_ArquivoISO88591`, que falhava só no FPC.
`ConverteXMLtoNativeString` não convertia XML ISO-8859-1 no FPC, e o libxml2
recebia bytes CP1252 ("Input is not proper UTF-8").

## Validação

| Compilador                            | Testes | Falhas | Erros | Base   |
|---------------------------------------|-------:|-------:|------:|--------|
| Lazarus 4.4 e 4.6 (FPC 3.2.2, i386)   | 290    | 12     | 1     | r49521 |
| Lazarus 4.6 (FPC 3.2.2, i386)         | 290    | 12     | 1     | r49700 |
| Lazarus trunk (FPC 3.3.1, i386)       | 290    | 12     | 1     | r49700 |
| Delphi 12 Athens (DUnit, Win32)       | 295    | 17     | 0     | r49700 |
| Delphi 10.3 Rio (DUnit, Win32)        | 295    | 17     | 0     | r49521 |
| Delphi 7 (DUnit)                      | —      | —      | —     | pendente |

Todas as falhas e erros são os listados acima. O erro do FPC é o
`F03_ArquivoISO88591` (exceção do libxml2). A lista é idêntica entre os
Lazarus e entre os Delphi. Na mesma base, a suíte DUnitX original dá 15
falhas no Delphi 12 e 10.3. Em relação à convertida, ela tem a falha de
`Configuracoes_GravarIni_LerIni` (`ResourceName`) e não tem as 3 do NFref (falso
positivo). O Delphi 7 e o modo `DUNITX` ainda não foram compilados.

Observações sobre a r49700:

- O `Exemplos/ACBrDFe/Schemas/NFe/DFeTiposBasicos_v1.00.xsd` da r49699 usa o
  tipo `TDataRTC` (em `dPerda`), que não está definido em nenhum XSD da pasta.
  Com ele, todos os testes que validam o schema de uma NF-e com RTC falham
  (24 erros e 24 falhas a mais no FPC). A validação acima usou o XSD da r49698.
- `ValidarRegrasdeNegocios_55_*` passou a usar a data atual: a data fixa das
  fixtures (10/11/2026) disparava as rejeições 228 e 505 depois de 30 dias.

Para compilar o `.dpr` por linha de comando, os caminhos de unit precisam
incluir as pastas de `Fontes` usadas pela NF-e (ACBrDFe, ACBrNFe, DANFE,
OpenSSL, LibXml2, PosPrinter...).
