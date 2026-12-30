program ACBrMonitor;

{$mode objfpc}{$H+}
//{$IMAGEBASE $400000}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  Interfaces, sysutils, IniFiles,// this includes the LCL widgetset
  {$IFDEF MSWINDOWS}
   Windows, Dialogs,
  {$ENDIF}
  Forms, printer4lazarus, lazcontrols, lhelpcontrolpkg, UtilUnit,
  ACBrMonitor1, CmdUnit, ConfiguraSerial, DoACBrUnit, DoBALUnit, DoCHQUnit,
  DoDISUnit, DoECFBemafi32, DoECFObserver, DoECFUnit, DoETQUnit, DoGAVUnit,
  DoLCBUnit, Sobre, DoBoletoUnit, DoCEPUnit, DoIBGEUnit, DoEmailUnit, DoNcmUnit,
  DoACBrNFeUnit, DoACBrCTeUnit, DoACBrMDFeUnit, DoSATUnit, DoACBrGNReUnit,
  ACBrBoletoRelatorioRetorno, DoPosPrinterUnit, SelecionarCertificado,
  DoACBrDFeUnit, ACBrMonitorConsts, ACBrMonitorConfig, DoACBrReinfUnit,
  DoACBreSocialUnit, ACBrLibeSocialConsts,
  ACBrLibeSocialRespostas, ACBrLibMDFeConsts, ACBrLibMDFeRespostas,
  ACBrLibReinfConsts, ACBrLibReinfRespostas, ACBrLibNFeRespostas, ACBrLibCIOTRespostas,
  ACBrLibNFeConsts, ACBrLibSATConsts, ACBrLibSATRespostas, ACBrLibCEPRespostas,
  ACBrLibCertUtils, ACBrLibDeviceUtils, ACBrLibConsultaCNPJConsts,
  ACBrLibConsultaCPFRespostas, DoCNPJUnit, DoCPFUnit, ACBrLibBoletoRespostas,
  DoACBrGTINUnit, DoACBrNFSeUnit, ACBrLibNCMsRespostas, ACBrLibNFSeRespostas,
  ACBrLibNFSeConsts, ACBrLibNFSeConfig, DoACBrExtratoAPIUnit;

{$R *.res}
var
  Ini : TIniFile;
  UmaInstancia : Boolean;
begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  Ini := TIniFile.Create(  ExtractFilePath(Application.ExeName)+ 'ACBrMonitor.ini' ) ;
  try
     UmaInstancia := Ini.ReadBool('ACBrMonitor','Uma_Instancia',false);
  finally
     Ini.Free;
  end;
  Application.Initialize;

  {$IFDEF MSWINDOWS}
   if UmaInstancia then
   begin
     CreateMutex(nil, True, 'ACBrMonitor');
     if GetLastError = ERROR_ALREADY_EXISTS then
     begin
        MessageDlg('ACBrMonitor','O programa ACBrMonitor já está em execução',
            mtError, [mbOK], 0);
        Application.Terminate;
        Exit ;
     end;
   end;
  {$ENDIF}

  Application.CreateForm(TFrmACBrMonitor, FrmACBrMonitor) ;
  Application.Run;
end.

