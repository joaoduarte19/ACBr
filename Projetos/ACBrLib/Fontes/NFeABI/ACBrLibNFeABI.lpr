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

library ACBrLibNFeABI;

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
  {$IFDEF MT} ACBrLibNFeABIMT {$ELSE} ACBrLibNFeABIST {$ENDIF},
  ACBrLibNFeABIDataModule, ACBrLibNFeABIConfig, ACBrLibNFeABIBase,
  ACBrLibConfig, ACBrLibResposta, ACBrLibComum, ACBrLibConsts,
  ACBrLibDataModule, ACBrLibNFeABIConsts, ACBrLibNFeABIRespostas;

{$R *.res}

exports
  //Importadas ACBrLibComum
  NFeABI_Inicializar,
  NFeABI_Finalizar,
  NFeABI_Nome,
  NFeABI_Versao,
  NFeABI_OpenSSLInfo,
  NFeABI_UltimoRetorno,
  NFeABI_ConfigImportar,
  NFeABI_ConfigExportar,
  NFeABI_ConfigLer,
  NFeABI_ConfigGravar,
  NFeABI_ConfigLerValor,
  NFeABI_ConfigGravarValor,
  NFeABI_ObterCertificados,

  //Arquivos
  NFeABI_CarregarXML,
  NFeABI_CarregarINI,
  NFeABI_ObterXml,
  NFeABI_GravarXml,
  NFeABI_ObterIni,
  NFeABI_GravarIni,
  NFeABI_CarregarEventoXML,
  NFeABI_CarregarEventoINI,
  NFeABI_LimparLista,
  NFeABI_LimparListaEventos,
  NFeABI_Assinar,
  NFeABI_Validar,
  NFeABI_ValidarRegrasdeNegocios,
  NFeABI_VerificarAssinatura,
  NFeABI_GetPath,
  NFeABI_GetPathEvento,

  //Serviços
  NFeABI_StatusServico,
  NFeABI_Enviar,
  NFeABI_Consultar,
  NFeABI_Cancelar,
  NFeABI_EnviarEvento,
  NFeABI_EnviarEmail,
  NFeABI_EnviarEmailEvento,
  NFeABI_Imprimir,
  NFeABI_ImprimirPDF,
  NFeABI_SalvarPDF,
  NFeABI_ImprimirEvento,
  NFeABI_ImprimirEventoPDF,
  NFeABI_SalvarEventoPDF;

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  SysUtils.DeleteFile(ExtractFilePath(ParamStr(0)) + 'ACBrLibNFeABI.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ExtractFilePath(ParamStr(0)) + 'ACBrLibNFeABI.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf}

  MainThreadID := GetCurrentThreadId();
  Application.FindGlobalComponentEnabled := False;
  Application.Initialize;
end.

