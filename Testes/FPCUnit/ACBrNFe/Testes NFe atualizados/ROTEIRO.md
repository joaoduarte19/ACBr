# Roteiro dos casos de teste (Testes NFe atualizados)

Este documento descreve os cenários, os casos de teste e a cobertura de métodos da suíte
"Testes NFe atualizados" do `TACBrNFe`, além dos achados registrados por ela. A suíte é o porte
da suíte DUnitX "Testes Gerais NFe", removida do repositório na ACBR-10378, e este roteiro
substitui o `ROTEIRO.md` que a acompanhava. Estrutura, projetos, pastas, DLLs, como executar,
diferenças por compilador e a validação estão no `LEIAME.md`, nesta pasta.

As units ficam em `Testes/` (uma por fixture) e a base em `Base/`. Os arquivos de dados
(`cert_teste.pfx`, senha `1234`, `nfeProc_correto.xml` e `nfeProc_corrompido.xml`) ficam em
`Testes/Recursos/NFe/TestesAtualizados/` (função `PastaDados` em
`Base/NFeXmlTesteHelpers.pas`). Os casos parametrizados da suíte original (`[TestCase]`) viraram
um método published por caso, com o sufixo `_<cenário>` (ex.: `Validar_Schema_55_RTC_INT_NCF`).
Ao todo são 296 métodos de teste; a quantidade compilada em cada compilador está no LEIAME.md.

---

## 1. Cenários (NT / tipo de operação)

O construtor `PreencherNFe` (`Base/NFeTesteBase.pas`) monta uma NF-e completa "do zero". O
cenário é identificado por um código, que também é o sufixo dos métodos parametrizados:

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

Todos os cenários de NF-e incluem transportadora, volumes, cobrança (fatura e duplicata),
pagamento, informações complementares, `obsCont` e `infRespTec`. Os campos de texto recebem
caracteres especiais (`TXT_ESPECIAL`):

```
Ação & Cia <Ltda> "aspas" 'apóstrofo' nº 1º/2ª - São João D'Ávila ÀÈÌÒÙ âêîôû äëïöü ñÑ çÇ ãõ ÃÕ ¹²³ ½ ©®
```

> O schema da SEFAZ só aceita caracteres Latin-1 (padrão `[!-ÿ]`). `€ – — ™ • …` existem no
> CP1252, mas são rejeitados na validação. Há um teste específico para isso.

---

## 2. Fixtures e casos de teste

Nas tabelas, `/` separa métodos irmãos e `_*` indica o conjunto de métodos parametrizados.

### 2.1 `NFeComponenteTests` (`TTestNFeComponente`): métodos utilitários e pré-condições

| Caso | Método(s) | Verifica |
|---|---|---|
| GetNomeModeloDFe_NFe / _NFCe | `GetNomeModeloDFe` | `NFe` / `NFCe` |
| GetNameSpaceURI_PortalFiscal | `GetNameSpaceURI` | namespace oficial |
| CstatConfirmada_* (4 casos) | `CstatConfirmada` | 100/150 = True; 204/302 = False |
| CstatProcessado_* (7 casos) | `CstatProcessado` | 100/120/150 = True; 110/301/302/204 = False (regra do ACBr) |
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

### 2.2 `NFeGeracaoXMLTests` (`TTestNFeGeracaoXML`): criação de XML por cenário

| Caso | Cenários | Verifica |
|---|---|---|
| GerarXML_EstruturaDoCenario_* | 13 | grupos presentes/ausentes conforme o cenário (IBSCBS, entrega, retirada, exporta, ICMSUFDest, idDest, indFinal, transporta, cobr, pag, infRespTec) e declaração UTF-8 |
| GerarXML_TextoEspecialPreservado_* | 5 | `XMLOriginal` em UTF-8 correto; recarregar preserva todos os campos de texto |
| ChaveDeAcesso_DigitoVerificador_* | 4 | 44 dígitos, cUF, CNPJ, modelo, DV (`GerarDigito`) e `Ide.cDV` |
| Assinar_AssinaturaValidaETextoPreservado_* | 6 | `XMLAssinado` em UTF-8, `<Signature>`, `VerificarAssinatura` |
| Validar_Schema_* | 6 | `Validar` contra os XSD oficiais (`Exemplos/ACBrDFe/Schemas/NFe`) |
| ValidarRegrasdeNegocios_* | 4 | `TNotasFiscais.ValidarRegrasdeNegocios` e `NotaFiscal.ValidarRegrasdeNegocios` |
| NFCe_Assinar_GeraQRCodeEUrlChave | NFC-e | `infNFeSupl`, `qrCode`, `urlChave` |
| RetirarAcentos_True_RemoveAcentosDoXML | — | XML sem acentos com `RetirarAcentos = True` |
| CaracteresReservados_SaoEscapadosNoXML | — | `&` → `&amp;`, `<` → `&lt;` |
| NotasFiscais_GerarNFe_GeraTodas | 3 notas | `GerarNFe`, chaves distintas |
| NotaFiscal_GerarTXT_ComACBrXmlDocument_RetornaVazio | — | comportamento documentado (ver §4.3) |
| Validar_SimbolosCP1252ForaDoLatin1_RejeitadosPeloSchema | — | schema rejeita `€ –` |
| NotaFiscal_Alertas_CampoAcimaDoTamanho / NotaFiscal_CalcularNomeArquivoCompleto / NotaFiscal_NumID_IgualChave | — | `Alertas` (natOp > 60), nome do arquivo, chave = `infNFe.ID` |

### 2.3 `NFeManipulacaoXMLTests` (`TTestNFeManipulacaoXML`): ida e volta de todos os métodos de XML

Cada método recebe uma NF-e com `TXT_ESPECIAL`. O resultado é recarregado num componente
**novo** e comparado campo a campo (`CompararCampos`). Os bytes produzidos também são
classificados (`UTF-8 CORRETO`, `UTF-8 DUPLO`, `ANSI/CP1252`).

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

### 2.4 `NFeWebServicesTests` (`TTestNFeWebServices`): serviços SEFAZ (mock)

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
| Consultar_NotaNaoAutorizada_RetornoDoMetodo_217 / _302 | `Consultar`, `WebServices.Consulta.Executar` | cStat 217/302; `Executar` = False; `Consultar` continua devolvendo True (comportamento atual) |
| Consultar_NotaCarregada_AtualizaNfeProc | `Consultar` | `XMLOriginal` vira nfeProc em UTF-8 |
| Cancelamento_GeraEventoEVinculaNFe | `Cancelamento` | Consulta + Evento, `xJust` acentuado |
| EnviarCartaCorrecao_TextoAcentuado | `EnviarCartaCorrecao` | `xCorrecao` com acentos e `&` escapado |
| EnviarEvento_ManifestacaoDestinatario | `EnviarEvento` | tpEvento 210240, AN (cOrgao 91) |
| Inutilizar | `Inutilizar` | cStat 102, protocolo |
| ConsultaCadastro_NomeAcentuado | `WebServices.ConsultaCadastro` | `xNome` e `xMun` com acentos |
| DistribuicaoDFePorUltNSU / DistribuicaoDFePorNSU / DistribuicaoDFePorChaveNFe | `DistribuicaoDFe*` | docZip gzip/base64, `resNFe.xNome` acentuado |
| AdministrarCSC_NFCe | `AdministrarCSC` | UF AM, cStat 150 |
| ObterListaChaves_NFCeSP / ObterDownloadXml_NFCeSP | `ObterListaChaves`, `ObterDownloadXml` | NFC-e SP |
| GravarStream_Evento | `TACBrNFe.GravarStream` | XML do evento igual ao enviado (ver §4.1, ACBR-10383) |

### 2.5 `NFeImpressaoTests` (`TTestNFeImpressao`): DANFE e eventos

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

### 2.6 `NFeProtocoloMensagemTests` (`TTestNFeProtocoloMensagem`): protocolo 100/120/150 com mensagem da SEFAZ

A SEFAZ pode devolver no `<protNFe>` uma mensagem ao contribuinte (`cMsg`/`xMsg`). O mock envia
um `xMsg` com acentos e entidades (`&amp;`, `&lt;SEFAZ&gt;`). Sufixos: `_S` síncrono,
`_A` assíncrono, `_C` consulta.

| Caso | Modos | Verifica |
|---|---|---|
| Autorizacao_ComMensagemSEFAZ_Acentuada_<cStat>_<modo> | 100/120/150 × S, A, C (9 casos) | `Confirmada`, `Processada`, `cStat`, `procNFe.xMotivo/cMsg/xMsg` nativos; nfeProc com `<xMsg>` escapado, UTF-8 correto, uma declaração; assinatura |
| Autorizacao_ComMensagem_GravarERecarregar_120_S / _120_A | 120 × S/A | `GravarXML` → `LoadFromFile`: cStat, cMsg, xMsg, xMotivo, campos da NF-e e assinatura |
| Autorizacao120_SemMensagem_NaoGeraTagXMsg | — | sem `cMsg` no retorno, o nfeProc não tem `<xMsg>` |
| Autorizacao120_DANFE_PDF | — | DANFE FPDF de nota com cStat 120 |
| DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo_100 / _120 / _150 | `ManterProtocolo` (FPDF) | nota em contingência (FS-DA) autorizada imprime o protocolo no DANFE |

### 2.7 `NFeCoberturaPropriedadesTests` (`TTestNFeCoberturaPropriedades`): cobertura de propriedades (INI/JSON)

O motor de cobertura percorre as propriedades graváveis, inclusive objetos aninhados e coleções
(adiciona um item via `New`). Ele preenche cada propriedade com um valor distinto do padrão
(texto com acento, CNPJ/CPF válidos, números, datas, enums, boolean) e depois lista e compara
"caminho=valor". Propriedades novas no ACBr entram no teste automaticamente. Há dois motores:
`Base/NFeCoberturaTypInfo.pas` (propriedades `published`, todos os compiladores) e
`Base/NFeCoberturaRTTI.pas` (RTTI estendida, somente Delphi 2010+); o LEIAME.md explica qual teste
usa qual.

| Caso | Fluxo | Critério |
|---|---|---|
| Configuracoes_GravarIni_LerIni_TodasPropriedades | propriedades de `Configuracoes` (Geral, WebServices, Certificados, Arquivos, RespTec) → `GravarIni` → arquivo → componente novo → `LerIni` | todas preservadas |
| NFe_GerarNFeIni_LoadFromIni_TodasPropriedades_* (3 cenários) | cenário completo + todas as propriedades vazias preenchidas → `GerarNFeIni` → arquivo → `LoadFromIni` | todas as **aplicáveis** preservadas (somente Delphi 2010+) |
| NFe_GerarJSON_LoadFromJSON_TodasPropriedades_* (2 cenários) | idem com `GerarJSON` / `LoadFromJSON` | idem |
| NFref_PorTipo_<INI\|JSON>_<tipo> (12 casos) | uma nota referenciada de cada tipo (refNFe, refNFeSig, refCTe, RefNF, RefNFP, RefECF) × INI/JSON | todos os campos do NFref; falha se a lista de campos vier vazia |

**O que é "aplicável":** o XML oficial serve de referência. Uma propriedade é aplicável ao
cenário quando sobrevive a `GerarXML` → `LoadFromString`. Campos que dependem de outro CST
(ex.: `vICMSST` com CST 00) não vão para o XML e ficam como `NAO_APLICAVEL`. O INI e o JSON
precisam preservar tudo o que o XML preserva. Ficam fora da comparação: chave e campos que a
compõem, assinatura, QR-Code e `procNFe` (protocolo é saída da SEFAZ, coberto em
`NFeProtocoloMensagemTests`). A cobertura também não preenche os dois lados de um choice do
schema (ver §4.1, ACBR-10380 e ACBR-10381).

Relatórios CSV em `saida/cobertura/`, ao lado do executável, com os status PRESERVADA,
PERDIDA, ALTERADA, NAO_APLICAVEL e SO_NO_INI/SO_NO_JSON.

### 2.8 `NFeFusoHorarioTests` (`TTestNFeFusoHorario`): fuso horário (offset) em dhEmi, dhSaiEnt, dhEvento e dhRecbto

Como o ACBr trabalha: na **geração**, o offset vem do `TimeZoneConf` global (copiado de
`Configuracoes.WebServices.TimeZoneConf` em `NotaFiscal.GerarXML`), em três modos: `tzSistema`
(fuso do Windows), `tzPCN` (pela UF) e `tzManual` (`TimeZoneStr`). Na **leitura**,
`ParseDataHora` descarta o offset e o objeto guarda só a hora de relógio.

| Caso | Verifica |
|---|---|
| Sistema_UsaFusoDoWindows | `dhEmi` com o offset do Windows |
| PorUF_OffsetDaUF_<UF>_<cUF>_<offset> (11 UFs) | SP/RJ/DF/PA/RS −03:00; AM/MS/MT/RO/RR −04:00; AC −05:00 (`dhEmi` e `dhSaiEnt`) |
| Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_* (6 offsets) | `dhEmi`/`dhSaiEnt` com o `TimeZoneStr` configurado; a hora de relógio não muda |
| Manual_TimeZoneStrAntesDoModo_EhDescartado | `TimeZoneStr` atribuído antes de `ModoDeteccao := tzManual` é **descartado** (documentado) |
| Manual_TimeZoneStrInvalido_GeraExcecao_* (4 casos) | formatos inválidos geram exceção |
| PorUF_HorarioDeVerao_* (5 casos) | horário de verão até 2018 (SP −02:00, MS −03:00), extinto desde 2019 |
| Leitura_GuardaHoraDeRelogioEDescartaOffset | `Ide.dEmi` guarda 10:00 de `10:00:00-05:00`, sem converter |
| Leitura_XMLOriginalPreservaOffset | sem regerar, `XMLOriginal` mantém o offset e a assinatura |
| Regerar_LoadFromStringAGerarNFe_PreservaOffset / Assinar_NotaCarregadaDeOutroFuso_PreservaOffset | ao regerar ou assinar, o offset deve continuar o do XML original (ver §4.2) |
| IdaEVolta_PreservaOffset_INI / _JSON | o offset do `dhEmi` sobrevive a Gerar/Load (ver §4.2) |
| Protocolo_dhRecbtoComOffsetDaSEFAZ_PreservadoNoNfeProc | nfeProc mantém o `dhRecbto` da SEFAZ com o offset dela |
| Evento_dhEventoUsaOffsetDoComponente | evento usa o fuso do próprio componente, mesmo após outro componente gerar em outro fuso |
| DoisComponentes_OffsetsIndependentes | componentes com fusos diferentes não interferem um no outro |

### 2.9 Regressão do bug de acentuação (dupla conversão UTF-8)

`NFeConversoesTests` (`TTestRotinasConversao`), `NFeXmlDocumentTests` (`TTestACBrXmlDocument`) e
`NFeFluxoTests` (`TTestFluxoNFe`) são os testes que reproduziram e validaram a correção da dupla
conversão no `TProcDFe.GerarXML`:

- `NFeConversoesTests`: `XmlEhUTF8`, `ConverteXMLtoUTF8`, `ConverteXMLtoNativeString`,
  `NativeStringToUTF8`/`UTF8ToNativeString`, `RemoverDeclaracaoXML`, `TACBrDFe.Gravar` e
  `TProcDFe` de todos os DFe (`TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_*`, 8 casos). Os
  testes `Limitacao_*` registram limitações conhecidas das rotinas.
- `NFeXmlDocumentTests`: `TACBrXmlDocument` com acentos (`Content`, atributos, `Xml`,
  `OuterXml`, `InnerXml`, `SetContent`).
- `NFeFluxoTests`: rastreiam cada etapa do fluxo, numeradas no nome do teste: E1 Load, E2
  Assinar, E3 Envio, E4 Retorno, E5 `Items[i]`/`XMLOriginal`, E6 arquivo, E7 banco, E8
  assinatura do nfeProc; `Rastreio_FluxoCompleto` percorre todas. Detalhes em
  `rastreio_etapas.log`, ao lado do executável.

---

## 3. Matriz de cobertura de métodos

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
| | ImprimirEvento / ImprimirEventoPDF | 01, 05 |
| | ImprimirInutilizacao / ImprimirInutilizacaoPDF | 01, 05 |
| | GravarStream | 04 |
| | EnviarEmail / EnviarEmailEvento | 01 (pré-condição) |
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

Fora do escopo automatizado: envio real de e-mail (exige servidor SMTP) e impressão em
impressora do Windows (`TESTE_IMPRESSORA`).

---

## 4. Achados registrados pelos testes

A ACBR-10379 validou a suíte no FPC (Lazarus 4.6 e Trunk) e no Delphi 12; falta o Delphi 7.
Os defeitos encontrados pela suíte original foram corrigidos nos tickets abaixo, exceto o de
fuso horário, cuja complexidade e causa ainda estão em reavaliação.

### 4.1 Defeitos corrigidos

| Ticket | Correção | Testes que passaram a passar |
|---|---|---|
| ACBR-10386 | `ConverteXMLtoNativeString` passa a converter XML ISO-8859-1 no FPC (antes o libxml2 recebia bytes CP1252: "Input is not proper UTF-8") | `F03_ArquivoISO88591` (só falhava no FPC) |
| ACBR-10384 | O DANFE trata os cStat 120 e 150 como autorizados: `ManterProtocolo` e os DANFE Fortes `Etiqueta` e `Simplificado` (rótulo "Protocolo de Autorização"); `ACBrECFVirtualNFCe` também | `DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo_120` e `_150` |
| ACBR-10383 | `GravarStream` do evento usa as opções do componente e a versão do serviço, e grava em UTF-8 (antes saía sem acentos e com `versao=""`) | `GravarStream_Evento` |
| ACBR-10382 | NFref: `refNFP/mod` lido como texto (`"04"`, antes virava `"4"`); `RefECF` lê a chave `modelo` do INI (antes lia `mod`/`ModECF`) | `NFref_PorTipo_INI_RefNFP`, `NFref_PorTipo_JSON_RefNFP`, `NFref_PorTipo_INI_RefECF` |
| ACBR-10380 | INI: `Retirada` completa, `vAFRMM` fora da via marítima, `refDFeAnt`, `gMono`, `gTribCompraGov` | `M10_GerarNFeIni_LoadFromIni`, `M11_NotasFiscais_GerarIni_LoadFromIni` e os 3 `NFe_GerarNFeIni_*` |
| ACBR-10381 | JSON: `pCred`/`vCredPresumido` trocados, PIS Outr, chave `vAliqProd` (antes `vAlidProd`), `exporta` a partir da 3.10, `dPrevEntrega`, `tpCredPresIBSZFM`, `indDoacao`, `gPgtoVinc`, `gEstornoCred`, `gCredPresOper` | os 2 `NFe_GerarJSON_*` |
| "ACBr 10300" | `ACBrNFe.RetConsSit.pas` inclui o cStat 120 na leitura do `<protNFe>` da consulta | `Autorizacao_ComMensagemSEFAZ_Acentuada_120_C` (já passava) |

Decisões registradas junto às correções:

- **ACBR-10380:** `WebServices.ResourceName` **não** é persistido no INI: é parâmetro do código
  (nome do recurso embutido), não configuração do usuário. `vCredPresCondSus` é choice com
  `vCredPres` em `gCredPresOper`, e a cobertura não preenche os dois.
- **ACBR-10381:** em `PISST`/`COFINSST`, `qBCProd`/`vAliqProd` é choice com `vBC` + alíquota, e a
  cobertura não preenche os dois lados.

### 4.2 Fuso horário: em reavaliação (ACBR-10385)

Continuam falhando, até a reavaliação, os 4 testes:

- `Regerar_LoadFromStringAGerarNFe_PreservaOffset`
- `Assinar_NotaCarregadaDeOutroFuso_PreservaOffset`
- `IdaEVolta_PreservaOffset_INI`
- `IdaEVolta_PreservaOffset_JSON`

O contrato atual do ACBr guarda a hora de relógio (`TDateTime`, sem offset) e grava o offset da
configuração no momento de gerar (`TimeZoneConf`: `tzSistema`, `tzPCN` ou `tzManual`). Com uma
configuração coerente com a UF do emitente (`tzPCN`), Regerar e Assinar passariam. Quando a
configuração não bate com a UF, o **instante** muda ao regerar a nota carregada (`LoadFrom*` com
`AGerarNFe`, `Assinar`, logo também `Enviar`): `10:00:00-05:00` vira `10:00:00-03:00`. INI e JSON
não carregam o offset.

Pela análise inicial, preservar o offset exigiria uma propriedade pública nova em `TIde` (e no
`Assign`), chaves novas no INI e no JSON e uma mudança de contrato: cerca de 8 a 10 arquivos só na
NF-e, e os outros DFe ficariam inconsistentes. A complexidade e a causa do problema ainda vão ser
reavaliadas antes de definir a correção.

### 4.3 Comportamentos documentados (testes passam, registrando o comportamento atual)

| Teste | Comportamento |
|---|---|
| NotaFiscal_GerarTXT_ComACBrXmlDocument_RetornaVazio / M15_GravarTXT | Com `USE_ACBr_XMLDOCUMENT` (padrão), `GerarTXT` devolve `''` e `GravarTXT` grava um arquivo vazio, sem exceção nem alerta. |
| G_GrupoDeCaracteres_IdaEVoltaCompleta_15 | No Delphi Unicode, caracteres fora do CP1252 (`Ł`, grego, `✓`) viram `?` no XML e no INI (o writer usa `AnsiString`); o JSON preserva. No FPC o XML preserva; no Delphi 7 o teste não existe. |
| Validar_SimbolosCP1252ForaDoLatin1_RejeitadosPeloSchema | `€ – — ™ • …` são gerados no XML, mas o schema da SEFAZ os rejeita. |
| CstatProcessado_* | Denegadas (110/301/302) não são "Processadas" para o ACBr. |
| Enviar_Rejeicao_NaoConfirma / Enviar_Denegada_NaoConfirmaNemProcessa | `Enviar` gera exceção com o `xMotivo`. |
| Consultar_NotaNaoAutorizada_RetornoDoMetodo_217 / _302 | `Consultar` devolve True mesmo para nota não autorizada; só `WebServices.Consulta.Executar` reflete o cStat. |
| NFe_ImprimirEventoPDF_* (FPDF) | O PDF é gerado, mas `DANFE.ArquivoPDF` fica vazio. |
| NFe_ImprimirResumidoPDF_FPDFNaoImplementa / NFe_ImprimirInutilizacaoPDF_FPDFNaoImplementa | Não implementados no `TACBrNFeDANFeFPDF`. |
| M10_GerarNFeIni_LoadFromIni | `GerarNFeIni` exige `GerarXML` antes (senão: "NFe Inconsistente para gerar INI. Chave Inválida"). |
| Manual_TimeZoneStrAntesDoModo_EhDescartado | `TimeZoneStr` atribuído antes de `ModoDeteccao := tzManual` é descartado. |

### 4.4 Falhas esperadas após as correções

Com todas as subtarefas aplicadas (inclusive a ACBR-10379, que corrigiu a data dos testes
`ValidarRegrasdeNegocios_*`), em todos os compiladores falham só os 4 testes de fuso horário
da §4.2. Com a ACBR-10386, o
`F03_ArquivoISO88591`, que era o único achado exclusivo do FPC, também passa. As diferenças de
resultado esperado no FPC (`USE_UTF8`) e a quantidade de testes por compilador estão no
LEIAME.md, em "Diferenças por compilador".
