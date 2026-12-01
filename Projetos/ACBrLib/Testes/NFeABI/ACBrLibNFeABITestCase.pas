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

unit ACBrLibNFeABITestCase;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testutils, testregistry;

type

  { TTestACBrNFeABILib }

  TTestACBrNFeABILib = class(TTestCase)
  private
    fCaminhoExec: string;
  public
    procedure SetUp; override;
  published
    procedure Test_NFeABI_Inicializar_Com_DiretorioInvalido;
    procedure Test_NFeABI_Inicializar;
    procedure Test_NFeABI_Inicializar_Ja_Inicializado;
    procedure Test_NFeABI_Finalizar;
    procedure Test_NFeABI_Finalizar_Ja_Finalizado;
    procedure Test_NFeABI_Nome_Obtendo_LenBuffer;
    procedure Test_NFeABI_Nome_Lendo_Buffer_Tamanho_Identico;
    procedure Test_NFeABI_Nome_Lendo_Buffer_Tamanho_Maior;
    procedure Test_NFeABI_Nome_Lendo_Buffer_Tamanho_Menor;
    procedure Test_NFeABI_Versao;
    procedure Test_NFeABI_ConfigLerValor;
    procedure Test_NFeABI_ConfigGravarValor;
  end;

implementation

uses
  ACBrLibNFeABIStaticImportMT, ACBrLibNFeABIConsts, ACBrLibConsts, Dialogs;

{ TTestACBrNFeABILib }

procedure TTestACBrNFeABILib.SetUp;
begin
  inherited SetUp;
end;

procedure TTestACBrNFeABILib.Test_NFeABI_Inicializar_Com_DiretorioInvalido;
var
  Handle: THandle;
begin
  try
    //NFeABI_Inicializar(Handle);
    AssertEquals(ErrDiretorioNaoExiste, NFeABI_Inicializar(Handle, 'C:\NAOEXISTE\ACBrLib.ini',''));
  except
    on E: Exception do
     ShowMessage( 'Error: '+ E.ClassName + #13#10 + E.Message );
  end;
end;

procedure TTestACBrNFeABILib.Test_NFeABI_Inicializar;
var
  Handle: THandle;
begin
  AssertEquals(ErrOK, NFeABI_Inicializar(Handle, '', ''));
  AssertEquals(ErrOK, NFeABI_Finalizar(Handle));
end;

procedure TTestACBrNFeABILib.Test_NFeABI_Inicializar_Ja_Inicializado;
var
  Handle: THandle;
  HandleOriginal: THandle;
begin
  AssertEquals(ErrOK, NFeABI_Inicializar(Handle, '', ''));
  // Armazenado HandleOriginal para finalizar e não ficar com a Lib presa
  HandleOriginal := Handle;
  AssertEquals(ErrOK, NFeABI_Inicializar(Handle, '',''));
  AssertEquals(ErrOK, NFeABI_Finalizar(Handle));
  AssertEquals(ErrOK, NFeABI_Finalizar(HandleOriginal));
end;

procedure TTestACBrNFeABILib.Test_NFeABI_Finalizar;
var
  Handle: THandle;
begin
  AssertEquals(ErrOk, NFeABI_Inicializar(Handle,'',''));
  AssertEquals(ErrOk, NFeABI_Finalizar(Handle));
end;

procedure TTestACBrNFeABILib.Test_NFeABI_Finalizar_Ja_Finalizado;
var
  Handle: THandle;
begin
  AssertEquals(ErrOk, NFeABI_Inicializar(Handle,'',''));
  AssertEquals(ErrOk, NFeABI_Finalizar(Handle));
end;

procedure TTestACBrNFeABILib.Test_NFeABI_Nome_Obtendo_LenBuffer;
var
  Handle: THandle;
  Bufflen: Integer;
  AStr: String;
begin
  // Obtendo o Tamanho //
  AssertEquals(ErrOk, NFeABI_Inicializar(Handle,'',''));

  try
    Bufflen := 0;
    AssertEquals(ErrOk, NFeABI_Nome(Handle,Nil, Bufflen));
    AssertEquals(Length(CLibNFeABINome), Bufflen);
  finally
    AssertEquals(ErrOK, NFeABI_Finalizar(Handle));
  end;
end;

procedure TTestACBrNFeABILib.Test_NFeABI_Nome_Lendo_Buffer_Tamanho_Identico;
var
  AStr: String;
  Bufflen: Integer;
  Handle: THandle;
begin
  AssertEquals(ErrOK, NFeABI_Inicializar(Handle, '',''));

  try
    Bufflen := Length(CLibNFeABINome);
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFeABI_Nome(Handle, PChar(AStr), Bufflen));
    AssertEquals(Length(CLibNFeABINome), Bufflen);
    AssertEquals(CLibNFeABINome, AStr);
  finally
    AssertEquals(ErrOK, NFeABI_Finalizar(Handle));
  end;
end;

procedure TTestACBrNFeABILib.Test_NFeABI_Nome_Lendo_Buffer_Tamanho_Maior;
var
  AStr: String;
  Bufflen: Integer;
  Handle: THandle;
begin
  AssertEquals(ErrOK, NFeABI_Inicializar(Handle, '', ''));

  try
    Bufflen := Length(CLibNFeABINome)*2;
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFeABI_Nome(Handle, PChar(AStr), Bufflen));
    AStr := copy(AStr, 1, Bufflen);
    AssertEquals(Length(CLibNFeABINome), Bufflen);
    AssertEquals(CLibNFeABINome, AStr);
  finally
    AssertEquals(ErrOK, NFeABI_Finalizar(Handle));
  end;
end;

procedure TTestACBrNFeABILib.Test_NFeABI_Nome_Lendo_Buffer_Tamanho_Menor;
var
  AStr: String;
  Bufflen: Integer;
  Handle: THandle;
begin
  AssertEquals(ErrOK, NFeABI_Inicializar(Handle,  '', ''));

  try
    Bufflen := 11;
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFeABI_Nome(Handle,  PChar(AStr), Bufflen));
    AssertEquals(11, Bufflen);
    AssertEquals(Copy(CLibNFeABINome,1,11), AStr);
  finally
    AssertEquals(ErrOK, NFeABI_Finalizar(Handle));
  end;
end;

procedure TTestACBrNFeABILib.Test_NFeABI_Versao;
var
  AStr: String;
  Bufflen: Integer;
  Handle: THandle;
begin
  // Obtendo o Tamanho //
  AssertEquals(ErrOK, NFeABI_Inicializar(Handle,  '', ''));

  try
    Bufflen := 0;
    AssertEquals(ErrOk, NFeABI_Versao(Handle, nil, Bufflen));
    AssertEquals(Length(CLibNFeABIVersao), Bufflen);

    // Lendo a resposta //
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFeABI_Versao(Handle, PChar(AStr), Bufflen));
    AssertEquals(Length(CLibNFeABIVersao), Bufflen);
    AssertEquals(CLibNFeABIVersao, AStr);
  finally
    AssertEquals(ErrOK, NFeABI_Finalizar(Handle));
  end;
end;

procedure TTestACBrNFeABILib.Test_NFeABI_ConfigLerValor;
var
  AStr: String;
  Bufflen: Integer;
  Handle: THandle;
begin
  // Obtendo o Tamanho //
  AssertEquals(ErrOK, NFeABI_Inicializar(Handle, '', ''));

  try
    Bufflen := 255;
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFeABI_ConfigLerValor(Handle, CSessaoVersao, CLibNFeABINome, PChar(AStr), Bufflen));
    AStr := copy(AStr,1,Bufflen);
    AssertEquals(CLibNFeABIVersao, AStr);
  finally
    AssertEquals(ErrOK, NFeABI_Finalizar(Handle));
  end;
end;

procedure TTestACBrNFeABILib.Test_NFeABI_ConfigGravarValor;
var
  AStr: String;
  Bufflen: Integer;
  Handle: THandle;
begin
  // Gravando o valor
  AssertEquals(ErrOK, NFeABI_Inicializar(Handle, '', ''));

  try
    AssertEquals('Erro ao Mudar configuração', ErrOk, NFeABI_ConfigGravarValor(Handle, CSessaoPrincipal, CChaveLogNivel, '4'));

    // Checando se o valor foi atualizado //
    Bufflen := 255;
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFeABI_ConfigLerValor(Handle, CSessaoPrincipal, CChaveLogNivel, PChar(AStr), Bufflen));
    AStr := copy(AStr,1,Bufflen);
    AssertEquals('Erro ao Mudar configuração', '4', AStr);
  finally
    AssertEquals(ErrOK, NFeABI_Finalizar(Handle));
  end;
end;


initialization

  RegisterTest(TTestACBrNFeABILib);
end.

