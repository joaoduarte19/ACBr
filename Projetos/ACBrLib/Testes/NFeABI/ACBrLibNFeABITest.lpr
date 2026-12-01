program ACBrLibNFeABITest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, ACBrLibNFeABIStaticImportMT, GuiTestRunner,
  ACBrLibConsts, ACBrLibNFeABITestCase;

{$R *.res}

begin
  Application.Scaled:=True;
  Application.Initialize;
  Application.CreateForm(TGuiTestRunner, TestRunner);
  Application.Run;
end.

