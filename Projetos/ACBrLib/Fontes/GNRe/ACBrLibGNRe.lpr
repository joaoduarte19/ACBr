{$I ACBr.inc}

library ACBrLibGNRe;

uses
  {$IFDEF MT}
   {$if not declared(UseHeapTrace)}
    cmem, // the c memory manager is on some systems much faster for multi-threading
   {$ENDIF}
   {$IFDEF UNIX}
    cthreads,
   {$ENDIF}
  {$ENDIF}
  Interfaces, sysutils, Classes, Forms, ACBrLibConfig,
  {$IFDEF MT}ACBrLibGNReMT{$ELSE}ACBrLibGNReST{$ENDIF},
  ACBrLibComum, ACBrLibConsts, ACBrLibGNReConfig, ACBrLibResposta,
  ACBrLibGNReRespostas, ACBrLibGNReConsts;

{$R *.res}

exports
  // Importadas de ACBrLibComum
  GNRE_Inicializar,
  GNRE_Finalizar,
  GNRE_Nome,
  GNRE_Versao,
  GNRE_UltimoRetorno,
  GNRE_ConfigImportar,
  GNRE_ConfigExportar,
  GNRE_ConfigLer,
  GNRE_ConfigGravar,
  GNRE_ConfigLerValor,
  GNRE_ConfigGravarValor,

  // Servicos
  GNRE_Enviar,
  GNRE_Consultar,
  GNRE_EnviarEmail,
  GNRE_Imprimir,
  GNRE_ImprimirPDF,

  // Arquivos
  GNRE_LimparLista,
  GNRE_CarregarXML,
  GNRE_CarregarINI,
  GNRE_ObterXml,
  GNRE_GravarXml,
  GNRE_LimparListaGuiaRetorno,
  GNRE_CarregarGuiaRetorno,
  GNRE_Assinar,
  GNRE_Validar,
  GNRE_VerificarAssinatura,
  GNRE_ObterCertificados;

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  SysUtils.DeleteFile(ExtractFilePath(ParamStr(0)) + 'ACBrLibGNRe.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ExtractFilePath(ParamStr(0)) + 'ACBrLibGNRe.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf}

  MainThreadID := GetCurrentThreadId();
  Application.FindGlobalComponentEnabled := False;
  Application.Initialize;
end.


