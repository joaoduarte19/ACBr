program ACBrANe_Exemplo;

{$MODE Delphi}

uses
  Forms,
  Interfaces,
  Frm_ACBrANe in 'Frm_ACBrANe.pas' {frmACBrANe},
  Frm_SelecionarCertificado in 'Frm_SelecionarCertificado.pas' {frmSelecionarCertificado},
  Frm_Status in 'Frm_Status.pas' {frmStatus}, SysUtils;

{.$R *.res}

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
  Application.CreateForm(TfrmACBrANe, frmACBrANe);
  Application.Run;
end.
