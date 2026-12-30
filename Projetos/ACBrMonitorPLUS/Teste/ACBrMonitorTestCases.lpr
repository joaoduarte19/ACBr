program ACBrMonitorTestCases;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, ACBrLibResposta, ACBrLibNFeRespostas, ACBrLibNFSeRespostas,
  ACBrLibCTeRespostas, ACBrLibBPeRespostas, ACBrLibBoletoRespostas,
  ACBrLibeSocialRespostas, ACBrLibGNReRespostas, ACBrLibMDFeRespostas,
  ACBrLibReinfConsts, ACBrLibCEPRespostas, ACBrLibIBGERespostas,
  ACBrLibGTINRespostas, ACBrLibNCMsRespostas, ACBrLibSedexRespostas,
  ACBrLibSATRespostas, ACBrLibConsultaCNPJRespostas,
  ACBrLibConsultaCPFRespostas, CmdUnit, ACBrMonitorConfig, DoACBrNFSeUnit,
  ACBrTests.Util, ACBrMonitorTests, GuiTestRunner, DoACBrNFSeTests, 
ACBrMonitorTestConsts, ACBrMonitorConfigTests, SysUtils;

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

