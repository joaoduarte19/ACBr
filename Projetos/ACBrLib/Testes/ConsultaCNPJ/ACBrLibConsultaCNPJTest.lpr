program ACBrLibConsultaCNPJTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, ACBrLibConsultaCNPJStaticImportMT, ACBrLibConsultaCNPJStaticImportST,
  ACBrLibConsts, GuiTestRunner, fpcunittestrunner, ACBrLibConsultaCNPJTestCase, SysUtils;

{$R *.res}
begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  Application.Scaled:=True;
  Application.Initialize;
  Application.CreateForm(TGuiTestRunner, TestRunner);
  Application.Run;
end.

