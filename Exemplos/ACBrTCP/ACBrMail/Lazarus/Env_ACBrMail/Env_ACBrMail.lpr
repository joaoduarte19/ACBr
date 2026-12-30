program Env_ACBrMail;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}{$IFDEF UseCThreads}
  cthreads,
  {$ENDIF}{$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, Unit1, uProvedores, uContasList, uContasCad, uContatosCad,
  uContatosList, uDados, sdflaz, uTestes, SysUtils;

{$R *.res}

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  Application.Title := 'Enviador de E-mails ACBrMail - v1.0';
  RequireDerivedFormResource := True;
  Application.Initialize;
  Application.CreateForm(Tdm, dm);
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.

