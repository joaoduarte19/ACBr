program ConsultaCNPJ;

{$mode objfpc}{$H+}

uses
  Forms, Interfaces,
  U_Principal in 'U_Principal.pas' {F_Principal}, SysUtils;


begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  Application.Initialize;
  Application.CreateForm(TF_Principal, F_Principal);
  Application.Run;
end.
