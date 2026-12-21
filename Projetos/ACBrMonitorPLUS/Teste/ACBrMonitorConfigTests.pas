unit ACBrMonitorConfigTests;

{$I ACBr.inc}

interface

uses
  Classes, SysUtils, ACBrTests.Util, ACBrMonitorConfig;

type

  { TACBrMonitorConfigTest }

  TACBrMonitorConfigTest = class(TTestCase)
  private
    FArquivo: String;
    FConfig: TMonitorConfig;
    procedure CarregarIni(const AWebService: array of String;
      const AGeral: array of String);
    procedure VerificarFormasEmissao(AEsperado: Integer);
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure FormaEmissao_MenosUm_UsaNormal;
    procedure FormaEmissao_ForaDaFaixa_UsaNormal;
    procedure FormaEmissao_ValoresValidos_SaoMantidos;
    procedure FormaEmissao_SemChave_UsaFormaEmissaoGeral;
    procedure FormaEmissao_SemChaveComGeralInvalido_UsaNormal;
    procedure Ambiente_MenosUm_UsaHomologacao;
    procedure Ambiente_Dois_UsaHomologacao;
    procedure Ambiente_Producao_EhMantido;
    procedure Ambiente_Homologacao_EhMantido;
    procedure Ambiente_SemChave_UsaHomologacao;
    procedure IniDaTK10502_CarregaValoresValidos;
  end;

implementation

const
  CTeNormal = 0;
  CProducao = 0;
  CHomologacao = 1;

{ TACBrMonitorConfigTest }

procedure TACBrMonitorConfigTest.SetUp;
begin
  inherited SetUp;
  FArquivo := IncludeTrailingPathDelimiter(GetTempDir) + 'ACBrMonitorConfigTests.ini';
  if FileExists(FArquivo) then
    DeleteFile(FArquivo);
  FConfig := TMonitorConfig.Create(FArquivo);
end;

procedure TACBrMonitorConfigTest.TearDown;
begin
  FConfig.Free;
  if FileExists(FArquivo) then
    DeleteFile(FArquivo);
  inherited TearDown;
end;

procedure TACBrMonitorConfigTest.CarregarIni(const AWebService: array of String;
  const AGeral: array of String);
var
  SL: TStringList;
  I: Integer;
begin
  SL := TStringList.Create;
  try
    SL.Add('[Geral]');
    for I := Low(AGeral) to High(AGeral) do
      SL.Add(AGeral[I]);
    SL.Add('[WebService]');
    for I := Low(AWebService) to High(AWebService) do
      SL.Add(AWebService[I]);
    SL.SaveToFile(FArquivo);
  finally
    SL.Free;
  end;

  FConfig.CarregarArquivo;
end;

procedure TACBrMonitorConfigTest.VerificarFormasEmissao(AEsperado: Integer);
begin
  with FConfig.DFE.WebService do
  begin
    CheckEquals(AEsperado, FormaEmissaoNFe, 'FormaEmissaoNFe');
    CheckEquals(AEsperado, FormaEmissaoCTe, 'FormaEmissaoCTe');
    CheckEquals(AEsperado, FormaEmissaoMDFe, 'FormaEmissaoMDFe');
    CheckEquals(AEsperado, FormaEmissaoGNRe, 'FormaEmissaoGNRe');
    CheckEquals(AEsperado, FormaEmissaoBPe, 'FormaEmissaoBPe');
  end;
end;

procedure TACBrMonitorConfigTest.FormaEmissao_MenosUm_UsaNormal;
begin
  CarregarIni(['FormaEmissaoNFe=-1', 'FormaEmissaoCTe=-1', 'FormaEmissaoMDFe=-1',
    'FormaEmissaoGNRe=-1', 'FormaEmissaoBPe=-1'], []);

  VerificarFormasEmissao(CTeNormal);
end;

procedure TACBrMonitorConfigTest.FormaEmissao_ForaDaFaixa_UsaNormal;
begin
  CarregarIni(['FormaEmissaoNFe=-2', 'FormaEmissaoCTe=9', 'FormaEmissaoMDFe=20',
    'FormaEmissaoGNRe=-100', 'FormaEmissaoBPe=99'], []);

  VerificarFormasEmissao(CTeNormal);
end;

procedure TACBrMonitorConfigTest.FormaEmissao_ValoresValidos_SaoMantidos;
begin
  CarregarIni(['FormaEmissaoNFe=0', 'FormaEmissaoCTe=8', 'FormaEmissaoMDFe=4',
    'FormaEmissaoGNRe=5', 'FormaEmissaoBPe=1'], []);

  with FConfig.DFE.WebService do
  begin
    CheckEquals(0, FormaEmissaoNFe, 'FormaEmissaoNFe');
    CheckEquals(8, FormaEmissaoCTe, 'FormaEmissaoCTe');
    CheckEquals(4, FormaEmissaoMDFe, 'FormaEmissaoMDFe');
    CheckEquals(5, FormaEmissaoGNRe, 'FormaEmissaoGNRe');
    CheckEquals(1, FormaEmissaoBPe, 'FormaEmissaoBPe');
  end;
end;

procedure TACBrMonitorConfigTest.FormaEmissao_SemChave_UsaFormaEmissaoGeral;
begin
  CarregarIni([], ['FormaEmissao=3']);

  VerificarFormasEmissao(3);
end;

procedure TACBrMonitorConfigTest.FormaEmissao_SemChaveComGeralInvalido_UsaNormal;
begin
  CarregarIni([], ['FormaEmissao=-1']);

  VerificarFormasEmissao(CTeNormal);
end;

procedure TACBrMonitorConfigTest.Ambiente_MenosUm_UsaHomologacao;
begin
  CarregarIni(['Ambiente=-1'], []);

  CheckEquals(CHomologacao, FConfig.DFE.WebService.Ambiente);
end;

procedure TACBrMonitorConfigTest.Ambiente_Dois_UsaHomologacao;
begin
  CarregarIni(['Ambiente=2'], []);

  CheckEquals(CHomologacao, FConfig.DFE.WebService.Ambiente);
end;

procedure TACBrMonitorConfigTest.Ambiente_Producao_EhMantido;
begin
  CarregarIni(['Ambiente=0'], []);

  CheckEquals(CProducao, FConfig.DFE.WebService.Ambiente);
end;

procedure TACBrMonitorConfigTest.Ambiente_Homologacao_EhMantido;
begin
  CarregarIni(['Ambiente=1'], []);

  CheckEquals(CHomologacao, FConfig.DFE.WebService.Ambiente);
end;

procedure TACBrMonitorConfigTest.Ambiente_SemChave_UsaHomologacao;
begin
  CarregarIni([], []);

  CheckEquals(CHomologacao, FConfig.DFE.WebService.Ambiente);
end;

procedure TACBrMonitorConfigTest.IniDaTK10502_CarregaValoresValidos;
begin
  // Valores do INI anexado na ACBR-10502
  CarregarIni(['FormaEmissaoNFe=-1', 'FormaEmissaoCTe=-1', 'FormaEmissaoMDFe=-1',
    'FormaEmissaoGNRe=-1', 'FormaEmissaoBPe=0', 'Ambiente=0'], []);

  VerificarFormasEmissao(CTeNormal);
  CheckEquals(CProducao, FConfig.DFE.WebService.Ambiente, 'Ambiente');
end;

initialization
  _RegisterTest('ACBrMonitor.ACBrMonitorConfig', TACBrMonitorConfigTest);

end.
