program SinaleiraDemo;

{$MODE Delphi}

uses
  Forms, Interfaces,
  FSinaleiraDemo in 'FSinaleiraDemo.pas' {FormSinaleiraDemo}, SysUtils;

{$R *.res}

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormSinaleiraDemo, FormSinaleiraDemo);
  Application.Run;
end.
