program ACBrOpenDelivery_ConsoleSrv;

{$mode delphi} {$Hint+}

{$APPTYPE CONSOLE}

uses
  Horse,
  Horse.CORS,
  SysUtils,
  SrvOD.Controller.Merchant in 'SrvOD.Controller.Merchant.pas',
  SrvOD.Middlewares in 'Middlewares\SrvOD.Middlewares.pas',
  SrvOD.Controller in 'SrvOD.Controller.pas';


begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  {$IFDEF MSWINDOWS}
  IsConsole := False;
  {$ENDIF}

  CreateServer;
  StartServer;
end.
