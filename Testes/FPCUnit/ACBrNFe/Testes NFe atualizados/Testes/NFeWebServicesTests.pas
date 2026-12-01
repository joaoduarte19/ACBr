unit NFeWebServicesTests;

{$I ACBr.inc}

{ Todos os serviços SEFAZ do TACBrNFe com a SEFAZ simulada (NFeSefazMock).
  Em cada serviço verifica: requisição montada (bytes UTF-8 corretos),
  leitura do retorno (campos nativos com acentos) e efeitos colaterais
  (XMLOriginal/nfeProc, arquivos, eventos). }

interface

uses
  ACBrTests.Util, SysUtils, Classes, ACBrNFe, NFeSefazMock, NFeTesteBase;

type
  TTestNFeWebServices = class(TNFeTestCase)
  protected
    procedure SetUp; override;
    procedure TearDown; override;
    procedure Enviar_Sincrono_Autorizada(const ACenario: string);
    procedure Consultar_NotaNaoAutorizada_RetornoDoMetodo(const ACStat: Integer);
  private
    FNFe: TACBrNFe;
    FMock: TSefazMock;
    procedure CriarComNota(const ACenario: string = '55_RTC_INT_NCF');
    procedure AssertRequisicaoUTF8(const ATexto: string);
    procedure EnviarSincrono;  // usada com VerificarExcecao
  published

    procedure StatusServico;

    procedure Enviar_Sincrono_Autorizada_55_RTC_INT_NCF;
    procedure Enviar_Sincrono_Autorizada_55_SemRTC_IES_CF;
    procedure Enviar_Sincrono_Autorizada_55_RTC_EXT_NCF;
    procedure Enviar_Sincrono_Autorizada_65_RTC_INT_CF;

    procedure Enviar_Assincrono_Autorizada;
    procedure Enviar_Rejeicao_NaoConfirma;
    procedure Enviar_Denegada_NaoConfirmaNemProcessa;
    procedure Enviar_DigestDivergente_GeraExcecao;
    procedure Enviar_FalhaHTTP_GeraExcecao;
    procedure Enviar_RespostaSemDeclaracao;
    procedure Enviar_xMotivoComEntidades;
    procedure Enviar_SalvaArquivosDeEnvioERetorno;

    procedure Consultar_PorChave;

    { TACBrNFe.Consultar devolve True sempre que a SEFAZ responde; não olha o cStat.
      (TNFeConsulta.TratarResposta calcula o resultado, mas Consultar o ignora) }
    procedure Consultar_NotaNaoAutorizada_RetornoDoMetodo_217;
    procedure Consultar_NotaNaoAutorizada_RetornoDoMetodo_302;
    procedure Consultar_NotaCarregada_AtualizaNfeProc;
    procedure Cancelamento_GeraEventoEVinculaNFe;
    procedure EnviarCartaCorrecao_TextoAcentuado;
    procedure EnviarEvento_ManifestacaoDestinatario;
    procedure Inutilizar;
    procedure ConsultaCadastro_NomeAcentuado;
    procedure DistribuicaoDFePorUltNSU;
    procedure DistribuicaoDFePorNSU;
    procedure DistribuicaoDFePorChaveNFe;
    procedure AdministrarCSC_NFCe;
    procedure ObterListaChaves_NFCeSP;
    procedure ObterDownloadXml_NFCeSP;
    procedure GravarStream_Evento;
  end;

implementation

uses
  ACBrNFeNotasFiscais, ACBrNFe.Classes, ACBrNFe.Conversao, ACBrDFe.Conversao,
  ACBrNFe.EventoClass, ACBrUtil.Strings, ACBrUtil.XMLHTML,
  NFeXmlTesteHelpers;

procedure TTestNFeWebServices.Setup;
begin
  FMock := TSefazMock.Create;
  FNFe := nil;
end;

procedure TTestNFeWebServices.TearDown;
begin
  FreeAndNil(FNFe);
  FreeAndNil(FMock);
end;

procedure TTestNFeWebServices.EnviarSincrono;
begin
  FNFe.Enviar(1, False, True);
end;

procedure TTestNFeWebServices.CriarComNota(const ACenario: string);
var
  C: TCenarioNFe;
begin
  FreeAndNil(FNFe);
  C := CenarioPorCodigo(ACenario);
  FNFe := CriarACBrNFe(C.Modelo, FMock, 'ws\' + ACenario);
  PreencherNFe(FNFe, C);
end;

procedure TTestNFeWebServices.AssertRequisicaoUTF8(const ATexto: string);
var
  C: TCodificacao;
begin
  C := ClassificarStringACBr(FMock.UltimosDados, ATexto);
  LogEtapa(ACBrStr('Requisição ') + NomeServico(FMock.UltimoServico), 'envelope SOAP', C);
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[C], ACBrStr('Requisição ') + NomeServico(FMock.UltimoServico));
end;

procedure TTestNFeWebServices.StatusServico;
begin
  FNFe := CriarACBrNFe(55, FMock, 'ws');
  CheckTrue(FNFe.WebServices.StatusServico.Executar);
  CheckEquals(107, FNFe.WebServices.StatusServico.cStat);
  CheckEquals(ACBrStr('Serviço em Operação'), FNFe.WebServices.StatusServico.xMotivo, 'xMotivo nativo');
  CheckTrue(FMock.UltimoServico = ssStatus);
end;

procedure TTestNFeWebServices.Enviar_Sincrono_Autorizada(const ACenario: string);
var
  NF: NotaFiscal;
  C: TCodificacao;
begin
  CriarComNota(ACenario);
  FMock.xMotivoProtocolo := ACBrStr('Autorizado o uso da NF-e – ação');
  CheckTrue(FNFe.Enviar(1, False, True), 'Enviar: ' + FNFe.WebServices.Enviar.Msg);
  NF := FNFe.NotasFiscais.Items[0];
  AssertRequisicaoUTF8(ACBrStr('ÀÈÌÒÙ âêîôû'));
  CheckTrue(NF.Confirmada, 'Confirmada');
  CheckTrue(NF.Processada, 'Processada');
  CheckEquals(100, NF.cStat);
  CheckEquals(NPROT_TESTE, NF.NFe.procNFe.nProt);
  CheckEquals(FMock.xMotivoProtocolo, NF.Msg, 'Msg (xMotivo nativo)');
  C := ClassificarStringACBr(NF.XMLOriginal, ACBrStr('ÀÈÌÒÙ âêîôû'));
  LogEtapa(ACenario, 'nfeProc em XMLOriginal', C);
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[C], 'nfeProc');
  CheckEquals(1, Pos('<?xml version="1.0" encoding="UTF-8"?><nfeProc', NF.XMLOriginal), ACBrStr('início do nfeProc'));
  CheckEquals(1, ContarOcorrencias('<?xml', NF.XMLOriginal), ACBrStr('uma declaração'));
  CheckTrue(NF.VerificarAssinatura, NF.ErroValidacao);
end;

procedure TTestNFeWebServices.Enviar_Assincrono_Autorizada;
var
  NF: NotaFiscal;
begin
  CriarComNota;
  CheckTrue(FNFe.Enviar(1, False, False), FNFe.WebServices.Retorno.Msg);
  NF := FNFe.NotasFiscais.Items[0];
  CheckEquals('Autorizacao,RetAutorizacao', FMock.Requisicoes.CommaText);
  CheckEquals(NREC_TESTE, FNFe.WebServices.Retorno.Recibo);
  CheckTrue(NF.Confirmada);
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[ClassificarStringACBr(NF.XMLOriginal, ACBrStr('ÀÈÌÒÙ âêîôû'))]);
end;

procedure TTestNFeWebServices.Enviar_Rejeicao_NaoConfirma;
var
  NF: NotaFiscal;
begin
  CriarComNota;
  FMock.CStatProtocolo := 539;
  FMock.xMotivoProtocolo := ACBrStr('Rejeição: Duplicidade de NF-e, com diferença na Chave de Acesso');
  // Enviar gera exceção com o xMotivo quando a nota não é autorizada
  VerificarExcecao(EnviarSincrono, FMock.xMotivoProtocolo);
  NF := FNFe.NotasFiscais.Items[0];
  CheckFalse(NF.Confirmada, ACBrStr('Não deveria estar confirmada'));
  CheckEquals(539, FNFe.WebServices.Enviar.cStat);
  CheckEquals(FMock.xMotivoProtocolo, FNFe.WebServices.Enviar.xMotivo);
  CheckEquals(0, Pos('<nfeProc', NF.XMLOriginal), ACBrStr('Rejeitada não deve virar nfeProc'));
end;

procedure TTestNFeWebServices.Enviar_Denegada_NaoConfirmaNemProcessa;
var
  NF: NotaFiscal;
begin
  CriarComNota;
  FMock.CStatProtocolo := 302;
  FMock.xMotivoProtocolo := ACBrStr('Uso Denegado: Irregularidade fiscal do destinatário');
  VerificarExcecao(EnviarSincrono, FMock.xMotivoProtocolo);
  NF := FNFe.NotasFiscais.Items[0];
  // ACBr: CstatProcessado considera só 100/120/150 -> denegada não é "Processada"
  CheckFalse(NF.Processada, ACBrStr('Denegada (ACBr) não é Processada'));
  CheckFalse(NF.Confirmada, ACBrStr('Denegada não é confirmada'));
  CheckEquals(302, FNFe.WebServices.Enviar.cStat);
end;

procedure TTestNFeWebServices.Enviar_DigestDivergente_GeraExcecao;
begin
  CriarComNota;
  FMock.DigestDivergente := True;
  VerificarExcecao(EnviarSincrono);
end;

procedure TTestNFeWebServices.Enviar_FalhaHTTP_GeraExcecao;
begin
  CriarComNota;
  FMock.FalharHTTP := True;
  VerificarExcecao(EnviarSincrono);
end;

procedure TTestNFeWebServices.Enviar_RespostaSemDeclaracao;
begin
  CriarComNota;
  FMock.SemDeclaracaoNaResposta := True;
  FMock.xMotivoProtocolo := ACBrStr('Autorizado – resposta sem declaração');
  CheckTrue(FNFe.Enviar(1, False, True));
  CheckEquals(FMock.xMotivoProtocolo, FNFe.NotasFiscais.Items[0].NFe.procNFe.xMotivo);
  CheckEquals(NOMES_COD[cdUTF8Correto],
    NOMES_COD[ClassificarStringACBr(FNFe.NotasFiscais.Items[0].XMLOriginal, ACBrStr('ÀÈÌÒÙ âêîôû'))]);
end;

procedure TTestNFeWebServices.Enviar_xMotivoComEntidades;
begin
  CriarComNota;
  FMock.xMotivoProtocolo := 'Autorizado: A &amp; B &lt;x&gt; &quot;ok&quot; a&#231;&#227;o';
  CheckTrue(FNFe.Enviar(1, False, False), ACBrStr('assíncrono'));
  CheckEquals(ACBrStr('Autorizado: A & B <x> "ok" ação'), FNFe.NotasFiscais.Items[0].NFe.procNFe.xMotivo);
end;

procedure TTestNFeWebServices.Enviar_SalvaArquivosDeEnvioERetorno;
var
  NF: NotaFiscal;
  Pasta: string;
begin
  CriarComNota;
  FNFe.Enviar(1, False, True);
  NF := FNFe.NotasFiscais.Items[0];
  Pasta := FNFe.Configuracoes.Arquivos.PathSalvar;
  CheckTrue(FileExists(Pasta + '1-env-lot.xml'), 'env-lot');
  CheckTrue(FileExists(Pasta + '1-rec.xml'), 'rec');
  CheckTrue(FileExists(NF.NomeArq), 'nfeProc gravado: ' + NF.NomeArq);
  CheckEquals(NOMES_COD[cdUTF8Correto],
    NOMES_COD[ClassificarBytes(LerArquivoBytes(NF.NomeArq), ACBrStr('ÀÈÌÒÙ âêîôû'))], 'arquivo nfeProc');
  CheckEquals(NOMES_COD[cdUTF8Correto],
    NOMES_COD[ClassificarBytes(LerArquivoBytes(Pasta + '1-env-lot.xml'), ACBrStr('ÀÈÌÒÙ âêîôû'))], 'arquivo env-lot');
end;

procedure TTestNFeWebServices.Consultar_PorChave;
begin
  FNFe := CriarACBrNFe(55, FMock, 'ws');
  FMock.xMotivoProtocolo := 'Autorizado o uso da NF-e';
  CheckTrue(FNFe.Consultar('35261118760540000139550030000000831312257860'));
  CheckTrue(FMock.UltimoServico = ssConsulta);
  CheckEquals(100, FNFe.WebServices.Consulta.cStat);
  CheckEquals(NPROT_TESTE, FNFe.WebServices.Consulta.Protocolo);
end;

procedure TTestNFeWebServices.Consultar_NotaNaoAutorizada_RetornoDoMetodo(const ACStat: Integer);
var
  R, RExec: Boolean;
begin
  FNFe := CriarACBrNFe(55, FMock, 'ws');
  FMock.CStatProtocolo := ACStat;
  if ACStat = 217 then
    FMock.xMotivoProtocolo := ACBrStr('Rejeição: NF-e não consta na base de dados da SEFAZ')
  else
    FMock.xMotivoProtocolo := ACBrStr('Uso Denegado: Irregularidade fiscal do destinatário');
  R := FNFe.Consultar('35261118760540000139550030000000831312257860');
  RExec := FNFe.WebServices.Consulta.Executar;
  LogLinha(Format('  [Consulta cStat %d] Consultar=%s  WebServices.Consulta.Executar=%s  cStat=%d  xMotivo="%s"',
    [ACStat, SysUtils.BoolToStr(R, True), SysUtils.BoolToStr(RExec, True),
     FNFe.WebServices.Consulta.cStat, FNFe.WebServices.Consulta.XMotivo]));
  CheckEquals(ACStat, FNFe.WebServices.Consulta.cStat, 'cStat');
  CheckFalse(RExec, ACBrStr('WebServices.Consulta.Executar deve indicar que a nota não está autorizada'));
  CheckTrue(R, 'Comportamento mudou: Consultar passou a refletir o cStat');
end;

procedure TTestNFeWebServices.Consultar_NotaCarregada_AtualizaNfeProc;
var
  NF: NotaFiscal;
begin
  CriarComNota;
  FNFe.NotasFiscais.Assinar;
  NF := FNFe.NotasFiscais.Items[0];
  FMock.xMotivoProtocolo := ACBrStr('Autorizado – consulta');
  // a consulta compara o digest da nota com o digVal devolvido
  FMock.DefinirProtocolo(NF.NumID, NF.NFe.signature.DigestValue);
  CheckTrue(FNFe.Consultar, FNFe.WebServices.Consulta.Msg);
  CheckTrue(Pos('<nfeProc', NF.XMLOriginal) > 0, 'XMLOriginal deve virar nfeProc');
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[ClassificarStringACBr(NF.XMLOriginal, ACBrStr('ÀÈÌÒÙ âêîôû'))]);
  CheckTrue(NF.VerificarAssinatura, NF.ErroValidacao);
end;

procedure TTestNFeWebServices.Cancelamento_GeraEventoEVinculaNFe;
var
  Just: string;
begin
  CriarComNota;
  FNFe.Enviar(1, False, True);
  FMock.Requisicoes.Clear;
  Just := ACBrStr('Cancelamento por erro de digitação - ação & teste');
  CheckTrue(FNFe.Cancelamento(Just, 1), 'Cancelamento');
  CheckEquals('Consulta,Evento', FMock.Requisicoes.CommaText);
  AssertRequisicaoUTF8(ACBrStr('digitação'));
  CheckEquals(1, FNFe.EventoNFe.Evento.Count);
  CheckEquals(135, FNFe.WebServices.EnvEvento.EventoRetorno.retEvento.Items[0].RetInfEvento.cStat);
  CheckEquals(Just, FNFe.EventoNFe.Evento[0].InfEvento.detEvento.xJust);
end;

procedure TTestNFeWebServices.EnviarCartaCorrecao_TextoAcentuado;
var
  CORRECAO: string;
begin
  CORRECAO := ACBrStr('Correção do endereço: Rua São João, nº 10 - Ação & Cia <teste>');
  CriarComNota;
  FNFe.NotasFiscais.Assinar;
  with FNFe.CartaCorrecao.CCe.Evento.New do
  begin
    infEvento.chNFe := FNFe.NotasFiscais.Items[0].NumID;
    infEvento.CNPJ := CNPJ_EMIT;
    infEvento.cOrgao := 35;
    infEvento.dhEvento := Now;
    infEvento.nSeqEvento := 1;
    infEvento.detEvento.xCorrecao := CORRECAO;
  end;
  CheckTrue(FNFe.EnviarCartaCorrecao(1));
  AssertRequisicaoUTF8(ACBrStr('endereço'));
  CheckTrue(Pos('&amp;', FMock.UltimosDados) > 0, ACBrStr('& escapado na requisição'));
  CheckEquals(135, FNFe.WebServices.EnvEvento.EventoRetorno.retEvento.Items[0].RetInfEvento.cStat);
end;

procedure TTestNFeWebServices.EnviarEvento_ManifestacaoDestinatario;
begin
  FNFe := CriarACBrNFe(55, FMock, 'ws');
  FNFe.EventoNFe.Evento.Clear;
  with FNFe.EventoNFe.Evento.New do
  begin
    infEvento.cOrgao := 91;
    infEvento.chNFe := '35261118760540000139550030000000831312257860';
    infEvento.CNPJ := '05481336000137';
    infEvento.dhEvento := Now;
    infEvento.tpEvento := teManifDestOperNaoRealizada;
    infEvento.detEvento.xJust := ACBrStr('Operação não realizada - mercadoria devolvida');
  end;
  CheckTrue(FNFe.EnviarEvento(1));
  CheckTrue(Pos('210240', FMock.UltimosDados) > 0, 'tpEvento 210240');
  AssertRequisicaoUTF8(ACBrStr('Operação'));
end;

procedure TTestNFeWebServices.Inutilizar;
begin
  FNFe := CriarACBrNFe(55, FMock, 'ws');
  FNFe.Inutilizar(CNPJ_EMIT, ACBrStr('Inutilização por quebra de sequência - ação'), 26, 1, 10, 12);
  CheckTrue(FMock.UltimoServico = ssInutilizacao);
  AssertRequisicaoUTF8(ACBrStr('sequência'));
  CheckEquals(102, FNFe.WebServices.Inutilizacao.cStat);
  CheckEquals(NPROT_TESTE, FNFe.WebServices.Inutilizacao.Protocolo);
end;

procedure TTestNFeWebServices.ConsultaCadastro_NomeAcentuado;
begin
  FNFe := CriarACBrNFe(55, FMock, 'ws');
  FNFe.WebServices.ConsultaCadastro.UF := 'SP';
  FNFe.WebServices.ConsultaCadastro.CNPJ := CNPJ_EMIT;
  CheckTrue(FNFe.WebServices.ConsultaCadastro.Executar);
  CheckEquals(111, FNFe.WebServices.ConsultaCadastro.cStat);
  CheckEquals(FMock.NomeEmitenteCadastro,
    FNFe.WebServices.ConsultaCadastro.RetConsCad.InfCad[0].xNome, 'xNome nativo');
  CheckEquals(ACBrStr('TATUÍ'), FNFe.WebServices.ConsultaCadastro.RetConsCad.InfCad[0].xMun);
end;

procedure TTestNFeWebServices.DistribuicaoDFePorUltNSU;
begin
  FNFe := CriarACBrNFe(55, FMock, 'ws');
  CheckTrue(FNFe.DistribuicaoDFePorUltNSU(35, CNPJ_EMIT, '0'));
  CheckTrue(Pos('<ultNSU>', FMock.UltimosDados) > 0);
  with FNFe.WebServices.DistribuicaoDFe.retDistDFeInt do
  begin
    CheckEquals(138, cStat);
    CheckEquals(1, docZip.Count);
    CheckEquals(ACBrStr('EMITENTE AÇÃO LTDA'), docZip[0].resDFe.xNome, 'xNome do resNFe (gzip/base64)');
  end;
end;

procedure TTestNFeWebServices.DistribuicaoDFePorNSU;
begin
  FNFe := CriarACBrNFe(55, FMock, 'ws');
  CheckTrue(FNFe.DistribuicaoDFePorNSU(35, CNPJ_EMIT, '1'));
  CheckTrue(Pos('<consNSU>', FMock.UltimosDados) > 0);
end;

procedure TTestNFeWebServices.DistribuicaoDFePorChaveNFe;
begin
  FNFe := CriarACBrNFe(55, FMock, 'ws');
  CheckTrue(FNFe.DistribuicaoDFePorChaveNFe(35, CNPJ_EMIT, '35261118760540000139550030000000831312257860'));
  CheckTrue(Pos('<consChNFe>', FMock.UltimosDados) > 0);
end;

procedure TTestNFeWebServices.AdministrarCSC_NFCe;
begin
  FNFe := CriarACBrNFe(65, FMock, 'ws');
  FNFe.Configuracoes.WebServices.UF := 'AM';
  CheckTrue(FNFe.AdministrarCSC('18760540', ioConsultaCSC, 0, ''));
  CheckTrue(FMock.UltimoServico = ssAdmCSC);
  CheckEquals(150, FNFe.WebServices.AdministrarCSCNFCe.retAdmCSCNFCe.cStat);
end;

procedure TTestNFeWebServices.ObterListaChaves_NFCeSP;
begin
  FNFe := CriarACBrNFe(65, FMock, 'ws');
  FNFe.ObterListaChaves(EncodeDate(2026, 11, 10), EncodeDate(2026, 11, 10) + 0.99);
  CheckTrue(FMock.UltimoServico = ssObterListagem, ACBrStr('serviço chamado'));
  CheckEquals(2, FNFe.WebServices.ObterDFe.RetObterDFe.chNFCe.Count);
end;

procedure TTestNFeWebServices.ObterDownloadXml_NFCeSP;
begin
  FNFe := CriarACBrNFe(65, FMock, 'ws');
  FNFe.ObterDownloadXml('35261118760540000139650010000000011000000016');
  CheckTrue(FMock.UltimoServico = ssObterDownload, ACBrStr('serviço chamado'));
  CheckEquals(100, FNFe.WebServices.ObterDFe.RetObterDFe.cStat);
end;

procedure TTestNFeWebServices.GravarStream_Evento;
var
  MS: TMemoryStream;
  B: AnsiString;
begin
  FNFe := CriarACBrNFe(55, FMock, 'ws');
  with FNFe.EventoNFe.Evento.New do
  begin
    infEvento.cOrgao := 35;
    infEvento.chNFe := '35261118760540000139550030000000831312257860';
    infEvento.CNPJ := CNPJ_EMIT;
    infEvento.dhEvento := Now;
    infEvento.tpEvento := teCCe;
    infEvento.nSeqEvento := 1;
    infEvento.detEvento.xCorrecao := ACBrStr('Correção da razão social do destinatário');
  end;
  MS := TMemoryStream.Create;
  try
    CheckTrue(FNFe.GravarStream(MS));
    SetLength(B, MS.Size);
    MS.Position := 0;
    if MS.Size > 0 then
      MS.ReadBuffer(B[1], MS.Size);
  finally
    MS.Free;
  end;
  GravarBytesArquivo(PastaSaidaTeste('ws') + 'gravarstream-evento.xml', B);
  LogLinha('  GravarStream(evento): ' + string(Copy(B, 1, 200)));
  CheckTrue(Pos(AnsiString('<envEvento'), B) > 0, 'envEvento no stream');
  { ACHADO: TACBrNFe.GravarStream chama EventoNFe.GerarXML sem aplicar as
    configurações do componente: RetirarAcentos fica no padrão (True) e versao="".
    O XML do stream difere do que é efetivamente enviado à SEFAZ. }
  CheckEquals(0, Pos(AnsiString('versao=""'), B), 'ACHADO: evento no stream com versao vazia');
  CheckEquals(NOMES_COD[cdUTF8Correto], NOMES_COD[ClassificarBytes(B, ACBrStr('Correção'))],
    ACBrStr('ACHADO: GravarStream remove os acentos do evento (RetirarAcentos não vem da configuração)'));
end;

{ Casos parametrizados ([TestCase] da suite DUnitX) }

procedure TTestNFeWebServices.Enviar_Sincrono_Autorizada_55_RTC_INT_NCF;
begin
  Enviar_Sincrono_Autorizada('55_RTC_INT_NCF');
end;

procedure TTestNFeWebServices.Enviar_Sincrono_Autorizada_55_SemRTC_IES_CF;
begin
  Enviar_Sincrono_Autorizada('55_SemRTC_IES_CF');
end;

procedure TTestNFeWebServices.Enviar_Sincrono_Autorizada_55_RTC_EXT_NCF;
begin
  Enviar_Sincrono_Autorizada('55_RTC_EXT_NCF');
end;

procedure TTestNFeWebServices.Enviar_Sincrono_Autorizada_65_RTC_INT_CF;
begin
  Enviar_Sincrono_Autorizada('65_RTC_INT_CF');
end;

procedure TTestNFeWebServices.Consultar_NotaNaoAutorizada_RetornoDoMetodo_217;
begin
  Consultar_NotaNaoAutorizada_RetornoDoMetodo(217);
end;

procedure TTestNFeWebServices.Consultar_NotaNaoAutorizada_RetornoDoMetodo_302;
begin
  Consultar_NotaNaoAutorizada_RetornoDoMetodo(302);
end;

initialization
  _RegisterTest('ACBrNFe.Atualizados', TTestNFeWebServices);

end.
