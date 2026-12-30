program ACBrNFSeXTestCases;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, ACBrNFSeXTests, ACBrTests.Util, GuiTestRunner,
  ACBrNFSeXProviderBaseTests,
  ACBrNFSeXProvedorABRASFv1Tests, ACBrNFSeXProvedorABRASFv2Tests,
  ACBrNFSeXProvedorAgiliTests,
  ACBrNFSeXProvedorAssessorPublicoTests,
  ACBrNFSeXProvedorBauhausTests,
  ACBrNFSeXProvedorEquiplanoTests,
  ACBrNFSeXProvedorIPMTests,
  ACBrNFSeXProvedorISSBarueriTests,
  ACBrNFSeXProvedorPadraoNacionalTests,
  ACBrNFSeXProvedorSigISSTests,
  ACBrNFSeXProvedorSigISSWebTests,
  ACBrNFSeXProvedorSoftPlanTests,
  ACBrNFSeXProvedorWebFiscoTests,
  ACBrNFSeXRetornoSoapTests, SysUtils;
  //ACBrNFSeXIniTests;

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

