program ACBrDebitoAutomatico_Exemplo;

{$MODE Delphi}

uses
  Forms,
  Interfaces,
  Frm_ACBrDebitoAutomatico_Exemplo in 'Frm_ACBrDebitoAutomatico_Exemplo.pas' {frmACBrDebitoAutomatico_Exemplo}, SysUtils;

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  Application.Initialize;
  Application.CreateForm(TfrmACBrDebitoAutomatico_Exemplo, frmACBrDebitoAutomatico_Exemplo);
  Application.Run;
end.
