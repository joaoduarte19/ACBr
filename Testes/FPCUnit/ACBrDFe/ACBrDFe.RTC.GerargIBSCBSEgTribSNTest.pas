{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
{                                                                              }
{  Esta biblioteca é software livre; você pode redistribuí-la e/ou modificá-la }
{ sob os termos da Licença Pública Geral Menor do GNU conforme publicada pela  }
{ Free Software Foundation; tanto a versão 2.1 da Licença, ou (a seu critério) }
{ qualquer versão posterior.                                                   }
{                                                                              }
{ Daniel Simões de Almeida - daniel@projetoacbr.com.br - www.projetoacbr.com.br}
{******************************************************************************}

{
  Testes da propriedade GerargIBSCBSEgTribSN (TGerargIBSCBSEgTribSN), que
  define como os writers de BP-e, CT-e, NF-e e NFCom configuram as flags
  GerargIBSCBS, GerargIBSSN e GerargCBSSN herdadas de TDFeRTCXmlWriter:

    fggNunca          -> nenhum dos grupos gIBSCBS / gIBSSN / gCBSSN
    fggSempre         -> todos os grupos (valor padrão)
    fggPelasRegrasNT  -> conforme CRT e tpRegimeIBSCBS do emitente:

      CRT                    tpRegimeIBSCBS                    gIBSCBS gIBSSN gCBSSN
      ---------------------  --------------------------------  ------- ------ ------
      Simples Nacional       Nenhum                               N      S      S
      Simples Nacional       SN Regime Regular                    S      N      N
      Simples Exc. Receita   Nenhum                               S      N      S
      Regime Normal          Nenhum                               S      N      N
      Regime Normal          Pendente CRT1 sem Regime Regular     S      S      S
      Regime Normal          Pendente CRT2 sem Regime Regular     S      N      S
      Regime Normal          Pendente CRT1/2 Regime Regular       S      N      N

  Estrutura:
    * TGerargIBSCBSEgTribSNWriterTestBase: testes comuns executados contra o
      writer de cada DF-e (GerarXml + inspeção do XML e das flags).
    * TGerargIBSCBSEgTribSNWriterComTotTestBase: acrescenta verificações do
      gTribSN dos totais (somente NF-e e NFCom geram IBSCBSTot neste cenário).
    * TGerargIBSCBSEgTribSNConfigTestBase: valor padrão, Assign, INI e repasse
      da configuração do componente para o writer em GerarXML.
}

unit ACBrDFe.RTC.GerargIBSCBSEgTribSNTest;

{$I ACBr.inc}

interface

uses
  Classes, SysUtils, IniFiles,
  ACBrTests.Util,
  ACBrDFe.Conversao,
  ACBrDFe.RTC.XmlWriter,
  ACBrNFe.Classes, ACBrNFe.XmlWriter,
  ACBrNFComClass, ACBrNFComXmlWriter,
  ACBrBPeClass, ACBrBPeXmlWriter,
  ACBrCTe.Classes, ACBrCTe.XmlWriter;

type
  // CRT neutro: cada DF-e possui seu próprio enumerado TCRT
  TCRTTeste = (ctSimplesNacional, ctSimplesExcessoReceita, ctRegimeNormal);

  { TGerargIBSCBSEgTribSNWriterTestBase }

  TGerargIBSCBSEgTribSNWriterTestBase = class(TTestCase)
  protected
    FXml: string;

    procedure SetUp; override;
    procedure TearDown; override;

    // Ganchos implementados por DF-e
    procedure CriarWriter; virtual; abstract;
    procedure DestruirWriter; virtual; abstract;
    function Writer: TDFeRTCXmlWriter; virtual; abstract;
    function GetOpcao: TGerargIBSCBSEgTribSN; virtual; abstract;
    procedure SetOpcao(AValor: TGerargIBSCBSEgTribSN); virtual; abstract;
    procedure ConfigurarEmitente(ACRT: TCRTTeste; ARegime: TtpRegimeIBSCBS); virtual; abstract;

    function Contem(const ATrecho: string): Boolean;
    function Contem_gTribSNItem: Boolean;
    procedure Gerar(AOpcao: TGerargIBSCBSEgTribSN; ACRT: TCRTTeste;
      ARegime: TtpRegimeIBSCBS);
    procedure VerificarResultado(AEspera_gIBSCBS, AEspera_gIBSSN,
      AEspera_gCBSSN: Boolean);
  published
    procedure Opcao_PorPadrao_PelasRegrasNT;
    procedure PelasRegrasNT_SNSemRegime_GeraTribSNSem_gIBSCBS;
    procedure PelasRegrasNT_SNComRegimeRegular_GeraSomente_gIBSCBS;
    procedure PelasRegrasNT_SNExcessoSemRegime_Gera_gIBSCBS_e_gCBSSN;
    procedure PelasRegrasNT_NormalSemRegime_GeraSomente_gIBSCBS;
    procedure PelasRegrasNT_NormalPendenteCRT1_GeraTodosOsGrupos;
    procedure PelasRegrasNT_NormalPendenteCRT2_Gera_gIBSCBS_e_gCBSSN;
    procedure PelasRegrasNT_NormalPendenteCRT12Regular_GeraSomente_gIBSCBS;
    procedure Reprocessamento_NuncaDepoisSempre_RecalculaFlags;
    procedure Reprocessamento_SempreDepoisNunca_RecalculaFlags;
  end;

  { TGerargIBSCBSEgTribSNWriterComTotTestBase }

  TGerargIBSCBSEgTribSNWriterComTotTestBase = class(TGerargIBSCBSEgTribSNWriterTestBase)
  protected
    function Contem_gTribSNTot: Boolean;
  published
    procedure Nunca_NaoGera_gTribSNTot;
    procedure Sempre_Gera_gTribSNTotZerado;
    procedure PelasRegrasNT_NormalSemRegime_NaoGera_gTribSNTot;
    procedure PelasRegrasNT_SNExcessoSemRegime_Gera_gTribSNTot;
  end;

  { TNFeGerargIBSCBSEgTribSNTest }

  TNFeGerargIBSCBSEgTribSNTest = class(TGerargIBSCBSEgTribSNWriterComTotTestBase)
  private
    FNFe: ACBrNFe.Classes.TNFe;
    FWriter: TNFeXmlWriter;
  protected
    procedure CriarWriter; override;
    procedure DestruirWriter; override;
    function Writer: TDFeRTCXmlWriter; override;
    function GetOpcao: TGerargIBSCBSEgTribSN; override;
    procedure SetOpcao(AValor: TGerargIBSCBSEgTribSN); override;
    procedure ConfigurarEmitente(ACRT: TCRTTeste; ARegime: TtpRegimeIBSCBS); override;
  published
    procedure PelasRegrasNT_MEI_GeraSomente_gIBSCBS;
  end;

  { TNFComGerargIBSCBSEgTribSNTest }

  TNFComGerargIBSCBSEgTribSNTest = class(TGerargIBSCBSEgTribSNWriterComTotTestBase)
  private
    FNFCom: TNFCom;
    FWriter: TNFComXmlWriter;
  protected
    procedure CriarWriter; override;
    procedure DestruirWriter; override;
    function Writer: TDFeRTCXmlWriter; override;
    function GetOpcao: TGerargIBSCBSEgTribSN; override;
    procedure SetOpcao(AValor: TGerargIBSCBSEgTribSN); override;
    procedure ConfigurarEmitente(ACRT: TCRTTeste; ARegime: TtpRegimeIBSCBS); override;
  end;

  { TBPeGerargIBSCBSEgTribSNTest }

  TBPeGerargIBSCBSEgTribSNTest = class(TGerargIBSCBSEgTribSNWriterTestBase)
  private
    FBPe: TBPe;
    FWriter: TBPeXmlWriter;
  protected
    procedure CriarWriter; override;
    procedure DestruirWriter; override;
    function Writer: TDFeRTCXmlWriter; override;
    function GetOpcao: TGerargIBSCBSEgTribSN; override;
    procedure SetOpcao(AValor: TGerargIBSCBSEgTribSN); override;
    procedure ConfigurarEmitente(ACRT: TCRTTeste; ARegime: TtpRegimeIBSCBS); override;
  end;

  { TCTeGerargIBSCBSEgTribSNTest }

  TCTeGerargIBSCBSEgTribSNTest = class(TGerargIBSCBSEgTribSNWriterTestBase)
  private
    FCTe: TCTe;
    FWriter: TCTeXmlWriter;
  protected
    procedure CriarWriter; override;
    procedure DestruirWriter; override;
    function Writer: TDFeRTCXmlWriter; override;
    function GetOpcao: TGerargIBSCBSEgTribSN; override;
    procedure SetOpcao(AValor: TGerargIBSCBSEgTribSN); override;
    procedure ConfigurarEmitente(ACRT: TCRTTeste; ARegime: TtpRegimeIBSCBS); override;
  published
    procedure PelasRegrasNT_CRTNenhum_GeraSomente_gIBSCBS;
  end;

  { TGerargIBSCBSEgTribSNConfigTestBase }

  TGerargIBSCBSEgTribSNConfigTestBase = class(TTestCase)
  protected
    FComp1: TComponent;
    FComp2: TComponent;

    procedure SetUp; override;
    procedure TearDown; override;

    // Ganchos implementados por DF-e
    function CriarComponente: TComponent; virtual; abstract;
    function GetConfig(AComp: TComponent): TGerargIBSCBSEgTribSN; virtual; abstract;
    procedure SetConfig(AComp: TComponent; AValor: TGerargIBSCBSEgTribSN); virtual; abstract;
    procedure AssignGeral(ADe, APara: TComponent); virtual; abstract;
    procedure GravarIni(AComp: TComponent; AIni: TCustomIniFile); virtual; abstract;
    procedure LerIni(AComp: TComponent; AIni: TCustomIniFile); virtual; abstract;
    // Adiciona um documento (emitente Regime Normal, sem regime IBS/CBS e
    // IBSCBS com CST 000) e retorna o XML gerado pelo componente.
    function GerarXmlPeloComponente(AComp: TComponent): string; virtual; abstract;
  published
    procedure Configuracao_PorPadrao_Sempre;
    procedure Configuracao_Assign_CopiaCadaValor;
    procedure Configuracao_GravarELerIni_PreservaCadaValor;
    procedure Configuracao_LerIniSemChave_MantemValorAtual;
    procedure GerarXML_ConfigNunca_NaoGeraGrupos;
    procedure GerarXML_ConfigSempreAposNunca_GeraTodosOsGrupos;
    procedure GerarXML_ConfigPelasRegrasNT_AplicaRegraDoEmitente;
  end;

  { TNFeGerargIBSCBSEgTribSNConfigTest }

  TNFeGerargIBSCBSEgTribSNConfigTest = class(TGerargIBSCBSEgTribSNConfigTestBase)
  protected
    function CriarComponente: TComponent; override;
    function GetConfig(AComp: TComponent): TGerargIBSCBSEgTribSN; override;
    procedure SetConfig(AComp: TComponent; AValor: TGerargIBSCBSEgTribSN); override;
    procedure AssignGeral(ADe, APara: TComponent); override;
    procedure GravarIni(AComp: TComponent; AIni: TCustomIniFile); override;
    procedure LerIni(AComp: TComponent; AIni: TCustomIniFile); override;
    function GerarXmlPeloComponente(AComp: TComponent): string; override;
  end;

  { TNFComGerargIBSCBSEgTribSNConfigTest }

  TNFComGerargIBSCBSEgTribSNConfigTest = class(TGerargIBSCBSEgTribSNConfigTestBase)
  protected
    function CriarComponente: TComponent; override;
    function GetConfig(AComp: TComponent): TGerargIBSCBSEgTribSN; override;
    procedure SetConfig(AComp: TComponent; AValor: TGerargIBSCBSEgTribSN); override;
    procedure AssignGeral(ADe, APara: TComponent); override;
    procedure GravarIni(AComp: TComponent; AIni: TCustomIniFile); override;
    procedure LerIni(AComp: TComponent; AIni: TCustomIniFile); override;
    function GerarXmlPeloComponente(AComp: TComponent): string; override;
  end;

  { TBPeGerargIBSCBSEgTribSNConfigTest }

  TBPeGerargIBSCBSEgTribSNConfigTest = class(TGerargIBSCBSEgTribSNConfigTestBase)
  protected
    function CriarComponente: TComponent; override;
    function GetConfig(AComp: TComponent): TGerargIBSCBSEgTribSN; override;
    procedure SetConfig(AComp: TComponent; AValor: TGerargIBSCBSEgTribSN); override;
    procedure AssignGeral(ADe, APara: TComponent); override;
    procedure GravarIni(AComp: TComponent; AIni: TCustomIniFile); override;
    procedure LerIni(AComp: TComponent; AIni: TCustomIniFile); override;
    function GerarXmlPeloComponente(AComp: TComponent): string; override;
  end;

  { TCTeGerargIBSCBSEgTribSNConfigTest }

  TCTeGerargIBSCBSEgTribSNConfigTest = class(TGerargIBSCBSEgTribSNConfigTestBase)
  protected
    function CriarComponente: TComponent; override;
    function GetConfig(AComp: TComponent): TGerargIBSCBSEgTribSN; override;
    procedure SetConfig(AComp: TComponent; AValor: TGerargIBSCBSEgTribSN); override;
    procedure AssignGeral(ADe, APara: TComponent); override;
    procedure GravarIni(AComp: TComponent; AIni: TCustomIniFile); override;
    procedure LerIni(AComp: TComponent; AIni: TCustomIniFile); override;
    function GerarXmlPeloComponente(AComp: TComponent): string; override;
  end;

implementation

uses
  TypInfo,
  ACBrNFe, ACBrNFe.Conversao,
  ACBrNFCom, ACBrNFComConversao,
  ACBrBPe, ACBrBPeConversao,
  ACBrCTe, ACBrCTe.Conversao;

const
  CTAG_gIBSCBS = '<gIBSCBS>';
  CTAG_gIBSSN = '<gIBSSN>';
  CTAG_gCBSSN = '<gCBSSN>';

function NomeOpcao(AValor: TGerargIBSCBSEgTribSN): string;
begin
  Result := GetEnumName(TypeInfo(TGerargIBSCBSEgTribSN), Ord(AValor));
end;

function ContemTrecho(const AXml, ATrecho: string): Boolean;
begin
  Result := Pos(ATrecho, AXml) > 0;
end;

{ TGerargIBSCBSEgTribSNWriterTestBase }

procedure TGerargIBSCBSEgTribSNWriterTestBase.SetUp;
begin
  inherited SetUp;
  FXml := '';
  CriarWriter;
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.TearDown;
begin
  DestruirWriter;
  inherited TearDown;
end;

function TGerargIBSCBSEgTribSNWriterTestBase.Contem(const ATrecho: string): Boolean;
begin
  Result := ContemTrecho(FXml, ATrecho);
end;

function TGerargIBSCBSEgTribSNWriterTestBase.Contem_gTribSNItem: Boolean;
begin
  // No item o gTribSN contém os grupos gIBSSN/gCBSSN
  Result := Contem('<gTribSN><gIBSSN>') or Contem('<gTribSN><gCBSSN>');
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.Gerar(
  AOpcao: TGerargIBSCBSEgTribSN; ACRT: TCRTTeste; ARegime: TtpRegimeIBSCBS);
begin
  SetOpcao(AOpcao);
  ConfigurarEmitente(ACRT, ARegime);
  Writer.GerarXml;
  FXml := string(Writer.Document.Xml);
  CheckTrue(Contem('<IBSCBS>'), 'Pre-condicao: grupo IBSCBS do item deveria ser gerado');
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.VerificarResultado(
  AEspera_gIBSCBS, AEspera_gIBSSN, AEspera_gCBSSN: Boolean);
begin
  // Flags configuradas no writer
  CheckEquals(AEspera_gIBSCBS, Writer.GerargIBSCBS, 'Flag GerargIBSCBS');
  CheckEquals(AEspera_gIBSSN, Writer.GerargIBSSN, 'Flag GerargIBSSN');
  CheckEquals(AEspera_gCBSSN, Writer.GerargCBSSN, 'Flag GerargCBSSN');

  // XML gerado
  CheckEquals(AEspera_gIBSCBS, Contem(CTAG_gIBSCBS), 'Tag <gIBSCBS> no XML');
  CheckEquals(AEspera_gIBSSN, Contem(CTAG_gIBSSN), 'Tag <gIBSSN> no XML');
  CheckEquals(AEspera_gCBSSN, Contem(CTAG_gCBSSN), 'Tag <gCBSSN> no XML');
  CheckEquals(AEspera_gIBSSN or AEspera_gCBSSN, Contem_gTribSNItem,
    'Tag <gTribSN> do item no XML');
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.Opcao_PorPadrao_PelasRegrasNT;
begin
  CheckEquals(NomeOpcao(fggPelasRegrasNT), NomeOpcao(GetOpcao));
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.PelasRegrasNT_SNSemRegime_GeraTribSNSem_gIBSCBS;
begin
  Gerar(fggPelasRegrasNT, ctSimplesNacional, trNenhum);
  VerificarResultado(False, True, True);
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.PelasRegrasNT_SNComRegimeRegular_GeraSomente_gIBSCBS;
begin
  Gerar(fggPelasRegrasNT, ctSimplesNacional, trSNRegimeRegular);
  VerificarResultado(True, False, False);
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.PelasRegrasNT_SNExcessoSemRegime_Gera_gIBSCBS_e_gCBSSN;
begin
  Gerar(fggPelasRegrasNT, ctSimplesExcessoReceita, trNenhum);
  VerificarResultado(True, False, True);
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.PelasRegrasNT_NormalSemRegime_GeraSomente_gIBSCBS;
begin
  Gerar(fggPelasRegrasNT, ctRegimeNormal, trNenhum);
  VerificarResultado(True, False, False);
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.PelasRegrasNT_NormalPendenteCRT1_GeraTodosOsGrupos;
begin
  Gerar(fggPelasRegrasNT, ctRegimeNormal, trNormalPendenteCRT1SemRegimeRegular);
  VerificarResultado(True, True, True);
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.PelasRegrasNT_NormalPendenteCRT2_Gera_gIBSCBS_e_gCBSSN;
begin
  Gerar(fggPelasRegrasNT, ctRegimeNormal, trNormalPendenteCRT2SemRegimeRegular);
  VerificarResultado(True, False, True);
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.PelasRegrasNT_NormalPendenteCRT12Regular_GeraSomente_gIBSCBS;
begin
  Gerar(fggPelasRegrasNT, ctRegimeNormal, trNormalPendenteCRT12RegimeRegular);
  VerificarResultado(True, False, False);
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.Reprocessamento_NuncaDepoisSempre_RecalculaFlags;
begin
  Gerar(fggNunca, ctRegimeNormal, trNenhum);
  VerificarResultado(False, False, False);

  Gerar(fggSempre, ctRegimeNormal, trNenhum);
  VerificarResultado(True, True, True);
end;

procedure TGerargIBSCBSEgTribSNWriterTestBase.Reprocessamento_SempreDepoisNunca_RecalculaFlags;
begin
  Gerar(fggSempre, ctSimplesNacional, trNenhum);
  VerificarResultado(True, True, True);

  Gerar(fggNunca, ctSimplesNacional, trNenhum);
  VerificarResultado(False, False, False);
end;

{ TGerargIBSCBSEgTribSNWriterComTotTestBase }

function TGerargIBSCBSEgTribSNWriterComTotTestBase.Contem_gTribSNTot: Boolean;
begin
  // Nos totais o gTribSN contém diretamente vIBSSN/vCBSSN
  Result := Contem('<gTribSN><vIBSSN>');
end;

procedure TGerargIBSCBSEgTribSNWriterComTotTestBase.Nunca_NaoGera_gTribSNTot;
begin
  Gerar(fggNunca, ctSimplesNacional, trNenhum);

  CheckTrue(Contem('<IBSCBSTot>'), 'IBSCBSTot deveria ser gerado');
  CheckFalse(Contem_gTribSNTot, 'gTribSN dos totais nao deveria ser gerado');
end;

procedure TGerargIBSCBSEgTribSNWriterComTotTestBase.Sempre_Gera_gTribSNTotZerado;
begin
  Gerar(fggSempre, ctRegimeNormal, trNenhum);

  CheckTrue(Contem('<gTribSN><vIBSSN>0.00</vIBSSN><vCBSSN>0.00</vCBSSN></gTribSN>'),
    'gTribSN dos totais deveria ser gerado zerado');
end;

procedure TGerargIBSCBSEgTribSNWriterComTotTestBase.PelasRegrasNT_NormalSemRegime_NaoGera_gTribSNTot;
begin
  Gerar(fggPelasRegrasNT, ctRegimeNormal, trNenhum);

  CheckFalse(Contem_gTribSNTot, 'gTribSN dos totais nao deveria ser gerado');
end;

procedure TGerargIBSCBSEgTribSNWriterComTotTestBase.PelasRegrasNT_SNExcessoSemRegime_Gera_gTribSNTot;
begin
  // Somente GerargCBSSN fica ligado, o que basta para gerar o gTribSN dos totais
  Gerar(fggPelasRegrasNT, ctSimplesExcessoReceita, trNenhum);

  CheckTrue(Contem_gTribSNTot, 'gTribSN dos totais deveria ser gerado');
end;

{ TNFeGerargIBSCBSEgTribSNTest }

procedure TNFeGerargIBSCBSEgTribSNTest.CriarWriter;
begin
  FNFe := ACBrNFe.Classes.TNFe.Create;
  FNFe.infNFe.Versao := 4.00;
  FNFe.Ide.modelo := 55;
  with FNFe.Det.New do
  begin
    Prod.nItem := 1;
    Imposto.IBSCBS.CST := cst000;
    Imposto.IBSCBS.cClassTrib := '000001';
  end;

  FWriter := TNFeXmlWriter.Create(FNFe);
end;

procedure TNFeGerargIBSCBSEgTribSNTest.DestruirWriter;
begin
  FreeAndNil(FWriter);
  FreeAndNil(FNFe);
end;

function TNFeGerargIBSCBSEgTribSNTest.Writer: TDFeRTCXmlWriter;
begin
  Result := FWriter;
end;

function TNFeGerargIBSCBSEgTribSNTest.GetOpcao: TGerargIBSCBSEgTribSN;
begin
  Result := FWriter.Opcoes.GerargIBSCBSEgTribSN;
end;

procedure TNFeGerargIBSCBSEgTribSNTest.SetOpcao(AValor: TGerargIBSCBSEgTribSN);
begin
  FWriter.Opcoes.GerargIBSCBSEgTribSN := AValor;
end;

procedure TNFeGerargIBSCBSEgTribSNTest.ConfigurarEmitente(ACRT: TCRTTeste;
  ARegime: TtpRegimeIBSCBS);
begin
  case ACRT of
    ctSimplesNacional:       FNFe.Emit.CRT := ACBrNFe.Conversao.crtSimplesNacional;
    ctSimplesExcessoReceita: FNFe.Emit.CRT := ACBrNFe.Conversao.crtSimplesExcessoReceita;
  else
    FNFe.Emit.CRT := ACBrNFe.Conversao.crtRegimeNormal;
  end;
  FNFe.Emit.tpRegimeIBSCBS := ARegime;
end;

procedure TNFeGerargIBSCBSEgTribSNTest.PelasRegrasNT_MEI_GeraSomente_gIBSCBS;
begin
  SetOpcao(fggPelasRegrasNT);
  FNFe.Emit.CRT := ACBrNFe.Conversao.crtMEI;
  FNFe.Emit.tpRegimeIBSCBS := trNenhum;
  FWriter.GerarXml;
  FXml := string(FWriter.Document.Xml);

  VerificarResultado(True, False, False);
end;

{ TNFComGerargIBSCBSEgTribSNTest }

procedure TNFComGerargIBSCBSEgTribSNTest.CriarWriter;
begin
  FNFCom := TNFCom.Create;
  FNFCom.infNFCom.Versao := 1.00;
  with FNFCom.Det.New do
  begin
    nItem := 1;
    Imposto.IBSCBS.CST := cst000;
    Imposto.IBSCBS.cClassTrib := '000001';
  end;

  FWriter := TNFComXmlWriter.Create(FNFCom);
end;

procedure TNFComGerargIBSCBSEgTribSNTest.DestruirWriter;
begin
  FreeAndNil(FWriter);
  FreeAndNil(FNFCom);
end;

function TNFComGerargIBSCBSEgTribSNTest.Writer: TDFeRTCXmlWriter;
begin
  Result := FWriter;
end;

function TNFComGerargIBSCBSEgTribSNTest.GetOpcao: TGerargIBSCBSEgTribSN;
begin
  Result := FWriter.Opcoes.GerargIBSCBSEgTribSN;
end;

procedure TNFComGerargIBSCBSEgTribSNTest.SetOpcao(AValor: TGerargIBSCBSEgTribSN);
begin
  FWriter.Opcoes.GerargIBSCBSEgTribSN := AValor;
end;

procedure TNFComGerargIBSCBSEgTribSNTest.ConfigurarEmitente(ACRT: TCRTTeste;
  ARegime: TtpRegimeIBSCBS);
begin
  case ACRT of
    ctSimplesNacional:       FNFCom.Emit.CRT := ACBrNFComConversao.crtSimplesNacional;
    ctSimplesExcessoReceita: FNFCom.Emit.CRT := ACBrNFComConversao.crtSimplesExcessoReceita;
  else
    FNFCom.Emit.CRT := ACBrNFComConversao.crtRegimeNormal;
  end;
  FNFCom.Emit.tpRegimeIBSCBS := ARegime;
end;

{ TBPeGerargIBSCBSEgTribSNTest }

procedure TBPeGerargIBSCBSEgTribSNTest.CriarWriter;
begin
  FBPe := TBPe.Create;
  FBPe.infBPe.Versao := 1.00;
  FBPe.Imp.IBSCBS.CST := cst000;
  FBPe.Imp.IBSCBS.cClassTrib := '000001';

  FWriter := TBPeXmlWriter.Create(FBPe);
end;

procedure TBPeGerargIBSCBSEgTribSNTest.DestruirWriter;
begin
  FreeAndNil(FWriter);
  FreeAndNil(FBPe);
end;

function TBPeGerargIBSCBSEgTribSNTest.Writer: TDFeRTCXmlWriter;
begin
  Result := FWriter;
end;

function TBPeGerargIBSCBSEgTribSNTest.GetOpcao: TGerargIBSCBSEgTribSN;
begin
  Result := FWriter.Opcoes.GerargIBSCBSEgTribSN;
end;

procedure TBPeGerargIBSCBSEgTribSNTest.SetOpcao(AValor: TGerargIBSCBSEgTribSN);
begin
  FWriter.Opcoes.GerargIBSCBSEgTribSN := AValor;
end;

procedure TBPeGerargIBSCBSEgTribSNTest.ConfigurarEmitente(ACRT: TCRTTeste;
  ARegime: TtpRegimeIBSCBS);
begin
  case ACRT of
    ctSimplesNacional:       FBPe.Emit.CRT := ACBrBPeConversao.crtSimplesNacional;
    ctSimplesExcessoReceita: FBPe.Emit.CRT := ACBrBPeConversao.crtSimplesExcessoReceita;
  else
    FBPe.Emit.CRT := ACBrBPeConversao.crtRegimeNormal;
  end;
  FBPe.Emit.tpRegimeIBSCBS := ARegime;
end;

{ TCTeGerargIBSCBSEgTribSNTest }

procedure TCTeGerargIBSCBSEgTribSNTest.CriarWriter;
begin
  FCTe := TCTe.Create;
  FCTe.infCTe.Versao := 4.00;
  FCTe.Ide.modelo := 57;
  FCTe.Imp.IBSCBS.CST := cst000;
  FCTe.Imp.IBSCBS.cClassTrib := '000001';

  FWriter := TCTeXmlWriter.Create(FCTe);
end;

procedure TCTeGerargIBSCBSEgTribSNTest.DestruirWriter;
begin
  FreeAndNil(FWriter);
  FreeAndNil(FCTe);
end;

function TCTeGerargIBSCBSEgTribSNTest.Writer: TDFeRTCXmlWriter;
begin
  Result := FWriter;
end;

function TCTeGerargIBSCBSEgTribSNTest.GetOpcao: TGerargIBSCBSEgTribSN;
begin
  Result := FWriter.Opcoes.GerargIBSCBSEgTribSN;
end;

procedure TCTeGerargIBSCBSEgTribSNTest.SetOpcao(AValor: TGerargIBSCBSEgTribSN);
begin
  FWriter.Opcoes.GerargIBSCBSEgTribSN := AValor;
end;

procedure TCTeGerargIBSCBSEgTribSNTest.ConfigurarEmitente(ACRT: TCRTTeste;
  ARegime: TtpRegimeIBSCBS);
begin
  case ACRT of
    ctSimplesNacional:       FCTe.Emit.CRT := ACBrCTe.Conversao.crtSimplesNacional;
    ctSimplesExcessoReceita: FCTe.Emit.CRT := ACBrCTe.Conversao.crtSimplesExcessoReceita;
  else
    FCTe.Emit.CRT := ACBrCTe.Conversao.crtRegimeNormal;
  end;
  FCTe.Emit.tpRegimeIBSCBS := ARegime;
end;

procedure TCTeGerargIBSCBSEgTribSNTest.PelasRegrasNT_CRTNenhum_GeraSomente_gIBSCBS;
begin
  SetOpcao(fggPelasRegrasNT);
  FCTe.Emit.CRT := ACBrCTe.Conversao.crtNenhum;
  FCTe.Emit.tpRegimeIBSCBS := trNenhum;
  FWriter.GerarXml;
  FXml := string(FWriter.Document.Xml);

  VerificarResultado(True, False, False);
end;

{ TGerargIBSCBSEgTribSNConfigTestBase }

procedure TGerargIBSCBSEgTribSNConfigTestBase.SetUp;
begin
  inherited SetUp;
  FComp1 := CriarComponente;
  FComp2 := CriarComponente;
end;

procedure TGerargIBSCBSEgTribSNConfigTestBase.TearDown;
begin
  FreeAndNil(FComp2);
  FreeAndNil(FComp1);
  inherited TearDown;
end;

procedure TGerargIBSCBSEgTribSNConfigTestBase.Configuracao_PorPadrao_Sempre;
begin
  CheckEquals(NomeOpcao(fggSempre), NomeOpcao(GetConfig(FComp1)));
end;

procedure TGerargIBSCBSEgTribSNConfigTestBase.Configuracao_Assign_CopiaCadaValor;
var
  LValor: TGerargIBSCBSEgTribSN;
begin
  for LValor := Low(TGerargIBSCBSEgTribSN) to High(TGerargIBSCBSEgTribSN) do
  begin
    SetConfig(FComp1, LValor);
    AssignGeral(FComp1, FComp2);
    CheckEquals(NomeOpcao(LValor), NomeOpcao(GetConfig(FComp2)),
      'Assign de ' + NomeOpcao(LValor));
  end;
end;

procedure TGerargIBSCBSEgTribSNConfigTestBase.Configuracao_GravarELerIni_PreservaCadaValor;
var
  LValor: TGerargIBSCBSEgTribSN;
  LIni: TMemIniFile;
begin
  for LValor := Low(TGerargIBSCBSEgTribSN) to High(TGerargIBSCBSEgTribSN) do
  begin
    LIni := TMemIniFile.Create('');
    try
      SetConfig(FComp1, LValor);
      // Garante que o valor lido não é o que já estava no destino
      if LValor = fggSempre then
        SetConfig(FComp2, fggNunca)
      else
        SetConfig(FComp2, fggSempre);

      GravarIni(FComp1, LIni);
      LerIni(FComp2, LIni);

      CheckEquals(NomeOpcao(LValor), NomeOpcao(GetConfig(FComp2)),
        'INI com ' + NomeOpcao(LValor));
    finally
      LIni.Free;
    end;
  end;
end;

procedure TGerargIBSCBSEgTribSNConfigTestBase.Configuracao_LerIniSemChave_MantemValorAtual;
var
  LIni: TMemIniFile;
begin
  LIni := TMemIniFile.Create('');
  try
    SetConfig(FComp1, fggPelasRegrasNT);
    LerIni(FComp1, LIni);
    CheckEquals(NomeOpcao(fggPelasRegrasNT), NomeOpcao(GetConfig(FComp1)));
  finally
    LIni.Free;
  end;
end;

procedure TGerargIBSCBSEgTribSNConfigTestBase.GerarXML_ConfigNunca_NaoGeraGrupos;
var
  LXml: string;
begin
  SetConfig(FComp1, fggNunca);
  LXml := GerarXmlPeloComponente(FComp1);

  CheckTrue(ContemTrecho(LXml, '<IBSCBS>'), 'Pre-condicao: IBSCBS deveria ser gerado');
  CheckFalse(ContemTrecho(LXml, CTAG_gIBSCBS), 'gIBSCBS');
  CheckFalse(ContemTrecho(LXml, CTAG_gIBSSN), 'gIBSSN');
  CheckFalse(ContemTrecho(LXml, CTAG_gCBSSN), 'gCBSSN');
end;

procedure TGerargIBSCBSEgTribSNConfigTestBase.GerarXML_ConfigSempreAposNunca_GeraTodosOsGrupos;
var
  LXml: string;
begin
  // fggSempre é o padrão do writer interno; gerar antes com fggNunca garante
  // que o resultado abaixo vem do repasse da configuração, e não do padrão.
  SetConfig(FComp1, fggNunca);
  LXml := GerarXmlPeloComponente(FComp1);
  CheckFalse(ContemTrecho(LXml, CTAG_gIBSCBS), 'Pre-condicao: gIBSCBS com fggNunca');

  SetConfig(FComp1, fggSempre);
  LXml := GerarXmlPeloComponente(FComp1);

  CheckTrue(ContemTrecho(LXml, CTAG_gIBSCBS), 'gIBSCBS');
  CheckTrue(ContemTrecho(LXml, CTAG_gIBSSN), 'gIBSSN');
  CheckTrue(ContemTrecho(LXml, CTAG_gCBSSN), 'gCBSSN');
end;

procedure TGerargIBSCBSEgTribSNConfigTestBase.GerarXML_ConfigPelasRegrasNT_AplicaRegraDoEmitente;
var
  LXml: string;
begin
  // Emitente Regime Normal sem regime IBS/CBS: apenas gIBSCBS
  SetConfig(FComp1, fggPelasRegrasNT);
  LXml := GerarXmlPeloComponente(FComp1);

  CheckTrue(ContemTrecho(LXml, CTAG_gIBSCBS), 'gIBSCBS');
  CheckFalse(ContemTrecho(LXml, CTAG_gIBSSN), 'gIBSSN');
  CheckFalse(ContemTrecho(LXml, CTAG_gCBSSN), 'gCBSSN');
end;

{ TNFeGerargIBSCBSEgTribSNConfigTest }

function TNFeGerargIBSCBSEgTribSNConfigTest.CriarComponente: TComponent;
begin
  Result := TACBrNFe.Create(nil);
end;

function TNFeGerargIBSCBSEgTribSNConfigTest.GetConfig(AComp: TComponent): TGerargIBSCBSEgTribSN;
begin
  Result := TACBrNFe(AComp).Configuracoes.Geral.GerargIBSCBSEgTribSN;
end;

procedure TNFeGerargIBSCBSEgTribSNConfigTest.SetConfig(AComp: TComponent;
  AValor: TGerargIBSCBSEgTribSN);
begin
  TACBrNFe(AComp).Configuracoes.Geral.GerargIBSCBSEgTribSN := AValor;
end;

procedure TNFeGerargIBSCBSEgTribSNConfigTest.AssignGeral(ADe, APara: TComponent);
begin
  TACBrNFe(APara).Configuracoes.Geral.Assign(TACBrNFe(ADe).Configuracoes.Geral);
end;

procedure TNFeGerargIBSCBSEgTribSNConfigTest.GravarIni(AComp: TComponent;
  AIni: TCustomIniFile);
begin
  TACBrNFe(AComp).Configuracoes.Geral.GravarIni(AIni);
end;

procedure TNFeGerargIBSCBSEgTribSNConfigTest.LerIni(AComp: TComponent;
  AIni: TCustomIniFile);
begin
  TACBrNFe(AComp).Configuracoes.Geral.LerIni(AIni);
end;

function TNFeGerargIBSCBSEgTribSNConfigTest.GerarXmlPeloComponente(
  AComp: TComponent): string;
var
  LACBrNFe: TACBrNFe;
begin
  LACBrNFe := TACBrNFe(AComp);
  LACBrNFe.NotasFiscais.Clear;
  with LACBrNFe.NotasFiscais.Add.NFe do
  begin
    Ide.modelo := 55;
    Emit.CRT := ACBrNFe.Conversao.crtRegimeNormal;
    Emit.tpRegimeIBSCBS := trNenhum;
    with Det.New do
    begin
      Prod.nItem := 1;
      Imposto.IBSCBS.CST := cst000;
      Imposto.IBSCBS.cClassTrib := '000001';
    end;
  end;

  Result := LACBrNFe.NotasFiscais[0].GerarXML;
end;

{ TNFComGerargIBSCBSEgTribSNConfigTest }

function TNFComGerargIBSCBSEgTribSNConfigTest.CriarComponente: TComponent;
begin
  Result := TACBrNFCom.Create(nil);
end;

function TNFComGerargIBSCBSEgTribSNConfigTest.GetConfig(AComp: TComponent): TGerargIBSCBSEgTribSN;
begin
  Result := TACBrNFCom(AComp).Configuracoes.Geral.GerargIBSCBSEgTribSN;
end;

procedure TNFComGerargIBSCBSEgTribSNConfigTest.SetConfig(AComp: TComponent;
  AValor: TGerargIBSCBSEgTribSN);
begin
  TACBrNFCom(AComp).Configuracoes.Geral.GerargIBSCBSEgTribSN := AValor;
end;

procedure TNFComGerargIBSCBSEgTribSNConfigTest.AssignGeral(ADe, APara: TComponent);
begin
  TACBrNFCom(APara).Configuracoes.Geral.Assign(TACBrNFCom(ADe).Configuracoes.Geral);
end;

procedure TNFComGerargIBSCBSEgTribSNConfigTest.GravarIni(AComp: TComponent;
  AIni: TCustomIniFile);
begin
  TACBrNFCom(AComp).Configuracoes.Geral.GravarIni(AIni);
end;

procedure TNFComGerargIBSCBSEgTribSNConfigTest.LerIni(AComp: TComponent;
  AIni: TCustomIniFile);
begin
  TACBrNFCom(AComp).Configuracoes.Geral.LerIni(AIni);
end;

function TNFComGerargIBSCBSEgTribSNConfigTest.GerarXmlPeloComponente(
  AComp: TComponent): string;
var
  LACBrNFCom: TACBrNFCom;
begin
  LACBrNFCom := TACBrNFCom(AComp);
  LACBrNFCom.NotasFiscais.Clear;
  with LACBrNFCom.NotasFiscais.Add.NFCom do
  begin
    Emit.CRT := ACBrNFComConversao.crtRegimeNormal;
    Emit.tpRegimeIBSCBS := trNenhum;
    with Det.New do
    begin
      nItem := 1;
      Imposto.IBSCBS.CST := cst000;
      Imposto.IBSCBS.cClassTrib := '000001';
    end;
  end;

  Result := LACBrNFCom.NotasFiscais[0].GerarXML;
end;

{ TBPeGerargIBSCBSEgTribSNConfigTest }

function TBPeGerargIBSCBSEgTribSNConfigTest.CriarComponente: TComponent;
begin
  Result := TACBrBPe.Create(nil);
end;

function TBPeGerargIBSCBSEgTribSNConfigTest.GetConfig(AComp: TComponent): TGerargIBSCBSEgTribSN;
begin
  Result := TACBrBPe(AComp).Configuracoes.Geral.GerargIBSCBSEgTribSN;
end;

procedure TBPeGerargIBSCBSEgTribSNConfigTest.SetConfig(AComp: TComponent;
  AValor: TGerargIBSCBSEgTribSN);
begin
  TACBrBPe(AComp).Configuracoes.Geral.GerargIBSCBSEgTribSN := AValor;
end;

procedure TBPeGerargIBSCBSEgTribSNConfigTest.AssignGeral(ADe, APara: TComponent);
begin
  TACBrBPe(APara).Configuracoes.Geral.Assign(TACBrBPe(ADe).Configuracoes.Geral);
end;

procedure TBPeGerargIBSCBSEgTribSNConfigTest.GravarIni(AComp: TComponent;
  AIni: TCustomIniFile);
begin
  TACBrBPe(AComp).Configuracoes.Geral.GravarIni(AIni);
end;

procedure TBPeGerargIBSCBSEgTribSNConfigTest.LerIni(AComp: TComponent;
  AIni: TCustomIniFile);
begin
  TACBrBPe(AComp).Configuracoes.Geral.LerIni(AIni);
end;

function TBPeGerargIBSCBSEgTribSNConfigTest.GerarXmlPeloComponente(
  AComp: TComponent): string;
var
  LACBrBPe: TACBrBPe;
begin
  LACBrBPe := TACBrBPe(AComp);
  LACBrBPe.Bilhetes.Clear;
  with LACBrBPe.Bilhetes.Add.BPe do
  begin
    Emit.CRT := ACBrBPeConversao.crtRegimeNormal;
    Emit.tpRegimeIBSCBS := trNenhum;
    Imp.IBSCBS.CST := cst000;
    Imp.IBSCBS.cClassTrib := '000001';
  end;

  Result := LACBrBPe.Bilhetes[0].GerarXML;
end;

{ TCTeGerargIBSCBSEgTribSNConfigTest }

function TCTeGerargIBSCBSEgTribSNConfigTest.CriarComponente: TComponent;
begin
  Result := TACBrCTe.Create(nil);
end;

function TCTeGerargIBSCBSEgTribSNConfigTest.GetConfig(AComp: TComponent): TGerargIBSCBSEgTribSN;
begin
  Result := TACBrCTe(AComp).Configuracoes.Geral.GerargIBSCBSEgTribSN;
end;

procedure TCTeGerargIBSCBSEgTribSNConfigTest.SetConfig(AComp: TComponent;
  AValor: TGerargIBSCBSEgTribSN);
begin
  TACBrCTe(AComp).Configuracoes.Geral.GerargIBSCBSEgTribSN := AValor;
end;

procedure TCTeGerargIBSCBSEgTribSNConfigTest.AssignGeral(ADe, APara: TComponent);
begin
  TACBrCTe(APara).Configuracoes.Geral.Assign(TACBrCTe(ADe).Configuracoes.Geral);
end;

procedure TCTeGerargIBSCBSEgTribSNConfigTest.GravarIni(AComp: TComponent;
  AIni: TCustomIniFile);
begin
  TACBrCTe(AComp).Configuracoes.Geral.GravarIni(AIni);
end;

procedure TCTeGerargIBSCBSEgTribSNConfigTest.LerIni(AComp: TComponent;
  AIni: TCustomIniFile);
begin
  TACBrCTe(AComp).Configuracoes.Geral.LerIni(AIni);
end;

function TCTeGerargIBSCBSEgTribSNConfigTest.GerarXmlPeloComponente(
  AComp: TComponent): string;
var
  LACBrCTe: TACBrCTe;
begin
  LACBrCTe := TACBrCTe(AComp);
  LACBrCTe.Conhecimentos.Clear;
  with LACBrCTe.Conhecimentos.Add.CTe do
  begin
    Ide.modelo := 57;
    Emit.CRT := ACBrCTe.Conversao.crtRegimeNormal;
    Emit.tpRegimeIBSCBS := trNenhum;
    Imp.IBSCBS.CST := cst000;
    Imp.IBSCBS.cClassTrib := '000001';
  end;

  Result := LACBrCTe.Conhecimentos[0].GerarXML;
end;

initialization
  _RegisterTest('ACBrDFe.RTC.GerargIBSCBSEgTribSN.Writer', TNFeGerargIBSCBSEgTribSNTest);
  _RegisterTest('ACBrDFe.RTC.GerargIBSCBSEgTribSN.Writer', TNFComGerargIBSCBSEgTribSNTest);
  _RegisterTest('ACBrDFe.RTC.GerargIBSCBSEgTribSN.Writer', TBPeGerargIBSCBSEgTribSNTest);
  _RegisterTest('ACBrDFe.RTC.GerargIBSCBSEgTribSN.Writer', TCTeGerargIBSCBSEgTribSNTest);
  _RegisterTest('ACBrDFe.RTC.GerargIBSCBSEgTribSN.Configuracao', TNFeGerargIBSCBSEgTribSNConfigTest);
  _RegisterTest('ACBrDFe.RTC.GerargIBSCBSEgTribSN.Configuracao', TNFComGerargIBSCBSEgTribSNConfigTest);
  _RegisterTest('ACBrDFe.RTC.GerargIBSCBSEgTribSN.Configuracao', TBPeGerargIBSCBSEgTribSNConfigTest);
  _RegisterTest('ACBrDFe.RTC.GerargIBSCBSEgTribSN.Configuracao', TCTeGerargIBSCBSEgTribSNConfigTest);

end.
