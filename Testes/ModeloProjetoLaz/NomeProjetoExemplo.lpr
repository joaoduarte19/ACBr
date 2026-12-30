program NomeProjetoExemplo;
{
  Esse é um projeto de testes com a ajuda da ACBrTests.Runner.pas
  -------------------------
  Este projeto deve funcionar tanto em DUnit/DUnitX/TestInsight
  Por padrão ele irá utilizar DUnit e Interface (GUI)

  Para mudar o comportamento, adicione os seguintes "conditional defines" nas
	opções do projeto (project->options):
	* "NOGUI"       - Transforma os testes em uma aplicação CONSOLE
	* "DUNITX"      - Passa a usar a DUnitX ao invés da Dunit
	* "TESTINSIGHT" - Passa a usar o TestInsight
	* "CI"          - Caso use integração continua (por exemplo com o Continua CI ou Jenkins)
				--/ Geralmente usado em conjunto com NOGUI
	* "FMX"         - Para usar Firemonkey (FMX) ao invés de VCL. (Testado apenas com DUnitX)

  ATENÇÃO: 1) OS defines PRECISAM estar nas opções do projeto. Não basta definir no arquivo de projeto.
		   2) Faça um Build sempre que fizer alterações de Defines.
Para mais informações veja o arquivo: ACBrTests.Runner.pas
}
//mantenha a verificação abaixo como primeira linha.
{$IFDEF NOGUI}
{$APPTYPE CONSOLE}
{$ENDIF}

{$I ACBr.inc}

uses
  ACBrTests.Util,
  ACBrTests.Runner,
  NomeUnitComTestes, SysUtils;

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

