program ACBrDiversosTestCase;

//mantenha a verificação abaixo como primeira linha.
{$IFDEF NOGUI}
{$APPTYPE CONSOLE}
{$ENDIF}

{$I ACBr.inc}

uses
  ACBrTests.Util,
  ACBrTests.Runner,
  ACBrValidadorTest, SysUtils;

{$R *.res}

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  ACBrRunTests();
end.

