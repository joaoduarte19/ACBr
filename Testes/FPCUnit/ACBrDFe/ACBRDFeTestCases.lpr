program ACBrDiversosTestCase;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, GuiTestRunner, fpcunittestrunner, ACBrDFeUtilTest,
  LibXml2TestCases, ACBrTests.Util, ACBrLibXml2TestClass,
  ACBrLibXml2TestAnsiConsts, ACBrLibXml2TestUTF8Consts,
  ACBrLibXml2UTF8TestClass, ACBrLibXml2ANSITestClass,
  ACBrDFe.RTC.XmlWriterTest, ACBrDFe.RTC.GerargIBSCBSEgTribSNTest, SysUtils;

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

