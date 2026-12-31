{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2025 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Antonio Carlos Junior                           }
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

library ACBrLibIMendes;

uses
  {$IFDEF MT}
   {$if not declared(UseHeapTrace)}
    cmem, // the c memory manager is on some systems much faster for multi-threading
   {$ENDIF}
   {$IFDEF UNIX}
    cthreads,
   {$ENDIF}
  {$ENDIF}
  Interfaces, Forms, SysUtils, Classes,
  {$IFDEF MT} ACBrLibIMendesMT {$ELSE} ACBrLibIMendesST {$ENDIF},
  ACBrLibIMendesDataModule, ACBrLibIMendesConfig, ACBrLibIMendesBase,
  ACBrLibConfig, ACBrLibResposta, ACBrLibComum, ACBrLibConsts,
  ACBrLibDataModule, ACBrLibIMendesConsts, ACBrLibIMendesRespostas;

{$R *.res}

exports
  //Importadas ACBrLibComum
  IMendes_Inicializar,
  IMendes_Finalizar,
  IMendes_Nome,
  IMendes_Versao,
  IMendes_OpenSSLInfo,
  IMendes_UltimoRetorno,
  IMendes_ConfigImportar,
  IMendes_ConfigExportar,
  IMendes_ConfigLer,
  IMendes_ConfigGravar,
  IMendes_ConfigLerValor,
  IMendes_ConfigGravarValor,

  //IMendes
  IMendes_ConsultarDescricao,
  IMendes_ConsultarAlterados,
  IMendes_HistoricoAcesso,
  IMendes_ConsultarRegimesEspeciais,
  IMendes_SaneamentoGrades,
  IMendes_Inativar,
  IMendes_RemoveDevolvidos;

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  SysUtils.DeleteFile(ExtractFilePath(ParamStr(0)) + 'ACBrLibIMendes.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ExtractFilePath(ParamStr(0)) + 'ACBrLibIMendes.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf}

  MainThreadID := GetCurrentThreadId();
  Application.FindGlobalComponentEnabled := False;
  Application.Initialize;
end.

