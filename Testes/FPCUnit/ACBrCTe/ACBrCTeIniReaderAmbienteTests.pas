unit ACBrCTeIniReaderAmbienteTests;

{$I ACBr.inc}

interface

uses
  Classes, SysUtils, ACBrTests.Util,
  ACBrCTe;

type

  { TACBrCTeIniReaderAmbienteTests }

  TACBrCTeIniReaderAmbienteTests = class(TTestCase)
  private
    FACBrCTe1: TACBrCTe;
    function CarregarIniETpAmbLido(const AIni: String): String;
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure LerIni_SemTpAmbEmProducao_UsaProducaoDaConfiguracao;
    procedure LerIni_SemTpAmbEmHomologacao_UsaHomologacaoDaConfiguracao;
    procedure LerIni_ComTpAmbInformado_PrevaleceSobreConfiguracao;
  end;

implementation

uses
  ACBrDFe.Conversao;

const
  // INI minimo: a secao [ide] sem a chave tpAmb, para que o leitor use o
  // ambiente configurado em WebServices.Ambiente como valor padrao.
  CIniSemTpAmb =
    '[ide]' + sLineBreak +
    'cUF=35' + sLineBreak +
    'mod=57' + sLineBreak +
    'serie=1' + sLineBreak +
    'nCT=1' + sLineBreak;

  CIniComTpAmbHomologacao =
    CIniSemTpAmb +
    'tpAmb=2' + sLineBreak;

{ TACBrCTeIniReaderAmbienteTests }

procedure TACBrCTeIniReaderAmbienteTests.SetUp;
begin
  inherited SetUp;

  FACBrCTe1 := TACBrCTe.Create(nil);
end;

procedure TACBrCTeIniReaderAmbienteTests.TearDown;
begin
  FACBrCTe1.Free;

  inherited TearDown;
end;

function TACBrCTeIniReaderAmbienteTests.CarregarIniETpAmbLido(
  const AIni: String): String;
begin
  FACBrCTe1.Conhecimentos.Clear;
  FACBrCTe1.Conhecimentos.LoadFromIni(AIni);
  CheckEquals(1, FACBrCTe1.Conhecimentos.Count, 'CTe nao foi carregado do INI');

  Result := TipoAmbienteToStr(FACBrCTe1.Conhecimentos.Items[0].CTe.Ide.tpAmb);
end;

procedure TACBrCTeIniReaderAmbienteTests.LerIni_SemTpAmbEmProducao_UsaProducaoDaConfiguracao;
begin
  FACBrCTe1.Configuracoes.WebServices.Ambiente := taProducao;

  CheckEquals(TipoAmbienteToStr(taProducao), CarregarIniETpAmbLido(CIniSemTpAmb),
    'tpAmb deveria seguir o ambiente de Producao da configuracao');
end;

procedure TACBrCTeIniReaderAmbienteTests.LerIni_SemTpAmbEmHomologacao_UsaHomologacaoDaConfiguracao;
begin
  FACBrCTe1.Configuracoes.WebServices.Ambiente := taHomologacao;

  CheckEquals(TipoAmbienteToStr(taHomologacao), CarregarIniETpAmbLido(CIniSemTpAmb),
    'tpAmb deveria seguir o ambiente de Homologacao da configuracao');
end;

procedure TACBrCTeIniReaderAmbienteTests.LerIni_ComTpAmbInformado_PrevaleceSobreConfiguracao;
begin
  FACBrCTe1.Configuracoes.WebServices.Ambiente := taProducao;

  CheckEquals(TipoAmbienteToStr(taHomologacao), CarregarIniETpAmbLido(CIniComTpAmbHomologacao),
    'tpAmb informado no INI deveria prevalecer sobre a configuracao');
end;

initialization

  _RegisterTest('ACBrCTeIniReaderAmbienteTests', TACBrCTeIniReaderAmbienteTests);

end.
