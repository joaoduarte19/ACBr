unit NFeComponenteTests;

{$I ACBr.inc}

{ Métodos utilitários do TACBrNFe que não dependem de transmissão:
  modelo/namespace, classificação de cStat, leitura de parâmetros e URLs,
  schemas, QR-Code, chave de contingência, status e gravação de arquivos.
  Inclui as validações de erro (pré-condições) dos métodos de serviço. }

interface

uses
  ACBrTests.Util, SysUtils, Classes, ACBrNFe, NFeTesteBase;

type
  TTestNFeComponente = class(TNFeTestCase)
  protected
    procedure SetUp; override;
    procedure TearDown; override;
    procedure CstatConfirmada(const ACStat: Integer; AEsperado: Boolean);
    procedure CstatProcessado(const ACStat: Integer; AEsperado: Boolean);
    procedure CstatCancelada(const ACStat: Integer; AEsperado: Boolean);
  private
    FNFe: TACBrNFe;
    FMudouStatus: Integer;
    procedure StatusMudou(Sender: TObject);
    // ações usadas com VerificarExcecao
    procedure EnviarSincrono;
    procedure EnviarAssincrono;
    procedure EnviarEvento1;
    procedure CancelarSemJustificativa;
    procedure ImprimirEventoPDF;
    procedure ImprimirInutilizacaoPDF;
    procedure ImprimirNotasPDF;
    procedure EnviarEmailPrimeiraNota;
  published

    procedure GetNomeModeloDFe_NFe;
    procedure GetNomeModeloDFe_NFCe;
    procedure GetNameSpaceURI_PortalFiscal;

    procedure CstatConfirmada_100_True;
    procedure CstatConfirmada_150_True;
    procedure CstatConfirmada_204_False;
    procedure CstatConfirmada_302_False;

    procedure CstatProcessado_100_True;
    procedure CstatProcessado_120_True;
    procedure CstatProcessado_150_True;
    procedure CstatProcessado_110_False;
    procedure CstatProcessado_301_False;
    procedure CstatProcessado_302_False;
    procedure CstatProcessado_204_False;

    procedure CstatCancelada_101_True;
    procedure CstatCancelada_151_True;
    procedure CstatCancelada_155_True;
    procedure CstatCancelada_135_True;
    procedure CstatCancelada_100_False;

    procedure EhAutorizacao_NFe400_SP;
    procedure LerVersaoDeParams_Autorizacao_400;
    procedure LerServicoDeParams_RetornaURLHomologacaoSP;
    procedure IdentificaSchema_NFe_Evento_Inutilizacao;
    procedure GerarNomeArqSchema_Autorizacao;
    procedure GerarNomeArqSchemaEvento_CCe;
    procedure AjustarVersaoQRCode_NFe400;
    procedure GetURLConsultaNFCe_SPHomologacao;
    procedure GetURLQRCode_NFCe_ContemChave;
    procedure GerarChaveContingencia_FSDA;
    procedure SetStatus_DisparaOnStatusChange;
    procedure Gravar_ArquivoUTF8ComDeclaracao;

    // Pré-condições dos métodos de serviço
    procedure Enviar_SemNotas_GeraExcecao;
    procedure Enviar_MaisDe50Notas_GeraExcecao;
    procedure EnviarEvento_SemEventos_GeraExcecao;
    procedure Cancelamento_SemNotas_GeraExcecao;
    procedure ImprimirEventoPDF_SemDANFE_GeraExcecao;
    procedure ImprimirInutilizacaoPDF_SemDANFE_GeraExcecao;
    procedure ImprimirPDF_SemDANFE_GeraExcecao;
    procedure EnviarEmail_SemACBrMail_GeraExcecao;
  end;

implementation

uses
  ACBrNFe.Conversao, ACBrDFe.Conversao, ACBrNFe.Classes, ACBrNFeNotasFiscais,
  ACBrUtil.XMLHTML, ACBrUtil.Strings, NFeXmlTesteHelpers;

procedure TTestNFeComponente.Setup;
begin
  FNFe := CriarACBrNFe(55, nil, 'componente');
  FMudouStatus := 0;
end;

procedure TTestNFeComponente.TearDown;
begin
  FNFe.Free;
end;

procedure TTestNFeComponente.StatusMudou(Sender: TObject);
begin
  Inc(FMudouStatus);
end;

procedure TTestNFeComponente.GetNomeModeloDFe_NFe;
begin
  CheckEquals('NFe', FNFe.GetNomeModeloDFe);
end;

procedure TTestNFeComponente.GetNomeModeloDFe_NFCe;
begin
  FNFe.Configuracoes.Geral.ModeloDF := moNFCe;
  CheckEquals('NFCe', FNFe.GetNomeModeloDFe);
end;

procedure TTestNFeComponente.GetNameSpaceURI_PortalFiscal;
begin
  CheckEquals('http://www.portalfiscal.inf.br/nfe', FNFe.GetNameSpaceURI);
end;

procedure TTestNFeComponente.CstatConfirmada(const ACStat: Integer; AEsperado: Boolean);
begin
  CheckEquals(AEsperado, FNFe.CstatConfirmada(ACStat));
end;

procedure TTestNFeComponente.CstatProcessado(const ACStat: Integer; AEsperado: Boolean);
begin
  CheckEquals(AEsperado, FNFe.CstatProcessado(ACStat));
end;

procedure TTestNFeComponente.CstatCancelada(const ACStat: Integer; AEsperado: Boolean);
begin
  CheckEquals(AEsperado, FNFe.CstatCancelada(ACStat));
end;

procedure TTestNFeComponente.EhAutorizacao_NFe400_SP;
begin
  CheckTrue(FNFe.EhAutorizacao(ve400, moNFe, 35));
end;

procedure TTestNFeComponente.LerVersaoDeParams_Autorizacao_400;
begin
  CheckEquals('4.00', FNFe.LerVersaoDeParams(LayNfeAutorizacao));
end;

procedure TTestNFeComponente.LerServicoDeParams_RetornaURLHomologacaoSP;
var
  Versao: Double;
  URL, Servico, SoapAction: string;
begin
  Versao := 0;
  FNFe.LerServicoDeParams(LayNfeAutorizacao, Versao, URL, Servico, SoapAction);
  LogLinha('  LerServicoDeParams(Autorizacao) = ' + URL);
  CheckTrue(Pos('homologacao.nfe.fazenda.sp.gov.br', LowerCase(URL)) > 0, URL);
  CheckEquals(4.0, Versao, 0.001);
end;

procedure TTestNFeComponente.IdentificaSchema_NFe_Evento_Inutilizacao;
begin
  CheckTrue(FNFe.IdentificaSchema('<NFe xmlns="x"><infNFe versao="4.00"/></NFe>') = schNFe, 'NFe');
  CheckTrue(FNFe.IdentificaSchema('<inutNFe versao="4.00"><infInut/></inutNFe>') = schInutNFe, 'Inut');
  CheckTrue(FNFe.IdentificaSchema('<envEvento><evento><infEvento><tpEvento>110111</tpEvento></infEvento></evento></envEvento>') = schEnvEventoCancNFe, 'Canc');
  CheckTrue(FNFe.IdentificaSchema('<envEvento><evento><infEvento><tpEvento>110110</tpEvento></infEvento></evento></envEvento>') = schEnvCCe, 'CCe');
end;

procedure TTestNFeComponente.GerarNomeArqSchema_Autorizacao;
var
  S: string;
begin
  S := FNFe.GerarNomeArqSchema(LayNfeAutorizacao, 4.00);
  LogLinha('  GerarNomeArqSchema = ' + S);
  CheckTrue(Pos('nfe_v4.00.xsd', S) > 0, S);
end;

procedure TTestNFeComponente.GerarNomeArqSchemaEvento_CCe;
var
  S: string;
begin
  S := FNFe.GerarNomeArqSchemaEvento(schEnvCCe, 1.00);
  LogLinha('  GerarNomeArqSchemaEvento = ' + S);
  CheckTrue(Pos('e110110_v1.00.xsd', S) > 0, S);
end;

procedure TTestNFeComponente.AjustarVersaoQRCode_NFe400;
begin
  // Para 4.00 a versão mínima é veqr100; versões maiores são mantidas
  CheckTrue(FNFe.AjustarVersaoQRCode(veqr000, ve400) = veqr100, 'veqr000 -> veqr100');
  CheckTrue(FNFe.AjustarVersaoQRCode(veqr200, ve400) = veqr200, 'veqr200 mantido');
  CheckTrue(FNFe.AjustarVersaoQRCode(veqr200, ve310) = veqr000, '3.10 -> veqr000');
end;

procedure TTestNFeComponente.GetURLConsultaNFCe_SPHomologacao;
var
  S: string;
begin
  FNFe.Configuracoes.Geral.ModeloDF := moNFCe;
  S := FNFe.GetURLConsultaNFCe(35, taHomologacao, 4.00);
  LogLinha('  URL consulta NFC-e SP = ' + S);
  CheckTrue(Pos('fazenda.sp.gov.br', LowerCase(S)) > 0, S);
end;

procedure TTestNFeComponente.GetURLQRCode_NFCe_ContemChave;
var
  N: TACBrNFe;
  NF: NotaFiscal;
  S: string;
begin
  N := CriarACBrNFe(65, nil, 'componente');
  try
    NF := PreencherNFe(N, CenarioPorCodigo('65_RTC_INT_CF'));
    NF.GerarXML;
    S := N.GetURLQRCode(NF.NFe);
    LogLinha('  QR-Code = ' + S);
    CheckTrue(Pos(NF.NumID, S) > 0, 'QR-Code deve conter a chave');
    CheckTrue(Pos('p=', S) > 0, ACBrStr('QR-Code deve conter o parâmetro p='));
  finally
    N.Free;
  end;
end;

procedure TTestNFeComponente.GerarChaveContingencia_FSDA;
var
  NF: NotaFiscal;
  S: string;
begin
  NF := PreencherNFe(FNFe, CenarioPorCodigo('55_SemRTC_INT_NCF'));
  NF.NFe.Ide.tpEmis := teFSDA;
  NF.GerarXML;
  S := FNFe.GerarChaveContingencia(NF.NFe);
  LogLinha(ACBrStr('  Chave contingência = ') + S);
  CheckEquals(36, Length(S), ACBrStr('Chave de contingência FS-DA tem 36 dígitos'));
end;

procedure TTestNFeComponente.SetStatus_DisparaOnStatusChange;
begin
  FNFe.OnStatusChange := StatusMudou;
  FNFe.SetStatus(stNFeStatusServico);
  CheckTrue(FNFe.Status = stNFeStatusServico);
  FNFe.SetStatus(stIdle);
  CheckEquals(2, FMudouStatus);
end;

procedure TTestNFeComponente.Gravar_ArquivoUTF8ComDeclaracao;
var
  Arq: string;
  B: AnsiString;
begin
  Arq := PastaSaidaTeste('componente') + 'gravar.xml';
  // Padrão: ConteudoEhUTF8 = True -> conteúdo já deve estar em UTF-8 (convenção ACBr)
  CheckTrue(FNFe.Gravar(Arq, string(NativeStringToUTF8('<teste>' + TXT_ESPECIAL_CURTO + '</teste>'))));
  B := LerArquivoBytes(Arq);
  CheckEquals(1, Pos(AnsiString('<?xml version="1.0" encoding="UTF-8"?>'), B), ACBrStr('declaração'));
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[ClassificarBytes(B, ACBrStr('ÁÉÍÓÚ ãõç'))], 'UTF-8');
  // ConteudoEhUTF8 = False -> string nativa é convertida
  CheckTrue(FNFe.Gravar(Arq, '<teste>' + TXT_ESPECIAL_CURTO + '</teste>', '', False));
  B := LerArquivoBytes(Arq);
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[ClassificarBytes(B, ACBrStr('ÁÉÍÓÚ ãõç'))], 'nativa');
end;

procedure TTestNFeComponente.Enviar_SemNotas_GeraExcecao;
begin
  VerificarExcecao(EnviarSincrono);
end;

procedure TTestNFeComponente.Enviar_MaisDe50Notas_GeraExcecao;
var
  i: Integer;
begin
  for i := 1 to 51 do
    FNFe.NotasFiscais.Add;
  VerificarExcecao(EnviarAssincrono);
end;

procedure TTestNFeComponente.EnviarEvento_SemEventos_GeraExcecao;
begin
  VerificarExcecao(EnviarEvento1);
end;

procedure TTestNFeComponente.Cancelamento_SemNotas_GeraExcecao;
begin
  VerificarExcecao(CancelarSemJustificativa);
end;

procedure TTestNFeComponente.ImprimirEventoPDF_SemDANFE_GeraExcecao;
begin
  VerificarExcecao(ImprimirEventoPDF);
end;

procedure TTestNFeComponente.ImprimirInutilizacaoPDF_SemDANFE_GeraExcecao;
begin
  VerificarExcecao(ImprimirInutilizacaoPDF);
end;

procedure TTestNFeComponente.ImprimirPDF_SemDANFE_GeraExcecao;
begin
  PreencherNFe(FNFe, CenarioPadrao);
  VerificarExcecao(ImprimirNotasPDF);
end;

procedure TTestNFeComponente.EnviarEmail_SemACBrMail_GeraExcecao;
begin
  PreencherNFe(FNFe, CenarioPadrao);
  VerificarExcecao(EnviarEmailPrimeiraNota);
end;

procedure TTestNFeComponente.EnviarSincrono;
begin
  FNFe.Enviar(1, False, True);
end;

procedure TTestNFeComponente.EnviarAssincrono;
begin
  FNFe.Enviar(1, False, False);
end;

procedure TTestNFeComponente.EnviarEvento1;
begin
  FNFe.EnviarEvento(1);
end;

procedure TTestNFeComponente.CancelarSemJustificativa;
begin
  FNFe.Cancelamento('Justificativa de teste');
end;

procedure TTestNFeComponente.ImprimirEventoPDF;
begin
  FNFe.ImprimirEventoPDF;
end;

procedure TTestNFeComponente.ImprimirInutilizacaoPDF;
begin
  FNFe.ImprimirInutilizacaoPDF;
end;

procedure TTestNFeComponente.ImprimirNotasPDF;
begin
  FNFe.NotasFiscais.ImprimirPDF;
end;

procedure TTestNFeComponente.EnviarEmailPrimeiraNota;
begin
  FNFe.NotasFiscais.Items[0].EnviarEmail('destino@exemplo.com.br', 'Assunto', nil, False);
end;

{ Casos parametrizados ([TestCase] da suite DUnitX) }

procedure TTestNFeComponente.CstatConfirmada_100_True;
begin
  CstatConfirmada(100, True);
end;

procedure TTestNFeComponente.CstatConfirmada_150_True;
begin
  CstatConfirmada(150, True);
end;

procedure TTestNFeComponente.CstatConfirmada_204_False;
begin
  CstatConfirmada(204, False);
end;

procedure TTestNFeComponente.CstatConfirmada_302_False;
begin
  CstatConfirmada(302, False);
end;

procedure TTestNFeComponente.CstatProcessado_100_True;
begin
  CstatProcessado(100, True);
end;

procedure TTestNFeComponente.CstatProcessado_120_True;
begin
  CstatProcessado(120, True);
end;

procedure TTestNFeComponente.CstatProcessado_150_True;
begin
  CstatProcessado(150, True);
end;

procedure TTestNFeComponente.CstatProcessado_110_False;
begin
  CstatProcessado(110, False);
end;

procedure TTestNFeComponente.CstatProcessado_301_False;
begin
  CstatProcessado(301, False);
end;

procedure TTestNFeComponente.CstatProcessado_302_False;
begin
  CstatProcessado(302, False);
end;

procedure TTestNFeComponente.CstatProcessado_204_False;
begin
  CstatProcessado(204, False);
end;

procedure TTestNFeComponente.CstatCancelada_101_True;
begin
  CstatCancelada(101, True);
end;

procedure TTestNFeComponente.CstatCancelada_151_True;
begin
  CstatCancelada(151, True);
end;

procedure TTestNFeComponente.CstatCancelada_155_True;
begin
  CstatCancelada(155, True);
end;

procedure TTestNFeComponente.CstatCancelada_135_True;
begin
  CstatCancelada(135, True);
end;

procedure TTestNFeComponente.CstatCancelada_100_False;
begin
  CstatCancelada(100, False);
end;

initialization
  _RegisterTest('ACBrNFe.Atualizados', TTestNFeComponente);

end.
