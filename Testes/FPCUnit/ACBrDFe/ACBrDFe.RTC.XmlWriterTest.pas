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
  Testes de cobertura da unit ACBrDFe.RTC.XmlWriter com foco nas flags
  GerargIBSCBS, GerargIBSSN e GerargCBSSN e nos métodos que as utilizam:

    - Gerar_gIBSCBS     (grupo gIBSCBS do item, controlado por GerargIBSCBS)
    - Gerar_gTribSN     (grupo gTribSN do item: gIBSSN / gCBSSN)
    - Gerar_gIBSSN
    - Gerar_gCBSSN
    - Gerar_gTribSNTot  (grupo gTribSN dos totais)
    - Gerar_IBSCBS      (decide, por modelo, se gTribSN é inserido no item)
    - Gerar_IBSCBSTot   (decide, por modelo, a posição de gTribSN nos totais)

  Observações:
    * TDFeRTCXmlWriter possui GerarXml abstrato, por isso os testes usam a
      subclasse TDFeRTCXmlWriterTeste.
    * Os nós retornados pelos métodos Gerar_* não ficam vinculados ao documento,
      portanto são liberados pelo teste (sempre ANTES do writer).
}

unit ACBrDFe.RTC.XmlWriterTest;

{$I ACBr.inc}

interface

uses
  Classes, SysUtils,
  ACBrTests.Util,
  ACBrXmlDocument,
  ACBrDFe.Conversao,
  ACBrDFe.RTC.Classes,
  ACBrDFe.RTC.XmlWriter;

type

  { TDFeRTCXmlWriterTeste }

  TDFeRTCXmlWriterTeste = class(TDFeRTCXmlWriter)
  public
    function GerarXml: Boolean; override;
  end;

  { TDFeRTCXmlWriterTestBase }

  TDFeRTCXmlWriterTestBase = class(TTestCase)
  protected
    FWriter: TDFeRTCXmlWriterTeste;
    FNode: TACBrXmlNode;

    procedure SetUp; override;
    procedure TearDown; override;

    procedure LiberarNode;
    function Filho(ANode: TACBrXmlNode; const ANome: string): TACBrXmlNode;
    procedure VerificarConteudoFilho(ANode: TACBrXmlNode; const ANome,
      AEsperado: string);
    procedure VerificarFilhos(ANode: TACBrXmlNode; const ANomes: array of string;
      const AContexto: string = '');
    procedure AtivarGrupoIBSCBSTot;
    procedure PreencherIBSCBSValido(IBSCBS: TIBSCBS; ACST: TCSTIBSCBS = cst410;
      const AcClassTrib: string = '410001');
  end;

  { TDFeRTCXmlWriterFlagsSNTest }

  TDFeRTCXmlWriterFlagsSNTest = class(TDFeRTCXmlWriterTestBase)
  published
    procedure Create_GerargIBSSN_PadraoFalse;
    procedure Create_GerargCBSSN_PadraoFalse;
    procedure Create_GerargIBSCBS_PadraoTrue;
    procedure GerargIBSSN_AlteraSomenteSuaFlag;
    procedure GerargCBSSN_AlteraSomenteSuaFlag;
  end;

  { TDFeRTCXmlWriterGerar_gIBSSN_gCBSSNTest }

  TDFeRTCXmlWriterGerar_gIBSSN_gCBSSNTest = class(TDFeRTCXmlWriterTestBase)
  published
    procedure Gerar_gIBSSN_ValoresZerados_GeraTagsComZero;
    procedure Gerar_gIBSSN_ComValores_FormataDecimais;
    procedure Gerar_gIBSSN_OrdemDosFilhos;
    procedure Gerar_gCBSSN_ValoresZerados_GeraTagsComZero;
    procedure Gerar_gCBSSN_ComValores_FormataDecimais;
    procedure Gerar_gCBSSN_OrdemDosFilhos;
  end;

  { TDFeRTCXmlWriterGerar_gTribSNTest }

  TDFeRTCXmlWriterGerar_gTribSNTest = class(TDFeRTCXmlWriterTestBase)
  private
    FTribSN: TTribSN;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure FlagsDesligadas_ComValores_RetornaNil;
    procedure SomenteGerargIBSSN_GeraApenas_gIBSSN;
    procedure SomenteGerargCBSSN_GeraApenas_gCBSSN;
    procedure AmbasFlags_Gera_gIBSSN_e_gCBSSN_NaOrdem;
    procedure AmbasFlags_ValoresZerados_GeraTagsComZero;
    procedure AmbasFlags_ComValores_PropagaValores;
  end;

  { TDFeRTCXmlWriterGerar_gTribSNTotTest }

  TDFeRTCXmlWriterGerar_gTribSNTotTest = class(TDFeRTCXmlWriterTestBase)
  private
    FgTribSN: TgTribSN;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SemFlags_SemGrupo_SemValores_RetornaNil;
    procedure GerargIBSSN_SemGrupoIBSCBSTot_RetornaNil;
    procedure GerargCBSSN_SemGrupoIBSCBSTot_RetornaNil;
    procedure GerargIBSSN_ComGrupoIBSCBSTot_GeraZerado;
    procedure GerargCBSSN_ComGrupoIBSCBSTot_GeraZerado;
    procedure AmbasFlags_ComGrupoIBSCBSTot_GeraZerado;
    procedure SemFlags_ComGrupo_ComValores_RetornaNil;
    procedure ComFlags_SemGrupo_ComValores_RetornaNil;
    procedure ComFlags_ComValores_PropagaValores;
    procedure GrupoNaoAtivadoPorCSTNenhum_ComFlags_RetornaNil;
    procedure GrupoNaoAtivadoPorcClassTribVazio_ComFlags_RetornaNil;
  end;

  { TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest }

  TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest = class(TDFeRTCXmlWriterTestBase)
  private
    FIBSCBS: TIBSCBS;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SemFlags_NaoGera_gTribSN;
    procedure GerargIBSSN_Gera_gTribSN_ComApenas_gIBSSN;
    procedure GerargCBSSN_Gera_gTribSN_ComApenas_gCBSSN;
    procedure AmbasFlags_ModelosComSN_Gera_gTribSN;
    procedure AmbasFlags_ModelosSemSN_NaoGera_gTribSN;
    procedure NFe_CST000_gTribSN_AposGrupo_gIBSCBS;
    procedure NFe_GerargIBSCBSFalse_ComFlags_Gera_gTribSN_Sem_gIBSCBS;
    procedure AmbasFlags_PropagaValoresDo_gTribSN;
  end;

  { TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest }

  TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest = class(TDFeRTCXmlWriterTestBase)
  private
    FIBSCBSTot: TIBSCBSTot;
    procedure ForcarGruposTot;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SemGrupoIBSCBS_ComFlags_RetornaNil;
    procedure SemFlags_SemValores_NaoGera_gTribSN;
    procedure SemFlags_ComValoresSN_NaoGera_gTribSN;
    procedure ComFlags_GeraGrupo_gTribSNZerado;
    procedure SomenteGerargIBSSN_Gera_gTribSN;
    procedure SomenteGerargCBSSN_Gera_gTribSN;
    procedure NFe_ComFlags_gTribSN_UltimoFilho;
    procedure NFCe_ComFlags_gTribSN_UltimoFilho;
    procedure DemaisModelos_ComFlags_gTribSN_AntesDe_gMono;
  end;

  { TDFeRTCXmlWriterGerargIBSCBSTest }

  TDFeRTCXmlWriterGerargIBSCBSTest = class(TDFeRTCXmlWriterTestBase)
  private
    FIBSCBS: TIBSCBS;
    FgIBSCBS: TgIBSCBS;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure Gerar_gIBSCBS_GerargIBSCBSTrue_GeraGrupoCompleto;
    procedure Gerar_gIBSCBS_GerargIBSCBSFalse_ComValores_RetornaNil;
    procedure Gerar_IBSCBS_GerargIBSCBSTrue_TodosModelos_Gera_gIBSCBS;
    procedure Gerar_IBSCBS_GerargIBSCBSFalse_MantemCSTecClassTrib;
    procedure Gerar_IBSCBS_GerargIBSCBSFalse_NFeABI_Mantem_gIBSCBS;
    procedure Gerar_IBSCBS_GerargIBSCBSTrue_SemFlagsSN_Sem_gTribSN;
    procedure Gerar_IBSCBS_GerargIBSCBSFalse_SemFlagsSN_SomenteCSTecClassTrib;
    procedure GerargIBSCBSFalse_AindaAtivaGrupoIBSCBSTot;
    procedure GerargIBSCBS_AlteradoEntreChamadas_RespeitaValorAtual;
  end;

implementation

uses
  TypInfo;

const
  ModelosComGrupoSNNoItem: array[0..9] of TModelosDFe = (
    mdfBPe, mdfBPeTM, mdfBPeTA, mdfCTe, mdfCTeOS, mdfCTeSimp, mdfGTVe,
    mdfNFCom, mdfNFe, mdfNFCe);

  ModelosSemGrupoSNNoItem: array[0..3] of TModelosDFe = (
    mdfNF3e, mdfNFAg, mdfNFeABI, mdfNFGas);

  ModelosTotSNAntesMono: array[0..11] of TModelosDFe = (
    mdfBPe, mdfBPeTM, mdfBPeTA, mdfCTe, mdfCTeOS, mdfCTeSimp, mdfGTVe,
    mdfNF3e, mdfNFAg, mdfNFCom, mdfNFeABI, mdfNFGas);

function NomeModelo(AModelo: TModelosDFe): string;
begin
  Result := GetEnumName(TypeInfo(TModelosDFe), Ord(AModelo));
end;

{ TDFeRTCXmlWriterTeste }

function TDFeRTCXmlWriterTeste.GerarXml: Boolean;
begin
  Result := True;
end;

{ TDFeRTCXmlWriterTestBase }

procedure TDFeRTCXmlWriterTestBase.SetUp;
begin
  inherited SetUp;
  FNode := nil;
  FWriter := TDFeRTCXmlWriterTeste.Create;
end;

procedure TDFeRTCXmlWriterTestBase.TearDown;
begin
  // O nó pertence ao xmlDoc interno do writer: liberar antes do writer.
  LiberarNode;
  FreeAndNil(FWriter);
  inherited TearDown;
end;

procedure TDFeRTCXmlWriterTestBase.LiberarNode;
begin
  FreeAndNil(FNode);
end;

function TDFeRTCXmlWriterTestBase.Filho(ANode: TACBrXmlNode;
  const ANome: string): TACBrXmlNode;
begin
  Result := nil;
  if Assigned(ANode) then
    Result := ANode.Childrens.Find(ANome);
end;

procedure TDFeRTCXmlWriterTestBase.VerificarConteudoFilho(ANode: TACBrXmlNode;
  const ANome, AEsperado: string);
var
  LFilho: TACBrXmlNode;
begin
  LFilho := Filho(ANode, ANome);
  CheckTrue(Assigned(LFilho), 'Tag <' + ANome + '> nao encontrada');
  CheckEquals(AEsperado, LFilho.Content, 'Conteudo da tag <' + ANome + '>');
end;

procedure TDFeRTCXmlWriterTestBase.VerificarFilhos(ANode: TACBrXmlNode;
  const ANomes: array of string; const AContexto: string);
var
  i: Integer;
begin
  CheckTrue(Assigned(ANode), AContexto + ' No nao gerado');
  CheckEquals(Length(ANomes), ANode.Childrens.Count,
    AContexto + ' Quantidade de filhos de <' + ANode.Name + '>');

  for i := 0 to High(ANomes) do
    CheckEquals(ANomes[i], ANode.Childrens[i].Name,
      AContexto + ' Filho ' + IntToStr(i) + ' de <' + ANode.Name + '>');
end;

procedure TDFeRTCXmlWriterTestBase.PreencherIBSCBSValido(IBSCBS: TIBSCBS;
  ACST: TCSTIBSCBS; const AcClassTrib: string);
begin
  IBSCBS.CST := ACST;
  IBSCBS.cClassTrib := AcClassTrib;
end;

procedure TDFeRTCXmlWriterTestBase.AtivarGrupoIBSCBSTot;
var
  LIBSCBS: TIBSCBS;
  LNode: TACBrXmlNode;
begin
  // FpGerarGrupoIBSCBSTot é privado e só é ligado quando Gerar_IBSCBS gera
  // um grupo IBSCBS válido (CST <> cstNenhum e cClassTrib <> '').
  LIBSCBS := TIBSCBS.Create;
  try
    PreencherIBSCBSValido(LIBSCBS);
    LNode := FWriter.Gerar_IBSCBS(LIBSCBS);
    CheckTrue(Assigned(LNode), 'Pre-condicao: Gerar_IBSCBS deveria gerar o grupo');
    LNode.Free;
  finally
    LIBSCBS.Free;
  end;
end;

{ TDFeRTCXmlWriterFlagsSNTest }

procedure TDFeRTCXmlWriterFlagsSNTest.Create_GerargIBSSN_PadraoFalse;
begin
  CheckFalse(FWriter.GerargIBSSN);
end;

procedure TDFeRTCXmlWriterFlagsSNTest.Create_GerargCBSSN_PadraoFalse;
begin
  CheckFalse(FWriter.GerargCBSSN);
end;

procedure TDFeRTCXmlWriterFlagsSNTest.Create_GerargIBSCBS_PadraoTrue;
begin
  CheckTrue(FWriter.GerargIBSCBS);
end;

procedure TDFeRTCXmlWriterFlagsSNTest.GerargIBSSN_AlteraSomenteSuaFlag;
begin
  FWriter.GerargIBSSN := True;
  CheckTrue(FWriter.GerargIBSSN, 'GerargIBSSN');
  CheckFalse(FWriter.GerargCBSSN, 'GerargCBSSN nao deveria mudar');

  FWriter.GerargIBSSN := False;
  CheckFalse(FWriter.GerargIBSSN, 'GerargIBSSN apos desligar');
end;

procedure TDFeRTCXmlWriterFlagsSNTest.GerargCBSSN_AlteraSomenteSuaFlag;
begin
  FWriter.GerargCBSSN := True;
  CheckTrue(FWriter.GerargCBSSN, 'GerargCBSSN');
  CheckFalse(FWriter.GerargIBSSN, 'GerargIBSSN nao deveria mudar');

  FWriter.GerargCBSSN := False;
  CheckFalse(FWriter.GerargCBSSN, 'GerargCBSSN apos desligar');
end;

{ TDFeRTCXmlWriterGerar_gIBSSN_gCBSSNTest }

procedure TDFeRTCXmlWriterGerar_gIBSSN_gCBSSNTest.Gerar_gIBSSN_ValoresZerados_GeraTagsComZero;
var
  LgIBSSN: TgIBSSN;
begin
  LgIBSSN := TgIBSSN.Create;
  try
    FNode := FWriter.Gerar_gIBSSN(LgIBSSN);

    CheckTrue(Assigned(FNode));
    CheckEquals('gIBSSN', FNode.Name);
    // Ocorrência obrigatória (1): valores zerados devem ser gerados
    VerificarConteudoFilho(FNode, 'pIBSSN', '0.0000');
    VerificarConteudoFilho(FNode, 'vIBSSN', '0.00');
  finally
    LgIBSSN.Free;
  end;
end;

procedure TDFeRTCXmlWriterGerar_gIBSSN_gCBSSNTest.Gerar_gIBSSN_ComValores_FormataDecimais;
var
  LgIBSSN: TgIBSSN;
begin
  LgIBSSN := TgIBSSN.Create;
  try
    LgIBSSN.pIBSSN := 1.2345;
    LgIBSSN.vIBSSN := 123.45;

    FNode := FWriter.Gerar_gIBSSN(LgIBSSN);

    VerificarConteudoFilho(FNode, 'pIBSSN', '1.2345');
    VerificarConteudoFilho(FNode, 'vIBSSN', '123.45');
  finally
    LgIBSSN.Free;
  end;
end;

procedure TDFeRTCXmlWriterGerar_gIBSSN_gCBSSNTest.Gerar_gIBSSN_OrdemDosFilhos;
var
  LgIBSSN: TgIBSSN;
begin
  LgIBSSN := TgIBSSN.Create;
  try
    FNode := FWriter.Gerar_gIBSSN(LgIBSSN);
    VerificarFilhos(FNode, ['pIBSSN', 'vIBSSN']);
  finally
    LgIBSSN.Free;
  end;
end;

procedure TDFeRTCXmlWriterGerar_gIBSSN_gCBSSNTest.Gerar_gCBSSN_ValoresZerados_GeraTagsComZero;
var
  LgCBSSN: TgCBSSN;
begin
  LgCBSSN := TgCBSSN.Create;
  try
    FNode := FWriter.Gerar_gCBSSN(LgCBSSN);

    CheckTrue(Assigned(FNode));
    CheckEquals('gCBSSN', FNode.Name);
    VerificarConteudoFilho(FNode, 'pCBSSN', '0.0000');
    VerificarConteudoFilho(FNode, 'vCBSSN', '0.00');
  finally
    LgCBSSN.Free;
  end;
end;

procedure TDFeRTCXmlWriterGerar_gIBSSN_gCBSSNTest.Gerar_gCBSSN_ComValores_FormataDecimais;
var
  LgCBSSN: TgCBSSN;
begin
  LgCBSSN := TgCBSSN.Create;
  try
    LgCBSSN.pCBSSN := 0.9;
    LgCBSSN.vCBSSN := 9.99;

    FNode := FWriter.Gerar_gCBSSN(LgCBSSN);

    VerificarConteudoFilho(FNode, 'pCBSSN', '0.9000');
    VerificarConteudoFilho(FNode, 'vCBSSN', '9.99');
  finally
    LgCBSSN.Free;
  end;
end;

procedure TDFeRTCXmlWriterGerar_gIBSSN_gCBSSNTest.Gerar_gCBSSN_OrdemDosFilhos;
var
  LgCBSSN: TgCBSSN;
begin
  LgCBSSN := TgCBSSN.Create;
  try
    FNode := FWriter.Gerar_gCBSSN(LgCBSSN);
    VerificarFilhos(FNode, ['pCBSSN', 'vCBSSN']);
  finally
    LgCBSSN.Free;
  end;
end;

{ TDFeRTCXmlWriterGerar_gTribSNTest }

procedure TDFeRTCXmlWriterGerar_gTribSNTest.SetUp;
begin
  inherited SetUp;
  FTribSN := TTribSN.Create;
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTest.TearDown;
begin
  inherited TearDown;
  FreeAndNil(FTribSN);
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTest.FlagsDesligadas_ComValores_RetornaNil;
begin
  // No item, a geração do grupo depende exclusivamente das flags,
  // independentemente dos valores informados.
  FTribSN.gIBSSN.pIBSSN := 1;
  FTribSN.gIBSSN.vIBSSN := 10;
  FTribSN.gCBSSN.pCBSSN := 2;
  FTribSN.gCBSSN.vCBSSN := 20;

  FNode := FWriter.Gerar_gTribSN(FTribSN);

  CheckFalse(Assigned(FNode), 'gTribSN nao deveria ser gerado sem as flags');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTest.SomenteGerargIBSSN_GeraApenas_gIBSSN;
begin
  FWriter.GerargIBSSN := True;

  FNode := FWriter.Gerar_gTribSN(FTribSN);

  CheckTrue(Assigned(FNode));
  CheckEquals('gTribSN', FNode.Name);
  VerificarFilhos(FNode, ['gIBSSN']);
  CheckFalse(Assigned(Filho(FNode, 'gCBSSN')), 'gCBSSN nao deveria ser gerado');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTest.SomenteGerargCBSSN_GeraApenas_gCBSSN;
begin
  FWriter.GerargCBSSN := True;

  FNode := FWriter.Gerar_gTribSN(FTribSN);

  CheckTrue(Assigned(FNode));
  CheckEquals('gTribSN', FNode.Name);
  VerificarFilhos(FNode, ['gCBSSN']);
  CheckFalse(Assigned(Filho(FNode, 'gIBSSN')), 'gIBSSN nao deveria ser gerado');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTest.AmbasFlags_Gera_gIBSSN_e_gCBSSN_NaOrdem;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;

  FNode := FWriter.Gerar_gTribSN(FTribSN);

  VerificarFilhos(FNode, ['gIBSSN', 'gCBSSN']);
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTest.AmbasFlags_ValoresZerados_GeraTagsComZero;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;

  FNode := FWriter.Gerar_gTribSN(FTribSN);

  VerificarConteudoFilho(Filho(FNode, 'gIBSSN'), 'pIBSSN', '0.0000');
  VerificarConteudoFilho(Filho(FNode, 'gIBSSN'), 'vIBSSN', '0.00');
  VerificarConteudoFilho(Filho(FNode, 'gCBSSN'), 'pCBSSN', '0.0000');
  VerificarConteudoFilho(Filho(FNode, 'gCBSSN'), 'vCBSSN', '0.00');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTest.AmbasFlags_ComValores_PropagaValores;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;

  FTribSN.gIBSSN.pIBSSN := 0.1;
  FTribSN.gIBSSN.vIBSSN := 1.5;
  FTribSN.gCBSSN.pCBSSN := 0.9;
  FTribSN.gCBSSN.vCBSSN := 13.5;

  FNode := FWriter.Gerar_gTribSN(FTribSN);

  VerificarConteudoFilho(Filho(FNode, 'gIBSSN'), 'pIBSSN', '0.1000');
  VerificarConteudoFilho(Filho(FNode, 'gIBSSN'), 'vIBSSN', '1.50');
  VerificarConteudoFilho(Filho(FNode, 'gCBSSN'), 'pCBSSN', '0.9000');
  VerificarConteudoFilho(Filho(FNode, 'gCBSSN'), 'vCBSSN', '13.50');
end;

{ TDFeRTCXmlWriterGerar_gTribSNTotTest }

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.SetUp;
begin
  inherited SetUp;
  FgTribSN := TgTribSN.Create;
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.TearDown;
begin
  inherited TearDown;
  FreeAndNil(FgTribSN);
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.SemFlags_SemGrupo_SemValores_RetornaNil;
begin
  FNode := FWriter.Gerar_gTribSNTot(FgTribSN);

  CheckFalse(Assigned(FNode));
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.GerargIBSSN_SemGrupoIBSCBSTot_RetornaNil;
begin
  FWriter.GerargIBSSN := True;

  FNode := FWriter.Gerar_gTribSNTot(FgTribSN);

  CheckFalse(Assigned(FNode),
    'Flag ligada exige que algum grupo IBSCBS tenha sido gerado');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.GerargCBSSN_SemGrupoIBSCBSTot_RetornaNil;
begin
  FWriter.GerargCBSSN := True;

  FNode := FWriter.Gerar_gTribSNTot(FgTribSN);

  CheckFalse(Assigned(FNode),
    'Flag ligada exige que algum grupo IBSCBS tenha sido gerado');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.GerargIBSSN_ComGrupoIBSCBSTot_GeraZerado;
begin
  FWriter.GerargIBSSN := True;
  AtivarGrupoIBSCBSTot;

  FNode := FWriter.Gerar_gTribSNTot(FgTribSN);

  CheckTrue(Assigned(FNode));
  CheckEquals('gTribSN', FNode.Name);
  // Nos totais, ambas as tags são sempre geradas
  VerificarFilhos(FNode, ['vIBSSN', 'vCBSSN']);
  VerificarConteudoFilho(FNode, 'vIBSSN', '0.00');
  VerificarConteudoFilho(FNode, 'vCBSSN', '0.00');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.GerargCBSSN_ComGrupoIBSCBSTot_GeraZerado;
begin
  FWriter.GerargCBSSN := True;
  AtivarGrupoIBSCBSTot;

  FNode := FWriter.Gerar_gTribSNTot(FgTribSN);

  VerificarFilhos(FNode, ['vIBSSN', 'vCBSSN']);
  VerificarConteudoFilho(FNode, 'vIBSSN', '0.00');
  VerificarConteudoFilho(FNode, 'vCBSSN', '0.00');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.AmbasFlags_ComGrupoIBSCBSTot_GeraZerado;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;
  AtivarGrupoIBSCBSTot;

  FNode := FWriter.Gerar_gTribSNTot(FgTribSN);

  VerificarFilhos(FNode, ['vIBSSN', 'vCBSSN']);
  VerificarConteudoFilho(FNode, 'vIBSSN', '0.00');
  VerificarConteudoFilho(FNode, 'vCBSSN', '0.00');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.SemFlags_ComGrupo_ComValores_RetornaNil;
begin
  AtivarGrupoIBSCBSTot;
  FgTribSN.vIBSSN := 1;
  FgTribSN.vCBSSN := 2;

  FNode := FWriter.Gerar_gTribSNTot(FgTribSN);

  CheckFalse(Assigned(FNode),
    'Sem flags, gTribSN dos totais nao deve ser gerado mesmo com valores');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.ComFlags_SemGrupo_ComValores_RetornaNil;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;
  FgTribSN.vIBSSN := 1;
  FgTribSN.vCBSSN := 2;

  FNode := FWriter.Gerar_gTribSNTot(FgTribSN);

  CheckFalse(Assigned(FNode),
    'Sem grupo IBSCBS gerado, gTribSN dos totais nao deve ser gerado');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.ComFlags_ComValores_PropagaValores;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;
  AtivarGrupoIBSCBSTot;

  FgTribSN.vIBSSN := 100.25;
  FgTribSN.vCBSSN := 200.75;

  FNode := FWriter.Gerar_gTribSNTot(FgTribSN);

  VerificarConteudoFilho(FNode, 'vIBSSN', '100.25');
  VerificarConteudoFilho(FNode, 'vCBSSN', '200.75');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.GrupoNaoAtivadoPorCSTNenhum_ComFlags_RetornaNil;
var
  LIBSCBS: TIBSCBS;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;

  LIBSCBS := TIBSCBS.Create;
  try
    PreencherIBSCBSValido(LIBSCBS, cstNenhum);
    FNode := FWriter.Gerar_IBSCBS(LIBSCBS);
    CheckFalse(Assigned(FNode), 'Pre-condicao: IBSCBS nao deveria ser gerado');
  finally
    LIBSCBS.Free;
  end;

  FNode := FWriter.Gerar_gTribSNTot(FgTribSN);

  CheckFalse(Assigned(FNode),
    'IBSCBS com CST nenhum nao deve ativar a geracao do gTribSN dos totais');
end;

procedure TDFeRTCXmlWriterGerar_gTribSNTotTest.GrupoNaoAtivadoPorcClassTribVazio_ComFlags_RetornaNil;
var
  LIBSCBS: TIBSCBS;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;

  LIBSCBS := TIBSCBS.Create;
  try
    PreencherIBSCBSValido(LIBSCBS, cst000, '');
    FNode := FWriter.Gerar_IBSCBS(LIBSCBS);
    CheckFalse(Assigned(FNode), 'Pre-condicao: IBSCBS nao deveria ser gerado');
  finally
    LIBSCBS.Free;
  end;

  FNode := FWriter.Gerar_gTribSNTot(FgTribSN);

  CheckFalse(Assigned(FNode),
    'IBSCBS sem cClassTrib nao deve ativar a geracao do gTribSN dos totais');
end;

{ TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest }

procedure TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest.SetUp;
begin
  inherited SetUp;
  FIBSCBS := TIBSCBS.Create;
  PreencherIBSCBSValido(FIBSCBS);
  FWriter.ModelosDFe := mdfNFe;
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest.TearDown;
begin
  inherited TearDown;
  FreeAndNil(FIBSCBS);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest.SemFlags_NaoGera_gTribSN;
begin
  FNode := FWriter.Gerar_IBSCBS(FIBSCBS);

  CheckTrue(Assigned(FNode));
  CheckFalse(Assigned(Filho(FNode, 'gTribSN')),
    'gTribSN nao deveria ser gerado sem as flags');
  VerificarFilhos(FNode, ['CST', 'cClassTrib']);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest.GerargIBSSN_Gera_gTribSN_ComApenas_gIBSSN;
begin
  FWriter.GerargIBSSN := True;

  FNode := FWriter.Gerar_IBSCBS(FIBSCBS);

  VerificarFilhos(FNode, ['CST', 'cClassTrib', 'gTribSN']);
  VerificarFilhos(Filho(FNode, 'gTribSN'), ['gIBSSN']);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest.GerargCBSSN_Gera_gTribSN_ComApenas_gCBSSN;
begin
  FWriter.GerargCBSSN := True;

  FNode := FWriter.Gerar_IBSCBS(FIBSCBS);

  VerificarFilhos(FNode, ['CST', 'cClassTrib', 'gTribSN']);
  VerificarFilhos(Filho(FNode, 'gTribSN'), ['gCBSSN']);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest.AmbasFlags_ModelosComSN_Gera_gTribSN;
var
  i: Integer;
  LModelo: TModelosDFe;
  LgTribSN: TACBrXmlNode;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;

  for i := Low(ModelosComGrupoSNNoItem) to High(ModelosComGrupoSNNoItem) do
  begin
    LModelo := ModelosComGrupoSNNoItem[i];
    FWriter.ModelosDFe := LModelo;

    FNode := FWriter.Gerar_IBSCBS(FIBSCBS);
    try
      LgTribSN := Filho(FNode, 'gTribSN');
      CheckTrue(Assigned(LgTribSN),
        'gTribSN deveria ser gerado para ' + NomeModelo(LModelo));
      VerificarFilhos(LgTribSN, ['gIBSSN', 'gCBSSN'], NomeModelo(LModelo));
    finally
      LiberarNode;
    end;
  end;
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest.AmbasFlags_ModelosSemSN_NaoGera_gTribSN;
var
  i: Integer;
  LModelo: TModelosDFe;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;

  for i := Low(ModelosSemGrupoSNNoItem) to High(ModelosSemGrupoSNNoItem) do
  begin
    LModelo := ModelosSemGrupoSNNoItem[i];
    FWriter.ModelosDFe := LModelo;

    FNode := FWriter.Gerar_IBSCBS(FIBSCBS);
    try
      CheckTrue(Assigned(FNode), 'IBSCBS deveria ser gerado para ' + NomeModelo(LModelo));
      CheckFalse(Assigned(Filho(FNode, 'gTribSN')),
        'gTribSN nao deveria ser gerado para ' + NomeModelo(LModelo));
    finally
      LiberarNode;
    end;
  end;
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest.NFe_CST000_gTribSN_AposGrupo_gIBSCBS;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;
  PreencherIBSCBSValido(FIBSCBS, cst000, '000001');

  FNode := FWriter.Gerar_IBSCBS(FIBSCBS);

  VerificarFilhos(FNode, ['CST', 'cClassTrib', 'gIBSCBS', 'gTribSN']);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest.NFe_GerargIBSCBSFalse_ComFlags_Gera_gTribSN_Sem_gIBSCBS;
begin
  // Cenário Simples Nacional (CRT=1): gIBSCBS suprimido, mas gTribSN gerado
  FWriter.GerargIBSCBS := False;
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;
  PreencherIBSCBSValido(FIBSCBS, cst000, '000001');

  FNode := FWriter.Gerar_IBSCBS(FIBSCBS);

  VerificarFilhos(FNode, ['CST', 'cClassTrib', 'gTribSN']);
  VerificarFilhos(Filho(FNode, 'gTribSN'), ['gIBSSN', 'gCBSSN']);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest.AmbasFlags_PropagaValoresDo_gTribSN;
var
  LgTribSN: TACBrXmlNode;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;
  FIBSCBS.gTribSN.gIBSSN.pIBSSN := 0.5;
  FIBSCBS.gTribSN.gIBSSN.vIBSSN := 5;
  FIBSCBS.gTribSN.gCBSSN.pCBSSN := 1.25;
  FIBSCBS.gTribSN.gCBSSN.vCBSSN := 12.5;

  FNode := FWriter.Gerar_IBSCBS(FIBSCBS);

  LgTribSN := Filho(FNode, 'gTribSN');
  VerificarConteudoFilho(Filho(LgTribSN, 'gIBSSN'), 'pIBSSN', '0.5000');
  VerificarConteudoFilho(Filho(LgTribSN, 'gIBSSN'), 'vIBSSN', '5.00');
  VerificarConteudoFilho(Filho(LgTribSN, 'gCBSSN'), 'pCBSSN', '1.2500');
  VerificarConteudoFilho(Filho(LgTribSN, 'gCBSSN'), 'vCBSSN', '12.50');
end;

{ TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest }

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.SetUp;
begin
  inherited SetUp;
  FIBSCBSTot := TIBSCBSTot.Create;
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.TearDown;
begin
  inherited TearDown;
  FreeAndNil(FIBSCBSTot);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.ForcarGruposTot;
begin
  // Força a geração de gIBS, gCBS e gMono para validar a posição de gTribSN
  FWriter.NrOcorrgIBSTot := 1;
  FWriter.NrOcorrgCBSTot := 1;
  FWriter.NrOcorrgMonoTot := 1;
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.SemGrupoIBSCBS_ComFlags_RetornaNil;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;

  FNode := FWriter.Gerar_IBSCBSTot(FIBSCBSTot);

  CheckFalse(Assigned(FNode),
    'IBSCBSTot so deve ser gerado apos algum grupo IBSCBS valido');
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.SemFlags_SemValores_NaoGera_gTribSN;
begin
  FWriter.ModelosDFe := mdfNFe;
  AtivarGrupoIBSCBSTot;

  FNode := FWriter.Gerar_IBSCBSTot(FIBSCBSTot);

  VerificarFilhos(FNode, ['vBCIBSCBS']);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.SemFlags_ComValoresSN_NaoGera_gTribSN;
begin
  FWriter.ModelosDFe := mdfNFe;
  AtivarGrupoIBSCBSTot;
  FIBSCBSTot.gTribSN.vIBSSN := 3.33;
  FIBSCBSTot.gTribSN.vCBSSN := 4.44;

  FNode := FWriter.Gerar_IBSCBSTot(FIBSCBSTot);

  VerificarFilhos(FNode, ['vBCIBSCBS']);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.ComFlags_GeraGrupo_gTribSNZerado;
begin
  FWriter.ModelosDFe := mdfNFe;
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;
  AtivarGrupoIBSCBSTot;

  FNode := FWriter.Gerar_IBSCBSTot(FIBSCBSTot);

  VerificarFilhos(FNode, ['vBCIBSCBS', 'gTribSN']);
  VerificarConteudoFilho(Filho(FNode, 'gTribSN'), 'vIBSSN', '0.00');
  VerificarConteudoFilho(Filho(FNode, 'gTribSN'), 'vCBSSN', '0.00');
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.SomenteGerargIBSSN_Gera_gTribSN;
begin
  FWriter.ModelosDFe := mdfNFe;
  FWriter.GerargIBSSN := True;
  AtivarGrupoIBSCBSTot;

  FNode := FWriter.Gerar_IBSCBSTot(FIBSCBSTot);

  VerificarFilhos(FNode, ['vBCIBSCBS', 'gTribSN']);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.SomenteGerargCBSSN_Gera_gTribSN;
begin
  FWriter.ModelosDFe := mdfNFe;
  FWriter.GerargCBSSN := True;
  AtivarGrupoIBSCBSTot;

  FNode := FWriter.Gerar_IBSCBSTot(FIBSCBSTot);

  VerificarFilhos(FNode, ['vBCIBSCBS', 'gTribSN']);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.NFe_ComFlags_gTribSN_UltimoFilho;
begin
  FWriter.ModelosDFe := mdfNFe;
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;
  ForcarGruposTot;
  AtivarGrupoIBSCBSTot;

  FNode := FWriter.Gerar_IBSCBSTot(FIBSCBSTot);

  VerificarFilhos(FNode, ['vBCIBSCBS', 'gIBS', 'gCBS', 'gMono', 'gTribSN']);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.NFCe_ComFlags_gTribSN_UltimoFilho;
begin
  FWriter.ModelosDFe := mdfNFCe;
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;
  ForcarGruposTot;
  AtivarGrupoIBSCBSTot;

  FNode := FWriter.Gerar_IBSCBSTot(FIBSCBSTot);

  VerificarFilhos(FNode, ['vBCIBSCBS', 'gIBS', 'gCBS', 'gMono', 'gTribSN']);
end;

procedure TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest.DemaisModelos_ComFlags_gTribSN_AntesDe_gMono;
var
  i: Integer;
  LModelo: TModelosDFe;
begin
  FWriter.GerargIBSSN := True;
  FWriter.GerargCBSSN := True;
  ForcarGruposTot;
  AtivarGrupoIBSCBSTot;

  for i := Low(ModelosTotSNAntesMono) to High(ModelosTotSNAntesMono) do
  begin
    LModelo := ModelosTotSNAntesMono[i];
    FWriter.ModelosDFe := LModelo;

    FNode := FWriter.Gerar_IBSCBSTot(FIBSCBSTot);
    try
      VerificarFilhos(FNode, ['vBCIBSCBS', 'gIBS', 'gCBS', 'gTribSN', 'gMono'],
        NomeModelo(LModelo));
    finally
      LiberarNode;
    end;
  end;
end;

{ TDFeRTCXmlWriterGerargIBSCBSTest }

type
  TModeloCSTgIBSCBS = record
    Modelo: TModelosDFe;
    CST: TCSTIBSCBS;
  end;

const
  // Combinações modelo/CST em que Gerar_IBSCBS delega para Gerar_gIBSCBS
  ModelosComgIBSCBS: array[0..11] of TModeloCSTgIBSCBS = (
    (Modelo: mdfBPe;     CST: cst000),
    (Modelo: mdfBPeTM;   CST: cst200),
    (Modelo: mdfBPeTA;   CST: cst000),
    (Modelo: mdfCTe;     CST: cst000),
    (Modelo: mdfCTeOS;   CST: cst000),
    (Modelo: mdfCTeSimp; CST: cst000),
    (Modelo: mdfNF3e;    CST: cst000),
    (Modelo: mdfNFAg;    CST: cst000),
    (Modelo: mdfNFCom;   CST: cst000),
    (Modelo: mdfNFe;     CST: cst000),
    (Modelo: mdfNFCe;    CST: cst000),
    (Modelo: mdfNFGas;   CST: cst000));

procedure TDFeRTCXmlWriterGerargIBSCBSTest.SetUp;
begin
  inherited SetUp;
  FIBSCBS := TIBSCBS.Create;
  FgIBSCBS := TgIBSCBS.Create;
  FWriter.ModelosDFe := mdfNFe;
end;

procedure TDFeRTCXmlWriterGerargIBSCBSTest.TearDown;
begin
  inherited TearDown;
  FreeAndNil(FgIBSCBS);
  FreeAndNil(FIBSCBS);
end;

procedure TDFeRTCXmlWriterGerargIBSCBSTest.Gerar_gIBSCBS_GerargIBSCBSTrue_GeraGrupoCompleto;
begin
  FWriter.GerargIBSCBS := True;

  FNode := FWriter.Gerar_gIBSCBS(FgIBSCBS);

  CheckTrue(Assigned(FNode));
  CheckEquals('gIBSCBS', FNode.Name);
  VerificarFilhos(FNode, ['vBC', 'gIBSUF', 'gIBSMun', 'vIBS', 'gCBS']);
  VerificarConteudoFilho(FNode, 'vBC', '0.00');
  VerificarConteudoFilho(FNode, 'vIBS', '0.00');
end;

procedure TDFeRTCXmlWriterGerargIBSCBSTest.Gerar_gIBSCBS_GerargIBSCBSFalse_ComValores_RetornaNil;
begin
  // A flag tem precedência sobre os valores informados
  FWriter.GerargIBSCBS := False;
  FgIBSCBS.vBC := 100;
  FgIBSCBS.vIBS := 10;
  FgIBSCBS.gCBS.vCBS := 9;

  FNode := FWriter.Gerar_gIBSCBS(FgIBSCBS);

  CheckFalse(Assigned(FNode), 'gIBSCBS nao deveria ser gerado mesmo com valores');
end;

procedure TDFeRTCXmlWriterGerargIBSCBSTest.Gerar_IBSCBS_GerargIBSCBSTrue_TodosModelos_Gera_gIBSCBS;
var
  i: Integer;
begin
  FWriter.GerargIBSCBS := True;

  for i := Low(ModelosComgIBSCBS) to High(ModelosComgIBSCBS) do
  begin
    FWriter.ModelosDFe := ModelosComgIBSCBS[i].Modelo;
    PreencherIBSCBSValido(FIBSCBS, ModelosComgIBSCBS[i].CST, '000001');

    FNode := FWriter.Gerar_IBSCBS(FIBSCBS);
    try
      CheckTrue(Assigned(Filho(FNode, 'gIBSCBS')),
        'gIBSCBS deveria ser gerado para ' + NomeModelo(ModelosComgIBSCBS[i].Modelo));
    finally
      LiberarNode;
    end;
  end;
end;

procedure TDFeRTCXmlWriterGerargIBSCBSTest.Gerar_IBSCBS_GerargIBSCBSFalse_MantemCSTecClassTrib;
begin
  FWriter.GerargIBSCBS := False;
  PreencherIBSCBSValido(FIBSCBS, cst000, '000001');

  FNode := FWriter.Gerar_IBSCBS(FIBSCBS);

  VerificarConteudoFilho(FNode, 'CST', '000');
  VerificarConteudoFilho(FNode, 'cClassTrib', '000001');
end;

procedure TDFeRTCXmlWriterGerargIBSCBSTest.Gerar_IBSCBS_GerargIBSCBSFalse_NFeABI_Mantem_gIBSCBS;
begin
  // Na NF-e ABI o grupo é gerado por Gerar_gIBSCBSNFeABI, que não
  // consulta GerargIBSCBS (comportamento atual documentado por este teste).
  FWriter.ModelosDFe := mdfNFeABI;
  FWriter.GerargIBSCBS := False;
  PreencherIBSCBSValido(FIBSCBS, cst200, '200001');

  FNode := FWriter.Gerar_IBSCBS(FIBSCBS);

  CheckTrue(Assigned(Filho(FNode, 'gIBSCBS')),
    'Na NF-e ABI o gIBSCBS nao depende de GerargIBSCBS');
end;

procedure TDFeRTCXmlWriterGerargIBSCBSTest.Gerar_IBSCBS_GerargIBSCBSTrue_SemFlagsSN_Sem_gTribSN;
begin
  FWriter.GerargIBSCBS := True;
  PreencherIBSCBSValido(FIBSCBS, cst000, '000001');

  FNode := FWriter.Gerar_IBSCBS(FIBSCBS);

  VerificarFilhos(FNode, ['CST', 'cClassTrib', 'gIBSCBS']);
end;

procedure TDFeRTCXmlWriterGerargIBSCBSTest.Gerar_IBSCBS_GerargIBSCBSFalse_SemFlagsSN_SomenteCSTecClassTrib;
var
  i: Integer;
begin
  FWriter.GerargIBSCBS := False;

  for i := Low(ModelosComgIBSCBS) to High(ModelosComgIBSCBS) do
  begin
    FWriter.ModelosDFe := ModelosComgIBSCBS[i].Modelo;
    PreencherIBSCBSValido(FIBSCBS, ModelosComgIBSCBS[i].CST, '000001');

    FNode := FWriter.Gerar_IBSCBS(FIBSCBS);
    try
      VerificarFilhos(FNode, ['CST', 'cClassTrib'],
        NomeModelo(ModelosComgIBSCBS[i].Modelo));
    finally
      LiberarNode;
    end;
  end;
end;

procedure TDFeRTCXmlWriterGerargIBSCBSTest.GerargIBSCBSFalse_AindaAtivaGrupoIBSCBSTot;
var
  LIBSCBSTot: TIBSCBSTot;
begin
  // Suprimir gIBSCBS não impede a geração do grupo de totais IBSCBSTot
  FWriter.GerargIBSCBS := False;
  PreencherIBSCBSValido(FIBSCBS, cst000, '000001');
  FNode := FWriter.Gerar_IBSCBS(FIBSCBS);
  LiberarNode;

  LIBSCBSTot := TIBSCBSTot.Create;
  try
    FNode := FWriter.Gerar_IBSCBSTot(LIBSCBSTot);
    CheckTrue(Assigned(FNode), 'IBSCBSTot deveria ser gerado');
    CheckEquals('IBSCBSTot', FNode.Name);
  finally
    LIBSCBSTot.Free;
  end;
end;

procedure TDFeRTCXmlWriterGerargIBSCBSTest.GerargIBSCBS_AlteradoEntreChamadas_RespeitaValorAtual;
begin
  FWriter.GerargIBSCBS := True;
  FNode := FWriter.Gerar_gIBSCBS(FgIBSCBS);
  CheckTrue(Assigned(FNode), '1a chamada (True)');
  LiberarNode;

  FWriter.GerargIBSCBS := False;
  FNode := FWriter.Gerar_gIBSCBS(FgIBSCBS);
  CheckFalse(Assigned(FNode), '2a chamada (False)');

  FWriter.GerargIBSCBS := True;
  FNode := FWriter.Gerar_gIBSCBS(FgIBSCBS);
  CheckTrue(Assigned(FNode), '3a chamada (True)');
end;

initialization
  _RegisterTest('ACBrDFe.RTC.XmlWriter', TDFeRTCXmlWriterGerargIBSCBSTest);
  _RegisterTest('ACBrDFe.RTC.XmlWriter', TDFeRTCXmlWriterFlagsSNTest);
  _RegisterTest('ACBrDFe.RTC.XmlWriter', TDFeRTCXmlWriterGerar_gIBSSN_gCBSSNTest);
  _RegisterTest('ACBrDFe.RTC.XmlWriter', TDFeRTCXmlWriterGerar_gTribSNTest);
  _RegisterTest('ACBrDFe.RTC.XmlWriter', TDFeRTCXmlWriterGerar_gTribSNTotTest);
  _RegisterTest('ACBrDFe.RTC.XmlWriter', TDFeRTCXmlWriterGerar_IBSCBSFlagsSNTest);
  _RegisterTest('ACBrDFe.RTC.XmlWriter', TDFeRTCXmlWriterGerar_IBSCBSTotFlagsSNTest);

end.
