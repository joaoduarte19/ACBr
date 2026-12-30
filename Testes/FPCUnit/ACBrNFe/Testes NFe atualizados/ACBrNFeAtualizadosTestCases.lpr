program ACBrNFeAtualizadosTestCases;
{
  Testes do componente TACBrNFe (porte da suíte DUnitX "Testes Gerais NFe", removida na ACBR-10378)
  com a ajuda da ACBrTests.Runner.pas
  -------------------------
  Projeto Lazarus/FPCUnit. Por padrão usa a interface gráfica (GUI).
  O modo de compilação "ConsoleRelease" define NOGUI e CI (linha de comando / CI).

  O projeto Delphi equivalente está em:
    Testes\Dunit\ACBrNFe\Testes NFe atualizados\ACBrNFeAtualizadosTestCases.dpr

  Para mais informações veja o arquivo: ACBrTests.Runner.pas e LEIAME.md
}
//mantenha a verificação abaixo como primeira linha.
{$IFDEF NOGUI}
{$APPTYPE CONSOLE}
{$ENDIF}

{$I ACBr.inc}

uses
  ACBrTests.Util,
  ACBrTests.Runner,
  NFeXmlTesteHelpers,
  NFeSefazMock,
  NFeTesteBase,
  NFeCoberturaTypInfo,
  NFeCoberturaRTTI,
  NFeComponenteTests,
  NFeGeracaoXMLTests,
  NFeWebServicesTests,
  NFeImpressaoTests,
  NFeProtocoloMensagemTests,
  NFeFusoHorarioTests,
  NFeConversoesTests,
  NFeXmlDocumentTests,
  NFeManipulacaoXMLTests,
  NFeFluxoTests,
  NFeCoberturaPropriedadesTests, SysUtils;

{$R *.res}

begin
  {$if declared(UseHeapTrace)}
  GlobalSkipIfNoLeaks := True; // supported as of debugger version 3.2.0
  {$ifdef CI}
  SysUtils.DeleteFile(ParamStr(0) + '.heaptrc.log'); // se nao conseguir apagar, segue normalmente
  SetHeapTraceOutput(ParamStr(0) + '.heaptrc.log'); // supported as of debugger version 3.2.0
  {$endIf CI}
  {$endIf}

  ACBrRunTests();
end.
