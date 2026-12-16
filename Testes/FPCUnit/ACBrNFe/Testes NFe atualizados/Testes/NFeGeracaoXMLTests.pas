unit NFeGeracaoXMLTests;

{$I ACBr.inc}

{ Criação de XML "do zero" por cenário (NT / tipo de operação).

  Código do cenário: <modelo>_<RTC|SemRTC>_<INT|IES|EXT>_<CF|NCF>[_ENT][_RET]
    RTC    = com grupos da Reforma Tributária (IBS/CBS)
    INT    = operação interna (idDest=1)       IES = interestadual (idDest=2)
    EXT    = exportação (idDest=3)             CF/NCF = consumidor final ou não
    ENT    = grupo <entrega>                   RET = grupo <retirada>

  Cada cenário passa por: GerarXML, estrutura esperada, texto preservado,
  chave/DV, Assinar + VerificarAssinatura, Validar (schema) e
  ValidarRegrasdeNegocios. }

interface

uses
  ACBrTests.Util, SysUtils, Classes, ACBrNFe;

type
  TTestNFeGeracaoXML = class(TTestCase)
  protected
    procedure TearDown; override;
    procedure GerarXML_EstruturaDoCenario(const ACodigo: string);
    procedure GerarXML_TextoEspecialPreservado(const ACodigo: string);
    procedure ChaveDeAcesso_DigitoVerificador(const ACodigo: string);
    procedure Assinar_AssinaturaValidaETextoPreservado(const ACodigo: string);
    procedure Validar_Schema(const ACodigo: string);
    procedure ValidarRegrasdeNegocios(const ACodigo: string);
  private
    FNFe: TACBrNFe;
    procedure Preparar(const ACodigo: string);
  published

    procedure GerarXML_EstruturaDoCenario_55_RTC_INT_NCF;
    procedure GerarXML_EstruturaDoCenario_55_SemRTC_INT_NCF;
    procedure GerarXML_EstruturaDoCenario_55_RTC_INT_CF;
    procedure GerarXML_EstruturaDoCenario_55_RTC_IES_NCF;
    procedure GerarXML_EstruturaDoCenario_55_RTC_IES_CF;
    procedure GerarXML_EstruturaDoCenario_55_SemRTC_IES_CF;
    procedure GerarXML_EstruturaDoCenario_55_RTC_EXT_NCF;
    procedure GerarXML_EstruturaDoCenario_55_SemRTC_EXT_NCF;
    procedure GerarXML_EstruturaDoCenario_55_RTC_INT_NCF_ENT;
    procedure GerarXML_EstruturaDoCenario_55_RTC_INT_NCF_RET;
    procedure GerarXML_EstruturaDoCenario_55_RTC_IES_CF_ENT_RET;
    procedure GerarXML_EstruturaDoCenario_65_RTC_INT_CF;
    procedure GerarXML_EstruturaDoCenario_65_SemRTC_INT_CF;

    procedure GerarXML_TextoEspecialPreservado_55_RTC_INT_NCF;
    procedure GerarXML_TextoEspecialPreservado_55_SemRTC_IES_CF;
    procedure GerarXML_TextoEspecialPreservado_55_RTC_EXT_NCF;
    procedure GerarXML_TextoEspecialPreservado_55_RTC_IES_CF_ENT_RET;
    procedure GerarXML_TextoEspecialPreservado_65_RTC_INT_CF;

    procedure ChaveDeAcesso_DigitoVerificador_55_RTC_INT_NCF;
    procedure ChaveDeAcesso_DigitoVerificador_55_SemRTC_INT_NCF;
    procedure ChaveDeAcesso_DigitoVerificador_55_RTC_EXT_NCF;
    procedure ChaveDeAcesso_DigitoVerificador_65_RTC_INT_CF;

    procedure Assinar_AssinaturaValidaETextoPreservado_55_RTC_INT_NCF;
    procedure Assinar_AssinaturaValidaETextoPreservado_55_SemRTC_IES_CF;
    procedure Assinar_AssinaturaValidaETextoPreservado_55_RTC_EXT_NCF;
    procedure Assinar_AssinaturaValidaETextoPreservado_55_RTC_IES_CF_ENT_RET;
    procedure Assinar_AssinaturaValidaETextoPreservado_65_RTC_INT_CF;
    procedure Assinar_AssinaturaValidaETextoPreservado_65_SemRTC_INT_CF;

    procedure Validar_Schema_55_RTC_INT_NCF;
    procedure Validar_Schema_55_SemRTC_INT_NCF;
    procedure Validar_Schema_55_RTC_IES_CF;
    procedure Validar_Schema_55_RTC_EXT_NCF;
    procedure Validar_Schema_55_RTC_IES_CF_ENT_RET;
    procedure Validar_Schema_65_RTC_INT_CF;

    procedure ValidarRegrasdeNegocios_55_RTC_INT_NCF;
    procedure ValidarRegrasdeNegocios_55_RTC_IES_CF;
    procedure ValidarRegrasdeNegocios_55_RTC_EXT_NCF;
    procedure ValidarRegrasdeNegocios_65_RTC_INT_CF;

    procedure NFCe_Assinar_GeraQRCodeEUrlChave;
    procedure RetirarAcentos_True_RemoveAcentosDoXML;
    procedure CaracteresReservados_SaoEscapadosNoXML;
    procedure NotasFiscais_GerarNFe_GeraTodas;
    procedure NotaFiscal_GerarTXT_ComACBrXmlDocument_RetornaVazio;
    procedure Validar_SimbolosCP1252ForaDoLatin1_RejeitadosPeloSchema;
    procedure NotaFiscal_Alertas_CampoAcimaDoTamanho;
    procedure NotaFiscal_CalcularNomeArquivoCompleto;
    procedure NotaFiscal_NumID_IgualChave;
  end;

implementation

uses
  StrUtils,
  ACBrNFe.Conversao, ACBrDFe.Conversao, ACBrNFe.Classes, ACBrNFeNotasFiscais,
  ACBrDFeUtil, ACBrUtil.XMLHTML, ACBrUtil.Strings,
  NFeTesteBase, NFeXmlTesteHelpers;

procedure TTestNFeGeracaoXML.Preparar(const ACodigo: string);
var
  C: TCenarioNFe;
begin
  FreeAndNil(FNFe);
  C := CenarioPorCodigo(ACodigo);
  FNFe := CriarACBrNFe(C.Modelo, nil, 'geracao\' + ACodigo);
  PreencherNFe(FNFe, C);
end;

procedure TTestNFeGeracaoXML.TearDown;
begin
  FreeAndNil(FNFe);
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario(const ACodigo: string);
var
  C: TCenarioNFe;
  X: string;
  procedure Tem(const ATag: string; AEsperado: Boolean);
  begin
    CheckEquals(AEsperado, Pos(ATag, X) > 0,
      Format('%s: tag %s presente=%s', [ACodigo, ATag, SysUtils.BoolToStr(not AEsperado, True)]));
  end;
begin
  C := CenarioPorCodigo(ACodigo);
  Preparar(ACodigo);
  X := FNFe.NotasFiscais.Items[0].GerarXML;
  LogLinha(Format('  [%s] XML gerado: %d caracteres; alertas: %s',
    [ACodigo, Length(X), StringReplace(FNFe.NotasFiscais.Items[0].Alertas, sLineBreak, ' | ', [rfReplaceAll])]));

  Tem('<mod>' + IntToStr(C.Modelo) + '</mod>', True);
  Tem('<IBSCBS>', C.Reforma);
  Tem('<IBSCBSTot>', C.Reforma);
  Tem('<entrega>', C.ComEntrega);
  Tem('<retirada>', C.ComRetirada);
  Tem('<exporta>', C.Destino = doExterior);
  Tem('<idEstrangeiro>', C.Destino = doExterior);
  Tem('<ICMSUFDest>', (C.Destino = doInterestadual) and C.ConsumidorFinal);
  if C.Modelo = 55 then
    Tem('<idDest>' + IntToStr(Ord(C.Destino) + 1) + '</idDest>', True);
  Tem('<indFinal>' + IfThen(C.ConsumidorFinal or (C.Modelo = 65), '1', '0') + '</indFinal>', True);
  Tem('<transporta>', C.ComTransportadora);
  Tem('<cobr>', C.ComCobranca);
  Tem('<pag>', True);
  Tem('<infRespTec>', True);
  CheckTrue(XmlEhUTF8(X), ACBrStr('XMLOriginal deve ter declaração UTF-8'));
end;

procedure TTestNFeGeracaoXML.GerarXML_TextoEspecialPreservado(const ACodigo: string);
var
  N2: TACBrNFe;
  C: TCenarioNFe;
  Dif: string;
  Cod: TCodificacao;
begin
  C := CenarioPorCodigo(ACodigo);
  Preparar(ACodigo);
  FNFe.NotasFiscais.Items[0].GerarXML;
  Cod := ClassificarStringACBr(FNFe.NotasFiscais.Items[0].XMLOriginal, ACBrStr('ÀÈÌÒÙ âêîôû'));
  LogEtapa(ACodigo, 'GerarXML -> XMLOriginal', Cod);
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[Cod]);

  N2 := CriarACBrNFe(C.Modelo, nil, 'geracao\' + ACodigo);
  try
    N2.NotasFiscais.LoadFromString(FNFe.NotasFiscais.Items[0].XMLOriginal);
    Dif := CompararCampos(FNFe.NotasFiscais.Items[0].NFe, N2.NotasFiscais.Items[0].NFe);
    CheckEquals('', Dif, ACBrStr('Campos alterados após GerarXML -> LoadFromString:') + Dif);
  finally
    N2.Free;
  end;
end;

procedure TTestNFeGeracaoXML.ChaveDeAcesso_DigitoVerificador(const ACodigo: string);
var
  NF: NotaFiscal;
  Chave: string;
  DV: Integer;
begin
  Preparar(ACodigo);
  NF := FNFe.NotasFiscais.Items[0];
  NF.GerarXML;
  Chave := NF.NumID;
  CheckEquals(44, Length(Chave), ACBrStr('Chave com 44 dígitos'));
  CheckEquals('35', Copy(Chave, 1, 2), 'cUF');
  CheckEquals(CNPJ_EMIT, Copy(Chave, 7, 14), 'CNPJ');
  CheckEquals(Format('%.2d', [NF.NFe.Ide.modelo]), Copy(Chave, 21, 2), 'modelo');
  CheckTrue(GerarDigito(DV, Copy(Chave, 1, 43)), 'GerarDigito');
  CheckEquals(IntToStr(DV), Copy(Chave, 44, 1), 'DV');
  CheckEquals(DV, NF.NFe.Ide.cDV, 'Ide.cDV');
end;

procedure TTestNFeGeracaoXML.Assinar_AssinaturaValidaETextoPreservado(const ACodigo: string);
var
  NF: NotaFiscal;
  Cod: TCodificacao;
begin
  Preparar(ACodigo);
  FNFe.NotasFiscais.Assinar;
  NF := FNFe.NotasFiscais.Items[0];
  Cod := ClassificarStringACBr(NF.XMLAssinado, ACBrStr('ÀÈÌÒÙ âêîôû'));
  LogEtapa(ACodigo, 'Assinar -> XMLAssinado', Cod);
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[Cod]);
  CheckTrue(Pos('<Signature', NF.XMLAssinado) > 0, 'Signature');
  CheckTrue(NF.VerificarAssinatura, 'VerificarAssinatura: ' + NF.ErroValidacao);
end;

procedure TTestNFeGeracaoXML.Validar_Schema(const ACodigo: string);
var
  NF: NotaFiscal;
  Ok: Boolean;
begin
  Preparar(ACodigo);
  FNFe.NotasFiscais.Assinar;
  NF := FNFe.NotasFiscais.Items[0];
  Ok := True;
  try
    NF.Validar;
  except
    Ok := False;
  end;
  if not Ok then
    LogLinha('  [' + ACodigo + '] Validar: ' + NF.ErroValidacaoCompleto);
  CheckTrue(Ok, 'Schema: ' + NF.ErroValidacao);
end;

procedure TTestNFeGeracaoXML.ValidarRegrasdeNegocios(const ACodigo: string);
var
  NF: NotaFiscal;
  Ok: Boolean;
  Erros: string;
  Desloc: TDateTime;
  i: Integer;
begin
  Preparar(ACodigo);
  NF := FNFe.NotasFiscais.Items[0];
  // As regras 228 (emissão muito atrasada) e 505 (entrada/saída anterior ao permitido)
  // comparam as datas com a data atual. A NF-e 55 das fixtures usa data fixa, que fica
  // atrasada depois de 30 dias; aqui a nota é validada com a data de hoje. Os vencimentos
  // das duplicatas andam o mesmo intervalo, para continuar depois da emissão (regras 894/867).
  if NF.NFe.Ide.modelo = 55 then
  begin
    Desloc := Trunc(Now) - Trunc(NF.NFe.Ide.dEmi);
    NF.NFe.Ide.dEmi := Now;
    NF.NFe.Ide.dSaiEnt := NF.NFe.Ide.dEmi;
    for i := 0 to NF.NFe.Cobr.Dup.Count - 1 do
      NF.NFe.Cobr.Dup[i].dVenc := NF.NFe.Cobr.Dup[i].dVenc + Desloc;
  end;
  FNFe.NotasFiscais.Assinar;
  Ok := FNFe.NotasFiscais.ValidarRegrasdeNegocios(Erros);
  if not Ok then
    LogLinha('  [' + ACodigo + ACBrStr('] Regras de negócio: ') + StringReplace(Erros, sLineBreak, ' | ', [rfReplaceAll]));
  CheckTrue(Ok, Erros);
  CheckTrue(NF.ValidarRegrasdeNegocios, NF.ErroRegrasdeNegocios);
end;

procedure TTestNFeGeracaoXML.NFCe_Assinar_GeraQRCodeEUrlChave;
var
  NF: NotaFiscal;
begin
  Preparar('65_RTC_INT_CF');
  FNFe.NotasFiscais.Assinar;
  NF := FNFe.NotasFiscais.Items[0];
  CheckTrue(Pos('<infNFeSupl>', NF.XMLAssinado) > 0, 'infNFeSupl');
  CheckTrue(Pos('<qrCode>', NF.XMLAssinado) > 0, 'qrCode');
  CheckTrue(Pos('<urlChave>', NF.XMLAssinado) > 0, 'urlChave');
  CheckTrue(NF.NFe.infNFeSupl.qrCode <> '', 'NFe.infNFeSupl.qrCode');
  CheckTrue(NF.VerificarAssinatura, NF.ErroValidacao);
end;

procedure TTestNFeGeracaoXML.RetirarAcentos_True_RemoveAcentosDoXML;
var
  X: string;
begin
  Preparar('55_RTC_INT_NCF');
  FNFe.Configuracoes.Geral.RetirarAcentos := True;
  X := UTF8ToNativeString(AnsiString(FNFe.NotasFiscais.Items[0].GerarXML));
  CheckEquals(0, Pos(ACBrStr('Ç'), X) + Pos(ACBrStr('ã'), X) + Pos(ACBrStr('é'), X), ACBrStr('Ainda há acentos no XML'));
  CheckTrue(Pos('ACAO', UpperCase(X)) > 0, 'Texto sem acento esperado (ACAO)');
end;

procedure TTestNFeGeracaoXML.CaracteresReservados_SaoEscapadosNoXML;
var
  X: string;
begin
  Preparar('55_RTC_INT_NCF');
  X := FNFe.NotasFiscais.Items[0].GerarXML;
  CheckTrue(Pos('&amp;', X) > 0, '& deve virar &amp;');
  CheckTrue(Pos('&lt;Ltda&gt;', X) > 0, '<Ltda> deve virar &lt;Ltda&gt;');
  CheckEquals(0, Pos('<Ltda>', X), ACBrStr('"<Ltda>" não pode aparecer cru no XML'));
end;

procedure TTestNFeGeracaoXML.NotasFiscais_GerarNFe_GeraTodas;
var
  i: Integer;
begin
  Preparar('55_RTC_INT_NCF');
  PreencherNFe(FNFe, CenarioPorCodigo('55_SemRTC_IES_CF'), 2);
  PreencherNFe(FNFe, CenarioPorCodigo('55_RTC_EXT_NCF'), 3);
  FNFe.NotasFiscais.GerarNFe;
  CheckEquals(3, FNFe.NotasFiscais.Count);
  for i := 0 to 2 do
    CheckTrue(FNFe.NotasFiscais.Items[i].XMLOriginal <> '', 'Nota ' + IntToStr(i));
  CheckNotEquals(FNFe.NotasFiscais.Items[0].NumID, FNFe.NotasFiscais.Items[1].NumID);
end;

procedure TTestNFeGeracaoXML.NotaFiscal_GerarTXT_ComACBrXmlDocument_RetornaVazio;
var
  T: string;
begin
  { ACHADO: com USE_ACBr_XMLDOCUMENT (padrão do ACBr.inc) GerarTXT não é
    implementado e devolve '' sem exceção nem alerta. GravarTXT grava arquivo vazio. }
  Preparar('55_SemRTC_INT_NCF');
  T := FNFe.NotasFiscais.Items[0].GerarTXT;
  LogLinha('  ACHADO GerarTXT: ' + IntToStr(Length(T)) + ' caracteres (USE_ACBr_XMLDOCUMENT)');
  CheckEquals('', T, ACBrStr('Comportamento mudou: GerarTXT passou a gerar conteúdo'));
end;

procedure TTestNFeGeracaoXML.Validar_SimbolosCP1252ForaDoLatin1_RejeitadosPeloSchema;
var
  NF: NotaFiscal;
  Ok: Boolean;
begin
  { € e – existem no CP1252 mas estão fora do Latin-1: o schema da SEFAZ
    (padrão [!-ÿ]) os rejeita. O ACBr gera o XML, mas a validação deve falhar. }
  Preparar('55_RTC_INT_NCF');
  NF := FNFe.NotasFiscais.Items[0];
  NF.NFe.InfAdic.infCpl := ACBrStr('Preço € 10 – promoção');
  FNFe.NotasFiscais.Assinar;
  Ok := True;
  try
    NF.Validar;
  except
    Ok := False;
  end;
  CheckFalse(Ok, 'Schema deveria rejeitar caracteres fora do Latin-1');
  CheckTrue(Pos('infCpl', NF.ErroValidacaoCompleto) > 0, NF.ErroValidacaoCompleto);
end;

procedure TTestNFeGeracaoXML.NotaFiscal_Alertas_CampoAcimaDoTamanho;
var
  NF: NotaFiscal;
begin
  Preparar('55_RTC_INT_NCF');
  NF := FNFe.NotasFiscais.Items[0];
  NF.NFe.Ide.natOp := StringOfChar('A', 70);   // máximo 60
  NF.GerarXML;
  LogLinha('  Alertas: ' + StringReplace(NF.Alertas, sLineBreak, ' | ', [rfReplaceAll]));
  CheckTrue(Pos('natOp', NF.Alertas) > 0, 'Deveria alertar natOp > 60');
end;

procedure TTestNFeGeracaoXML.NotaFiscal_CalcularNomeArquivoCompleto;
var
  NF: NotaFiscal;
  S: string;
begin
  Preparar('55_RTC_INT_NCF');
  NF := FNFe.NotasFiscais.Items[0];
  NF.GerarXML;
  S := NF.CalcularNomeArquivoCompleto;
  CheckTrue(Pos(NF.NumID + '-nfe.xml', S) > 0, S);
  S := NF.CalcularNomeArquivoCompleto('meu.xml', 'C:\temp\');
  CheckEquals('C:\temp\meu.xml', S);
end;

procedure TTestNFeGeracaoXML.NotaFiscal_NumID_IgualChave;
var
  NF: NotaFiscal;
begin
  Preparar('55_RTC_INT_NCF');
  NF := FNFe.NotasFiscais.Items[0];
  NF.GerarXML;
  CheckEquals('NFe' + NF.NumID, NF.NFe.infNFe.ID);
end;

{ Casos parametrizados ([TestCase] da suite DUnitX) }

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_55_RTC_INT_NCF;
begin
  GerarXML_EstruturaDoCenario('55_RTC_INT_NCF');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_55_SemRTC_INT_NCF;
begin
  GerarXML_EstruturaDoCenario('55_SemRTC_INT_NCF');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_55_RTC_INT_CF;
begin
  GerarXML_EstruturaDoCenario('55_RTC_INT_CF');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_55_RTC_IES_NCF;
begin
  GerarXML_EstruturaDoCenario('55_RTC_IES_NCF');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_55_RTC_IES_CF;
begin
  GerarXML_EstruturaDoCenario('55_RTC_IES_CF');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_55_SemRTC_IES_CF;
begin
  GerarXML_EstruturaDoCenario('55_SemRTC_IES_CF');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_55_RTC_EXT_NCF;
begin
  GerarXML_EstruturaDoCenario('55_RTC_EXT_NCF');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_55_SemRTC_EXT_NCF;
begin
  GerarXML_EstruturaDoCenario('55_SemRTC_EXT_NCF');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_55_RTC_INT_NCF_ENT;
begin
  GerarXML_EstruturaDoCenario('55_RTC_INT_NCF_ENT');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_55_RTC_INT_NCF_RET;
begin
  GerarXML_EstruturaDoCenario('55_RTC_INT_NCF_RET');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_55_RTC_IES_CF_ENT_RET;
begin
  GerarXML_EstruturaDoCenario('55_RTC_IES_CF_ENT_RET');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_65_RTC_INT_CF;
begin
  GerarXML_EstruturaDoCenario('65_RTC_INT_CF');
end;

procedure TTestNFeGeracaoXML.GerarXML_EstruturaDoCenario_65_SemRTC_INT_CF;
begin
  GerarXML_EstruturaDoCenario('65_SemRTC_INT_CF');
end;

procedure TTestNFeGeracaoXML.GerarXML_TextoEspecialPreservado_55_RTC_INT_NCF;
begin
  GerarXML_TextoEspecialPreservado('55_RTC_INT_NCF');
end;

procedure TTestNFeGeracaoXML.GerarXML_TextoEspecialPreservado_55_SemRTC_IES_CF;
begin
  GerarXML_TextoEspecialPreservado('55_SemRTC_IES_CF');
end;

procedure TTestNFeGeracaoXML.GerarXML_TextoEspecialPreservado_55_RTC_EXT_NCF;
begin
  GerarXML_TextoEspecialPreservado('55_RTC_EXT_NCF');
end;

procedure TTestNFeGeracaoXML.GerarXML_TextoEspecialPreservado_55_RTC_IES_CF_ENT_RET;
begin
  GerarXML_TextoEspecialPreservado('55_RTC_IES_CF_ENT_RET');
end;

procedure TTestNFeGeracaoXML.GerarXML_TextoEspecialPreservado_65_RTC_INT_CF;
begin
  GerarXML_TextoEspecialPreservado('65_RTC_INT_CF');
end;

procedure TTestNFeGeracaoXML.ChaveDeAcesso_DigitoVerificador_55_RTC_INT_NCF;
begin
  ChaveDeAcesso_DigitoVerificador('55_RTC_INT_NCF');
end;

procedure TTestNFeGeracaoXML.ChaveDeAcesso_DigitoVerificador_55_SemRTC_INT_NCF;
begin
  ChaveDeAcesso_DigitoVerificador('55_SemRTC_INT_NCF');
end;

procedure TTestNFeGeracaoXML.ChaveDeAcesso_DigitoVerificador_55_RTC_EXT_NCF;
begin
  ChaveDeAcesso_DigitoVerificador('55_RTC_EXT_NCF');
end;

procedure TTestNFeGeracaoXML.ChaveDeAcesso_DigitoVerificador_65_RTC_INT_CF;
begin
  ChaveDeAcesso_DigitoVerificador('65_RTC_INT_CF');
end;

procedure TTestNFeGeracaoXML.Assinar_AssinaturaValidaETextoPreservado_55_RTC_INT_NCF;
begin
  Assinar_AssinaturaValidaETextoPreservado('55_RTC_INT_NCF');
end;

procedure TTestNFeGeracaoXML.Assinar_AssinaturaValidaETextoPreservado_55_SemRTC_IES_CF;
begin
  Assinar_AssinaturaValidaETextoPreservado('55_SemRTC_IES_CF');
end;

procedure TTestNFeGeracaoXML.Assinar_AssinaturaValidaETextoPreservado_55_RTC_EXT_NCF;
begin
  Assinar_AssinaturaValidaETextoPreservado('55_RTC_EXT_NCF');
end;

procedure TTestNFeGeracaoXML.Assinar_AssinaturaValidaETextoPreservado_55_RTC_IES_CF_ENT_RET;
begin
  Assinar_AssinaturaValidaETextoPreservado('55_RTC_IES_CF_ENT_RET');
end;

procedure TTestNFeGeracaoXML.Assinar_AssinaturaValidaETextoPreservado_65_RTC_INT_CF;
begin
  Assinar_AssinaturaValidaETextoPreservado('65_RTC_INT_CF');
end;

procedure TTestNFeGeracaoXML.Assinar_AssinaturaValidaETextoPreservado_65_SemRTC_INT_CF;
begin
  Assinar_AssinaturaValidaETextoPreservado('65_SemRTC_INT_CF');
end;

procedure TTestNFeGeracaoXML.Validar_Schema_55_RTC_INT_NCF;
begin
  Validar_Schema('55_RTC_INT_NCF');
end;

procedure TTestNFeGeracaoXML.Validar_Schema_55_SemRTC_INT_NCF;
begin
  Validar_Schema('55_SemRTC_INT_NCF');
end;

procedure TTestNFeGeracaoXML.Validar_Schema_55_RTC_IES_CF;
begin
  Validar_Schema('55_RTC_IES_CF');
end;

procedure TTestNFeGeracaoXML.Validar_Schema_55_RTC_EXT_NCF;
begin
  Validar_Schema('55_RTC_EXT_NCF');
end;

procedure TTestNFeGeracaoXML.Validar_Schema_55_RTC_IES_CF_ENT_RET;
begin
  Validar_Schema('55_RTC_IES_CF_ENT_RET');
end;

procedure TTestNFeGeracaoXML.Validar_Schema_65_RTC_INT_CF;
begin
  Validar_Schema('65_RTC_INT_CF');
end;

procedure TTestNFeGeracaoXML.ValidarRegrasdeNegocios_55_RTC_INT_NCF;
begin
  ValidarRegrasdeNegocios('55_RTC_INT_NCF');
end;

procedure TTestNFeGeracaoXML.ValidarRegrasdeNegocios_55_RTC_IES_CF;
begin
  ValidarRegrasdeNegocios('55_RTC_IES_CF');
end;

procedure TTestNFeGeracaoXML.ValidarRegrasdeNegocios_55_RTC_EXT_NCF;
begin
  ValidarRegrasdeNegocios('55_RTC_EXT_NCF');
end;

procedure TTestNFeGeracaoXML.ValidarRegrasdeNegocios_65_RTC_INT_CF;
begin
  ValidarRegrasdeNegocios('65_RTC_INT_CF');
end;

initialization
  _RegisterTest('ACBrNFe.Atualizados', TTestNFeGeracaoXML);

end.
