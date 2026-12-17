# Testes NFe atualizados

Suíte de testes do `TACBrNFe` no padrão `ACBrTests.Util` / `ACBrTests.Runner`. Cobre geração,
leitura, assinatura, validação, INI/JSON, serviços da SEFAZ (simulados), impressão, fuso horário e
conversões de texto. O mesmo código compila no Delphi 7, nos Delphi recentes (DUnit) e no
FPC/Lazarus (FPCUnit).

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
  Testes/                     uma unit por fixture (ver "Casos de teste")
Testes/Dunit/ACBrNFe/Testes NFe atualizados/
  ACBrNFeAtualizadosTestCases.dpr        projeto Delphi (usa as mesmas units)
Testes/Recursos/NFe/TestesAtualizados/
  cert_teste.pfx              certificado autoassinado de teste (senha 1234)
  nfeProc_correto.xml         nfeProc assinado com cert_teste.pfx (dados fictícios)
  nfeProc_corrompido.xml      idem, com natOp/xProd em dupla codificação após assinar
```

Os casos parametrizados são um método published por caso, com o sufixo `_<cenário>` (ex.:
`Validar_Schema_55_RTC_INT_NCF`). Exceções esperadas usam `VerificarExcecao` (`TNFeTestCase`), que
confere se a mensagem **contém** o trecho informado. Os literais acentuados ficam em CP1252 com
`ACBrStr(...)`, como no restante do ACBr.

## Como executar

**Lazarus:** abra `ACBrNFeAtualizadosTestCases.lpi`. Pacotes requeridos: `ACBrComum`,
`ACBrDFeComum`, `ACBr_NFe`, `ACBr_NFe_DanfeFPDF`, `ACBr_NFe_DanfeESCPOS` e `FPCUnitTestRunner`.

- Modo `Debug` (padrão): runner gráfico.
- Modo `ConsoleRelease`: define `NOGUI` e `CI`, para linha de comando.

```
lazbuild --bm=ConsoleRelease ACBrNFeAtualizadosTestCases.lpi
ACBrNFeAtualizadosTestCases.exe --all --format=plain
ACBrNFeAtualizadosTestCases.exe --suite=TTestNFeGeracaoXML --format=plain
```

**Delphi:** abra `Testes/Dunit/ACBrNFe/Testes NFe atualizados/ACBrNFeAtualizadosTestCases.dpr`, com
os fontes do ACBr no Library Path. Os defines `NOGUI`, `CI` e `TESTINSIGHT` funcionam como nos
demais projetos ACBrTests (veja `Testes/ACBrTests.Runner.pas`). O `.res` é versionado, porque o
`{$R *.RES}` o exige no build por linha de comando. O `.dproj` é gerado pela IDE. Para compilar
por linha de comando, os caminhos de unit precisam incluir as pastas de `Fontes` usadas pela NF-e
(ACBrDFe, ACBrNFe, DANFE, OpenSSL, LibXml2, PosPrinter...).

**Pastas e DLLs:**

- A raiz do ACBr vem da variável de ambiente `ACBR_DIR`. Sem ela, os testes sobem a partir da pasta
  do executável até encontrar `Fontes\ACBrComum\ACBr.inc`.
- O OpenSSL 3.1.3 e a LibXml2 do próprio ACBr (`DLLs\OpenSSL\3.1.3\<arq>` e `DLLs\LibXml2\<arq>`)
  são colocados no `PATH` do processo na inicialização, na arquitetura do executável (x86/x64).
  Nada é copiado.
- As saídas vão para `saida\` e `rastreio_etapas.log`, ao lado do executável.

## Cenários

`PreencherNFe` (`Base/NFeTesteBase.pas`) monta uma NF-e completa. O cenário é identificado por um
código, que também é o sufixo dos métodos parametrizados:

`<modelo>_<RTC|SemRTC>_<INT|IES|EXT>_<CF|NCF>[_ENT][_RET]`

| Parte | Significado | Efeito no XML |
|---|---|---|
| `55` / `65` | NF-e / NFC-e | `<mod>`, QR-Code e `infNFeSupl` na NFC-e |
| `RTC` / `SemRTC` | com/sem Reforma Tributária (NT 2025.002) | `<IBSCBS>`, `<IBSCBSTot>`, `cMunFGIBS`, `vItem`, `vNFTot` |
| `INT` | operação interna (idDest=1) | CFOP 5102, ICMS 18% |
| `IES` | interestadual (idDest=2) | CFOP 6102/6108, destinatário MG, ICMS 12% |
| `EXT` | exportação (idDest=3) | CFOP 7102, `idEstrangeiro`, `<exporta>`, ICMS CST 41 |
| `CF` / `NCF` | consumidor final ou não | `indFinal`, DIFAL `<ICMSUFDest>` quando IES+CF |
| `ENT` | endereço de entrega | `<entrega>` |
| `RET` | endereço de retirada | `<retirada>` |

O emitente é sempre de SP (cUF 35). Todos os cenários de NF-e incluem transportadora, volumes,
cobrança (fatura e duplicata), pagamento, informações complementares, `obsCont` e `infRespTec`. Os
campos de texto recebem caracteres especiais (`TXT_ESPECIAL`):

```
Ação & Cia <Ltda> "aspas" 'apóstrofo' nº 1º/2ª - São João D'Ávila ÀÈÌÒÙ âêîôû äëïöü ñÑ çÇ ãõ ÃÕ ¹²³ ½ ©®
```

> O schema da SEFAZ só aceita caracteres Latin-1 (padrão `[!-ÿ]`). `€ – — ™ • …` existem no
> CP1252, mas são rejeitados na validação. Há um teste específico para isso.

## Casos de teste

Nas tabelas, `/` separa métodos irmãos e `_*` indica o conjunto de métodos parametrizados.

### `NFeComponenteTests` (`TTestNFeComponente`): métodos utilitários e pré-condições

| Caso | Método(s) | Verifica |
|---|---|---|
| GetNomeModeloDFe_NFe / _NFCe | `GetNomeModeloDFe` | `NFe` / `NFCe` |
| GetNameSpaceURI_PortalFiscal | `GetNameSpaceURI` | namespace oficial |
| CstatConfirmada_* (4 casos) | `CstatConfirmada` | 100/150 = True; 204/302 = False |
| CstatProcessado_* (7 casos) | `CstatProcessado` | 100/120/150 = True; 110/301/302/204 = False |
| CstatCancelada_* (5 casos) | `CstatCancelada` | 101/135/151/155 = True; 100 = False |
| EhAutorizacao_NFe400_SP | `EhAutorizacao` | layout 4.00 |
| LerVersaoDeParams_Autorizacao_400 / LerServicoDeParams_RetornaURLHomologacaoSP | `LerVersaoDeParams`, `LerServicoDeParams` | versão 4.00 e URL de homologação SP |
| IdentificaSchema_NFe_Evento_Inutilizacao | `IdentificaSchema` | NFe, inutilização, cancelamento, CC-e |
| GerarNomeArqSchema_Autorizacao / GerarNomeArqSchemaEvento_CCe | `GerarNomeArqSchema`, `GerarNomeArqSchemaEvento` | `nfe_v4.00.xsd`, `e110110_v1.00.xsd` |
| AjustarVersaoQRCode_NFe400 | `AjustarVersaoQRCode` | 4.00 → mínimo `veqr100` (`veqr200` mantido); 3.10 → `veqr000` |
| GetURLConsultaNFCe_SPHomologacao / GetURLQRCode_NFCe_ContemChave | `GetURLConsultaNFCe`, `GetURLQRCode` | URL SP; QR-Code com chave e `p=` |
| GerarChaveContingencia_FSDA | `GerarChaveContingencia` | 36 dígitos |
| SetStatus_DisparaOnStatusChange | `SetStatus`, `Status`, `OnStatusChange` | evento disparado |
| Gravar_ArquivoUTF8ComDeclaracao | `TACBrDFe.Gravar` | UTF-8 com declaração, `ConteudoEhUTF8` True/False |
| Enviar_SemNotas_GeraExcecao / Enviar_MaisDe50Notas_GeraExcecao | `Enviar` | exceção |
| EnviarEvento_SemEventos_GeraExcecao / Cancelamento_SemNotas_GeraExcecao | `EnviarEvento`, `Cancelamento` | exceção |
| Imprimir*PDF_SemDANFE_GeraExcecao / EnviarEmail_SemACBrMail_GeraExcecao | `ImprimirEventoPDF`, `ImprimirInutilizacaoPDF`, `ImprimirPDF`, `EnviarEmail` | exceção |

### `NFeGeracaoXMLTests` (`TTestNFeGeracaoXML`): criação de XML por cenário

| Caso | Cenários | Verifica |
|---|---|---|
| GerarXML_EstruturaDoCenario_* | 13 | grupos presentes/ausentes conforme o cenário (IBSCBS, entrega, retirada, exporta, ICMSUFDest, idDest, indFinal, transporta, cobr, pag, infRespTec) e declaração UTF-8 |
| GerarXML_TextoEspecialPreservado_* | 5 | `XMLOriginal` em UTF-8 correto; recarregar preserva todos os campos de texto |
| ChaveDeAcesso_DigitoVerificador_* | 4 | 44 dígitos, cUF, CNPJ, modelo, DV (`GerarDigito`) e `Ide.cDV` |
| Assinar_AssinaturaValidaETextoPreservado_* | 6 | `XMLAssinado` em UTF-8, `<Signature>`, `VerificarAssinatura` |
| Validar_Schema_* | 6 | `Validar` contra os XSD oficiais (`Exemplos/ACBrDFe/Schemas/NFe`) |
| ValidarRegrasdeNegocios_* | 4 | `TNotasFiscais.ValidarRegrasdeNegocios` e `NotaFiscal.ValidarRegrasdeNegocios`, com a data atual (uma data fixa dispara as rejeições 228 e 505 depois de 30 dias) |
| NFCe_Assinar_GeraQRCodeEUrlChave | NFC-e | `infNFeSupl`, `qrCode`, `urlChave` |
| RetirarAcentos_True_RemoveAcentosDoXML | — | XML sem acentos com `RetirarAcentos = True` |
| CaracteresReservados_SaoEscapadosNoXML | — | `&` → `&amp;`, `<` → `&lt;` |
| NotasFiscais_GerarNFe_GeraTodas | 3 notas | `GerarNFe`, chaves distintas |
| NotaFiscal_GerarTXT_ComACBrXmlDocument_RetornaVazio | — | comportamento documentado (ver "Comportamentos documentados") |
| Validar_SimbolosCP1252ForaDoLatin1_RejeitadosPeloSchema | — | schema rejeita `€ –` |
| NotaFiscal_Alertas_CampoAcimaDoTamanho / NotaFiscal_CalcularNomeArquivoCompleto / NotaFiscal_NumID_IgualChave | — | `Alertas` (natOp > 60), nome do arquivo, chave = `infNFe.ID` |

### `NFeManipulacaoXMLTests` (`TTestNFeManipulacaoXML`): ida e volta de todos os métodos de XML

Cada método recebe uma NF-e com `TXT_ESPECIAL`. O resultado é recarregado num componente **novo** e
comparado campo a campo (`CompararCampos`). Os bytes produzidos também são classificados
(`UTF-8 CORRETO`, `UTF-8 DUPLO`, `ANSI/CP1252`).

| Caso | Caminho testado |
|---|---|
| M01_GerarXML_LoadFromString | `GerarXML` → `LoadFromString` |
| M02_GravarXML_LoadFromFile | `NotaFiscal.GravarXML` → `LoadFromFile` (+ `NomeArq`) |
| M03_NotasFiscais_GravarXML_LoadFromFile | `TNotasFiscais.GravarXML` → `LoadFromFile` |
| M04_GravarStream_LoadFromStream | `GravarStream` → `LoadFromStream` |
| M05_Assinar_XMLAssinado_LoadFromString | `Assinar` → `XMLAssinado` → `LoadFromString` + assinatura válida |
| M06_Assinar_GravarXML_LoadFromFile_AssinaturaValida | `Assinar` → `GravarXML` → `LoadFromFile` + `VerificarAssinatura` |
| M07_PropriedadeXML_Setter / M08_LerXML / M09_PropriedadeXMLOriginal_Setter | setter `XML`, `LerXML`, setter `XMLOriginal` (sem reconversão) |
| M10_GerarNFeIni_LoadFromIni / M11_NotasFiscais_GerarIni_LoadFromIni | `GerarNFeIni` / `GerarIni` → arquivo → `LoadFromIni` |
| M12_GerarJSON_LoadFromJSON | `GerarJSON` → `LoadFromJSON` |
| M13_LoadFromString_AGerarNFe_Regenera / M14_LoadFromFile_AGerarNFe_Regenera | `LoadFromString` / `LoadFromFile` com `AGerarNFe = True` (XML regenerado idêntico) |
| M15_GravarTXT | `GravarTXT` |
| M16_TACBrNFe_Gravar | `TACBrNFe.Gravar` (uma única declaração) |
| F01_ArquivoUTF8ComBOM / F02_ArquivoUTF8SemDeclaracao / F03_ArquivoISO88591 / F04_StringNativaSemDeclaracao | entrada UTF-8 com BOM, UTF-8 sem declaração, ISO-8859-1, string nativa |
| F05_LoteComVariasNFe | lote `enviNFe` com 2 NF-e (`LoadFromString` separa as notas) |
| F06_NfeProcAutorizado_GravarELer | nfeProc autorizado (mock) → `GravarXML` → `LoadFromFile` → `procNFe.xMotivo` e assinatura |
| F07_XMLsAnexados_CorretoECorrompido | `nfeProc_correto.xml` (assinatura válida) e `nfeProc_corrompido.xml` (assinatura inválida) |
| F08_EncadeamentoRepetido_SemDegradacao | 5 ciclos carregar → gravar → recarregar sem degradação |
| C01_Add_Insert_Clear_Count | `Add`, `Insert`, `Clear`, `Count`, `GetNamePath` |
| G_GrupoDeCaracteres_IdaEVoltaCompleta_1 a _15 | grupos de caracteres em XML + INI + JSON + assinatura: agudos, til, cedilha, circunflexo, crase, trema, ñ, `&`, `< >`, aspas, apóstrofo, ordinais, símbolos CP1252, sobrescritos, fora do CP1252 (o 15 não existe no Delphi 7) |

### `NFeWebServicesTests` (`TTestNFeWebServices`): serviços da SEFAZ (simulados)

A SEFAZ simulada (`Base/NFeSefazMock.pas`) responde a todos os serviços da NF-e/NFC-e pelo evento
`TACBrNFe.OnTransmit`, no layout oficial. Nenhum teste acessa a rede.

| Caso | Método(s) | Verifica |
|---|---|---|
| StatusServico | `WebServices.StatusServico.Executar` | cStat 107, `xMotivo` nativo com acento |
| Enviar_Sincrono_Autorizada_* (4 cenários) | `Enviar(lote, False, True)` | requisição em UTF-8, `Confirmada`, `Processada`, nProt, `Msg`, nfeProc com uma declaração, assinatura |
| Enviar_Assincrono_Autorizada | `Enviar(lote, False, False)` | sequência Autorização → RetAutorização, recibo |
| Enviar_Rejeicao_NaoConfirma | `Enviar` | exceção com `xMotivo`; não vira nfeProc |
| Enviar_Denegada_NaoConfirmaNemProcessa | `Enviar` | exceção; cStat 302 |
| Enviar_DigestDivergente_GeraExcecao | `Enviar` + `ValidarDigest` | exceção |
| Enviar_FalhaHTTP_GeraExcecao | `Enviar` | exceção |
| Enviar_RespostaSemDeclaracao | `Enviar` | retorno sem `<?xml?>` |
| Enviar_xMotivoComEntidades | `Enviar` assíncrono | `&amp; &lt; &#231;` decodificados corretamente |
| Enviar_SalvaArquivosDeEnvioERetorno | `Enviar` + `Arquivos.Salvar` | `env-lot`, `rec`, nfeProc gravados em UTF-8 |
| Consultar_PorChave | `Consultar(chave)` | cStat, protocolo |
| Consultar_NotaNaoAutorizada_RetornoDoMetodo_217 / _302 | `Consultar`, `WebServices.Consulta.Executar` | cStat 217/302; `Executar` = False; `Consultar` devolve True |
| Consultar_NotaCarregada_AtualizaNfeProc | `Consultar` | `XMLOriginal` vira nfeProc em UTF-8 |
| Cancelamento_GeraEventoEVinculaNFe | `Cancelamento` | Consulta + Evento, `xJust` acentuado |
| EnviarCartaCorrecao_TextoAcentuado | `EnviarCartaCorrecao` | `xCorrecao` com acentos e `&` escapado |
| EnviarEvento_ManifestacaoDestinatario | `EnviarEvento` | tpEvento 210240, AN (cOrgao 91) |
| Inutilizar | `Inutilizar` | cStat 102, protocolo |
| ConsultaCadastro_NomeAcentuado | `WebServices.ConsultaCadastro` | `xNome` e `xMun` com acentos |
| DistribuicaoDFePorUltNSU / DistribuicaoDFePorNSU / DistribuicaoDFePorChaveNFe | `DistribuicaoDFe*` | docZip gzip/base64, `resNFe.xNome` acentuado |
| AdministrarCSC_NFCe | `AdministrarCSC` | UF AM, cStat 150 |
| ObterListaChaves_NFCeSP / ObterDownloadXml_NFCeSP | `ObterListaChaves`, `ObterDownloadXml` | NFC-e SP |
| GravarStream_Evento | `TACBrNFe.GravarStream` | XML do evento igual ao enviado: opções do componente, versão do serviço e UTF-8 |

### `NFeImpressaoTests` (`TTestNFeImpressao`): DANFE e eventos

Impressão sem impressora: DANFE FPDF (PDF em arquivo e em stream) e ESC/POS gravado em arquivo.

| Caso | Método(s) | Verifica |
|---|---|---|
| NFe_ImprimirPDF_Arquivo_* (3 cenários) | `NotasFiscais.ImprimirPDF` (FPDF) | `%PDF`, `%%EOF`, tamanho |
| NFe_ImprimirPDF_Stream / NFe_NotaFiscal_ImprimirPDF_Stream | `ImprimirPDF(AStream)` | PDF em stream |
| NFe_ImprimirPDF_NfeProcAutorizado / NFe_ImprimirPDF_XMLAnexadoCorreto | `ImprimirPDF` | DANFE de nfeProc e de `nfeProc_correto.xml` |
| NFe_ImprimirEventoPDF_Cancelamento / NFe_ImprimirEventoPDF_CCe | `ImprimirEventoPDF` | PDF do evento |
| NFe_ImprimirResumidoPDF_FPDFNaoImplementa / NFe_ImprimirInutilizacaoPDF_FPDFNaoImplementa | — | FPDF não implementa (exceção documentada) |
| NFCe_ImprimirPDF_FPDF | `ImprimirPDF` (TACBrNFCeDANFeFPDF) | PDF da NFC-e |
| NFCe_ESCPOS_Imprimir_EmArquivo / NFCe_ESCPOS_ImprimirResumido_EmArquivo / NFCe_ESCPOS_ImprimirCancelado_EmArquivo | `Imprimir`, `ImprimirResumido`, `ImprimirCancelado` | ESC/POS gravado em arquivo |
| NFe_Imprimir_ImpressoraWindows | `Imprimir` | só compilado com o define `TESTE_IMPRESSORA`: executar manualmente |

### `NFeProtocoloMensagemTests` (`TTestNFeProtocoloMensagem`): protocolo 100/120/150 com mensagem da SEFAZ

A SEFAZ pode devolver no `<protNFe>` uma mensagem ao contribuinte (`cMsg`/`xMsg`). O mock envia um
`xMsg` com acentos e entidades (`&amp;`, `&lt;SEFAZ&gt;`). Sufixos: `_S` síncrono, `_A` assíncrono,
`_C` consulta.

| Caso | Modos | Verifica |
|---|---|---|
| Autorizacao_ComMensagemSEFAZ_Acentuada_<cStat>_<modo> | 100/120/150 × S, A, C (9 casos) | `Confirmada`, `Processada`, `cStat`, `procNFe.xMotivo/cMsg/xMsg` nativos; nfeProc com `<xMsg>` escapado, UTF-8 correto, uma declaração; assinatura |
| Autorizacao_ComMensagem_GravarERecarregar_120_S / _120_A | 120 × S/A | `GravarXML` → `LoadFromFile`: cStat, cMsg, xMsg, xMotivo, campos da NF-e e assinatura |
| Autorizacao120_SemMensagem_NaoGeraTagXMsg | — | sem `cMsg` no retorno, o nfeProc não tem `<xMsg>` |
| Autorizacao120_DANFE_PDF | — | DANFE FPDF de nota com cStat 120 |
| DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo_100 / _120 / _150 | `ManterProtocolo` (FPDF) | nota em contingência (FS-DA) autorizada imprime o protocolo no DANFE |

### `NFeCoberturaPropriedadesTests` (`TTestNFeCoberturaPropriedades`): cobertura de propriedades (INI/JSON)

O motor de cobertura percorre as propriedades graváveis, inclusive objetos aninhados e coleções
(adiciona um item via `New`). Preenche cada uma com um valor diferente do padrão (texto com
acento, CNPJ/CPF válidos, números, datas, enums, boolean) e depois compara a lista "caminho=valor".
Propriedades novas no ACBr entram no teste automaticamente.

| Caso | Fluxo | Critério |
|---|---|---|
| Configuracoes_GravarIni_LerIni_TodasPropriedades | propriedades de `Configuracoes` (Geral, WebServices, Certificados, Arquivos, RespTec) → `GravarIni` → arquivo → componente novo → `LerIni` | todas preservadas |
| NFe_GerarNFeIni_LoadFromIni_TodasPropriedades_* (3 cenários) | cenário completo + todas as propriedades vazias preenchidas → `GerarNFeIni` → arquivo → `LoadFromIni` | todas as **aplicáveis** preservadas (somente Delphi 2010+) |
| NFe_GerarJSON_LoadFromJSON_TodasPropriedades_* (2 cenários) | idem com `GerarJSON` / `LoadFromJSON` | idem (somente Delphi 2010+) |
| NFref_PorTipo_<INI\|JSON>_<tipo> (12 casos) | uma nota referenciada de cada tipo (refNFe, refNFeSig, refCTe, RefNF, RefNFP, RefECF) × INI/JSON | todos os campos do NFref; falha se a lista de campos vier vazia |

- **Motores:** `Base/NFeCoberturaTypInfo.pas` enxerga só propriedades `published` e roda em todos
  os compiladores. `Base/NFeCoberturaRTTI.pas` usa RTTI estendida e só existe no Delphi 2010+. As
  classes de dados da NF-e (`TNFe`, `TIde`...) só têm propriedades `public`, por isso os testes
  `NFe_*` exigem o Delphi 2010+.
- **`Configuracoes_GravarIni_LerIni`** usa TypInfo e cobre só as propriedades `published` (65 no
  FPC). `WebServices.ResourceName` (`public`) não é gravado no INI de propósito: é parâmetro do
  código (nome do recurso embutido), não configuração do usuário.
- **`NFref_PorTipo`** usa RTTI estendida no Delphi 2010+. Nos demais compiladores, usa a lista
  explícita de campos de `TNFrefCollectionItem` em `ListarNFref`: atualize-a se a classe ganhar
  campos.
- **O que é "aplicável":** o XML oficial é a referência. Uma propriedade é aplicável ao cenário
  quando sobrevive a `GerarXML` → `LoadFromString`. Campos que dependem de outro CST (ex.:
  `vICMSST` com CST 00) não vão para o XML e ficam como `NAO_APLICAVEL`. O INI e o JSON precisam
  preservar tudo o que o XML preserva.
- **Fora da comparação:** a chave e os campos que a compõem, a assinatura, o QR-Code e o `procNFe`
  (o protocolo é saída da SEFAZ e é coberto em `NFeProtocoloMensagemTests`).
- **Choices do schema:** a cobertura não preenche os dois lados de um choice. Ignora
  `vCredPresCondSus` em `gCredPresOper` (choice com `vCredPres`) e `qBCProd`/`vAliqProd` em
  `PISST`/`COFINSST` (choice com `vBC` + alíquota).

Relatórios CSV em `saida/cobertura/`, ao lado do executável, com os status PRESERVADA, PERDIDA,
ALTERADA, NAO_APLICAVEL e SO_NO_INI/SO_NO_JSON.

### `NFeFusoHorarioTests` (`TTestNFeFusoHorario`): offset em dhEmi, dhSaiEnt, dhEvento e dhRecbto

Na **geração**, o offset vem do `TimeZoneConf` global, copiado de
`Configuracoes.WebServices.TimeZoneConf` em `NotaFiscal.GerarXML`, em três modos: `tzSistema`
(fuso do Windows), `tzPCN` (pela UF) e `tzManual` (`TimeZoneStr`). Na **leitura**, `ParseDataHora`
descarta o offset, e o objeto guarda só a hora de relógio. Os testes com `tzSistema` assumem o
Windows em -03:00.

| Caso | Verifica |
|---|---|
| Sistema_UsaFusoDoWindows | `dhEmi` com o offset do Windows |
| PorUF_OffsetDaUF_<UF>_<cUF>_<offset> (11 UFs) | SP/RJ/DF/PA/RS −03:00; AM/MS/MT/RO/RR −04:00; AC −05:00 (`dhEmi` e `dhSaiEnt`) |
| Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_* (6 offsets) | `dhEmi`/`dhSaiEnt` com o `TimeZoneStr` configurado; a hora de relógio não muda |
| Manual_TimeZoneStrAntesDoModo_EhDescartado | `TimeZoneStr` atribuído antes de `ModoDeteccao := tzManual` é **descartado** |
| Manual_TimeZoneStrInvalido_GeraExcecao_* (4 casos) | formatos inválidos geram exceção |
| PorUF_HorarioDeVerao_* (5 casos) | horário de verão até 2018 (SP −02:00, MS −03:00), extinto desde 2019 |
| Leitura_GuardaHoraDeRelogioEDescartaOffset | `Ide.dEmi` guarda 10:00 de `10:00:00-05:00`, sem converter |
| Leitura_XMLOriginalPreservaOffset | sem regerar, `XMLOriginal` mantém o offset e a assinatura |
| Regerar_LoadFromStringAGerarNFe_PreservaOffset / Assinar_NotaCarregadaDeOutroFuso_PreservaOffset | ao regerar ou assinar, o offset deve continuar o do XML original (falha conhecida, ver "Falhas conhecidas") |
| IdaEVolta_PreservaOffset_INI / _JSON | o offset do `dhEmi` sobrevive a Gerar/Load (falha conhecida) |
| Protocolo_dhRecbtoComOffsetDaSEFAZ_PreservadoNoNfeProc | nfeProc mantém o `dhRecbto` da SEFAZ com o offset dela |
| Evento_dhEventoUsaOffsetDoComponente | evento usa o fuso do próprio componente, mesmo depois de outro componente gerar em outro fuso |
| DoisComponentes_OffsetsIndependentes | componentes com fusos diferentes não interferem um no outro |

### Conversões de texto: `NFeConversoesTests`, `NFeXmlDocumentTests` e `NFeFluxoTests`

Cobrem as rotinas de conversão UTF-8/CP1252 e protegem contra a dupla conversão UTF-8 no XML:

- `NFeConversoesTests` (`TTestRotinasConversao`): `XmlEhUTF8`, `ConverteXMLtoUTF8`,
  `ConverteXMLtoNativeString`, `NativeStringToUTF8`/`UTF8ToNativeString`, `RemoverDeclaracaoXML`,
  `TACBrDFe.Gravar` e `TProcDFe` de todos os DFe (`TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_*`,
  8 casos). Os testes `Limitacao_*` registram limitações conhecidas das rotinas.
- `NFeXmlDocumentTests` (`TTestACBrXmlDocument`): `TACBrXmlDocument` com acentos (`Content`,
  atributos, `Xml`, `OuterXml`, `InnerXml`, `SetContent`).
- `NFeFluxoTests` (`TTestFluxoNFe`): rastreiam cada etapa do fluxo, numeradas no nome do teste: E1
  Load, E2 Assinar, E3 Envio, E4 Retorno, E5 `Items[i]`/`XMLOriginal`, E6 arquivo, E7 banco, E8
  assinatura do nfeProc. `Rastreio_FluxoCompleto` percorre todas. Detalhes em
  `rastreio_etapas.log`, ao lado do executável.

## Matriz de cobertura de métodos

Legenda: 01 `NFeComponenteTests`, 02 `NFeGeracaoXMLTests`, 03 `NFeManipulacaoXMLTests`,
04 `NFeWebServicesTests`, 05 `NFeImpressaoTests`.

| Classe | Método | Coberto em |
|---|---|---|
| TACBrNFe | Enviar (Int64 e String) | 01, 04, 05 |
| | Cancelamento | 01, 04, 05 |
| | Consultar | 04 |
| | EnviarCartaCorrecao | 04 |
| | EnviarEvento | 01, 04, 05 |
| | Inutilizar | 04, 05 |
| | DistribuicaoDFe / PorUltNSU / PorNSU / PorChaveNFe | 04 |
| | AdministrarCSC | 04 |
| | ObterDFe / ObterListaChaves / ObterDownloadXml | 04 |
| | ImprimirEventoPDF | 01, 05 |
| | ImprimirInutilizacaoPDF | 01, 05 |
| | GravarStream | 04 |
| | EnviarEmail | 01 (pré-condição) |
| | GetNomeModeloDFe, GetNameSpaceURI, EhAutorizacao | 01 |
| | CstatConfirmada / CstatProcessado / CstatCancelada | 01 |
| | LerServicoDeParams, LerVersaoDeParams | 01 |
| | AjustarVersaoQRCode, GetURLConsultaNFCe, GetURLQRCode | 01 |
| | IdentificaSchema, GerarNomeArqSchema, GerarNomeArqSchemaEvento | 01 |
| | GerarChaveContingencia, SetStatus | 01 |
| | Gravar (TACBrDFe) | 01, 03 |
| TNotasFiscais | Add, Insert, Clear, GetNamePath | 03 |
| | GerarNFe, Assinar, Validar, VerificarAssinatura, ValidarRegrasdeNegocios | 02, 03 |
| | LoadFromFile / Stream / String / Ini / JSON | 02, 03 |
| | GerarIni, GerarJSON, GravarXML, GravarTXT | 03 |
| | Imprimir, ImprimirCancelado, ImprimirResumido | 05 |
| | ImprimirPDF (arquivo e stream), ImprimirResumidoPDF | 01, 05 |
| NotaFiscal | GerarXML, LerXML, XML, XMLOriginal, XMLAssinado | 02, 03 |
| | Assinar, Validar, VerificarAssinatura, ValidarRegrasdeNegocios | 02, 03 |
| | GravarXML, GravarStream, GerarTXT, GravarTXT | 02, 03 |
| | GerarNFeIni, LerArqIni, GerarJSON, LerJSON | 03 |
| | ImprimirPDF (stream) | 05 |
| | CalcularNomeArquivoCompleto, NumID, Alertas, Confirmada, Processada, cStat, Msg | 02, 04 |

Fora do escopo automatizado: envio real de e-mail (exige servidor SMTP) e impressão em impressora
do Windows (`TESTE_IMPRESSORA`).

## Diferenças por compilador

| Compilador | Testes | Fora da contagem |
|---|---:|---|
| Delphi 2010+ | 295 | 1: impressora (`TESTE_IMPRESSORA`) |
| Delphi 2009 | 290 | + 5: cobertura RTTI da NF-e (`NFe_GerarNFeIni_*` e `NFe_GerarJSON_*`) |
| FPC/Lazarus | 290 | idem Delphi 2009 |
| Delphi 7 | 289 | + 1: `G_GrupoDeCaracteres_IdaEVoltaCompleta_15` (texto fora do CP1252) |

**FPC (`USE_UTF8`):** a string nativa já é UTF-8, então algumas limitações do Delphi não existem e
o resultado esperado muda:

- `NativeStringToUTF8` aplicado duas vezes não gera dupla codificação.
- `ConverteXMLtoUTF8` com UTF-8 sem declaração não corrompe o texto.
- `ConverteXMLtoNativeString` mantém a declaração XML (`{$IfNDef FPC}` em `ACBrUtil.XMLHTML`).
- O anti-padrão "memo Unicode" (E7) não duplica a codificação.
- O grupo 15 (texto fora do CP1252) é preservado no XML.

**Delphi 7:** o grupo 15 não é compilado, porque a string nativa é CP1252.

## Comportamentos documentados

Os testes abaixo passam e registram o comportamento atual do ACBr. Se ele mudar, o teste falha.

| Teste | Comportamento |
|---|---|
| NotaFiscal_GerarTXT_ComACBrXmlDocument_RetornaVazio / M15_GravarTXT | Com `USE_ACBr_XMLDOCUMENT` (padrão), `GerarTXT` devolve `''` e `GravarTXT` grava um arquivo vazio, sem exceção nem alerta. |
| G_GrupoDeCaracteres_IdaEVoltaCompleta_15 | No Delphi Unicode, caracteres fora do CP1252 (`Ł`, grego, `✓`) viram `?` no XML e no INI (o writer usa `AnsiString`); o JSON preserva. No FPC o XML preserva. |
| Validar_SimbolosCP1252ForaDoLatin1_RejeitadosPeloSchema | `€ – — ™ • …` são gerados no XML, mas o schema da SEFAZ os rejeita. |
| CstatProcessado_* | Denegadas (110/301/302) não são "Processadas" para o ACBr. |
| Enviar_Rejeicao_NaoConfirma / Enviar_Denegada_NaoConfirmaNemProcessa | `Enviar` gera exceção com o `xMotivo`. |
| Consultar_NotaNaoAutorizada_RetornoDoMetodo_217 / _302 | `Consultar` devolve True mesmo para nota não autorizada; só `WebServices.Consulta.Executar` reflete o cStat. |
| NFe_ImprimirEventoPDF_* (FPDF) | O PDF é gerado, mas `DANFE.ArquivoPDF` fica vazio. |
| NFe_ImprimirResumidoPDF_FPDFNaoImplementa / NFe_ImprimirInutilizacaoPDF_FPDFNaoImplementa | Não implementados no `TACBrNFeDANFeFPDF`. |
| M10_GerarNFeIni_LoadFromIni | `GerarNFeIni` exige `GerarXML` antes (senão: "NFe Inconsistente para gerar INI. Chave Inválida"). |
| Manual_TimeZoneStrAntesDoModo_EhDescartado | `TimeZoneStr` atribuído antes de `ModoDeteccao := tzManual` é descartado. |
| Leitura_GuardaHoraDeRelogioEDescartaOffset | Ao ler o XML, `Ide.dEmi` guarda a hora de relógio e descarta o offset. |

## Falhas conhecidas

Na r49853, falham só os testes abaixo, e cada um tem TK aberta.

### Fuso horário (todos os compiladores): ACBR-10500, em reavaliação

- `Regerar_LoadFromStringAGerarNFe_PreservaOffset`
- `Assinar_NotaCarregadaDeOutroFuso_PreservaOffset`
- `IdaEVolta_PreservaOffset_INI`
- `IdaEVolta_PreservaOffset_JSON`

Como o ACBr guarda só a hora de relógio e grava o offset da configuração atual, regerar uma nota
carregada (`LoadFrom*` com `AGerarNFe`, `Assinar`, logo também `Enviar`) com uma configuração
diferente do fuso do XML original muda o **instante**: `10:00:00-05:00` vira `10:00:00-03:00`.

**Os próprios testes podem estar incorretos.** Antes de alterar o código de produção, avalie cada
um:

- **Cenário inconsistente:** o XML original é gerado com `-05:00` (`tzManual`), mas o emitente é de
  SP. O comentário do teste fala em "emitente do Acre", mas não é.
- **Dependência da máquina:** o lado que regera usa `tzSistema`, então o resultado depende do fuso
  do Windows.
- **O que se compara:** os testes comparam o texto do offset (`-05:00`), e não o instante. Uma
  correção que preserve o instante convertendo para o fuso configurado (`10:00-05:00` →
  `12:00-03:00`) também seria válida, e mesmo assim falharia.
- **INI e JSON:** os dois formatos não têm campo de offset. O INI usa `DateTimeToStr`, e o JSON usa
  ISO 8601 sem o offset original. Os testes `IdaEVolta_*` exigem, na prática, uma mudança de formato
  da ACBrLib e do ACBrMonitor.
- **Contrato documentado:** `Leitura_GuardaHoraDeRelogioEDescartaOffset`, que passa, documenta o
  contrato atual. Os 4 testes pedem a mudança desse contrato.

A ACBR-10500 lista as opções (preservar o offset, preservar o instante ou documentar), as perguntas
a responder e a estimativa preliminar.

### Campos da NT 2025.002 v1.60 no JSON (Delphi 2010+): ACBR-10492

- `NFe_GerarJSON_LoadFromJSON_TodasPropriedades_55_RTC_IES_CF_ENT_RET`
- `NFe_GerarJSON_LoadFromJSON_TodasPropriedades_65_RTC_INT_CF`

O JSON não grava nem lê os campos que a NT 2025.002 v1.60 acrescentou às classes, ao XML e ao INI:
`cIndOpCN`, `cCIBObra`, `nDPI`, `identProd`, `gPagAntecipado` do item, `dPerda` e `xDecPag`.

## Validação

| Compilador | Testes | Falhas | Erros | Base |
|---|---:|---:|---:|---|
| Lazarus 4.6 (FPC 3.2.2, i386) | 290 | 4 | 0 | r49853 |
| Lazarus trunk (FPC 3.3.1, i386) | 290 | 4 | 0 | r49853 |
| Delphi 12 Athens (DUnit, Win32) | 295 | 6 | 0 | r49853 |
| Delphi 7 (DUnit) | — | — | — | pendente (ACBR-10501) |

As falhas são as de "Falhas conhecidas": as 4 de fuso em todos os compiladores e, no Delphi 12,
também as 2 do JSON. O Delphi 10.3 Rio foi validado só antes das correções da NF-e (r49521) e não
foi executado de novo.
