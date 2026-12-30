program ACBrSMSDemo;

{$MODE Delphi}

uses
  Forms, Interfaces,
  uPrincipal in 'uPrincipal.pas' {frmPrincipal},
  uListaMensagem in 'uListaMensagem.pas' {frmListaMensagem},
  uTrocarBandeja in 'uTrocarBandeja.pas' {frmTrocarBandeja},
  uEnviarMensagem in 'uEnviarMensagem.pas' {frmEnviarMensagem},
  uEnvioLote in 'uEnvioLote.pas' {frmEnvioLote}, SysUtils;

{$R *.res}

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'Demo ACBrSMS';
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  Application.Run;
end.
