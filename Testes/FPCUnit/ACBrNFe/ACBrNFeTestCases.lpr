program ACBrNFeTestCases;

{$mode objfpc}{$H+}

uses
  Interfaces,
  Forms,
  ACBrNFeTests,
  ACBrTests.Util,
  GuiTestRunner,
  ACBrNFeAdmCSCTests,
  ACBrNFeConsCadTests,
  ACBrNFeConsSitTests,
  ACBrNFeConstantesTests,
  ACBrNFeEnvEventoTests,
  ACBrNFeInutTests,
  ACBrNFeRetAdmCSCTests,
  ACBrNFeRetConsSitTests,
  ACBrNFeRetEnvEventoTests,
  ACBrNFeRetInutTests,
  ACBrNFeJSONTests,
  ACBrNFeINITests,
  ACBrNFeXmlWriterTests, SysUtils;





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
  Application.CreateForm(TGuiTestRunner, TestRunner);
  Application.Run;
end.

