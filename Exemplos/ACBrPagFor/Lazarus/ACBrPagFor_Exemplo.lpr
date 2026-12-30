program ACBrPagFor_Exemplo;

{$MODE Delphi}

uses
  Forms, Interfaces,
  Frm_ACBrPagFor_Exemplo in 'Frm_ACBrPagFor_Exemplo.pas' {frmACBrPagFor_Exemplo}, SysUtils;

{.$R *.res}

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  Application.Initialize;
  Application.CreateForm(TfrmACBrPagFor_Exemplo, frmACBrPagFor_Exemplo);
  Application.Run;
end.
