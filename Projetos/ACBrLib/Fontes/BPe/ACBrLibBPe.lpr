{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Rafael Teno Dias, Renato Rubinho                }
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

library ACBrLibBPe;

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
  {$IFDEF MT} ACBrLibBPeMT {$ELSE} ACBrLibBPeST {$ENDIF},
  ACBrLibBPeDataModule, ACBrLibBPeConfig, ACBrLibBPeBase,
  ACBrLibConfig, ACBrLibResposta, ACBrLibComum, ACBrLibConsts,
  ACBrLibDataModule, ACBrLibBPeConsts, ACBrLibBPeRespostas;

{$R *.res}

exports
  //Importadas ACBrLibComum
  BPe_Inicializar,
  BPe_Finalizar,
  BPe_Nome,
  BPe_Versao,
  BPe_OpenSSLInfo,
  BPe_UltimoRetorno,
  BPe_ConfigImportar,
  BPe_ConfigExportar,
  BPe_ConfigLer,
  BPe_ConfigGravar,
  BPe_ConfigLerValor,
  BPe_ConfigGravarValor,
  BPe_ObterCertificados,

  //Arquivos
  BPe_CarregarXML,
  BPe_CarregarINI,
  BPe_ObterXml,
  BPe_GravarXml,
  BPe_ObterIni,
  BPe_GravarIni,
  BPe_CarregarEventoXML,
  BPe_CarregarEventoINI,
  BPe_LimparLista,
  BPe_LimparListaEventos,
  BPe_Assinar,
  BPe_Validar,
  BPe_ValidarRegrasdeNegocios,
  BPe_VerificarAssinatura,
  BPe_GetPath,
  BPe_GetPathEvento,

  //Serviços
  BPe_StatusServico,
  BPe_Enviar,
  BPe_Consultar,
  BPe_Cancelar,
  BPe_EnviarEvento,
  BPe_EnviarEmail,
  BPe_EnviarEmailEvento,
  BPe_Imprimir,
  BPe_ImprimirPDF,
  BPe_SalvarPDF,
  BPe_ImprimirEvento,
  BPe_ImprimirEventoPDF,
  BPe_SalvarEventoPDF;

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  SysUtils.DeleteFile(ExtractFilePath(ParamStr(0)) + 'ACBrLibBPe.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ExtractFilePath(ParamStr(0)) + 'ACBrLibBPe.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf}

  MainThreadID := GetCurrentThreadId();
  Application.FindGlobalComponentEnabled := False;
  Application.Initialize;
end.

