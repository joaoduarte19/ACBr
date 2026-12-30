program ACBrCTeTestCases;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, GuiTestRunner, fpcunittestrunner, ACBrTests.Util,
  ACBrCTeTestConsts, ACBrCTeXmlReaderOtherTests,
  ACBrCTeXmlReaderReadingTests_CTe_Ver400,
  ACBrCTeXmlReaderReadingTests_GTVe_Ver400,
  ACBrCTeXmlReaderReadingTests_CTeOS_Ver400,
  ACBrCTeXmlReaderReadingTests_CTe_Ver300,
  ACBrCTeIniReaderAmbienteTests, SysUtils;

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

