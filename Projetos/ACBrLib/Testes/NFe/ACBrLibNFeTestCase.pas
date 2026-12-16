{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2020 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Rafael Teno Dias                                }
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

unit ACBrLibNFeTestCase;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testutils, testregistry;

const
  CLibNFeNome = 'ACBrLibNFE';

type

  { TTestACBrNFeLib }

  TTestACBrNFeLib = class(TTestCase)
  published
    procedure Test_NFE_Inicializar_Com_DiretorioInvalido;
    procedure Test_NFE_Inicializar;
    procedure Test_NFE_Inicializar_Ja_Inicializado;
    procedure Teste_NFE_Inicializar_Ini_Erro_Conversao_Enumerado;
    procedure Test_NFE_Finalizar;
    procedure Test_NFE_Finalizar_Ja_Finalizado;
    procedure Test_NFE_Nome_Obtendo_LenBuffer;
    procedure Test_NFE_Nome_Lendo_Buffer_Tamanho_Identico;
    procedure Test_NFE_Nome_Lendo_Buffer_Tamanho_Maior;
    procedure Test_NFE_Nome_Lendo_Buffer_Tamanho_Menor;
    procedure Test_NFE_Versao;
    procedure Test_NFE_ConfigLerValor;
    procedure Test_NFE_SetModeloDF_65_AtualizaConfigEComponente;
    procedure Test_NFE_SetModeloDF_55_VoltaParaNFe;
    procedure Test_NFE_SetModeloDF_Invalido_PreservaModelo;
    procedure Test_NFE_SetModeloDF_SemInicializar;
    procedure Test_NFE_SetModeloDF_MantidoAposConfigGravarValor;
    procedure Test_NFE_SetModeloDF_IniAlteradoEmDisco;

  end;

implementation

uses
  ACBrLibNFeStaticImportMT, ACBrLibNFeConsts, ACBrLibConsts, Dialogs;

procedure TTestACBrNFeLib.Test_NFE_Inicializar_Com_DiretorioInvalido;
var
  plibHandle: TLibHandle;
  pathACBrLib : Pansichar;
begin

  try
    //NFE_Finalizar(Handle);

    pathACBrLib :=
    {$IFDEF WIN32}
    'C:\NAOEXISTE\ACBrLib.ini';
    {$else}

    '/NAOEXISTE/ACBrLib.ini';
    {$endif}

    AssertEquals(ErrDiretorioNaoExiste, NFE_Inicializar(plibHandle,pathACBrLib,''));
  except
  on E: Exception do
     ShowMessage( 'Error: '+ E.ClassName + #13#10 + E.Message );
  end

end;

procedure TTestACBrNFeLib.Test_NFE_Inicializar;
var
  Handle: TLibHandle;
begin
  AssertEquals(ErrOk, NFE_Inicializar(Handle,'',''));
  AssertEquals(ErrOk, NFE_Finalizar(Handle));
end;

procedure TTestACBrNFeLib.Test_NFE_Inicializar_Ja_Inicializado;
var
  Handle: TLibHandle;
begin
  AssertEquals(ErrOk, NFE_Inicializar(Handle,'',''));
  AssertEquals(ErrOk, NFE_Inicializar(Handle,'',''));
  AssertEquals(ErrOk, NFE_Finalizar(Handle));
end;

procedure TTestACBrNFeLib.Teste_NFE_Inicializar_Ini_Erro_Conversao_Enumerado;
var
  handle: TLibHandle;
  iniInvalido : Pansichar;
begin
  iniInvalido :='[Memory]' +
    sLineBreak+'[NFe]' +
    sLineBreak+ 'Ambiente=2'+
    sLineBreak;
  AssertEquals(ErrConfigLer, NFE_Inicializar(handle,iniInvalido, ''));

end;

procedure TTestACBrNFeLib.Test_NFE_Finalizar;
var
  Handle: TLibHandle;
begin
  AssertEquals(ErrOk, NFE_Inicializar(Handle,'',''));
  AssertEquals(ErrOk, NFE_Finalizar(Handle));
end;

procedure TTestACBrNFeLib.Test_NFE_Finalizar_Ja_Finalizado;
var
  Handle: TLibHandle;
begin

  try
    AssertEquals(ErrOk, NFE_Inicializar(Handle,'',''));
    AssertEquals(ErrOk, NFE_Finalizar(Handle));
    //AssertEquals(ErrOk, NFE_Finalizar(Handle));
  except
  on E: Exception do
    ShowMessage( 'Error: '+ E.ClassName + #13#10 + E.Message );
  end;

end;

procedure TTestACBrNFeLib.Test_NFE_Nome_Obtendo_LenBuffer;
var
  Handle: TLibHandle;
  Bufflen: Integer;
begin
  // Obtendo o Tamanho //
  AssertEquals(ErrOk, NFE_Inicializar(Handle,'',''));
  Bufflen := 0;
  AssertEquals(ErrOk, NFE_Nome(Handle,Nil, Bufflen));
  AssertEquals(Length(CLibNFeNome), Bufflen);
  AssertEquals(ErrOk, NFE_Finalizar(Handle));
end;

procedure TTestACBrNFeLib.Test_NFE_Nome_Lendo_Buffer_Tamanho_Identico;
var
  Handle: TLibHandle;
  AStr: String;
  Bufflen: Integer;
begin
  AssertEquals(ErrOk, NFE_Inicializar(Handle,'',''));
  Bufflen := Length(CLibNFeNome);
  AStr := Space(Bufflen);
  AssertEquals(ErrOk, NFE_Nome(Handle ,PChar(AStr), Bufflen));
  AssertEquals(Length(CLibNFeNome), Bufflen);
  AssertEquals(CLibNFeNome, AStr);
  AssertEquals(ErrOk, NFE_Finalizar(Handle));
end;

procedure TTestACBrNFeLib.Test_NFE_Nome_Lendo_Buffer_Tamanho_Maior;
var
  Handle: TLibHandle;
  AStr: String;
  Bufflen: Integer;
begin
  AssertEquals(ErrOk, NFE_Inicializar(Handle,'',''));
  Bufflen := Length(CLibNFeNome)*2;
  AStr := Space(Bufflen);
  AssertEquals(ErrOk, NFE_Nome(Handle,PChar(AStr), Bufflen));
  AStr := copy(AStr, 1, Bufflen);
  AssertEquals(Length(CLibNFeNome), Bufflen);
  AssertEquals(CLibNFeNome, AStr);
  AssertEquals(ErrOk, NFE_Finalizar(Handle));
end;

procedure TTestACBrNFeLib.Test_NFE_Nome_Lendo_Buffer_Tamanho_Menor;
var
  Handle: TLibHandle;
  AStr: String;
  Bufflen: Integer;
begin
  AssertEquals(ErrOk, NFE_Inicializar(Handle,'',''));
  Bufflen := 4;
  AStr := Space(Bufflen);
  AssertEquals(ErrOk, NFE_Nome(Handle,PChar(AStr), Bufflen));
  AssertEquals(Length(CLibNFeNome), Bufflen);
  AssertEquals(copy(CLibNFeNome,1,4), AStr);
  AssertEquals(ErrOk, NFE_Finalizar(Handle));
end;

procedure TTestACBrNFeLib.Test_NFE_Versao;
var
  Handle: TLibHandle;
  Bufflen: Integer;
  AStr: String;
begin
  // Obtendo o Tamanho //
  AssertEquals(ErrOk, NFE_Inicializar(Handle,'',''));
  Bufflen := 0;
  AssertEquals(ErrOk, NFE_Versao(Handle,Nil, Bufflen));
  Assert(Bufflen > 0);

  // Lendo a resposta //
  AStr := Space(Bufflen);
  AssertEquals(ErrOk, NFE_Versao(Handle,PChar(AStr), Bufflen));
  Assert(Bufflen > 0);
  Assert(AStr <> '');
  AssertEquals(ErrOk, NFE_Finalizar(Handle));
end;

procedure TTestACBrNFeLib.Test_NFE_ConfigLerValor;
var
  Handle: TLibHandle;
  Bufflen: Integer;
  AStr: String;
begin
  // Obtendo o Tamanho //
  AssertEquals(ErrOk, NFE_Inicializar(Handle,'',''));
  Bufflen := 255;
  AStr := Space(Bufflen);
  AssertEquals(ErrOk, NFE_ConfigLerValor(Handle,CSessaoVersao, CACBrLib, PChar(AStr), Bufflen));
  AStr := copy(AStr,1,Bufflen);
  AssertEquals(CACBrLibVersaoConfig, AStr);

  NFE_ConfigGravarValor(Handle,'DFe', 'DadosPFX', '');
  AssertEquals(ErrOk, NFE_Finalizar(Handle));
end;

function LerModeloDF(const AHandle: TLibHandle): String;
var
  Bufflen: Integer;
begin
  Bufflen := 255;
  Result := '';
  SetLength(Result, Bufflen);
  TAssert.AssertEquals(ErrOK, NFE_ConfigLerValor(AHandle, CSessaoNFe, CChaveModeloDF, PChar(Result), Bufflen));
  Result := Copy(Result, 1, Bufflen);
end;

// Com SepararPorModelo o final do path vem do modelo configurado no componente
function LerPastaModelo(const AHandle: TLibHandle): String;
var
  Bufflen: Integer;
begin
  Bufflen := 1024;
  Result := '';
  SetLength(Result, Bufflen);
  TAssert.AssertEquals(ErrOK, NFE_GetPath(AHandle, 0, PChar(Result), Bufflen));
  Result := ExtractFileName(ExcludeTrailingPathDelimiter(Copy(Result, 1, Bufflen)));
end;

function InicializarModeloDF(const ANomeIni: String): TLibHandle;
var
  Dir: String;
begin
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'ACBrLibNFeTest' + PathDelim;
  ForceDirectories(Dir);
  DeleteFile(Dir + ANomeIni);
  TAssert.AssertEquals(ErrOK, NFE_Inicializar(Result, PChar(Dir + ANomeIni), ''));
  TAssert.AssertEquals(ErrOK, NFE_ConfigGravarValor(Result, CSessaoNFe, 'PathSalvar', PChar(Dir)));
  TAssert.AssertEquals(ErrOK, NFE_ConfigGravarValor(Result, CSessaoNFe, 'PathNFe', PChar(Dir)));
  TAssert.AssertEquals(ErrOK, NFE_ConfigGravarValor(Result, CSessaoNFe, 'SepararPorModelo', '1'));
  TAssert.AssertEquals(ErrOK, NFE_ConfigGravar(Result, ''));
end;

procedure TTestACBrNFeLib.Test_NFE_SetModeloDF_65_AtualizaConfigEComponente;
var
  Handle: TLibHandle;
begin
  Handle := InicializarModeloDF('modelo65.ini');
  try
    AssertEquals('NFe', LerPastaModelo(Handle));
    AssertEquals(ErrOK, NFE_SetModeloDF(Handle, '65'));
    AssertEquals('1', LerModeloDF(Handle));
    AssertEquals('NFCe', LerPastaModelo(Handle));
  finally
    NFE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFeLib.Test_NFE_SetModeloDF_55_VoltaParaNFe;
var
  Handle: TLibHandle;
begin
  Handle := InicializarModeloDF('modelo55.ini');
  try
    AssertEquals(ErrOK, NFE_SetModeloDF(Handle, '65'));
    AssertEquals(ErrOK, NFE_SetModeloDF(Handle, '55'));
    AssertEquals('0', LerModeloDF(Handle));
    AssertEquals('NFe', LerPastaModelo(Handle));
  finally
    NFE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFeLib.Test_NFE_SetModeloDF_Invalido_PreservaModelo;
const
  CInvalidos: array[0..4] of String = ('', '0', '1', '57', 'abc');
var
  Handle: TLibHandle;
  I: Integer;
begin
  Handle := InicializarModeloDF('modeloinvalido.ini');
  try
    AssertEquals(ErrOK, NFE_SetModeloDF(Handle, '65'));
    for I := Low(CInvalidos) to High(CInvalidos) do
      AssertEquals('Modelo "' + CInvalidos[I] + '"', ErrExecutandoMetodo, NFE_SetModeloDF(Handle, PChar(CInvalidos[I])));
    AssertEquals('1', LerModeloDF(Handle));
    AssertEquals('NFCe', LerPastaModelo(Handle));
  finally
    NFE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFeLib.Test_NFE_SetModeloDF_SemInicializar;
var
  Handle: TLibHandle;
begin
  Handle := 0;
  AssertEquals(ErrLibNaoInicializada, NFE_SetModeloDF(Handle, '65'));
end;

procedure TTestACBrNFeLib.Test_NFE_SetModeloDF_MantidoAposConfigGravarValor;
var
  Handle: TLibHandle;
begin
  Handle := InicializarModeloDF('modelomantido.ini');
  try
    AssertEquals(ErrOK, NFE_SetModeloDF(Handle, '65'));
    AssertEquals(ErrOK, NFE_ConfigGravarValor(Handle, CSessaoPrincipal, CChaveLogNivel, '0'));
    AssertEquals('1', LerModeloDF(Handle));
    AssertEquals('NFCe', LerPastaModelo(Handle));
  finally
    NFE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFeLib.Test_NFE_SetModeloDF_IniAlteradoEmDisco;
var
  Handle: TLibHandle;
  ArqIni: String;
begin
  Handle := InicializarModeloDF('modelodisco.ini');
  try
    ArqIni := IncludeTrailingPathDelimiter(GetTempDir) + 'ACBrLibNFeTest' + PathDelim + 'modelodisco.ini';
    // Simula a gravação do INI por outro processo
    FileSetDate(ArqIni, DateTimeToFileDate(Now + EncodeTime(0, 1, 0, 0)));
    AssertEquals(ErrOK, NFE_SetModeloDF(Handle, '65'));
    AssertEquals('1', LerModeloDF(Handle));
    AssertEquals('NFCe', LerPastaModelo(Handle));
  finally
    NFE_Finalizar(Handle);
  end;
end;

initialization
  RegisterTest(TTestACBrNFeLib);

end.

