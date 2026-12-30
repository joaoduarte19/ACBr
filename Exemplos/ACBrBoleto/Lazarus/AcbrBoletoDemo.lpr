program AcbrBoletoDemo;

{$MODE Delphi}

uses
  Forms, Interfaces,
  uDemoBoleto in 'uDemoBoleto.pas' {frmDemoBoleto}, SysUtils;

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  Application.Initialize;
  Application.CreateForm(TfrmDemoBoleto, frmDemoBoleto);
  Application.Run;
end.
