unit ACBrNFeTests;

{$I ACBr.inc}

interface

uses
  Classes, SysUtils, ACBrTests.Util, synautil,
  ACBrDFe.Conversao, ACBrNFe, ACBrNFe.Conversao, ACBrNFeWebServices;

const
  XML_UTF8_SEMACENTOS = '..\..\..\..\Recursos\NFe\NFe-UTF8-SemAcento.xml';
  XML_UTF8_COMACENTOS = '..\..\..\..\Recursos\NFe\NFe-UTF8-ComAcento.xml';
  XML_UTF8BOM_SEMACENTOS = '..\..\..\..\Recursos\NFe\NFe-UTF8BOM-SemAcento.xml';
  XML_UTF8BOM_COMACENTOS = '..\..\..\..\Recursos\NFe\NFe-UTF8BOM-ComAcento.xml';
  XML_ANSI_SEMACENTOS = '..\..\..\..\Recursos\NFe\NFe-ANSI-SemAcento.xml';
  XML_ANSI_COMACENTOS = '..\..\..\..\Recursos\NFe\NFe-ANSI-ComAcento.xml';
  // Lotes de envio (enviNFe) de NFC-e com dados ficticios, assinados com
  // Recursos\NFe\TestesAtualizados\cert_teste.pfx. O namespace fica so no
  // elemento enviNFe, as tags <NFe> nao tem xmlns proprio.
  XML_LOTE_ENVINFE_1NFE = '..\..\..\..\Recursos\NFe\NFe-Lote-enviNFe-1NFe.xml';
  XML_LOTE_ENVINFE_3NFE = '..\..\..\..\Recursos\NFe\NFe-Lote-enviNFe-3NFe.xml';
  // NFe processada (nfeProc) com acentos, assinada com cert_teste.pfx
  XML_NFEPROC_CORRETO = '..\..\..\..\Recursos\NFe\TestesAtualizados\nfeProc_correto.xml';
  XML_NFEPROC_CORROMPIDO = '..\..\..\..\Recursos\NFe\TestesAtualizados\nfeProc_corrompido.xml';
  // Variacoes validas dos arquivos acima, usadas na caracterizacao da leitura.
  // Os arquivos em "Caracterizacao\Esperado" guardam o XMLOriginal de cada
  // nota, gerado pela rotina de leitura antes da ACBR-8556.
  PASTA_CARACTERIZACAO = '..\..\..\..\Recursos\NFe\Caracterizacao\';
  PASTA_CARACTERIZACAO_ESPERADO = PASTA_CARACTERIZACAO + 'Esperado\';
  XML_PROCNFE_PORTAL = PASTA_CARACTERIZACAO + 'NFe-procNFe-Portal.xml';
  XML_NFEPROC_ISO88591 = PASTA_CARACTERIZACAO + 'NFe-nfeProc-ISO88591.xml';
  XML_NFEPROC_SEMDECLARACAO = PASTA_CARACTERIZACAO + 'NFe-nfeProc-SemDeclaracao.xml';
  XML_NFEPROC_BOM_SEMDECLARACAO = PASTA_CARACTERIZACAO + 'NFe-nfeProc-BOMSemDeclaracao.xml';
  XML_LOTE_ENVINFE_XMLNS_EM_CADA_NFE = PASTA_CARACTERIZACAO + 'NFe-Lote-enviNFe-xmlnsEmCadaNFe.xml';
  XML_LOTE_ENVINFE_SEM_ID_NA_SEGUNDA = PASTA_CARACTERIZACAO + 'NFe-Lote-enviNFe-SemIdNaSegunda.xml';
  XML_EVENTO_PROCEVENTONFE = PASTA_CARACTERIZACAO + 'Evento-procEventoNFe.xml';
  // XML válido, mas fora dos leiautes da NF-e: prefixo de namespace nas tags
  // NFe (não permitido, Rejeição 404) e nfeProc dentro de outra raiz.
  XML_LOTE_ENVINFE_PREFIXO_NAMESPACE = PASTA_CARACTERIZACAO + 'NFe-Lote-enviNFe-PrefixoNamespace.xml';
  XML_NFEPROC_NFE_COM_PREFIXO = PASTA_CARACTERIZACAO + 'NFe-nfeProc-NFeComPrefixo.xml';
  XML_EMBRULHO_NFEPROC = PASTA_CARACTERIZACAO + 'NFe-Embrulho-nfeProc.xml';
  // XML inválido (fora do contrato de leitura): truncado e dois documentos concatenados
  XML_NFEPROC_TRUNCADO = PASTA_CARACTERIZACAO + 'NFe-nfeProc-Truncado.xml';
  XML_NFEPROC_CONCATENADO = PASTA_CARACTERIZACAO + 'NFe-nfeProc-Concatenado.xml';

type

  { ACBrNFeBaseTest }

  ACBrNFeBaseTest = class(TTestCase)
  private
    FACBrNFe1: TACBrNFe;
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AoCriarComponente_ContadorDeNotas_DeveSerZero;
  end;

  { TACBrNFeFromFileTest }

  { TACBrNFeLoadFromTest }

  TACBrNFeLoadFromTest = class(TTestCase)
  private
    FACBrNFe: TACBrNFe;
  public
    procedure Setup; override;
    procedure TearDown; override;
  published
    procedure LoadFromFile_UTF8_SemAcentos;
    procedure LoadFromFile_UTF8_ComAcentos;
    procedure LoadFromFile_UTF8BOM_SemAcentos;
    procedure LoadFromFile_UTF8BOM_ComAcentos;
    procedure LoadFromFile_ANSI_SemAcentos;
    procedure LoadFromFile_ANSI_ComAcentos;
    procedure LoadFromString_UTF8_SemAcentos;
    procedure LoadFromString_UTF8_ComAcentos;
    procedure LoadFromString_UTF8BOM_SemAcentos;
    procedure LoadFromString_UTF8BOM_ComAcentos;
    procedure LoadFromString_ANSI_SemAcentos;
    procedure LoadFromString_ANSI_ComAcentos;
    procedure LoadFromStream_UTF8_SemAcentos;
    procedure LoadFromStream_UTF8_ComAcentos;
    procedure LoadFromStream_UTF8BOM_SemAcentos;
    procedure LoadFromStream_UTF8BOM_ComAcentos;
    procedure LoadFromStream_ANSI_SemAcentos;
    procedure LoadFromStream_ANSI_ComAcentos;

  end;

  { TACBrNFeLoadFromLoteTest }

  // Leitura de XML de lote de envio (enviNFe) com uma ou mais NFe.
  // Ref.: ACBR-8556
  TACBrNFeLoadFromLoteTest = class(TTestCase)
  private
    FACBrNFe: TACBrNFe;
    function LerArquivoComoString(const AArquivo: String): String;
    procedure VerificarNota(AIndice, AnNF: Integer; const AChave, AxProd1,
      AxProd2: String);
    procedure VerificarLoteComUmaNota;
    procedure VerificarLoteComTresNotas;
  public
    procedure Setup; override;
    procedure TearDown; override;
  published
    procedure LoadFromFile_LoteComUmaNota_CarregaNotaComProdutos;
    procedure LoadFromString_LoteComUmaNota_CarregaNotaComProdutos;
    procedure LoadFromStream_LoteComUmaNota_CarregaNotaComProdutos;
    procedure LoadFromFile_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
    procedure LoadFromString_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
    procedure LoadFromStream_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
  end;

  { TACBrNFeLoadFromCaracterizacaoTest }

  // Valida o comportamento da leitura de XML validos nos layouts da NF-e
  // (NFe, nfeProc, procNFe e enviNFe): quantidade de notas, XMLOriginal byte a
  // byte, assinatura, protocolo e NomeArq.
  // Ref.: ACBR-8556
  TACBrNFeLoadFromCaracterizacaoTest = class(TTestCase)
  private
    FACBrNFe: TACBrNFe;
    function LerArquivoComoAnsiString(const AArquivo: String): AnsiString;
    procedure VerificarXMLOriginal(AIndice: Integer; const AArquivoEsperado: String);
    procedure VerificarNotaAssinada(AIndice: Integer; AAssinaturaValida: Boolean);
    procedure VerificarNFeProcCorreto(const AArquivoEsperado: String);
  public
    procedure Setup; override;
    procedure TearDown; override;
  published
    procedure LoadFromFile_NFeProc_XMLOriginalIgualAoArquivoEProtocoloLido;
    procedure LoadFromString_NFeProc_XMLOriginalIgualAoArquivoEProtocoloLido;
    procedure LoadFromStream_NFeProc_XMLOriginalIgualAoArquivoEProtocoloLido;
    procedure LoadFromFile_ProcNFeDoPortal_XMLOriginalPreservadoEProtocoloLido;
    procedure LoadFromFile_NFeProcISO88591_XMLOriginalConvertidoParaUTF8;
    procedure LoadFromFile_NFeProcSemDeclaracao_XMLOriginalRecebeDeclaracaoUTF8;
    procedure LoadFromFile_NFeProcComBOMSemDeclaracao_XMLOriginalRecebeDeclaracaoUTF8;
    procedure LoadFromFile_NFeProcComDuplaCodificacao_CarregaComAssinaturaInvalida;
    procedure LoadFromFile_NFeUTF8_XMLOriginalPreservado;
    procedure LoadFromFile_NFeUTF8BOM_XMLOriginalSemBOM;
    procedure LoadFromFile_LoteComTresNotas_XMLOriginalDeCadaNotaEAssinaturaValida;
    procedure LoadFromString_LoteComTresNotas_XMLOriginalDeCadaNotaEAssinaturaValida;
    procedure LoadFromFile_LoteComXmlnsEmCadaNFe_XMLOriginalDeCadaNotaEAssinaturaValida;
    procedure LoadFromFile_LoteComTresNotas_NomeArqAtribuidoATodasAsNotas;
    procedure LoadFromFile_LoteComNotaSemId_GeraExcecaoEMantemNotasJaLidas;
    procedure LoadFromFile_EventoProcEventoNFe_RetornaFalsoSemExcecao;
    procedure LoadFromFile_NFeProcComGerarNFe_MantemDadosDaNota;
  end;

  { TACBrNFeLoadFromDocumentoXmlTest }

  // Leitura das notas pela estrutura do documento XML (TNFeXmlReader.ListarNFe).
  // Só os leiautes da NF-e são aceitos. XML válido fora deles (outra raiz,
  // prefixo de namespace) retorna False; XML inválido gera exceção.
  // Ref.: ACBR-8556
  TACBrNFeLoadFromDocumentoXmlTest = class(TTestCase)
  private
    FACBrNFe: TACBrNFe;
    procedure VerificarExcecaoAoCarregar(const AArquivo: String);
    procedure VerificarNaoReconhecido(const AArquivo: String);
  public
    procedure Setup; override;
    procedure TearDown; override;
  published
    procedure ListarNFe_RaizEnviNFe_ListaTodasAsNotasSemProtocolo;
    procedure ListarNFe_RaizNFeProc_ListaNotaComProtocolo;
    procedure ListarNFe_RaizNFe_ListaAPropriaRaiz;
    procedure ListarNFe_RaizDeEvento_ListaVazia;
    procedure LoadFromFile_LoteComPrefixoDeNamespace_RetornaFalsoSemCarregarNotas;
    procedure LoadFromFile_NFeProcComNFeComPrefixo_RetornaFalsoSemCarregarNotas;
    procedure LoadFromFile_NFeProcDentroDeOutraRaiz_RetornaFalsoSemCarregarNotas;
    procedure LoadFromFile_XMLTruncado_GeraExcecaoSemCarregarNotas;
    procedure LoadFromFile_DocumentosConcatenados_GeraExcecaoSemCarregarNotas;
  end;
  


  { TACBrNFeModeloDoDocumentoTest }

  // ACBR-10481: com documento ou chave, o modelo vem dele e nao da configuracao
  TACBrNFeModeloDoDocumentoTest = class(TTestCase)
  private
    FACBrNFe1: TACBrNFe;
    FOrigem: TACBrNFe;
    procedure PrepararNotaSemIE(AModelo: Integer);
    procedure VerificarNotaCarregada(AModelo: Integer; const AOrigem: String);
    procedure CarregarXML(AModelo: Integer; AConfig: TModeloDF);
    procedure CarregarINI(AModelo: Integer; AConfig: TModeloDF);
    procedure CarregarJSON(AModelo: Integer; AConfig: TModeloDF);
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure XML_ModeloDiferenteDaConfiguracao_UsaModeloDoDocumento;
    procedure INI_ModeloDiferenteDaConfiguracao_UsaModeloDoDocumento;
    procedure JSON_ModeloDiferenteDaConfiguracao_UsaModeloDoDocumento;
    procedure DocumentoSemModelo_UsaConfiguracao;
    procedure URLConsulta_UsaModeloDaNota;
    procedure URLConsulta_SemNota_UsaConfiguracao;
    procedure Servicos_SemNota_UsamConfiguracao;
    procedure Servicos_ComNota_UsamModeloDaNota;
    procedure Consulta_UsaModeloDaChave;
    procedure Evento_UsaModeloDaChave;
    procedure SchemaEPEC_UsaModeloInformado;
  end;

implementation

uses
  ACBrConsts, ACBrUtil.Strings, ACBrDFeSSL, ACBrDFeUtil,
  ACBrXmlDocument, ACBrNFe.XmlReader;

{ ACBrNFeBaseTest }

procedure ACBrNFeBaseTest.SetUp;
begin
  inherited SetUp;

  FACBrNFe1 := TACBrNFe.Create(nil);
end;

procedure ACBrNFeBaseTest.TearDown;
begin
  FACBrNFe1.Free;

  inherited TearDown;
end;

procedure ACBrNFeBaseTest.AoCriarComponente_ContadorDeNotas_DeveSerZero;
begin
  CheckEquals(0, FACBrNFe1.NotasFiscais.Count, 'Contador de NFeS Não é zero');
end;

{ TACBrNFeLoadFromTest }

procedure TACBrNFeLoadFromTest.Setup;
begin
  inherited Setup;
  FACBrNFe := TACBrNFe.Create(nil);
end;

procedure TACBrNFeLoadFromTest.TearDown;
begin
  FACBrNFe.Free;
  inherited TearDown;
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_UTF8_SemAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_UTF8_SEMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_UTF8_ComAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_UTF8_COMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_UTF8BOM_SemAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_UTF8BOM_SEMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_UTF8BOM_ComAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_UTF8BOM_COMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_ANSI_SemAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_ANSI_SEMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_ANSI_ComAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_ANSI_COMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromString_UTF8_SemAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8_SEMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromString_UTF8_ComAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8_COMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromString_UTF8BOM_SemAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8BOM_SEMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromString_UTF8BOM_ComAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8_COMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromString_ANSI_SemAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_ANSI_SEMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromString_ANSI_ComAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_ANSI_COMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_UTF8_SemAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8_SEMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_UTF8_ComAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8_COMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_UTF8BOM_SemAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8BOM_SEMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_UTF8BOM_ComAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8BOM_COMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_ANSI_SemAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_ANSI_SEMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_ANSI_ComAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_ANSI_COMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

{ TACBrNFeLoadFromLoteTest }

procedure TACBrNFeLoadFromLoteTest.Setup;
begin
  inherited Setup;
  FACBrNFe := TACBrNFe.Create(nil);
end;

procedure TACBrNFeLoadFromLoteTest.TearDown;
begin
  FACBrNFe.Free;
  inherited TearDown;
end;

function TACBrNFeLoadFromLoteTest.LerArquivoComoString(const AArquivo: String): String;
var
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(AArquivo);
    lTempStream.Position := 0;
    Result := ReadStrFromStream(lTempStream, lTempStream.Size);
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromLoteTest.VerificarNota(AIndice, AnNF: Integer;
  const AChave, AxProd1, AxProd2: String);
var
  lPrefixo: String;
begin
  lPrefixo := Format('Nota[%d]: ', [AIndice]);
  with FACBrNFe.NotasFiscais[AIndice].NFe do
  begin
    CheckEquals('NFe' + AChave, infNFe.ID, lPrefixo + 'infNFe.Id divergente');
    CheckEquals(AnNF, Ide.nNF, lPrefixo + 'Ide.nNF divergente');
    CheckEquals('EMPRESA FICTICIA DE TESTES LTDA', Emit.xNome, lPrefixo + 'Emit.xNome divergente');
    CheckEquals(2, Det.Count, lPrefixo + 'Det.Count divergente');
    CheckEquals(AxProd1, Det[0].Prod.xProd, lPrefixo + 'Det[0].Prod.xProd divergente');
    CheckEquals(AxProd2, Det[1].Prod.xProd, lPrefixo + 'Det[1].Prod.xProd divergente');
  end;
end;

procedure TACBrNFeLoadFromLoteTest.VerificarLoteComUmaNota;
begin
  CheckEquals(1, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  VerificarNota(0, 46, '35251111222333000181650010000000461300000462',
    'BANANA NANICA', 'BANANA PRATA');
end;

procedure TACBrNFeLoadFromLoteTest.VerificarLoteComTresNotas;
begin
  CheckEquals(3, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  VerificarNota(0, 46, '35251111222333000181650010000000461300000462',
    'BANANA NANICA', 'BANANA PRATA');
  VerificarNota(1, 47, '35251111222333000181650010000000471300000478',
    'LARANJA PERA', 'LIMAO TAHITI');
  VerificarNota(2, 48, '35251111222333000181650010000000481300000483',
    'MACA FUJI', 'PERA WILLIAMS');
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromFile_LoteComUmaNota_CarregaNotaComProdutos;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_LOTE_ENVINFE_1NFE);
  VerificarLoteComUmaNota;
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromString_LoteComUmaNota_CarregaNotaComProdutos;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromString(LerArquivoComoString(XML_LOTE_ENVINFE_1NFE));
  VerificarLoteComUmaNota;
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromStream_LoteComUmaNota_CarregaNotaComProdutos;
var
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_LOTE_ENVINFE_1NFE);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    VerificarLoteComUmaNota;
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromFile_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_LOTE_ENVINFE_3NFE);
  VerificarLoteComTresNotas;
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromString_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromString(LerArquivoComoString(XML_LOTE_ENVINFE_3NFE));
  VerificarLoteComTresNotas;
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromStream_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
var
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_LOTE_ENVINFE_3NFE);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    VerificarLoteComTresNotas;
  finally
    lTempStream.Free;
  end;
end;

{ TACBrNFeLoadFromCaracterizacaoTest }

procedure TACBrNFeLoadFromCaracterizacaoTest.Setup;
begin
  inherited Setup;
  FACBrNFe := TACBrNFe.Create(nil);
  FACBrNFe.Configuracoes.Geral.SSLLib := libOpenSSL;
  FACBrNFe.Configuracoes.Geral.SSLXmlSignLib := xsLibXml2;
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.TearDown;
begin
  FACBrNFe.Free;
  inherited TearDown;
end;

function TACBrNFeLoadFromCaracterizacaoTest.LerArquivoComoAnsiString(
  const AArquivo: String): AnsiString;
var
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(AArquivo);
    lTempStream.Position := 0;
    Result := ReadStrFromStream(lTempStream, lTempStream.Size);
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.VerificarXMLOriginal(
  AIndice: Integer; const AArquivoEsperado: String);
var
  lEsperado, lObtido: AnsiString;
  lPos: Integer;
begin
  // XMLOriginal guarda o XML em UTF-8. A conversão para AnsiString devolve os
  // bytes exatamente como o GravarXML os gravaria.
  lEsperado := LerArquivoComoAnsiString(PASTA_CARACTERIZACAO_ESPERADO + AArquivoEsperado);
  lObtido := AnsiString(FACBrNFe.NotasFiscais[AIndice].XMLOriginal);

  if lEsperado <> lObtido then
  begin
    lPos := 1;
    while (lPos <= Length(lEsperado)) and (lPos <= Length(lObtido)) and
          (lEsperado[lPos] = lObtido[lPos]) do
      Inc(lPos);

    Fail(Format('Nota[%d]: XMLOriginal difere de "%s" a partir do byte %d '+
      '(tamanho esperado %d, obtido %d). Trecho obtido: "%s"',
      [AIndice, AArquivoEsperado, lPos, Length(lEsperado), Length(lObtido),
       String(Copy(lObtido, lPos, 60))]));
  end;
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.VerificarNotaAssinada(
  AIndice: Integer; AAssinaturaValida: Boolean);
var
  lPrefixo: String;
begin
  lPrefixo := Format('Nota[%d]: ', [AIndice]);
  with FACBrNFe.NotasFiscais[AIndice] do
  begin
    CheckTrue(XmlEstaAssinado(XMLOriginal), lPrefixo + 'XMLOriginal deveria estar assinado');
    CheckTrue(XMLAssinado <> '', lPrefixo + 'XMLAssinado vazio');
    CheckEquals(AAssinaturaValida, VerificarAssinatura, lPrefixo + 'VerificarAssinatura divergente');
  end;
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.VerificarNFeProcCorreto(
  const AArquivoEsperado: String);
begin
  CheckEquals(1, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  with FACBrNFe.NotasFiscais[0].NFe do
  begin
    CheckEquals('NFe35261111222333000181550030000000831312257868', infNFe.ID, 'infNFe.Id divergente');
    CheckEquals(83, Ide.nNF, 'Ide.nNF divergente');
    CheckEquals('VENDA PRODUÇÃO DO ESTAB.', Ide.natOp, 'Ide.natOp divergente');
    CheckEquals('Camisa Polo ACBr com Acentuação', Det[0].Prod.xProd, 'Det[0].Prod.xProd divergente');
    CheckEquals('135260000000083', procNFe.nProt, 'procNFe.nProt divergente');
    CheckEquals(100, procNFe.cStat, 'procNFe.cStat divergente');
  end;
  VerificarXMLOriginal(0, AArquivoEsperado);
  VerificarNotaAssinada(0, True);
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_NFeProc_XMLOriginalIgualAoArquivoEProtocoloLido;
begin
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromFile(XML_NFEPROC_CORRETO), 'LoadFromFile retornou False');
  VerificarNFeProcCorreto('nfeProc_correto.0.xml');
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromString_NFeProc_XMLOriginalIgualAoArquivoEProtocoloLido;
begin
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromString(String(LerArquivoComoAnsiString(XML_NFEPROC_CORRETO))),
    'LoadFromString retornou False');
  VerificarNFeProcCorreto('nfeProc_correto.0.xml');
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromStream_NFeProc_XMLOriginalIgualAoArquivoEProtocoloLido;
var
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_NFEPROC_CORRETO);
    CheckTrue(FACBrNFe.NotasFiscais.LoadFromStream(lTempStream), 'LoadFromStream retornou False');
    VerificarNFeProcCorreto('nfeProc_correto.0.xml');
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_ProcNFeDoPortal_XMLOriginalPreservadoEProtocoloLido;
begin
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromFile(XML_PROCNFE_PORTAL), 'LoadFromFile retornou False');
  VerificarNFeProcCorreto('NFe-procNFe-Portal.0.xml');
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_NFeProcISO88591_XMLOriginalConvertidoParaUTF8;
begin
  // O XMLOriginal fica igual ao do nfeProc em UTF-8
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromFile(XML_NFEPROC_ISO88591), 'LoadFromFile retornou False');
  VerificarNFeProcCorreto('nfeProc_correto.0.xml');
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_NFeProcSemDeclaracao_XMLOriginalRecebeDeclaracaoUTF8;
begin
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromFile(XML_NFEPROC_SEMDECLARACAO), 'LoadFromFile retornou False');
  VerificarNFeProcCorreto('nfeProc_correto.0.xml');
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_NFeProcComBOMSemDeclaracao_XMLOriginalRecebeDeclaracaoUTF8;
begin
  // LoadFromFile insere a declaração antes do BOM; o BOM não pode atrapalhar a leitura
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromFile(XML_NFEPROC_BOM_SEMDECLARACAO), 'LoadFromFile retornou False');
  VerificarNFeProcCorreto('nfeProc_correto.0.xml');
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_NFeProcComDuplaCodificacao_CarregaComAssinaturaInvalida;
begin
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromFile(XML_NFEPROC_CORROMPIDO), 'LoadFromFile retornou False');
  CheckEquals(1, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  CheckEquals('135260000000081', FACBrNFe.NotasFiscais[0].NFe.procNFe.nProt, 'procNFe.nProt divergente');
  VerificarXMLOriginal(0, 'nfeProc_corrompido.0.xml');
  VerificarNotaAssinada(0, False);
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_NFeUTF8_XMLOriginalPreservado;
begin
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromFile(XML_UTF8_COMACENTOS), 'LoadFromFile retornou False');
  CheckEquals(1, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  VerificarXMLOriginal(0, 'NFe-UTF8-ComAcento.0.xml');
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_NFeUTF8BOM_XMLOriginalSemBOM;
begin
  // Mesmo XMLOriginal do arquivo UTF-8 sem BOM
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromFile(XML_UTF8BOM_COMACENTOS), 'LoadFromFile retornou False');
  CheckEquals(1, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  VerificarXMLOriginal(0, 'NFe-UTF8-ComAcento.0.xml');
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_LoteComTresNotas_XMLOriginalDeCadaNotaEAssinaturaValida;
var
  i: Integer;
begin
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromFile(XML_LOTE_ENVINFE_3NFE), 'LoadFromFile retornou False');
  CheckEquals(3, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  for i := 0 to 2 do
  begin
    VerificarXMLOriginal(i, Format('NFe-Lote-enviNFe-3NFe.%d.xml', [i]));
    VerificarNotaAssinada(i, True);
  end;
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromString_LoteComTresNotas_XMLOriginalDeCadaNotaEAssinaturaValida;
var
  i: Integer;
begin
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromString(String(LerArquivoComoAnsiString(XML_LOTE_ENVINFE_3NFE))),
    'LoadFromString retornou False');
  CheckEquals(3, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  for i := 0 to 2 do
  begin
    VerificarXMLOriginal(i, Format('NFe-Lote-enviNFe-3NFe.%d.xml', [i]));
    VerificarNotaAssinada(i, True);
  end;
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_LoteComXmlnsEmCadaNFe_XMLOriginalDeCadaNotaEAssinaturaValida;
var
  i: Integer;
begin
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromFile(XML_LOTE_ENVINFE_XMLNS_EM_CADA_NFE), 'LoadFromFile retornou False');
  CheckEquals(3, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  for i := 0 to 2 do
  begin
    VerificarXMLOriginal(i, Format('NFe-Lote-enviNFe-xmlnsEmCadaNFe.%d.xml', [i]));
    VerificarNotaAssinada(i, True);
  end;
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_LoteComTresNotas_NomeArqAtribuidoATodasAsNotas;
var
  i: Integer;
begin
  FACBrNFe.NotasFiscais.LoadFromFile(XML_LOTE_ENVINFE_1NFE);
  FACBrNFe.NotasFiscais.LoadFromFile(XML_LOTE_ENVINFE_3NFE);
  CheckEquals(4, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  CheckEquals(XML_LOTE_ENVINFE_1NFE, FACBrNFe.NotasFiscais[0].NomeArq, 'Nota[0]: NomeArq divergente');
  for i := 1 to 3 do
    CheckEquals(XML_LOTE_ENVINFE_3NFE, FACBrNFe.NotasFiscais[i].NomeArq,
      Format('Nota[%d]: NomeArq divergente', [i]));
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_LoteComNotaSemId_GeraExcecaoEMantemNotasJaLidas;
var
  lGerouExcecao: Boolean;
begin
  // Comportamento atual: a nota com erro já foi incluída na lista quando a
  // exceção ocorre, e as notas anteriores continuam carregadas.
  lGerouExcecao := False;
  try
    FACBrNFe.NotasFiscais.LoadFromFile(XML_LOTE_ENVINFE_SEM_ID_NA_SEGUNDA);
  except
    on E: Exception do
    begin
      lGerouExcecao := True;
      CheckTrue(Pos('Id', E.Message) > 0, 'Mensagem inesperada: ' + E.Message);
    end;
  end;

  CheckTrue(lGerouExcecao, 'Deveria gerar exceção pela falta do atributo Id');
  CheckEquals(2, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  CheckEquals('NFe35251111222333000181650010000000461300000462',
    FACBrNFe.NotasFiscais[0].NFe.infNFe.ID, 'Nota[0]: infNFe.Id divergente');
  VerificarXMLOriginal(0, 'NFe-Lote-enviNFe-3NFe.0.xml');
  CheckEquals('', FACBrNFe.NotasFiscais[1].NFe.infNFe.ID, 'Nota[1]: infNFe.Id deveria estar vazio');
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_EventoProcEventoNFe_RetornaFalsoSemExcecao;
begin
  CheckFalse(FACBrNFe.NotasFiscais.LoadFromFile(XML_EVENTO_PROCEVENTONFE),
    'XML de evento não é NF-e, LoadFromFile deveria retornar False');
  CheckEquals(0, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
end;

procedure TACBrNFeLoadFromCaracterizacaoTest.LoadFromFile_NFeProcComGerarNFe_MantemDadosDaNota;
begin
  CheckTrue(FACBrNFe.NotasFiscais.LoadFromFile(XML_NFEPROC_CORRETO, True), 'LoadFromFile retornou False');
  CheckEquals(1, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  with FACBrNFe.NotasFiscais[0].NFe do
  begin
    CheckEquals('NFe35261111222333000181550030000000831312257868', infNFe.ID, 'infNFe.Id divergente');
    CheckEquals('VENDA PRODUÇÃO DO ESTAB.', Ide.natOp, 'Ide.natOp divergente');
    CheckEquals('135260000000083', procNFe.nProt, 'procNFe.nProt divergente');
  end;
  CheckTrue(Pos('<infNFe Id="NFe35261111222333000181550030000000831312257868"',
    FACBrNFe.NotasFiscais[0].XMLOriginal) > 0, 'XMLOriginal regerado sem a infNFe');
  // Com AGerarNFe o XMLOriginal é o XML regerado, não mais o trecho lido do arquivo
  CheckTrue(AnsiString(FACBrNFe.NotasFiscais[0].XMLOriginal) <>
    LerArquivoComoAnsiString(PASTA_CARACTERIZACAO_ESPERADO + 'nfeProc_correto.0.xml'),
    'XMLOriginal deveria ter sido regerado');
end;

{ TACBrNFeLoadFromDocumentoXmlTest }

procedure TACBrNFeLoadFromDocumentoXmlTest.Setup;
begin
  inherited Setup;
  FACBrNFe := TACBrNFe.Create(nil);
  FACBrNFe.Configuracoes.Geral.SSLLib := libOpenSSL;
  FACBrNFe.Configuracoes.Geral.SSLXmlSignLib := xsLibXml2;
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.TearDown;
begin
  FACBrNFe.Free;
  inherited TearDown;
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.VerificarExcecaoAoCarregar(
  const AArquivo: String);
var
  lGerouExcecao: Boolean;
begin
  lGerouExcecao := False;
  try
    FACBrNFe.NotasFiscais.LoadFromFile(AArquivo);
  except
    on E: EACBrNFeException do
      lGerouExcecao := True;
  end;

  CheckTrue(lGerouExcecao, 'XML inválido deveria gerar EACBrNFeException');
  CheckEquals(0, FACBrNFe.NotasFiscais.Count, 'Nenhuma nota deveria ser carregada');
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.ListarNFe_RaizEnviNFe_ListaTodasAsNotasSemProtocolo;
var
  lDocumento: TACBrXmlDocument;
  lNos: TNFeXmlNosArray;
  i: Integer;
begin
  lDocumento := TACBrXmlDocument.Create;
  try
    lDocumento.LoadFromFile(XML_LOTE_ENVINFE_3NFE);
    lNos := TNFeXmlReader.ListarNFe(lDocumento.Root);
    CheckEquals(3, Length(lNos), 'Quantidade de NFe divergente');
    for i := 0 to 2 do
    begin
      CheckTrue(Assigned(lNos[i].NFe), Format('Nó NFe[%d] não encontrado', [i]));
      CheckEquals('NFe', lNos[i].NFe.Name, Format('Nó NFe[%d] com nome divergente', [i]));
      CheckFalse(Assigned(lNos[i].ProtNFe), Format('Nó NFe[%d] não deveria ter protNFe', [i]));
    end;
  finally
    lDocumento.Free;
  end;
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.ListarNFe_RaizNFeProc_ListaNotaComProtocolo;
var
  lDocumento: TACBrXmlDocument;
  lNos: TNFeXmlNosArray;
begin
  lDocumento := TACBrXmlDocument.Create;
  try
    lDocumento.LoadFromFile(XML_NFEPROC_CORRETO);
    lNos := TNFeXmlReader.ListarNFe(lDocumento.Root);
    CheckEquals(1, Length(lNos), 'Quantidade de NFe divergente');
    CheckEquals('NFe', lNos[0].NFe.Name, 'Nó NFe com nome divergente');
    CheckTrue(Assigned(lNos[0].ProtNFe), 'Nó protNFe não encontrado');
    CheckEquals('protNFe', lNos[0].ProtNFe.Name, 'Nó protNFe com nome divergente');
  finally
    lDocumento.Free;
  end;
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.ListarNFe_RaizNFe_ListaAPropriaRaiz;
var
  lDocumento: TACBrXmlDocument;
  lNos: TNFeXmlNosArray;
begin
  lDocumento := TACBrXmlDocument.Create;
  try
    lDocumento.LoadFromFile(XML_UTF8_COMACENTOS);
    lNos := TNFeXmlReader.ListarNFe(lDocumento.Root);
    CheckEquals(1, Length(lNos), 'Quantidade de NFe divergente');
    CheckTrue(lNos[0].NFe = lDocumento.Root, 'O nó da NFe deveria ser a raiz');
    CheckFalse(Assigned(lNos[0].ProtNFe), 'NFe avulsa não deveria ter protNFe');
  finally
    lDocumento.Free;
  end;
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.ListarNFe_RaizDeEvento_ListaVazia;
var
  lDocumento: TACBrXmlDocument;
begin
  lDocumento := TACBrXmlDocument.Create;
  try
    lDocumento.LoadFromFile(XML_EVENTO_PROCEVENTONFE);
    CheckEquals(0, Length(TNFeXmlReader.ListarNFe(lDocumento.Root)), 'Evento não contém NFe');
  finally
    lDocumento.Free;
  end;
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.VerificarNaoReconhecido(
  const AArquivo: String);
begin
  CheckFalse(FACBrNFe.NotasFiscais.LoadFromFile(AArquivo),
    'XML fora dos leiautes da NF-e, LoadFromFile deveria retornar False');
  CheckEquals(0, FACBrNFe.NotasFiscais.Count, 'Nenhuma nota deveria ser carregada');
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.LoadFromFile_LoteComPrefixoDeNamespace_RetornaFalsoSemCarregarNotas;
begin
  // A NF-e não admite prefixo de namespace (Rejeição 404)
  VerificarNaoReconhecido(XML_LOTE_ENVINFE_PREFIXO_NAMESPACE);
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.LoadFromFile_NFeProcComNFeComPrefixo_RetornaFalsoSemCarregarNotas;
begin
  VerificarNaoReconhecido(XML_NFEPROC_NFE_COM_PREFIXO);
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.LoadFromFile_NFeProcDentroDeOutraRaiz_RetornaFalsoSemCarregarNotas;
begin
  VerificarNaoReconhecido(XML_EMBRULHO_NFEPROC);
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.LoadFromFile_XMLTruncado_GeraExcecaoSemCarregarNotas;
begin
  VerificarExcecaoAoCarregar(XML_NFEPROC_TRUNCADO);
end;

procedure TACBrNFeLoadFromDocumentoXmlTest.LoadFromFile_DocumentosConcatenados_GeraExcecaoSemCarregarNotas;
begin
  VerificarExcecaoAoCarregar(XML_NFEPROC_CONCATENADO);
end;

{ TACBrNFeModeloDoDocumentoTest }

type
  // Dao acesso ao modelo que cada servico usa, sem precisar de rede
  TRecepcaoAcesso = class(TNFeRecepcao);
  TRetRecepcaoAcesso = class(TNFeRetRecepcao);
  TReciboAcesso = class(TNFeRecibo);
  TConsultaAcesso = class(TNFeConsulta);
  TEventoAcesso = class(TNFeEnvEvento);

procedure TACBrNFeModeloDoDocumentoTest.SetUp;
begin
  inherited SetUp;
  FACBrNFe1 := TACBrNFe.Create(nil);
  FOrigem := TACBrNFe.Create(nil);
end;

procedure TACBrNFeModeloDoDocumentoTest.TearDown;
begin
  FOrigem.Free;
  FACBrNFe1.Free;
  inherited TearDown;
end;

// Sem IE do emitente, o grupo ICMS sai no modelo 65 e nao sai no 55 (RV N01-10).
// Por isso o XML gerado mostra qual modelo definiu as regras.
procedure TACBrNFeModeloDoDocumentoTest.PrepararNotaSemIE(AModelo: Integer);
begin
  FOrigem.NotasFiscais.Clear;
  FOrigem.NotasFiscais.LoadFromFile(XML_UTF8_SEMACENTOS, False);
  FOrigem.NotasFiscais[0].NFe.Ide.modelo := AModelo;
  FOrigem.NotasFiscais[0].NFe.Emit.IE := '';
  FOrigem.NotasFiscais[0].GerarXML;
  FACBrNFe1.NotasFiscais.Clear;
end;

procedure TACBrNFeModeloDoDocumentoTest.VerificarNotaCarregada(AModelo: Integer;
  const AOrigem: String);
var
  lXML, lMsg: String;
begin
  lMsg := AOrigem + ' modelo ' + IntToStr(AModelo) + ': ';
  CheckEquals(1, FACBrNFe1.NotasFiscais.Count, lMsg + 'quantidade de notas');
  lXML := FACBrNFe1.NotasFiscais[0].XMLOriginal;
  CheckTrue(Pos('<mod>' + IntToStr(AModelo) + '</mod>', lXML) > 0, lMsg + 'tag mod');
  CheckEquals(AModelo = 65, Pos('<ICMS>', lXML) > 0, lMsg + 'grupo ICMS');
end;

procedure TACBrNFeModeloDoDocumentoTest.CarregarXML(AModelo: Integer; AConfig: TModeloDF);
begin
  PrepararNotaSemIE(AModelo);
  FACBrNFe1.Configuracoes.Geral.ModeloDF := AConfig;
  FACBrNFe1.NotasFiscais.LoadFromString(FOrigem.NotasFiscais[0].XMLOriginal, True);
  VerificarNotaCarregada(AModelo, 'XML');
  CheckTrue(FACBrNFe1.Configuracoes.Geral.ModeloDF = AConfig, 'XML: configuracao alterada');
end;

procedure TACBrNFeModeloDoDocumentoTest.CarregarINI(AModelo: Integer; AConfig: TModeloDF);
begin
  PrepararNotaSemIE(AModelo);
  FACBrNFe1.Configuracoes.Geral.ModeloDF := AConfig;
  FACBrNFe1.NotasFiscais.LoadFromIni(FOrigem.NotasFiscais.GerarIni);
  VerificarNotaCarregada(AModelo, 'INI');
  CheckTrue(FACBrNFe1.Configuracoes.Geral.ModeloDF = AConfig, 'INI: configuracao alterada');
end;

procedure TACBrNFeModeloDoDocumentoTest.CarregarJSON(AModelo: Integer; AConfig: TModeloDF);
begin
  PrepararNotaSemIE(AModelo);
  FACBrNFe1.Configuracoes.Geral.ModeloDF := AConfig;
  FACBrNFe1.NotasFiscais.LoadFromJSON(FOrigem.NotasFiscais.GerarJSON);
  VerificarNotaCarregada(AModelo, 'JSON');
  CheckTrue(FACBrNFe1.Configuracoes.Geral.ModeloDF = AConfig, 'JSON: configuracao alterada');
end;

procedure TACBrNFeModeloDoDocumentoTest.XML_ModeloDiferenteDaConfiguracao_UsaModeloDoDocumento;
begin
  CarregarXML(65, moNFe);
  CarregarXML(55, moNFCe);
end;

procedure TACBrNFeModeloDoDocumentoTest.INI_ModeloDiferenteDaConfiguracao_UsaModeloDoDocumento;
begin
  CarregarINI(65, moNFe);
  CarregarINI(55, moNFCe);
end;

procedure TACBrNFeModeloDoDocumentoTest.JSON_ModeloDiferenteDaConfiguracao_UsaModeloDoDocumento;
begin
  CarregarJSON(65, moNFe);
  CarregarJSON(55, moNFCe);
end;

procedure TACBrNFeModeloDoDocumentoTest.DocumentoSemModelo_UsaConfiguracao;
begin
  FACBrNFe1.NotasFiscais.Add.NFe.Ide.modelo := 0;
  FACBrNFe1.Configuracoes.Geral.ModeloDF := moNFCe;
  CheckTrue(FACBrNFe1.ModeloDFDaNFe(FACBrNFe1.NotasFiscais[0].NFe) = moNFCe, 'NFC-e');
  FACBrNFe1.Configuracoes.Geral.ModeloDF := moNFe;
  CheckTrue(FACBrNFe1.ModeloDFDaNFe(FACBrNFe1.NotasFiscais[0].NFe) = moNFe, 'NF-e');
end;

procedure TACBrNFeModeloDoDocumentoTest.URLConsulta_UsaModeloDaNota;
var
  lURLNFe, lURLNFCe: String;
begin
  PrepararNotaSemIE(65);
  with FOrigem.NotasFiscais[0].NFe do
  begin
    // SP, producao: as URLs de consulta da NF-e e da NFC-e sao diferentes
    Ide.cUF := 35;
    Ide.tpAmb := taProducao;
    FOrigem.Configuracoes.Geral.ModeloDF := moNFCe;
    lURLNFCe := FOrigem.GetURLConsultaNFCe(Ide.cUF, Ide.tpAmb, infNFe.Versao);
    FOrigem.Configuracoes.Geral.ModeloDF := moNFe;
    lURLNFe := FOrigem.GetURLConsultaNFCe(Ide.cUF, Ide.tpAmb, infNFe.Versao);
    CheckTrue((lURLNFe <> '') and (lURLNFCe <> ''), 'URLs preenchidas');
    CheckTrue(lURLNFe <> lURLNFCe, 'URLs deveriam ser diferentes');
  end;

  CheckEquals(lURLNFCe, FOrigem.GetURLConsultaNFCe(FOrigem.NotasFiscais[0].NFe), 'NFC-e');
  FOrigem.NotasFiscais[0].NFe.Ide.modelo := 55;
  FOrigem.Configuracoes.Geral.ModeloDF := moNFCe;
  CheckEquals(lURLNFe, FOrigem.GetURLConsultaNFCe(FOrigem.NotasFiscais[0].NFe), 'NF-e');
end;

procedure TACBrNFeModeloDoDocumentoTest.URLConsulta_SemNota_UsaConfiguracao;
var
  lURLNFe: String;
begin
  FACBrNFe1.Configuracoes.Geral.ModeloDF := moNFe;
  lURLNFe := FACBrNFe1.GetURLConsultaNFCe(35, taProducao, 4);
  FACBrNFe1.Configuracoes.Geral.ModeloDF := moNFCe;
  CheckTrue(lURLNFe <> FACBrNFe1.GetURLConsultaNFCe(35, taProducao, 4));
end;

procedure TACBrNFeModeloDoDocumentoTest.Servicos_SemNota_UsamConfiguracao;
begin
  FACBrNFe1.Configuracoes.Geral.ModeloDF := moNFCe;
  CheckTrue(TRecepcaoAcesso(FACBrNFe1.WebServices.Enviar).ModeloDFServico = moNFCe, 'Enviar');
  CheckTrue(TRetRecepcaoAcesso(FACBrNFe1.WebServices.Retorno).ModeloDFServico = moNFCe, 'Retorno');
  CheckTrue(TReciboAcesso(FACBrNFe1.WebServices.Recibo).ModeloDFServico = moNFCe, 'Recibo');
  CheckTrue(TConsultaAcesso(FACBrNFe1.WebServices.Consulta).ModeloDFServico = moNFCe, 'Consulta');
  CheckTrue(TEventoAcesso(FACBrNFe1.WebServices.EnvEvento).ModeloDFServico = moNFCe, 'Evento');
end;

procedure TACBrNFeModeloDoDocumentoTest.Servicos_ComNota_UsamModeloDaNota;
begin
  FACBrNFe1.Configuracoes.Geral.ModeloDF := moNFe;
  FACBrNFe1.NotasFiscais.Add.NFe.Ide.modelo := 65;
  CheckTrue(TRecepcaoAcesso(FACBrNFe1.WebServices.Enviar).ModeloDFServico = moNFCe, 'Enviar');
  CheckTrue(TRetRecepcaoAcesso(FACBrNFe1.WebServices.Retorno).ModeloDFServico = moNFCe, 'Retorno');
  CheckTrue(TReciboAcesso(FACBrNFe1.WebServices.Recibo).ModeloDFServico = moNFCe, 'Recibo');

  FACBrNFe1.Configuracoes.Geral.ModeloDF := moNFCe;
  FACBrNFe1.NotasFiscais[0].NFe.Ide.modelo := 55;
  CheckTrue(TRecepcaoAcesso(FACBrNFe1.WebServices.Enviar).ModeloDFServico = moNFe, 'Enviar NF-e');
end;

procedure TACBrNFeModeloDoDocumentoTest.Consulta_UsaModeloDaChave;
begin
  FACBrNFe1.Configuracoes.Geral.ModeloDF := moNFe;
  PrepararNotaSemIE(65);
  FACBrNFe1.WebServices.Consulta.NFeChave := FOrigem.NotasFiscais[0].NumID;
  CheckTrue(TConsultaAcesso(FACBrNFe1.WebServices.Consulta).ModeloDFServico = moNFCe, 'NFC-e');
  FACBrNFe1.Configuracoes.Geral.ModeloDF := moNFCe;
  PrepararNotaSemIE(55);
  FACBrNFe1.WebServices.Consulta.NFeChave := FOrigem.NotasFiscais[0].NumID;
  CheckTrue(TConsultaAcesso(FACBrNFe1.WebServices.Consulta).ModeloDFServico = moNFe, 'NF-e');
end;

procedure TACBrNFeModeloDoDocumentoTest.Evento_UsaModeloDaChave;
begin
  FACBrNFe1.Configuracoes.Geral.ModeloDF := moNFe;
  PrepararNotaSemIE(65);
  FACBrNFe1.EventoNFe.Evento.New.InfEvento.chNFe := FOrigem.NotasFiscais[0].NumID;
  CheckTrue(TEventoAcesso(FACBrNFe1.WebServices.EnvEvento).ModeloDFServico = moNFCe, 'NFC-e');
end;

procedure TACBrNFeModeloDoDocumentoTest.SchemaEPEC_UsaModeloInformado;
var
  lPadrao: String;
begin
  FACBrNFe1.Configuracoes.Geral.ModeloDF := moNFe;
  lPadrao := FACBrNFe1.GerarNomeArqSchemaEvento(schEnvEPEC, 1);
  CheckEquals(lPadrao, FACBrNFe1.GerarNomeArqSchemaEvento(schEnvEPEC, 1, moNFe), 'NF-e');
  CheckTrue(lPadrao <> FACBrNFe1.GerarNomeArqSchemaEvento(schEnvEPEC, 1, moNFCe), 'NFC-e');
end;

initialization

  _RegisterTest('ACBrNFeTests', ACBrNFeBaseTest);
  _RegisterTest('ACBrNFeTests.LoadFromTests', TACBrNFeLoadFromTest);
  _RegisterTest('ACBrNFeTests.LoadFromLoteTests', TACBrNFeLoadFromLoteTest);
  _RegisterTest('ACBrNFeTests.LoadFromCaracterizacaoTests', TACBrNFeLoadFromCaracterizacaoTest);
  _RegisterTest('ACBrNFeTests.LoadFromDocumentoXmlTests', TACBrNFeLoadFromDocumentoXmlTest);
  _RegisterTest('ACBrNFeTests.ModeloDoDocumentoTests', TACBrNFeModeloDoDocumentoTest);

end.
