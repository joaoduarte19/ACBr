unit NFeProtocoloMensagemTests;

{$I ACBr.inc}

{ Protocolo de autorização com MENSAGEM DA SEFAZ (cMsg/xMsg) acentuada.

  Para o ACBr, cStat 100, 120 e 150 são "autorizados" (CstatConfirmada,
  CstatProcessado e montagem do nfeProc). A SEFAZ pode devolver no <protNFe>
  uma mensagem ao contribuinte (cMsg/xMsg), por exemplo um alerta.

  Verifica, nos modos síncrono (S), assíncrono (A) e consulta (C):
    - NotaFiscal.Confirmada / Processada / cStat / Msg
    - NFe.procNFe.cMsg / xMsg / xMotivo (string nativa, acentos e & corretos)
    - nfeProc em XMLOriginal: UTF-8 correto, <xMsg> com & escapado, 1 declaração
    - assinatura válida; persistência (GravarXML -> LoadFromFile); DANFE PDF }

interface

uses
  ACBrTests.Util, SysUtils, Classes, ACBrNFe, NFeSefazMock;

type
  TTestNFeProtocoloMensagem = class(TTestCase)
  protected
    procedure SetUp; override;
    procedure TearDown; override;
    procedure Autorizacao_ComMensagemSEFAZ_Acentuada(const ACStat: Integer; const AModo: string);
    procedure Autorizacao_ComMensagem_GravarERecarregar(const ACStat: Integer; const AModo: string);
    procedure DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo(const ACStat: Integer);
  private
    FNFe: TACBrNFe;
    FMock: TSefazMock;
    procedure Autorizar(ACStat: Integer; const AModo: string);
  published

    procedure Autorizacao_ComMensagemSEFAZ_Acentuada_100_S;
    procedure Autorizacao_ComMensagemSEFAZ_Acentuada_100_A;
    procedure Autorizacao_ComMensagemSEFAZ_Acentuada_100_C;
    procedure Autorizacao_ComMensagemSEFAZ_Acentuada_120_S;
    procedure Autorizacao_ComMensagemSEFAZ_Acentuada_120_A;
    procedure Autorizacao_ComMensagemSEFAZ_Acentuada_120_C;
    procedure Autorizacao_ComMensagemSEFAZ_Acentuada_150_S;
    procedure Autorizacao_ComMensagemSEFAZ_Acentuada_150_A;
    procedure Autorizacao_ComMensagemSEFAZ_Acentuada_150_C;

    procedure Autorizacao_ComMensagem_GravarERecarregar_120_S;
    procedure Autorizacao_ComMensagem_GravarERecarregar_120_A;

    procedure Autorizacao120_SemMensagem_NaoGeraTagXMsg;
    procedure Autorizacao120_DANFE_PDF;

    { DANFE em contingência deve imprimir o protocolo de toda nota autorizada.
      ACBrNFeDANFEClass.ManterProtocolo só considera cStat = 100. }
    procedure DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo_100;
    procedure DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo_120;
    procedure DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo_150;
  end;

implementation

uses
  ACBrUtil.Strings, ACBrNFeNotasFiscais, ACBrNFe.Classes, ACBrUtil.XMLHTML, ACBrNFeDANFeFPDF,
  ACBrDFe.Conversao,
  NFeTesteBase, NFeXmlTesteHelpers;

const
  CMSG = 777;

// Como a SEFAZ envia (XML escapado) e como deve ficar no objeto (nativo)
function XMSG_XML: string;
begin
  Result := ACBrStr('Atenção: destinatário com situação cadastral irregular &amp; pendência de ' +
                'regularização no órgão &lt;SEFAZ&gt;. Ação requerida em até 30 dias.');
end;

function XMSG_NATIVO: string;
begin
  Result := ACBrStr('Atenção: destinatário com situação cadastral irregular & pendência de ' +
                'regularização no órgão <SEFAZ>. Ação requerida em até 30 dias.');
end;

function XMotivoDoCStat(ACStat: Integer): string;
begin
  case ACStat of
    120: Result := 'Autorizado o uso da NF-e com alerta';   // texto oficial do cStat 120
    150: Result := ACBrStr('Autorizado o uso da NF-e, autorização fora de prazo (contingência)');
  else
    Result := 'Autorizado o uso da NF-e';
  end;
end;

{ TTestNFeProtocoloMensagem }

procedure TTestNFeProtocoloMensagem.Setup;
begin
  FMock := TSefazMock.Create;
  FNFe := CriarACBrNFe(55, FMock, 'protocolo');
  PreencherNFe(FNFe, CenarioPorCodigo('55_RTC_INT_NCF'));
end;

procedure TTestNFeProtocoloMensagem.TearDown;
begin
  if Assigned(FNFe) then
    FNFe.DANFE := nil;
  FreeAndNil(FNFe);
  FreeAndNil(FMock);
end;

procedure TTestNFeProtocoloMensagem.Autorizar(ACStat: Integer; const AModo: string);
var
  NF: NotaFiscal;
begin
  FMock.CStatProtocolo := ACStat;
  FMock.xMotivoProtocolo := XMotivoDoCStat(ACStat);
  FMock.cMsgProtocolo := CMSG;
  FMock.xMsgProtocolo := XMSG_XML;
  if AModo = 'C' then
  begin
    FNFe.NotasFiscais.Assinar;
    NF := FNFe.NotasFiscais.Items[0];
    FMock.DefinirProtocolo(NF.NumID, NF.NFe.signature.DigestValue);
    CheckTrue(FNFe.Consultar, 'Consultar: ' + FNFe.WebServices.Consulta.Msg);
  end
  else
    CheckTrue(FNFe.Enviar(1, False, AModo = 'S'), 'Enviar ' + AModo);
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagemSEFAZ_Acentuada(
  const ACStat: Integer; const AModo: string);
var
  NF: NotaFiscal;
  C: TCodificacao;
begin
  Autorizar(ACStat, AModo);
  NF := FNFe.NotasFiscais.Items[0];

  LogLinha(Format('  [cStat %d/%s] procNFe.cStat=%d cMsg=%d xMsg="%s"',
    [ACStat, AModo, NF.NFe.procNFe.cStat, NF.NFe.procNFe.cMsg, NF.NFe.procNFe.xMsg]));

  // Situação da nota
  CheckTrue(NF.Confirmada, 'Confirmada');
  CheckTrue(NF.Processada, 'Processada');
  CheckEquals(ACStat, NF.cStat, 'NotaFiscal.cStat');
  CheckEquals(XMotivoDoCStat(ACStat), NF.NFe.procNFe.xMotivo, 'procNFe.xMotivo');

  // Mensagem da SEFAZ no objeto (nativo)
  CheckEquals(CMSG, NF.NFe.procNFe.cMsg, 'procNFe.cMsg');
  CheckEquals(XMSG_NATIVO, NF.NFe.procNFe.xMsg, 'procNFe.xMsg');

  // nfeProc
  CheckTrue(Pos('<nfeProc', NF.XMLOriginal) > 0, 'XMLOriginal deve ser nfeProc');
  CheckEquals(1, ContarOcorrencias('<?xml', NF.XMLOriginal), ACBrStr('uma declaração'));
  CheckTrue(Pos('<cStat>' + IntToStr(ACStat) + '</cStat>', NF.XMLOriginal) > 0, 'cStat no nfeProc');
  CheckTrue(Pos('<cMsg>' + IntToStr(CMSG) + '</cMsg>', NF.XMLOriginal) > 0, 'cMsg no nfeProc');
  CheckTrue(Pos('&amp; pend', NF.XMLOriginal) > 0, '& deve continuar escapado no nfeProc');
  CheckTrue(Pos('&lt;SEFAZ&gt;', NF.XMLOriginal) > 0, '<SEFAZ> deve continuar escapado');

  C := ClassificarStringACBr(NF.XMLOriginal, ACBrStr('situação cadastral irregular'));
  LogEtapa(Format('cStat %d/%s', [ACStat, AModo]), 'nfeProc: trecho xMsg', C);
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[C], 'xMsg no nfeProc');
  CheckEquals(NOMES_COD[cdUTF8Correto],
    NOMES_COD[ClassificarStringACBr(NF.XMLOriginal, ACBrStr('ÀÈÌÒÙ âêîôû'))], 'trecho NFe no nfeProc');
  CheckTrue(NF.VerificarAssinatura, 'Assinatura: ' + NF.ErroValidacao);
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagem_GravarERecarregar(
  const ACStat: Integer; const AModo: string);
var
  Arq: string;
  N2: TACBrNFe;
  NF2: NotaFiscal;
  Erros: string;
begin
  Autorizar(ACStat, AModo);
  Arq := PastaSaidaTeste('protocolo') + Format('nfeproc-%d-%s.xml', [ACStat, AModo]);
  FNFe.NotasFiscais.Items[0].GravarXML(ExtractFileName(Arq), ExtractFilePath(Arq));
  CheckEquals(NOMES_COD[cdUTF8Correto],
    NOMES_COD[ClassificarBytes(LerArquivoBytes(Arq), ACBrStr('situação cadastral irregular'))], 'arquivo');

  N2 := CriarACBrNFe(55, nil, 'protocolo');
  try
    N2.NotasFiscais.LoadFromFile(Arq);
    NF2 := N2.NotasFiscais.Items[0];
    CheckEquals(ACStat, NF2.NFe.procNFe.cStat, 'cStat recarregado');
    CheckEquals(CMSG, NF2.NFe.procNFe.cMsg, 'cMsg recarregado');
    CheckEquals(XMSG_NATIVO, NF2.NFe.procNFe.xMsg, 'xMsg recarregado');
    CheckEquals(XMotivoDoCStat(ACStat), NF2.NFe.procNFe.xMotivo, 'xMotivo recarregado');
    CheckTrue(N2.NotasFiscais.VerificarAssinatura(Erros), 'Assinatura: ' + Erros);
    CheckEquals('', CompararCampos(FNFe.NotasFiscais.Items[0].NFe, NF2.NFe), 'campos da NF-e');
  finally
    N2.Free;
  end;
end;

procedure TTestNFeProtocoloMensagem.Autorizacao120_SemMensagem_NaoGeraTagXMsg;
var
  NF: NotaFiscal;
begin
  FMock.CStatProtocolo := 120;
  FMock.xMotivoProtocolo := XMotivoDoCStat(120);
  CheckTrue(FNFe.Enviar(1, False, True));
  NF := FNFe.NotasFiscais.Items[0];
  CheckTrue(NF.Confirmada);
  CheckEquals(0, NF.NFe.procNFe.cMsg);
  CheckEquals('', NF.NFe.procNFe.xMsg);
  CheckEquals(0, Pos('<xMsg>', NF.XMLOriginal), ACBrStr('sem xMsg no retorno, o nfeProc não deve ter <xMsg>'));
end;

procedure TTestNFeProtocoloMensagem.Autorizacao120_DANFE_PDF;
var
  D: TACBrNFeDANFeFPDF;
  B: AnsiString;
begin
  D := TACBrNFeDANFeFPDF.Create(nil);
  try
    D.PathPDF := PastaSaidaTeste('protocolo\pdf');
    D.MostraPreview := False;
    D.MostraStatus := False;
    FNFe.DANFE := D;
    Autorizar(120, 'S');
    FNFe.NotasFiscais.ImprimirPDF;
    CheckTrue(FileExists(D.ArquivoPDF), 'PDF: ' + D.ArquivoPDF);
    B := LerArquivoBytes(D.ArquivoPDF);
    CheckEquals(AnsiString('%PDF'), AnsiString(Copy(B, 1, 4)));
  finally
    FNFe.DANFE := nil;
    D.Free;
  end;
end;

procedure TTestNFeProtocoloMensagem.DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo(const ACStat: Integer);
var
  D: TACBrNFeDANFeFPDF;
  NF: NotaFiscal;
  S: string;
begin
  NF := FNFe.NotasFiscais.Items[0];
  NF.NFe.Ide.tpEmis := teFSDA;
  NF.NFe.procNFe.cStat := ACStat;
  NF.NFe.procNFe.xMotivo := XMotivoDoCStat(ACStat);
  NF.NFe.procNFe.nProt := NPROT_TESTE;
  NF.NFe.procNFe.dhRecbto := EncodeDate(2026, 11, 10) + EncodeTime(9, 0, 38, 0);
  D := TACBrNFeDANFeFPDF.Create(nil);
  try
    S := D.ManterProtocolo(NF.NFe);
  finally
    D.Free;
  end;
  LogLinha(Format('  [ManterProtocolo cStat %d] "%s"', [ACStat, Trim(S)]));
  CheckTrue(Pos(NPROT_TESTE, S) > 0,
    Format(ACBrStr('DANFE em contingência não imprime o protocolo de nota autorizada com cStat %d'), [ACStat]));
end;

{ Casos parametrizados ([TestCase] da suite DUnitX) }

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagemSEFAZ_Acentuada_100_S;
begin
  Autorizacao_ComMensagemSEFAZ_Acentuada(100, 'S');
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagemSEFAZ_Acentuada_100_A;
begin
  Autorizacao_ComMensagemSEFAZ_Acentuada(100, 'A');
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagemSEFAZ_Acentuada_100_C;
begin
  Autorizacao_ComMensagemSEFAZ_Acentuada(100, 'C');
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagemSEFAZ_Acentuada_120_S;
begin
  Autorizacao_ComMensagemSEFAZ_Acentuada(120, 'S');
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagemSEFAZ_Acentuada_120_A;
begin
  Autorizacao_ComMensagemSEFAZ_Acentuada(120, 'A');
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagemSEFAZ_Acentuada_120_C;
begin
  Autorizacao_ComMensagemSEFAZ_Acentuada(120, 'C');
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagemSEFAZ_Acentuada_150_S;
begin
  Autorizacao_ComMensagemSEFAZ_Acentuada(150, 'S');
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagemSEFAZ_Acentuada_150_A;
begin
  Autorizacao_ComMensagemSEFAZ_Acentuada(150, 'A');
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagemSEFAZ_Acentuada_150_C;
begin
  Autorizacao_ComMensagemSEFAZ_Acentuada(150, 'C');
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagem_GravarERecarregar_120_S;
begin
  Autorizacao_ComMensagem_GravarERecarregar(120, 'S');
end;

procedure TTestNFeProtocoloMensagem.Autorizacao_ComMensagem_GravarERecarregar_120_A;
begin
  Autorizacao_ComMensagem_GravarERecarregar(120, 'A');
end;

procedure TTestNFeProtocoloMensagem.DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo_100;
begin
  DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo(100);
end;

procedure TTestNFeProtocoloMensagem.DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo_120;
begin
  DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo(120);
end;

procedure TTestNFeProtocoloMensagem.DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo_150;
begin
  DANFE_ManterProtocolo_Contingencia_ImprimeProtocolo(150);
end;

initialization
  _RegisterTest('ACBrNFe.Atualizados', TTestNFeProtocoloMensagem);

end.
