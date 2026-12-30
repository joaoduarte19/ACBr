program ACBrDeRE_Exemplo;

{$MODE Delphi}

uses
  Forms, Interfaces,
  // Salve a pasta Comum do programa de exemplo no mesmo caminho das pastas Delphi e Lazarus
  // ..\Exemplos\ACBrDFe\ACBrDeRE\Comum
  ACBrDeRE.Exemplo.Comum in '..\Comum\ACBrDeRE.Exemplo.Comum.pas',
  Frm_ACBrDeRE in 'Frm_ACBrDeRE.pas' {frmACBrDeRE},
  Frm_SelecionarCertificado in 'Frm_SelecionarCertificado.pas' {frmSelecionarCertificado},
  Frm_Status in 'Frm_Status.pas' {frmStatus}, SysUtils;

{.$R *.res}

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  Application.Initialize;
  Application.CreateForm(TfrmACBrDeRE, frmACBrDeRE);
  Application.CreateForm(TfrmSelecionarCertificado, frmSelecionarCertificado);
  Application.CreateForm(TfrmStatus, frmStatus);
  Application.Run;
end.
