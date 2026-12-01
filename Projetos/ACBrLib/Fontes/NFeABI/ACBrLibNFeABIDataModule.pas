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

unit ACBrLibNFeABIDataModule;

{$IfDef FPC}
{$mode delphi}
{$EndIf}

interface

uses
  Classes, SysUtils, FileUtil, ACBrLibComum, ACBrLibDataModule,
  ACBrDFe.Conversao,
  ACBrNFeABI.DANFEABIFPDF,
  ACBrNFeABI,
  ACBrMail;

type
  { TLibNFeABIDM }

  TLibNFeABIDM = class(TLibDataModule)
    ACBrMail1: TACBrMail;
    ACBrNFeABI1: TACBrNFeABI;
    FDANFEABIFPDF: TACBrNFeABIDANFeABIFPDF;
  protected
    procedure FreeReports;
  public
    procedure AplicarConfiguracoes; override;
    procedure AplicarConfigMail;
    procedure ConfigurarImpressao(NomeImpressora: String = ''; GerarPDF: Boolean = False;
                                  MostrarPreview: String = ''; AACBrNFeABI: TACBrNFeABI = nil);
    procedure FinalizarImpressao;
  end;

var
  LibNFeABIDM: TLibNFeABIDM;

implementation

uses
  ACBrLibConfig, ACBrLibNFeABIConfig, ACBrUtil.Base, ACBrUtil.FilesIO;

{$R *.lfm}

{ TLibNFeABIDM }

procedure TLibNFeABIDM.FreeReports;
begin
  ACBrNFeABI1.DANFEABI := nil;
  if Assigned(FDANFEABIFPDF) then
    FreeAndNil(FDANFEABIFPDF);
end;

procedure TLibNFeABIDM.AplicarConfiguracoes;
var
  pLibNFeABIConfig: TLibNFeABIConfig;
begin
  ACBrNFeABI1.SSL.DescarregarCertificado;
  pLibNFeABIConfig := TLibNFeABIConfig(Lib.Config);
  ACBrNFeABI1.Configuracoes.Assign(pLibNFeABIConfig.NFeABIConfig);
  ACBrNFeABI1.DANFEABI := FDANFEABIFPDF;

  {$IFDEF Demo}
  GravarLog('Modo DEMO - Forçando ambiente para Homologação', logNormal);
  ACBrNFeABI1.Configuracoes.WebServices.Ambiente := taHomologacao;
  {$ENDIF}

  AplicarConfigMail;
end;

procedure TLibNFeABIDM.AplicarConfigMail;
begin
  with ACBrMail1 do
  begin
    Attempts             := Lib.Config.Email.Tentativas;
    SetTLS               := Lib.Config.Email.TLS;
    DefaultCharset       := Lib.Config.Email.Codificacao;
    From                 := Lib.Config.Email.Conta;
    FromName             := Lib.Config.Email.Nome;
    SetSSL               := Lib.Config.Email.SSL;
    Host                 := Lib.Config.Email.Servidor;
    IDECharset           := Lib.Config.Email.Codificacao;
    IsHTML               := Lib.Config.Email.IsHTML;
    Password             := Lib.Config.Email.Senha;
    Port                 := IntToStr(Lib.Config.Email.Porta);
    Priority             := Lib.Config.Email.Priority;
    ReadingConfirmation  := Lib.Config.Email.Confirmacao;
    DeliveryConfirmation := Lib.Config.Email.ConfirmacaoEntrega;
    TimeOut              := Lib.Config.Email.TimeOut;
    Username             := Lib.Config.Email.Usuario;
    UseThread            := Lib.Config.Email.SegundoPlano;
  end;
end;

procedure TLibNFeABIDM.ConfigurarImpressao(NomeImpressora: String;
  GerarPDF: Boolean; MostrarPreview: String; AACBrNFeABI: TACBrNFeABI);
var
  LibConfig: TLibNFeABIConfig;
begin
  if not Assigned(AACBrNFeABI) then
    AACBrNFeABI := ACBrNFeABI1;

  LibConfig := TLibNFeABIConfig(Lib.Config);

  GravarLog('ConfigurarImpressao - Iniciado', logNormal);

  FDANFEABIFPDF := TACBrNFeABIDANFeABIFPDF.Create(Nil);
  AACBrNFeABI.DANFEABI := FDANFEABIFPDF;

  if GerarPDF then
  begin
    if (LibConfig.DANFEABIConfig.PathPDF <> '') then
      if not DirectoryExists(PathWithDelim(LibConfig.DANFEABIConfig.PathPDF))then
        ForceDirectories(PathWithDelim(LibConfig.DANFEABIConfig.PathPDF));
  end;

  if LibConfig.DANFEABIConfig.MargemInferior = 0 then
    LibConfig.DANFEABIConfig.MargemInferior := 7;
  if LibConfig.DANFEABIConfig.MargemSuperior = 0 then
    LibConfig.DANFEABIConfig.MargemSuperior := 7;
  if LibConfig.DANFEABIConfig.MargemEsquerda = 0 then
    LibConfig.DANFEABIConfig.MargemEsquerda := 4;
  if LibConfig.DANFEABIConfig.MargemDireita = 0 then
    LibConfig.DANFEABIConfig.MargemDireita := 4;

  LibConfig.DANFEABIConfig.Apply(FDANFEABIFPDF, Lib);

  if NaoEstaVazio(NomeImpressora) then
    FDANFEABIFPDF.Impressora := NomeImpressora;

  if NaoEstaVazio(MostrarPreview) then
    FDANFEABIFPDF.MostraPreview := StrToBoolDef(MostrarPreview, False);

  GravarLog('ConfigurarImpressao - Feito', logNormal);
end;

procedure TLibNFeABIDM.FinalizarImpressao;
begin
  GravarLog('FinalizarImpressao - Iniciado', logNormal);
  FreeReports;
  GravarLog('FinalizarImpressao - Feito', logNormal);
end;

end.

