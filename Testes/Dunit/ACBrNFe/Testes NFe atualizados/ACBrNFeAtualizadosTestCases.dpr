program ACBrNFeAtualizadosTestCases;

{
  Testes do componente TACBrNFe (porte da suite DUnitX "Testes Gerais NFe", removida na ACBR-10378)
  com a ajuda da ACBrTests.Runner.pas
  -------------------------
  Este projeto deve funcionar tanto em DUnit/DUnitX/TestInsight, do Delphi 7
  ao Delphi mais recente. Por padrao ele ira utilizar DUnit e Interface (GUI).
  As units de teste ficam em:
    Testes\FPCUnit\ACBrNFe\Testes NFe atualizados\
  (o mesmo codigo e usado pelo projeto Lazarus ACBrNFeAtualizadosTestCases.lpi)

  Para mudar o comportamento, adicione os seguintes "conditional defines" nas
  opcoes do projeto (project->options):
  * "NOGUI"             - Transforma os testes em uma aplicacao CONSOLE
  * "DUNITX"            - Passa a usar a DUnitX ao inves da Dunit
  * "TESTINSIGHT"       - Passa a usar o TestInsight
  * "CI"                - Caso use integracao continua (por exemplo com o Continua CI ou Jenkins)
                          --/ Geralmente usado em conjunto com NOGUI
  * "FMX"               - Para usar Firemonkey (FMX) ao inves de VCL. (Testado apenas com DUnitX)
  * "TESTE_IMPRESSORA"  - Inclui o teste que imprime na impressora padrao do Windows

  ATENCAO: 1) OS defines PRECISAM estar nas opcoes do projeto. Nao basta definir no arquivo de projeto.
           2) Faca um Build sempre que fizer alteracoes de Defines.
  Para mais informacoes veja o arquivo: ACBrTests.Runner.pas e o LEIAME.md
  da pasta das units de teste.
}

{$I ACBr.inc}

{$IFDEF NOGUI}
{$APPTYPE CONSOLE}
{$ENDIF}

{$IFDEF DUNITX}
  {$STRONGLINKTYPES ON}
{$ENDIF}

{$R *.RES}

uses
  ACBrTests.Util in '..\..\..\ACBrTests.Util.pas',
  ACBrTests.Runner in '..\..\..\ACBrTests.Runner.pas',
  NFeXmlTesteHelpers in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Base\NFeXmlTesteHelpers.pas',
  NFeSefazMock in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Base\NFeSefazMock.pas',
  NFeTesteBase in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Base\NFeTesteBase.pas',
  NFeCoberturaTypInfo in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Base\NFeCoberturaTypInfo.pas',
  NFeCoberturaRTTI in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Base\NFeCoberturaRTTI.pas',
  NFeComponenteTests in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Testes\NFeComponenteTests.pas',
  NFeGeracaoXMLTests in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Testes\NFeGeracaoXMLTests.pas',
  NFeManipulacaoXMLTests in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Testes\NFeManipulacaoXMLTests.pas',
  NFeWebServicesTests in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Testes\NFeWebServicesTests.pas',
  NFeImpressaoTests in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Testes\NFeImpressaoTests.pas',
  NFeProtocoloMensagemTests in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Testes\NFeProtocoloMensagemTests.pas',
  NFeCoberturaPropriedadesTests in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Testes\NFeCoberturaPropriedadesTests.pas',
  NFeFusoHorarioTests in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Testes\NFeFusoHorarioTests.pas',
  NFeConversoesTests in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Testes\NFeConversoesTests.pas',
  NFeXmlDocumentTests in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Testes\NFeXmlDocumentTests.pas',
  NFeFluxoTests in '..\..\..\FPCUnit\ACBrNFe\Testes NFe atualizados\Testes\NFeFluxoTests.pas';

begin
  ACBrRunTests;
end.
