unit ACBrNFeTests;

{$I ACBr.inc}

interface

uses
  Classes, SysUtils, ACBrTests.Util, synautil,
  ACBrNFe;

const
  XML_UTF8_SEMACENTOS = '..\..\..\..\Recursos\NFe\NFe-UTF8-SemAcento.xml';
  XML_UTF8_COMACENTOS = '..\..\..\..\Recursos\NFe\NFe-UTF8-ComAcento.xml';
  XML_UTF8BOM_SEMACENTOS = '..\..\..\..\Recursos\NFe\NFe-UTF8BOM-SemAcento.xml';
  XML_UTF8BOM_COMACENTOS = '..\..\..\..\Recursos\NFe\NFe-UTF8BOM-ComAcento.xml';
  XML_ANSI_SEMACENTOS = '..\..\..\..\Recursos\NFe\NFe-ANSI-SemAcento.xml';
  XML_ANSI_COMACENTOS = '..\..\..\..\Recursos\NFe\NFe-ANSI-ComAcento.xml';
  // Lotes de envio (enviNFe) de NFC-e com dados ficticios, assinados com
  // Recursos\NFe\TestesAtualizados\cert_teste.pfx. O namespace fica so no
  // elemento enviNFe, as tags <NFe> nao tem xmlns proprio.
  XML_LOTE_ENVINFE_1NFE = '..\..\..\..\Recursos\NFe\NFe-Lote-enviNFe-1NFe.xml';
  XML_LOTE_ENVINFE_3NFE = '..\..\..\..\Recursos\NFe\NFe-Lote-enviNFe-3NFe.xml';

type

  { ACBrNFeBaseTest }

  ACBrNFeBaseTest = class(TTestCase)
  private
    FACBrNFe1: TACBrNFe;
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AoCriarComponente_ContadorDeNotas_DeveSerZero;
  end;

  { TACBrNFeFromFileTest }

  { TACBrNFeLoadFromTest }

  TACBrNFeLoadFromTest = class(TTestCase)
  private
    FACBrNFe: TACBrNFe;
  public
    procedure Setup; override;
    procedure TearDown; override;
  published
    procedure LoadFromFile_UTF8_SemAcentos;
    procedure LoadFromFile_UTF8_ComAcentos;
    procedure LoadFromFile_UTF8BOM_SemAcentos;
    procedure LoadFromFile_UTF8BOM_ComAcentos;
    procedure LoadFromFile_ANSI_SemAcentos;
    procedure LoadFromFile_ANSI_ComAcentos;
    procedure LoadFromString_UTF8_SemAcentos;
    procedure LoadFromString_UTF8_ComAcentos;
    procedure LoadFromString_UTF8BOM_SemAcentos;
    procedure LoadFromString_UTF8BOM_ComAcentos;
    procedure LoadFromString_ANSI_SemAcentos;
    procedure LoadFromString_ANSI_ComAcentos;
    procedure LoadFromStream_UTF8_SemAcentos;
    procedure LoadFromStream_UTF8_ComAcentos;
    procedure LoadFromStream_UTF8BOM_SemAcentos;
    procedure LoadFromStream_UTF8BOM_ComAcentos;
    procedure LoadFromStream_ANSI_SemAcentos;
    procedure LoadFromStream_ANSI_ComAcentos;

  end;

  { TACBrNFeLoadFromLoteTest }

  // Leitura de XML de lote de envio (enviNFe) com uma ou mais NFe.
  // Ref.: ACBR-8556
  TACBrNFeLoadFromLoteTest = class(TTestCase)
  private
    FACBrNFe: TACBrNFe;
    function LerArquivoComoString(const AArquivo: String): String;
    procedure VerificarNota(AIndice, AnNF: Integer; const AChave, AxProd1,
      AxProd2: String);
    procedure VerificarLoteComUmaNota;
    procedure VerificarLoteComTresNotas;
  public
    procedure Setup; override;
    procedure TearDown; override;
  published
    procedure LoadFromFile_LoteComUmaNota_CarregaNotaComProdutos;
    procedure LoadFromString_LoteComUmaNota_CarregaNotaComProdutos;
    procedure LoadFromStream_LoteComUmaNota_CarregaNotaComProdutos;
    procedure LoadFromFile_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
    procedure LoadFromString_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
    procedure LoadFromStream_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
  end;

  


implementation

uses
  ACBrConsts, ACBrUtil.Strings;

{ ACBrNFeBaseTest }

procedure ACBrNFeBaseTest.SetUp;
begin
  inherited SetUp;

  FACBrNFe1 := TACBrNFe.Create(nil);
end;

procedure ACBrNFeBaseTest.TearDown;
begin
  FACBrNFe1.Free;

  inherited TearDown;
end;

procedure ACBrNFeBaseTest.AoCriarComponente_ContadorDeNotas_DeveSerZero;
begin
  CheckEquals(0, FACBrNFe1.NotasFiscais.Count, 'Contador de NFeS Não é zero');
end;

{ TACBrNFeLoadFromTest }

procedure TACBrNFeLoadFromTest.Setup;
begin
  inherited Setup;
  FACBrNFe := TACBrNFe.Create(nil);
end;

procedure TACBrNFeLoadFromTest.TearDown;
begin
  FACBrNFe.Free;
  inherited TearDown;
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_UTF8_SemAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_UTF8_SEMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_UTF8_ComAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_UTF8_COMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_UTF8BOM_SemAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_UTF8BOM_SEMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_UTF8BOM_ComAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_UTF8BOM_COMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_ANSI_SemAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_ANSI_SEMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromFile_ANSI_ComAcentos;
var
  lTestStr: String;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_ANSI_COMACENTOS);
  Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
  lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
  Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
end;

procedure TACBrNFeLoadFromTest.LoadFromString_UTF8_SemAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8_SEMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromString_UTF8_ComAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8_COMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromString_UTF8BOM_SemAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8BOM_SEMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromString_UTF8BOM_ComAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8_COMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromString_ANSI_SemAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_ANSI_SEMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromString_ANSI_ComAcentos;
var
  lTestStr, lTempStr: String;
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(XML_ANSI_COMACENTOS);
    lTempStream.Position := 0;
    lTempStr := ReadStrFromStream(lTempStream, lTempStream.Size);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromString(lTempStr);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_UTF8_SemAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8_SEMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_UTF8_ComAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8_COMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_UTF8BOM_SemAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8BOM_SEMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_UTF8BOM_ComAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_UTF8BOM_COMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_ANSI_SemAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_ANSI_SEMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromTest.LoadFromStream_ANSI_ComAcentos;
var
  lTestStr: String;
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_ANSI_COMACENTOS);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    Check(FACBrNFe.NotasFiscais.Count > 0, 'Falhou: NotasFiscais.Count deveria ser maior do que zero');
    lTestStr := 'RAZAO SOCIAL - ÁÀÃáàãÈÉéèÌÍíìÒÓóòÚÙÜúùüÇç';
    Check(FACBrNFe.NotasFiscais[0].NFe.Emit.xNome = lTestStr, Format('NFe.Emit.xNome divergente|Esperado:%s|Obtido:%s', [lTestStr, FACBrNFe.NotasFiscais[0].NFe.Emit.xNome]));
  finally
    lTempStream.Free;
  end;
end;

{ TACBrNFeLoadFromLoteTest }

procedure TACBrNFeLoadFromLoteTest.Setup;
begin
  inherited Setup;
  FACBrNFe := TACBrNFe.Create(nil);
end;

procedure TACBrNFeLoadFromLoteTest.TearDown;
begin
  FACBrNFe.Free;
  inherited TearDown;
end;

function TACBrNFeLoadFromLoteTest.LerArquivoComoString(const AArquivo: String): String;
var
  lTempStream: TMemoryStream;
begin
  lTempStream := TMemoryStream.Create;
  try
    lTempStream.LoadFromFile(AArquivo);
    lTempStream.Position := 0;
    Result := ReadStrFromStream(lTempStream, lTempStream.Size);
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromLoteTest.VerificarNota(AIndice, AnNF: Integer;
  const AChave, AxProd1, AxProd2: String);
var
  lPrefixo: String;
begin
  lPrefixo := Format('Nota[%d]: ', [AIndice]);
  with FACBrNFe.NotasFiscais[AIndice].NFe do
  begin
    CheckEquals('NFe' + AChave, infNFe.ID, lPrefixo + 'infNFe.Id divergente');
    CheckEquals(AnNF, Ide.nNF, lPrefixo + 'Ide.nNF divergente');
    CheckEquals('EMPRESA FICTICIA DE TESTES LTDA', Emit.xNome, lPrefixo + 'Emit.xNome divergente');
    CheckEquals(2, Det.Count, lPrefixo + 'Det.Count divergente');
    CheckEquals(AxProd1, Det[0].Prod.xProd, lPrefixo + 'Det[0].Prod.xProd divergente');
    CheckEquals(AxProd2, Det[1].Prod.xProd, lPrefixo + 'Det[1].Prod.xProd divergente');
  end;
end;

procedure TACBrNFeLoadFromLoteTest.VerificarLoteComUmaNota;
begin
  CheckEquals(1, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  VerificarNota(0, 46, '35251111222333000181650010000000461300000462',
    'BANANA NANICA', 'BANANA PRATA');
end;

procedure TACBrNFeLoadFromLoteTest.VerificarLoteComTresNotas;
begin
  CheckEquals(3, FACBrNFe.NotasFiscais.Count, 'NotasFiscais.Count divergente');
  VerificarNota(0, 46, '35251111222333000181650010000000461300000462',
    'BANANA NANICA', 'BANANA PRATA');
  VerificarNota(1, 47, '35251111222333000181650010000000471300000478',
    'LARANJA PERA', 'LIMAO TAHITI');
  VerificarNota(2, 48, '35251111222333000181650010000000481300000483',
    'MACA FUJI', 'PERA WILLIAMS');
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromFile_LoteComUmaNota_CarregaNotaComProdutos;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_LOTE_ENVINFE_1NFE);
  VerificarLoteComUmaNota;
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromString_LoteComUmaNota_CarregaNotaComProdutos;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromString(LerArquivoComoString(XML_LOTE_ENVINFE_1NFE));
  VerificarLoteComUmaNota;
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromStream_LoteComUmaNota_CarregaNotaComProdutos;
var
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_LOTE_ENVINFE_1NFE);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    VerificarLoteComUmaNota;
  finally
    lTempStream.Free;
  end;
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromFile_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromFile(XML_LOTE_ENVINFE_3NFE);
  VerificarLoteComTresNotas;
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromString_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
begin
  FACBrNFe.NotasFiscais.Clear;
  FACBrNFe.NotasFiscais.LoadFromString(LerArquivoComoString(XML_LOTE_ENVINFE_3NFE));
  VerificarLoteComTresNotas;
end;

procedure TACBrNFeLoadFromLoteTest.LoadFromStream_LoteComTresNotas_CarregaTodasAsNotasNaOrdem;
var
  lTempStream: TStringStream;
begin
  lTempStream := TStringStream.Create;
  try
    lTempStream.LoadFromFile(XML_LOTE_ENVINFE_3NFE);
    FACBrNFe.NotasFiscais.Clear;
    FACBrNFe.NotasFiscais.LoadFromStream(lTempStream);
    VerificarLoteComTresNotas;
  finally
    lTempStream.Free;
  end;
end;


initialization

  _RegisterTest('ACBrNFeTests', ACBrNFeBaseTest);
  _RegisterTest('ACBrNFeTests.LoadFromTests', TACBrNFeLoadFromTest);
  _RegisterTest('ACBrNFeTests.LoadFromLoteTests', TACBrNFeLoadFromLoteTest);

end.
