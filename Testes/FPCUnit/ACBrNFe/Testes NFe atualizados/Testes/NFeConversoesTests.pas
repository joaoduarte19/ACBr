unit NFeConversoesTests;

{$I ACBr.inc}

{ Testes unitários das rotinas de conversão usadas no fluxo da NF-e.
  Os testes afirmam o comportamento CORRETO esperado. Um teste que FALHA
  aponta exatamente a rotina/combinação que provoca a corrupção. }

interface

uses
  ACBrTests.Util;

type
  TTestRotinasConversao = class(TTestCase)
  protected
    procedure SetUp; override;
    procedure TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar(const AGrupo, ADFe, AProt: string);
  private
    FXmlNativoSemDecl: string;   // <NFe>... com acentos, string nativa, sem declaração
    FXmlUTF8ComDecl: string;     // mesmo XML na convenção "UTF8 ACBr", com declaração
    FXmlUTF8SemDecl: string;     // mesmo XML na convenção "UTF8 ACBr", SEM declaração
  published

    // ---- XmlEhUTF8 ----
    procedure XmlEhUTF8_ComDeclaracao_RetornaTrue;
    procedure XmlEhUTF8_SemDeclaracao_RetornaFalse;
    procedure Limitacao_XmlEhUTF8_SoDetectaPelaDeclaracao;
    procedure XmlEhUTF8_DeclaracaoISO88591_RetornaFalse;

    // ---- ConverteXMLtoUTF8 ----
    procedure ConverteXMLtoUTF8_NativoSemDeclaracao_ConverteUmaVez;
    procedure ConverteXMLtoUTF8_NativoComDeclaracaoISO_ConverteUmaVez;
    procedure ConverteXMLtoUTF8_UTF8ComDeclaracao_NaoAltera;
    procedure ConverteXMLtoUTF8_ChamadoDuasVezes_Idempotente;
    procedure Limitacao_ConverteXMLtoUTF8_UTF8SemDeclaracao_Recodifica;
    procedure TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_nfeProc_NFe_protNFe;
    procedure TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_cteProc_CTe_protCTe;
    procedure TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_mdfeProc_MDFe_protMDFe;
    procedure TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_bpeProc_BPe_protBPe;
    procedure TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_dceProc_DCe_protDCe;
    procedure TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_nfcomProc_NFCom_protNFCom;
    procedure TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_nfagProc_NFAg_protNFAg;
    procedure TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_nfgasProc_NFGas_protNFGas;
    procedure TProcDFe_GerarXML_DeveTerDeclaracaoUTF8;
    procedure TProcDFe_GerarXML_SetXMLOriginal_NaoDeveDuplicar;

    // ---- NativeStringToUTF8 / UTF8ToNativeString ----
    procedure NativeStringToUTF8_UTF8ToNativeString_RoundTrip;
    procedure NativeStringToUTF8_AplicadoDuasVezes_GeraDuploUTF8;

    // ---- ConverteXMLtoNativeString / RemoverDeclaracaoXML ----
    procedure ConverteXMLtoNativeString_ComDeclaracao_ConverteERemoveDeclaracao;
    procedure Limitacao_ConverteXMLtoNativeString_UTF8SemDeclaracao_NaoConverte;
    procedure RemoverDeclaracaoXML_NaoAlteraConteudo;

    // ---- Assinatura/Gravação de baixo nível ----
    procedure TACBrDFe_Gravar_StringUTF8SemDeclaracao_NaoDeveDuplicar;
  end;

implementation

uses
  SysUtils, Classes,
  ACBrUtil.Strings, ACBrUtil.XMLHTML, ACBrNFe, ACBrDFeComum.Proc,
  NFeXmlTesteHelpers;

const
  DECL = '<?xml version="1.0" encoding="UTF-8"?>';

{ TTestRotinasConversao }

procedure TTestRotinasConversao.Setup;
begin
  FXmlNativoSemDecl := '<NFe xmlns="http://www.portalfiscal.inf.br/nfe"><infNFe><xProd>' +
    TXT_ACENTOS + '</xProd></infNFe></NFe>';
  FXmlUTF8SemDecl := string(NativeStringToUTF8(FXmlNativoSemDecl));
  FXmlUTF8ComDecl := DECL + FXmlUTF8SemDecl;
end;

procedure TTestRotinasConversao.XmlEhUTF8_ComDeclaracao_RetornaTrue;
begin
  CheckTrue(XmlEhUTF8(FXmlUTF8ComDecl));
end;

procedure TTestRotinasConversao.XmlEhUTF8_SemDeclaracao_RetornaFalse;
begin
  CheckFalse(XmlEhUTF8(FXmlNativoSemDecl));
end;

procedure TTestRotinasConversao.Limitacao_XmlEhUTF8_SoDetectaPelaDeclaracao;
begin
  { DOCUMENTA a limitação (causa raiz): XmlEhUTF8 só verifica a DECLARAÇÃO nos
    primeiros 50 caracteres. Conteúdo já em UTF-8, sem declaração, NÃO é reconhecido.
    Logo, nenhum chamador pode entregar UTF-8 sem declaração a ConverteXMLtoUTF8. }
  LogLinha(ACBrStr('XmlEhUTF8(UTF8 sem declaração) = ') + SysUtils.BoolToStr(XmlEhUTF8(FXmlUTF8SemDecl), True));
  CheckFalse(XmlEhUTF8(FXmlUTF8SemDecl));
end;

procedure TTestRotinasConversao.XmlEhUTF8_DeclaracaoISO88591_RetornaFalse;
begin
  CheckFalse(XmlEhUTF8('<?xml version="1.0" encoding="ISO-8859-1"?>' + FXmlNativoSemDecl));
end;

procedure TTestRotinasConversao.ConverteXMLtoUTF8_NativoSemDeclaracao_ConverteUmaVez;
var
  R: string;
begin
  R := ConverteXMLtoUTF8(FXmlNativoSemDecl);
  CheckTrue(XmlEhUTF8(R), ACBrStr('Deveria incluir a declaração UTF-8'));
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[ClassificarStringACBr(R, TXT_ACENTOS)]);
end;

procedure TTestRotinasConversao.ConverteXMLtoUTF8_NativoComDeclaracaoISO_ConverteUmaVez;
var
  R: string;
begin
  R := ConverteXMLtoUTF8('<?xml version="1.0" encoding="ISO-8859-1"?>' + FXmlNativoSemDecl);
  CheckEquals(1, Pos('<?xml version="1.0" encoding="UTF-8"?>', R), ACBrStr('Declaração deve ser trocada'));
  CheckEquals(0, Pos('ISO-8859-1', R), ACBrStr('Declaração ISO não deve permanecer'));
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[ClassificarStringACBr(R, TXT_ACENTOS)]);
end;

procedure TTestRotinasConversao.ConverteXMLtoUTF8_UTF8ComDeclaracao_NaoAltera;
begin
  CheckEquals(FXmlUTF8ComDecl, ConverteXMLtoUTF8(FXmlUTF8ComDecl));
end;

procedure TTestRotinasConversao.ConverteXMLtoUTF8_ChamadoDuasVezes_Idempotente;
var
  R1, R2: string;
begin
  R1 := ConverteXMLtoUTF8(FXmlNativoSemDecl);
  R2 := ConverteXMLtoUTF8(R1);
  CheckEquals(R1, R2);
end;

procedure TTestRotinasConversao.Limitacao_ConverteXMLtoUTF8_UTF8SemDeclaracao_Recodifica;
var
  R: string;
  C: TCodificacao;
begin
  { DOCUMENTA o mecanismo da dupla conversão: UTF-8 sem declaração é recodificado }
  R := ConverteXMLtoUTF8(FXmlUTF8SemDecl);
  C := ClassificarStringACBr(R, TXT_ACENTOS);
  LogEtapa('ConverteXMLtoUTF8', ACBrStr('entrada: UTF-8 SEM declaração'), C,
    'bytes: ' + HexTrecho(BytesDeStringACBr(R), TXT_ACENTOS));
  {$IFDEF USE_UTF8}
  // FPC: a string nativa já é UTF-8 e NativeStringToUTF8 não altera os bytes,
  // então a recodificação não corrompe o texto
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[C]);
  {$ELSE}
  CheckEquals(NOMES_COD[cdUTF8Duplo], NOMES_COD[C]);
  {$ENDIF}
end;

function MontarProc(out AFinal: string): string;
var
  Proc: TProcDFe;
  Assinado: string;
begin
  { Reproduz exatamente TNFeRecepcao.TratarResposta (ACBrNFeWebServices.pas):
      AProcNFe.XML_DFe := RemoverDeclaracaoXML(XMLAssinado);
      AProcNFe.XML_Prot := ...XMLprotNFe;
      XMLOriginal := AProcNFe.GerarXML;   -> SetXMLOriginal -> ConverteXMLtoUTF8 }
  Assinado := ConverteXMLtoUTF8('<NFe xmlns="http://www.portalfiscal.inf.br/nfe"><infNFe><xProd>' +
    TXT_ACENTOS + '</xProd></infNFe></NFe>');
  Proc := TProcDFe.Create('4.00', 'xmlns="http://www.portalfiscal.inf.br/nfe"', 'nfeProc', 'NFe');
  try
    Proc.XML_DFe := RemoverDeclaracaoXML(Assinado);
    Proc.XML_Prot := '<protNFe versao="4.00"><infProt><cStat>100</cStat></infProt></protNFe>';
    Result := Proc.GerarXML;
  finally
    Proc.Free;
  end;
  AFinal := ConverteXMLtoUTF8(Result);   // o que NotaFiscal.SetXMLOriginal faz
end;

procedure TTestRotinasConversao.TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar(
  const AGrupo, ADFe, AProt: string);
var
  Proc: TProcDFe;
  Assinado, Prot, R, F: string;
begin
  { Mesmo padrão de XxxWebServices: XML_DFe := RemoverDeclaracaoXML(XMLAssinado);
    XML_Prot := XMLprotDFe (OuterXml, UTF8); XMLOriginal := GerarXML }
  Assinado := ConverteXMLtoUTF8('<' + ADFe + ' xmlns="http://x"><inf><xNome>' +
    TXT_ACENTOS + '</xNome></inf></' + ADFe + '>');
  Prot := string(NativeStringToUTF8('<' + AProt + ' versao="1.00"><infProt><xMotivo>' +
    TXT_XPROD + '</xMotivo></infProt></' + AProt + '>'));
  Proc := TProcDFe.Create('1.00', 'xmlns="http://x"', AGrupo, ADFe);
  try
    Proc.XML_DFe := RemoverDeclaracaoXML(Assinado);
    Proc.XML_Prot := Prot;
    R := Proc.GerarXML;
  finally
    Proc.Free;
  end;
  F := ConverteXMLtoUTF8(R);   // SetXMLOriginal
  LogEtapa('TProcDFe ' + ADFe, AGrupo + ': DFe / prot',
    ClassificarStringACBr(F, TXT_ACENTOS), 'prot: ' + NOMES_COD[ClassificarStringACBr(F, TXT_XPROD)]);
  CheckTrue(XmlEhUTF8(R), ACBrStr('GerarXML sem declaração UTF-8'));
  CheckEquals(1, Pos('<?xml version="1.0" encoding="UTF-8"?><' + AGrupo, F), ACBrStr('início do XML'));
  CheckEquals(0, Pos('<?xml', Copy(F, 2, MaxInt)), ACBrStr('declaração duplicada'));
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[ClassificarStringACBr(F, TXT_ACENTOS)], 'trecho DFe');
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[ClassificarStringACBr(F, TXT_XPROD)], 'trecho prot');
end;

procedure TTestRotinasConversao.TProcDFe_GerarXML_DeveTerDeclaracaoUTF8;
var
  R, F: string;
begin
  R := MontarProc(F);
  LogLinha(ACBrStr('  [TProcDFe.GerarXML] início = "') + Copy(R, 1, 60) + '..."');
  CheckTrue(XmlEhUTF8(R),
    ACBrStr('TProcDFe.GerarXML não emite <?xml ... encoding="UTF-8"?> (TProcNFe/TProcCTe/TProcMDFe emitiam)'));
end;

procedure TTestRotinasConversao.TProcDFe_GerarXML_SetXMLOriginal_NaoDeveDuplicar;
var
  R, F: string;
  C: TCodificacao;
begin
  R := MontarProc(F);
  C := ClassificarStringACBr(F, TXT_ACENTOS);
  LogEtapa('TProcDFe+SetXMLOriginal', 'RemoverDecl(Assinado)->GerarXML->ConverteXMLtoUTF8', C,
    'bytes: ' + HexTrecho(BytesDeStringACBr(F), TXT_ACENTOS));
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[C]);
end;

procedure TTestRotinasConversao.NativeStringToUTF8_UTF8ToNativeString_RoundTrip;
begin
  CheckEquals(TXT_ACENTOS, UTF8ToNativeString(NativeStringToUTF8(TXT_ACENTOS)));
end;

procedure TTestRotinasConversao.NativeStringToUTF8_AplicadoDuasVezes_GeraDuploUTF8;
var
  Duas: AnsiString;
begin
  // Demonstração: este é o padrão de bytes encontrado nos XMLs corrompidos
  Duas := NativeStringToUTF8(string(NativeStringToUTF8(TXT_NATOP)));
  {$IFDEF USE_UTF8}
  // FPC: NativeStringToUTF8 é identidade (a string nativa já é UTF-8); não há dupla conversão
  CheckEquals(NOMES_COD[cdUTF8Correto],
  {$ELSE}
  CheckEquals(NOMES_COD[cdUTF8Duplo],
  {$ENDIF}
    NOMES_COD[ClassificarBytes(AnsiString(Duas), TXT_NATOP)]);
  LogLinha('  Dupla NativeStringToUTF8("' + TXT_NATOP + '") lida como UTF-8 = "' +
    UTF8ToNativeString(Duas) + '"');
end;

procedure TTestRotinasConversao.ConverteXMLtoNativeString_ComDeclaracao_ConverteERemoveDeclaracao;
var
  R: string;
begin
  R := ConverteXMLtoNativeString(FXmlUTF8ComDecl);
  {$IFDEF FPC}
  // No FPC, ConverteXMLtoNativeString mantém a declaração (ACBrUtil.XMLHTML: {$IfNDef FPC})
  CheckEquals(FXmlUTF8ComDecl, R);
  {$ELSE}
  CheckEquals(FXmlNativoSemDecl, R);
  {$ENDIF}
end;

procedure TTestRotinasConversao.Limitacao_ConverteXMLtoNativeString_UTF8SemDeclaracao_NaoConverte;
var
  R: string;
begin
  { DOCUMENTA a mesma limitação no sentido inverso: sem declaração a string UTF-8
    é tratada como nativa (o objeto NFe receberia "Ã‡" em vez de "Ç"). }
  R := ConverteXMLtoNativeString(FXmlUTF8SemDecl);
  CheckEquals(FXmlUTF8SemDecl, R);
end;

procedure TTestRotinasConversao.RemoverDeclaracaoXML_NaoAlteraConteudo;
begin
  CheckEquals(FXmlUTF8SemDecl, RemoverDeclaracaoXML(FXmlUTF8ComDecl));
end;

procedure TTestRotinasConversao.TACBrDFe_Gravar_StringUTF8SemDeclaracao_NaoDeveDuplicar;
var
  NFe: TACBrNFe;
  Arq: string;
  C: TCodificacao;
begin
  { TACBrDFe.Gravar(..., ConteudoEhUTF8 = False [padrão]) chama ConverteXMLtoUTF8 }
  NFe := TACBrNFe.Create(nil);
  try
    Arq := PastaSaida + 'gravar_utf8_sem_decl.xml';
    NFe.Gravar(Arq, FXmlUTF8SemDecl);
    C := ClassificarBytes(BytesDeArquivo(Arq), TXT_ACENTOS);
    LogEtapa('TACBrDFe.Gravar', ACBrStr('string UTF-8 sem declaração'), C);
    CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[C]);
  finally
    NFe.Free;
  end;
end;

{ Casos parametrizados ([TestCase] da suite DUnitX) }

procedure TTestRotinasConversao.TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_nfeProc_NFe_protNFe;
begin
  TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar('nfeProc', 'NFe', 'protNFe');
end;

procedure TTestRotinasConversao.TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_cteProc_CTe_protCTe;
begin
  TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar('cteProc', 'CTe', 'protCTe');
end;

procedure TTestRotinasConversao.TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_mdfeProc_MDFe_protMDFe;
begin
  TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar('mdfeProc', 'MDFe', 'protMDFe');
end;

procedure TTestRotinasConversao.TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_bpeProc_BPe_protBPe;
begin
  TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar('bpeProc', 'BPe', 'protBPe');
end;

procedure TTestRotinasConversao.TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_dceProc_DCe_protDCe;
begin
  TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar('dceProc', 'DCe', 'protDCe');
end;

procedure TTestRotinasConversao.TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_nfcomProc_NFCom_protNFCom;
begin
  TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar('nfcomProc', 'NFCom', 'protNFCom');
end;

procedure TTestRotinasConversao.TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_nfagProc_NFAg_protNFAg;
begin
  TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar('nfagProc', 'NFAg', 'protNFAg');
end;

procedure TTestRotinasConversao.TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar_nfgasProc_NFGas_protNFGas;
begin
  TProcDFe_TodosDFe_UTF8ComDeclaracaoSemDuplicar('nfgasProc', 'NFGas', 'protNFGas');
end;

initialization
  _RegisterTest('ACBrNFe.Atualizados', TTestRotinasConversao);

end.
