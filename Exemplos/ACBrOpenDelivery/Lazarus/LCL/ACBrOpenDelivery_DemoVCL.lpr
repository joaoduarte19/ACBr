program ACBrOpenDelivery_DemoVCL;

{$MODE Delphi}

uses
  Forms, Interfaces,
  UntMain in 'UntMain.pas' {FMain},
  UntDM in 'UntDM.pas' {DM: TDataModule}, SysUtils;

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
  Application.CreateForm(TDM, DM);
  Application.CreateForm(TFMain, FMain);
  Application.Run;
end.
