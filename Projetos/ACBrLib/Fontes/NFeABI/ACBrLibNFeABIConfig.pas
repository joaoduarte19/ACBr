{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Renato Rubinho                                  }
{                                                                              }
{  Você pode obter a última versão desse arquivo na pagina do  Projeto ACBr    }
{ Componentes localizado em      http://www.sourceforge.net/projects/acbr      }
{                                                                              }
{  Esta biblioteca é software livre; você pode redistribuí-la e/ou modificá-la }
{ sob os termos da Licença Pública Geral Menor do GNU conforme publicada pela  }
{ Free Software Foundation; tanto a versão 2.1 da Licença, ou (a seu critério) }
{ qualquer versão posterior.                                                   }
{                                                                              }
{  Esta biblioteca é distribuída na expectativa de que seja útil, porém, SEM   }
{ NENHUMA GARANTIA; nem mesmo a garantia implícita de COMERCIABILIDADE OU      }
{ ADEQUAÇÃO A UMA FINALIDADE ESPECÍFICA. Consulte a Licença Pública Geral Menor}
{ do GNU para mais detalhes. (Arquivo LICENÇA.TXT ou LICENSE.TXT)              }
{                                                                              }
{  Você deve ter recebido uma cópia da Licença Pública Geral Menor do GNU junto}
{ com esta biblioteca; se não, escreva para a Free Software Foundation, Inc.,  }
{ no endereço 59 Temple Street, Suite 330, Boston, MA 02111-1307 USA.          }
{ Você também pode obter uma copia da licença em:                              }
{ http://www.opensource.org/licenses/lgpl-license.php                          }
{                                                                              }
{ Daniel Simões de Almeida - daniel@projetoacbr.com.br - www.projetoacbr.com.br}
{       Rua Coronel Aureliano de Camargo, 963 - Tatuí - SP - 18270-170         }
{******************************************************************************}

{$I ACBr.inc}

unit ACBrLibNFeABIConfig;

interface

uses
  Classes, SysUtils, IniFiles, synachar,
  ACBrLibComum, ACBrLibConfig, ACBrNFeABI,
  ACBrNFeABI.DANFEABIFPDF,
  ACBrNFeABI.Conversao, ACBrNFeABIConfiguracoes, ACBrXmlBase, DFeReportConfig, ACBrDFeReport;

type

  { TDANFEABIReportConfig }
  TDANFEABIReportConfig = class(TDFeReportConfig<TACBrDFeReport>)
  private
    FMostraPreview: Boolean;
    FMargemInferior: Double;
    FMargemSuperior: Double;
    FMargemEsquerda: Double;
    FMargemDireita: Double;
  protected
    procedure LerIniChild(const AIni: TCustomIniFile); override;
    procedure GravarIniChild(const AIni: TCustomIniFile); override;
    procedure ApplyChild(const DFeReport: TACBrDFeReport; const Lib: TACBrLib); override;
    procedure DefinirValoresPadroesChild; override;
  public
    constructor Create;
    destructor Destroy; override;

    property MostraPreview: Boolean read FMostraPreview write FMostraPreview;
    property MargemInferior: Double read FMargemInferior write FMargemInferior;
    property MargemSuperior: Double read FMargemSuperior write FMargemSuperior;
    property MargemEsquerda: Double read FMargemEsquerda write FMargemEsquerda;
    property MargemDireita: Double read FMargemDireita write FMargemDireita;
  end;

  { TLibNFeABIConfig }
  TLibNFeABIConfig = class(TLibConfig)
  private
    FNFeABIConfig: TConfiguracoesNFeABI;
    FDANFEABIConfig: TDANFEABIReportConfig;
  protected
    function AtualizarArquivoConfiguracao: Boolean; override;

    procedure INIParaClasse; override;
    procedure ClasseParaINI; override;
    procedure ClasseParaComponentes; override;

    procedure Travar; override;
    procedure Destravar; override;
  public
    constructor Create(AOwner: TObject; ANomeArquivo: String = ''; AChaveCrypt: AnsiString = ''); override;
    destructor Destroy; override;

    property NFeABIConfig: TConfiguracoesNFeABI read FNFeABIConfig;
    property DANFEABIConfig: TDANFEABIReportConfig read FDANFEABIConfig;
  end;

implementation

Uses
  ACBrLibNFeABIBase, ACBrLibNFeABIConsts, ACBrLibConsts, ACBrUtil.FilesIO;

{ TDANFEABIReportConfig }
procedure TDANFEABIReportConfig.LerIniChild(const AIni: TCustomIniFile);
begin
  FMostraPreview := AIni.ReadBool(CSessaoDANFEABI, CChaveMostraPreview, FMostraPreview);
  FMargemInferior := AIni.ReadFloat(CSessaoDANFEABI, CChaveMargemInferior, FMargemInferior);
  FMargemSuperior := AIni.ReadFloat(CSessaoDANFEABI, CChaveMargemSuperior, FMargemSuperior);
  FMargemEsquerda := AIni.ReadFloat(CSessaoDANFEABI, CChaveMargemEsquerda, FMargemEsquerda);
  FMargemDireita := AIni.ReadFloat(CSessaoDANFEABI, CChaveMargemDireita, FMargemDireita);
end;

procedure TDANFEABIReportConfig.GravarIniChild(const AIni: TCustomIniFile);
begin
  AIni.WriteBool(CSessaoDANFEABI, CChaveMostraPreview, FMostraPreview);
  AIni.WriteFloat(CSessaoDANFEABI, CChaveMargemInferior, FMargemInferior);
  AIni.WriteFloat(CSessaoDANFEABI, CChaveMargemSuperior, FMargemSuperior);
  AIni.WriteFloat(CSessaoDANFEABI, CChaveMargemEsquerda, FMargemEsquerda);
  AIni.WriteFloat(CSessaoDANFEABI, CChaveMargemDireita, FMargemDireita);
end;

procedure TDANFEABIReportConfig.ApplyChild(const DFeReport: TACBrDFeReport;
  const Lib: TACBrLib);
var
  LDANFEABI: TACBrNFeABIDANFeABIFPDF;
begin
  LDANFEABI := TACBrNFeABIDANFeABIFPDF(DFeReport);
  with LDANFEABI do
  begin
    MostraPreview := FMostraPreview;
    MargemInferior := FMargemInferior;
    MargemSuperior := FMargemSuperior;
    MargemEsquerda := FMargemEsquerda;
    MargemDireita  := FMargemDireita;
  end;
end;

procedure TDANFEABIReportConfig.DefinirValoresPadroesChild;
begin
  FMostraPreview := False;
  FMargemInferior := 0;
  FMargemSuperior := 0;
  FMargemEsquerda := 0;
  FMargemDireita := 0;
end;

constructor TDANFEABIReportConfig.Create;
begin
  inherited Create(CSessaoDANFEABI)
end;

destructor TDANFEABIReportConfig.Destroy;
begin
  inherited Destroy;
end;

{ TLibNFeABIConfig }
function TLibNFeABIConfig.AtualizarArquivoConfiguracao: Boolean;
var
  Versao: String;
begin
  Versao := Ini.ReadString(CSessaoVersao, CLibNFeABINome, '0');
  Result := (CompareVersions(CLibNFeABIVersao, Versao) > 0) or
            (inherited AtualizarArquivoConfiguracao);
end;

procedure TLibNFeABIConfig.INIParaClasse;
begin
  inherited INIParaClasse;

  FNFeABIConfig.ChaveCryptINI := ChaveCrypt;
  FNFeABIConfig.LerIni(Ini);
  FDANFEABIConfig.LerIni(Ini);
end;

procedure TLibNFeABIConfig.ClasseParaINI;
begin
  inherited ClasseParaINI;

  FNFeABIConfig.ChaveCryptINI := ChaveCrypt;
  FNFeABIConfig.GravarIni(Ini);
  FDANFEABIConfig.GravarIni(Ini);
end;

procedure TLibNFeABIConfig.ClasseParaComponentes;
begin
  FNFeABIConfig.ChaveCryptINI := ChaveCrypt;

  if Assigned(Owner) then
    TACBrLibNFeABI(Owner).NFeABIDM.AplicarConfiguracoes;
end;

procedure TLibNFeABIConfig.Travar;
begin
  if Assigned(Owner) then
    TACBrLibNFeABI(Owner).NFeABIDM.Travar;
end;

procedure TLibNFeABIConfig.Destravar;
begin
  if Assigned(Owner) then
    TACBrLibNFeABI(Owner).NFeABIDM.Destravar;
end;

constructor TLibNFeABIConfig.Create(AOwner: TObject; ANomeArquivo: String;
  AChaveCrypt: AnsiString);
begin
  inherited Create(AOwner, ANomeArquivo, AChaveCrypt);
  FNFeABIConfig := TConfiguracoesNFeABI.Create(nil);
  FNFeABIConfig.ChaveCryptINI := AChaveCrypt;
  FDANFEABIConfig := TDANFEABIReportConfig.Create;
end;

destructor TLibNFeABIConfig.Destroy;
begin
  FNFeABIConfig.Free;
  FDANFEABIConfig.Free;
  inherited Destroy;
end;

end.

