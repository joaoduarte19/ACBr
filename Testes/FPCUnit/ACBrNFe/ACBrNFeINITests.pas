unit ACBrNFeINITests;

{$mode ObjFPC}{$H+}

interface

uses
  Classes,
  SysUtils,
  IniFiles,
  ACBrTests.Util,
  ACBrUtil.FilesIO,
  ACBrUtil.Strings,
  ACBrDFe.Conversao,
  ACBrNFe,
  ACBrNFe.Conversao;

const
  CAMINHO_ARQ_INI = '..\..\..\..\Recursos\Arquivos-Comparacao\NFeNFCe\INI';

type

  { TNFeINISimetriaTest }

  TNFeINISimetriaTest = class(TTestCase)
  private
    FACBrNFe: TACBrNFe;
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure LeituraINIEmBrancoEhGeracaoNovoArquivo_DeveProduzirINIEquivalente;
    procedure LeituraINIPreenchidoEhGeracaoNovoArquivo_DeveProduzirINIEquivalente;
    procedure LeituraINIPreenchidoEhGeracaoNovoArquivo_ManteveNomesDeSecoesEspelhadas;
  end;

implementation

{ TNFeINISimetriaTest }

procedure TNFeINISimetriaTest.SetUp;
begin
  inherited SetUp;
  FACBrNFe := TACBrNFe.Create(nil);
  FACBrNFe.Configuracoes.WebServices.Ambiente := taHomologacao;
  FACBrNFe.Configuracoes.WebServices.UF := 'SP';
  FACBrNFe.Configuracoes.Geral.VersaoDF := ve400;
  FACBrNFe.Configuracoes.Geral.ModeloDF := moNFe;
end;

procedure TNFeINISimetriaTest.TearDown;
begin
  FACBrNFe.Free;
  inherited TearDown;
end;

procedure TNFeINISimetriaTest.LeituraINIEmBrancoEhGeracaoNovoArquivo_DeveProduzirINIEquivalente;
begin

end;

procedure TNFeINISimetriaTest.LeituraINIPreenchidoEhGeracaoNovoArquivo_DeveProduzirINIEquivalente;
begin

end;

procedure TNFeINISimetriaTest.LeituraINIPreenchidoEhGeracaoNovoArquivo_ManteveNomesDeSecoesEspelhadas;
var
  lStrINI: TStringList;
  lMemNovoINI: TMemIniFile;
  lSecao, lMsg: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromINI(CAMINHO_ARQ_INI + '\NFe_IBSCBS.ini');
  if FACBrNFe.NotasFiscais.Count > 0 then
  begin
    lStrINI := TStringList.Create;
    try
      lStrINI.Text := FACBrNFe.NotasFiscais.GerarIni;
      lMemNovoINI := TMemIniFile.Create('');
      try
        LerIniArquivoOuString(lStrINI.Text, lMemNovoINI);

        lMsg := ACBrStr('Seção ' + lSecao + ' do arquivo original "NFE_IBSCBS" não foi gerada no novo arquivo');

        lSecao := 'IS001';
        Check(lMemNovoINI.SectionExists(lSecao), lMsg);

        lSecao := 'IBSCBS001';
        Check(lMemNovoINI.SectionExists(lSecao), lMsg);

        lSecao := 'gIBSCBS001';
        Check(lMemNovoINI.SectionExists(lSecao), lMsg);

        lSecao := 'gIBSUF001';
        Check(lMemNovoINI.SectionExists(lSecao), lMsg);

        lSecao := 'gIBSMun001';
        Check(lMemNovoINI.SectionExists(lSecao), lMsg);

        lSecao := 'gCBS001';
        Check(lMemNovoINI.SectionExists(lSecao), lMsg);
      finally
        lMemNovoINI.Free;
      end;
    finally
      lStrINI.Free;
    end;
  end else
    Fail('Falha ao alimentar uma NF-e a partir do arquivo NFE_IBSCBS.ini');

  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromINI(CAMINHO_ARQ_INI + '\NFe_IBSCBS_TribMonofasica.ini');
  if FACBrNFe.NotasFiscais.Count > 0 then
  begin
    lStrINI := TStringList.Create;
    try
      lStrINI.Text := FACBrNFe.NotasFiscais.GerarIni;
      lMemNovoINI := TMemIniFile.Create('');
      try
        LerIniArquivoOuString(lStrINI.Text, lMemNovoINI);
        lStrINI.SaveToFile(ApplicationPath+'\TS.ini');

        lSecao := 'IBSCBS001';
        lMsg := ACBrStr('Seção ' + lSecao + ' do arquivo original "NFe_IBSCBS_TribMonofasica" não foi gerada no novo arquivo');
        Check(lMemNovoINI.SectionExists(lSecao), lMsg);

        lSecao := 'gIBSCBSMono001';
        lMsg := ACBrStr('Seção ' + lSecao + ' do arquivo original "NFe_IBSCBS_TribMonofasica" não foi gerada no novo arquivo');
        Check(lMemNovoINI.SectionExists(lSecao), lMsg);

        lSecao := 'gMonoPadraoIBSAliq001';
        lMsg := ACBrStr('Seção ' + lSecao + ' do arquivo original "NFe_IBSCBS_TribMonofasica" não foi gerada no novo arquivo');
        Check(lMemNovoINI.SectionExists(lSecao), lMsg);

        lSecao := 'gMonoPadraoCBSAliq001';
        lMsg := ACBrStr('Seção ' + lSecao + ' do arquivo original "NFe_IBSCBS_TribMonofasica" não foi gerada no novo arquivo');
        Check(lMemNovoINI.SectionExists(lSecao), lMsg);
      finally
        lMemNovoINI.Free;
      end;
    finally
      lStrINI.Free;
    end;
  end else
    Fail('Falha ao alimentar uma NF-e a partir do arquivo NFe_IBSCBS_TribMonofasica.ini');
end;

initialization
  _RegisterTest('ACBrNFeINI.SimetriaLeituraEscritaINI', TNFeINISimetriaTest);

end.

