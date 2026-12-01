unit NFeFusoHorarioTests;

{$I ACBr.inc}

{ Fuso horário (offset) nas datas/horas da NF-e: dhEmi, dhSaiEnt, dhEvento, dhRecbto.

  Como o ACBr trabalha:
   - Geração: o offset vem do TimeZoneConf GLOBAL (ACBrUtil.DateTime), copiado de
     Configuracoes.WebServices.TimeZoneConf em NotaFiscal.GerarXML. Modos:
       tzSistema = fuso do Windows | tzPCN = pela UF | tzManual = TimeZoneStr
   - Leitura: ParseDataHora DESCARTA o offset; o objeto guarda só a hora de relógio.
     Ao gerar de novo, o offset vem da configuração ATUAL, não do XML original.

  Verifica: offset gerado em cada modo, horário de verão (até 2018), validação do
  TimeZoneStr, preservação do offset ao recarregar/regerar/assinar, INI/JSON,
  protocolo (dhRecbto), evento (dhEvento) e isolamento entre componentes. }

interface

uses
  ACBrTests.Util, SysUtils, Classes, ACBrNFe, NFeSefazMock, NFeTesteBase;

type
  TTestNFeFusoHorario = class(TNFeTestCase)
  protected
    procedure SetUp; override;
    procedure TearDown; override;
    procedure PorUF_OffsetDaUF(const AUF: string; ACUF: Integer; const AEsperado: string);
    procedure Manual_dhEmiEdhSaiEntUsamOffsetConfigurado(const AOffset: string);
    procedure Manual_TimeZoneStrInvalido_GeraExcecao(const AOffset: string);
    procedure PorUF_HorarioDeVerao(const AUF: string; ACUF, AAno, AMes, ADia: Integer; const AEsperado: string);
    procedure IdaEVolta_PreservaOffset(const AFormato: string);
  private
    FNFe: TACBrNFe;
    FMock: TSefazMock;
    FOffsetTeste: string;
    procedure AtribuirTimeZoneStr;  // usada com VerificarExcecao
    procedure Configurar(ANFe: TACBrNFe; const AModo: string; const AOffset: string = '');
    function GerarComOffset(const AOffset: string): string;
  published

    // ---- Geração ----
    procedure Sistema_UsaFusoDoWindows;

    procedure PorUF_OffsetDaUF_SP_35_03_00;
    procedure PorUF_OffsetDaUF_RJ_33_03_00;
    procedure PorUF_OffsetDaUF_DF_53_03_00;
    procedure PorUF_OffsetDaUF_PA_15_03_00;
    procedure PorUF_OffsetDaUF_RS_43_03_00;
    procedure PorUF_OffsetDaUF_AM_13_04_00;
    procedure PorUF_OffsetDaUF_MS_50_04_00;
    procedure PorUF_OffsetDaUF_MT_51_04_00;
    procedure PorUF_OffsetDaUF_RO_11_04_00;
    procedure PorUF_OffsetDaUF_RR_14_04_00;
    procedure PorUF_OffsetDaUF_AC_12_05_00;

    procedure Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_02_00;
    procedure Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_03_00;
    procedure Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_04_00;
    procedure Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_05_00;
    procedure Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_00_00;
    procedure Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_03_30;

    procedure Manual_TimeZoneStrAntesDoModo_EhDescartado;

    procedure Manual_TimeZoneStrInvalido_GeraExcecao_03_00;
    procedure Manual_TimeZoneStrInvalido_GeraExcecao_3_00;
    procedure Manual_TimeZoneStrInvalido_GeraExcecao_abc;
    procedure Manual_TimeZoneStrInvalido_GeraExcecao_0300;

    procedure PorUF_HorarioDeVerao_SP_35_2018_12_10_02_00;
    procedure PorUF_HorarioDeVerao_MS_50_2018_12_10_03_00;
    procedure PorUF_HorarioDeVerao_AM_13_2018_12_10_04_00;
    procedure PorUF_HorarioDeVerao_SP_35_2026_12_10_03_00;
    procedure PorUF_HorarioDeVerao_MS_50_2026_12_10_04_00;

    // ---- Leitura / preservação ----
    procedure Leitura_GuardaHoraDeRelogioEDescartaOffset;
    procedure Leitura_XMLOriginalPreservaOffset;
    procedure Regerar_LoadFromStringAGerarNFe_PreservaOffset;
    procedure Assinar_NotaCarregadaDeOutroFuso_PreservaOffset;

    procedure IdaEVolta_PreservaOffset_INI;
    procedure IdaEVolta_PreservaOffset_JSON;

    // ---- Protocolo / evento / isolamento ----
    procedure Protocolo_dhRecbtoComOffsetDaSEFAZ_PreservadoNoNfeProc;
    procedure Evento_dhEventoUsaOffsetDoComponente;
    procedure DoisComponentes_OffsetsIndependentes;
  end;

implementation

uses
  StrUtils, ACBrNFeNotasFiscais, ACBrNFe.Classes, ACBrDFe.Conversao, ACBrUtil.DateTime,
  ACBrUtil.Strings, ACBrUtil.XMLHTML,
  NFeXmlTesteHelpers;

{ Offset no fim do conteúdo da tag, ex.: <dhEmi>2026-11-10T10:00:00-05:00</dhEmi> -> -05:00 }
function OffsetDe(const AXML, ATag: string): string;
var
  V: string;
begin
  V := RetornarConteudoEntre(AXML, '<' + ATag + '>', '</' + ATag + '>');
  Result := Copy(V, Length(V) - 5, 6);
end;

function HoraDe(const AXML, ATag: string): string;
var
  V: string;
begin
  V := RetornarConteudoEntre(AXML, '<' + ATag + '>', '</' + ATag + '>');
  Result := Copy(V, 12, 8);
end;

{ TTestNFeFusoHorario }

procedure TTestNFeFusoHorario.Setup;
begin
  FMock := TSefazMock.Create;
  FNFe := CriarACBrNFe(55, FMock, 'fuso');
end;

procedure TTestNFeFusoHorario.TearDown;
begin
  FreeAndNil(FNFe);
  FreeAndNil(FMock);
  // não deixar o TimeZoneConf global "sujo" para os demais fixtures
  TimeZoneConf.ModoDeteccao := tzSistema;
end;

procedure TTestNFeFusoHorario.Configurar(ANFe: TACBrNFe; const AModo, AOffset: string);
begin
  with ANFe.Configuracoes.WebServices.TimeZoneConf do
    if AModo = 'manual' then
    begin
      ModoDeteccao := tzManual;      // o modo PRECISA vir antes do TimeZoneStr
      TimeZoneStr := AOffset;
    end
    else if AModo = 'uf' then
      ModoDeteccao := tzPCN
    else
      ModoDeteccao := tzSistema;
end;

function TTestNFeFusoHorario.GerarComOffset(const AOffset: string): string;
var
  N: TACBrNFe;
begin
  { NF-e gerada e assinada "em outro fuso" (ex.: emitente do Acre) }
  N := CriarACBrNFe(55, nil, 'fuso');
  try
    Configurar(N, 'manual', AOffset);
    PreencherNFe(N, CenarioPorCodigo('55_RTC_INT_NCF'));
    N.NotasFiscais.Assinar;
    Result := N.NotasFiscais.Items[0].XMLAssinado;
  finally
    N.Free;
  end;
end;

// ------------------------------------------------------------------ Geração

procedure TTestNFeFusoHorario.Sistema_UsaFusoDoWindows;
var
  X: string;
begin
  Configurar(FNFe, 'sistema');
  PreencherNFe(FNFe, CenarioPadrao);
  X := FNFe.NotasFiscais.Items[0].GerarXML;
  LogLinha('  [Fuso sistema] Windows=' + GetUTCSistema + ' dhEmi=' +
    RetornarConteudoEntre(X, '<dhEmi>', '</dhEmi>'));
  CheckEquals(GetUTCSistema, OffsetDe(X, 'dhEmi'));
end;

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF(const AUF: string; ACUF: Integer; const AEsperado: string);
var
  NF: NotaFiscal;
  X: string;
begin
  Configurar(FNFe, 'uf');
  NF := PreencherNFe(FNFe, CenarioPadrao);
  NF.NFe.Ide.cUF := ACUF;
  NF.NFe.Emit.EnderEmit.UF := AUF;
  X := NF.GerarXML;
  CheckEquals(AEsperado, OffsetDe(X, 'dhEmi'), 'dhEmi ' + AUF);
  CheckEquals(AEsperado, OffsetDe(X, 'dhSaiEnt'), 'dhSaiEnt ' + AUF);
end;

procedure TTestNFeFusoHorario.Manual_dhEmiEdhSaiEntUsamOffsetConfigurado(const AOffset: string);
var
  X: string;
begin
  Configurar(FNFe, 'manual', AOffset);
  PreencherNFe(FNFe, CenarioPadrao);
  X := FNFe.NotasFiscais.Items[0].GerarXML;
  CheckEquals(AOffset, OffsetDe(X, 'dhEmi'), 'dhEmi');
  CheckEquals(AOffset, OffsetDe(X, 'dhSaiEnt'), 'dhSaiEnt');
  CheckEquals('10:00:00', HoraDe(X, 'dhEmi'), ACBrStr('hora de relógio não deve mudar'));
end;

procedure TTestNFeFusoHorario.Manual_TimeZoneStrAntesDoModo_EhDescartado;
var
  X: string;
begin
  { ACHADO (documentado): TTimeZoneConf.SetTimeZoneStr ignora o valor quando o modo
    ainda não é tzManual. Atribuir TimeZoneStr ANTES de ModoDeteccao perde o offset. }
  with FNFe.Configuracoes.WebServices.TimeZoneConf do
  begin
    TimeZoneStr := '-05:00';
    ModoDeteccao := tzManual;
  end;
  PreencherNFe(FNFe, CenarioPadrao);
  X := FNFe.NotasFiscais.Items[0].GerarXML;
  LogLinha('  ACHADO: TimeZoneStr antes do modo -> dhEmi com ' + OffsetDe(X, 'dhEmi') + ' (pedido -05:00)');
  CheckNotEquals('-05:00', OffsetDe(X, 'dhEmi'),
    ACBrStr('Comportamento mudou: TimeZoneStr atribuído antes do modo passou a valer'));
end;

procedure TTestNFeFusoHorario.AtribuirTimeZoneStr;
begin
  FNFe.Configuracoes.WebServices.TimeZoneConf.TimeZoneStr := FOffsetTeste;
end;

procedure TTestNFeFusoHorario.Manual_TimeZoneStrInvalido_GeraExcecao(const AOffset: string);
begin
  FNFe.Configuracoes.WebServices.TimeZoneConf.ModoDeteccao := tzManual;
  FOffsetTeste := AOffset;
  VerificarExcecao(AtribuirTimeZoneStr);
end;

procedure TTestNFeFusoHorario.PorUF_HorarioDeVerao(const AUF: string; ACUF, AAno, AMes, ADia: Integer;
  const AEsperado: string);
var
  NF: NotaFiscal;
  X: string;
begin
  Configurar(FNFe, 'uf');
  NF := PreencherNFe(FNFe, CenarioPadrao);
  NF.NFe.Ide.cUF := ACUF;
  NF.NFe.Emit.EnderEmit.UF := AUF;
  NF.NFe.Ide.dEmi := EncodeDate(AAno, AMes, ADia) + EncodeTime(10, 0, 0, 0);
  NF.NFe.Ide.dSaiEnt := NF.NFe.Ide.dEmi;
  X := NF.GerarXML;
  CheckEquals(AEsperado, OffsetDe(X, 'dhEmi'));
end;

// ------------------------------------------------------------------ Leitura

procedure TTestNFeFusoHorario.Leitura_GuardaHoraDeRelogioEDescartaOffset;
var
  X: string;
  H, M, S, MS: Word;
begin
  X := GerarComOffset('-05:00');            // 10:00:00-05:00 (= 12:00 em Brasília)
  Configurar(FNFe, 'sistema');
  FNFe.NotasFiscais.LoadFromString(X);
  DecodeTime(FNFe.NotasFiscais.Items[0].NFe.Ide.dEmi, H, M, S, MS);
  LogLinha(Format(ACBrStr('  [Leitura] dhEmi=%s -> Ide.dEmi=%.2d:%.2d (offset não fica no objeto)'),
    [RetornarConteudoEntre(X, '<dhEmi>', '</dhEmi>'), H, M]));
  CheckEquals(10, Integer(H), ACBrStr('Ide.dEmi guarda a hora de relógio do XML (sem converter fuso)'));
end;

procedure TTestNFeFusoHorario.Leitura_XMLOriginalPreservaOffset;
var
  X: string;
begin
  X := GerarComOffset('-05:00');
  Configurar(FNFe, 'sistema');
  FNFe.NotasFiscais.LoadFromString(X);
  CheckEquals('-05:00', OffsetDe(FNFe.NotasFiscais.Items[0].XMLOriginal, 'dhEmi'),
    ACBrStr('XMLOriginal (sem regerar) mantém o offset original'));
  CheckTrue(FNFe.NotasFiscais.Items[0].VerificarAssinatura);
end;

procedure TTestNFeFusoHorario.Regerar_LoadFromStringAGerarNFe_PreservaOffset;
var
  X, R: string;
begin
  X := GerarComOffset('-05:00');
  Configurar(FNFe, 'sistema');                 // máquina em -03:00
  FNFe.NotasFiscais.LoadFromString(X, True);   // AGerarNFe = True
  R := FNFe.NotasFiscais.Items[0].XMLOriginal;
  LogLinha(Format('  [Regerar] original %s -> regerado %s',
    [RetornarConteudoEntre(X, '<dhEmi>', '</dhEmi>'), RetornarConteudoEntre(R, '<dhEmi>', '</dhEmi>')]));
  CheckEquals('-05:00', OffsetDe(R, 'dhEmi'),
    ACBrStr('Ao regerar, o offset do XML original foi trocado pelo da configuração: o instante da emissão mudou'));
end;

procedure TTestNFeFusoHorario.Assinar_NotaCarregadaDeOutroFuso_PreservaOffset;
var
  X, R: string;
begin
  { Cenário real: XML assinado em outro fuso, carregado e enviado (Enviar chama
    Assinar, que REGERA o XML a partir do objeto). }
  X := GerarComOffset('-05:00');
  Configurar(FNFe, 'sistema');
  FNFe.NotasFiscais.LoadFromString(X);
  FNFe.NotasFiscais.Assinar;
  R := FNFe.NotasFiscais.Items[0].XMLAssinado;
  LogLinha(Format('  [Assinar nota carregada] original %s -> reassinado %s',
    [RetornarConteudoEntre(X, '<dhEmi>', '</dhEmi>'), RetornarConteudoEntre(R, '<dhEmi>', '</dhEmi>')]));
  CheckEquals('-05:00', OffsetDe(R, 'dhEmi'),
    'Assinar uma nota carregada trocou o offset do dhEmi');
end;

procedure TTestNFeFusoHorario.IdaEVolta_PreservaOffset(const AFormato: string);
var
  N1: TACBrNFe;
  T, R: string;
begin
  N1 := CriarACBrNFe(55, nil, 'fuso');
  try
    Configurar(N1, 'manual', '-05:00');
    PreencherNFe(N1, CenarioPadrao);
    N1.NotasFiscais.Items[0].GerarXML;
    if AFormato = 'INI' then T := N1.NotasFiscais.Items[0].GerarNFeIni
    else T := N1.NotasFiscais.Items[0].GerarJSON;
  finally
    N1.Free;
  end;
  Configurar(FNFe, 'sistema');
  if AFormato = 'INI' then FNFe.NotasFiscais.LoadFromIni(T)
  else FNFe.NotasFiscais.LoadFromJSON(T);
  R := FNFe.NotasFiscais.Items[0].GerarXML;
  LogLinha(Format(ACBrStr('  [%s] dhEmi gerado -05:00 -> após ida e volta: %s (%s)'), [AFormato,
    RetornarConteudoEntre(R, '<dhEmi>', '</dhEmi>'),
    IfThen(Pos('-05:00', T) > 0, 'offset presente no ' + AFormato, 'offset AUSENTE no ' + AFormato)]));
  CheckEquals('-05:00', OffsetDe(R, 'dhEmi'), AFormato + ACBrStr(' não preserva o offset do dhEmi'));
end;

// ------------------------------------------------------------------ Protocolo / evento

procedure TTestNFeFusoHorario.Protocolo_dhRecbtoComOffsetDaSEFAZ_PreservadoNoNfeProc;
var
  NF: NotaFiscal;
  H, M, S, MS: Word;
begin
  Configurar(FNFe, 'sistema');
  FMock.DhRecbtoProtocolo := '2026-11-10T09:00:38-04:00';   // SEFAZ-AM
  PreencherNFe(FNFe, CenarioPadrao);
  CheckTrue(FNFe.Enviar(1, False, True));
  NF := FNFe.NotasFiscais.Items[0];
  CheckTrue(Pos('<dhRecbto>2026-11-10T09:00:38-04:00</dhRecbto>', NF.XMLOriginal) > 0,
    'nfeProc deve manter o dhRecbto da SEFAZ com o offset original');
  DecodeTime(NF.NFe.procNFe.dhRecbto, H, M, S, MS);
  CheckEquals(9, Integer(H), ACBrStr('procNFe.dhRecbto guarda a hora de relógio'));
end;

procedure TTestNFeFusoHorario.Evento_dhEventoUsaOffsetDoComponente;
var
  N2: TACBrNFe;
  Off: string;
begin
  { O XML do evento usa o TimeZoneConf GLOBAL; ele só é atualizado a partir da
    configuração do componente em NotaFiscal.GerarXML. }
  N2 := CriarACBrNFe(55, nil, 'fuso');      // "outro" componente, gera NF-e em -02:00
  try
    Configurar(N2, 'manual', '-02:00');
    PreencherNFe(N2, CenarioPadrao);
    N2.NotasFiscais.Items[0].GerarXML;
  finally
    N2.Free;
  end;

  Configurar(FNFe, 'manual', '-05:00');     // este componente quer -05:00
  with FNFe.EventoNFe.Evento.New do
  begin
    infEvento.cOrgao := 35;
    infEvento.chNFe := '35261118760540000139550030000000831312257860';
    infEvento.CNPJ := CNPJ_EMIT;
    infEvento.dhEvento := EncodeDate(2026, 11, 10) + EncodeTime(11, 0, 0, 0);
    infEvento.tpEvento := teCCe;
    infEvento.nSeqEvento := 1;
    infEvento.detEvento.xCorrecao := ACBrStr('Correção do endereço do destinatário');
  end;
  CheckTrue(FNFe.EnviarEvento(1));
  Off := OffsetDe(FMock.UltimosDados, 'dhEvento');
  LogLinha('  [Evento] componente -05:00 -> dhEvento enviado com ' + Off);
  CheckEquals('-05:00', Off, ACBrStr('dhEvento não usou o fuso configurado no componente'));
end;

procedure TTestNFeFusoHorario.DoisComponentes_OffsetsIndependentes;
var
  A, B: TACBrNFe;
  XA1, XB, XA2: string;
begin
  A := CriarACBrNFe(55, nil, 'fuso');
  B := CriarACBrNFe(55, nil, 'fuso');
  try
    Configurar(A, 'manual', '-05:00');
    Configurar(B, 'manual', '-02:00');
    PreencherNFe(A, CenarioPadrao);
    PreencherNFe(B, CenarioPadrao);
    XA1 := A.NotasFiscais.Items[0].GerarXML;
    XB := B.NotasFiscais.Items[0].GerarXML;
    XA2 := A.NotasFiscais.Items[0].GerarXML;
    CheckEquals('-05:00', OffsetDe(XA1, 'dhEmi'), 'A antes de B');
    CheckEquals('-02:00', OffsetDe(XB, 'dhEmi'), 'B');
    CheckEquals('-05:00', OffsetDe(XA2, 'dhEmi'), 'A depois de B');
  finally
    B.Free;
    A.Free;
  end;
end;

{ Casos parametrizados ([TestCase] da suite DUnitX) }

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF_SP_35_03_00;
begin
  PorUF_OffsetDaUF('SP', 35, '-03:00');
end;

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF_RJ_33_03_00;
begin
  PorUF_OffsetDaUF('RJ', 33, '-03:00');
end;

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF_DF_53_03_00;
begin
  PorUF_OffsetDaUF('DF', 53, '-03:00');
end;

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF_PA_15_03_00;
begin
  PorUF_OffsetDaUF('PA', 15, '-03:00');
end;

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF_RS_43_03_00;
begin
  PorUF_OffsetDaUF('RS', 43, '-03:00');
end;

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF_AM_13_04_00;
begin
  PorUF_OffsetDaUF('AM', 13, '-04:00');
end;

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF_MS_50_04_00;
begin
  PorUF_OffsetDaUF('MS', 50, '-04:00');
end;

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF_MT_51_04_00;
begin
  PorUF_OffsetDaUF('MT', 51, '-04:00');
end;

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF_RO_11_04_00;
begin
  PorUF_OffsetDaUF('RO', 11, '-04:00');
end;

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF_RR_14_04_00;
begin
  PorUF_OffsetDaUF('RR', 14, '-04:00');
end;

procedure TTestNFeFusoHorario.PorUF_OffsetDaUF_AC_12_05_00;
begin
  PorUF_OffsetDaUF('AC', 12, '-05:00');
end;

procedure TTestNFeFusoHorario.Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_02_00;
begin
  Manual_dhEmiEdhSaiEntUsamOffsetConfigurado('-02:00');
end;

procedure TTestNFeFusoHorario.Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_03_00;
begin
  Manual_dhEmiEdhSaiEntUsamOffsetConfigurado('-03:00');
end;

procedure TTestNFeFusoHorario.Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_04_00;
begin
  Manual_dhEmiEdhSaiEntUsamOffsetConfigurado('-04:00');
end;

procedure TTestNFeFusoHorario.Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_05_00;
begin
  Manual_dhEmiEdhSaiEntUsamOffsetConfigurado('-05:00');
end;

procedure TTestNFeFusoHorario.Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_00_00;
begin
  Manual_dhEmiEdhSaiEntUsamOffsetConfigurado('+00:00');
end;

procedure TTestNFeFusoHorario.Manual_dhEmiEdhSaiEntUsamOffsetConfigurado_03_30;
begin
  Manual_dhEmiEdhSaiEntUsamOffsetConfigurado('-03:30');
end;

procedure TTestNFeFusoHorario.Manual_TimeZoneStrInvalido_GeraExcecao_03_00;
begin
  Manual_TimeZoneStrInvalido_GeraExcecao('03:00');
end;

procedure TTestNFeFusoHorario.Manual_TimeZoneStrInvalido_GeraExcecao_3_00;
begin
  Manual_TimeZoneStrInvalido_GeraExcecao('-3:00');
end;

procedure TTestNFeFusoHorario.Manual_TimeZoneStrInvalido_GeraExcecao_abc;
begin
  Manual_TimeZoneStrInvalido_GeraExcecao('abc');
end;

procedure TTestNFeFusoHorario.Manual_TimeZoneStrInvalido_GeraExcecao_0300;
begin
  Manual_TimeZoneStrInvalido_GeraExcecao('-0300');
end;

procedure TTestNFeFusoHorario.PorUF_HorarioDeVerao_SP_35_2018_12_10_02_00;
begin
  PorUF_HorarioDeVerao('SP', 35, 2018, 12, 10, '-02:00');
end;

procedure TTestNFeFusoHorario.PorUF_HorarioDeVerao_MS_50_2018_12_10_03_00;
begin
  PorUF_HorarioDeVerao('MS', 50, 2018, 12, 10, '-03:00');
end;

procedure TTestNFeFusoHorario.PorUF_HorarioDeVerao_AM_13_2018_12_10_04_00;
begin
  PorUF_HorarioDeVerao('AM', 13, 2018, 12, 10, '-04:00');
end;

procedure TTestNFeFusoHorario.PorUF_HorarioDeVerao_SP_35_2026_12_10_03_00;
begin
  PorUF_HorarioDeVerao('SP', 35, 2026, 12, 10, '-03:00');
end;

procedure TTestNFeFusoHorario.PorUF_HorarioDeVerao_MS_50_2026_12_10_04_00;
begin
  PorUF_HorarioDeVerao('MS', 50, 2026, 12, 10, '-04:00');
end;

procedure TTestNFeFusoHorario.IdaEVolta_PreservaOffset_INI;
begin
  IdaEVolta_PreservaOffset('INI');
end;

procedure TTestNFeFusoHorario.IdaEVolta_PreservaOffset_JSON;
begin
  IdaEVolta_PreservaOffset('JSON');
end;

initialization
  _RegisterTest('ACBrNFe.Atualizados', TTestNFeFusoHorario);

end.
