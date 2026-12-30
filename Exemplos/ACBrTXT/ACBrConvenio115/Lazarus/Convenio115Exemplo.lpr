program Convenio115Exemplo;

{$MODE Delphi}

uses
  Forms, Interfaces,
  uFrmMain in 'uFrmMain.pas' {Form3},
  uFrmACBrConvenio115_PRN in 'uFrmACBrConvenio115_PRN.pas' {FrmACBrConvenio115_PRN}, SysUtils;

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
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm3, Form3);
  Application.Run;
end.
