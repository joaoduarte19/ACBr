{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Victor H. Gonzales - Pandaaa (suíte original)   }
{                                                                              }
{  Você pode obter a última versão desse arquivo na pagina do  Projeto ACBr    }
{ Componentes localizado em      http://www.sourceforge.net/projects/acbr      }
{                                                                              }
{  Esta biblioteca é software livre; você pode redistribuí-la e/ou modificá-la }
{ sob os termos da Licença Pública Geral Menor do GNU conforme publicada pela  }
{ Free Software Foundation; tanto a versão 2.1 da Licença, ou (a seu critério) }
{ qualquer versão posterior.                                                   }
{                                                                              }
{  Esta biblioteca é distribuída na expectativa de que seja útil, porém, SEM   }
{ NENHUMA GARANTIA; nem mesmo a garantia implícita de COMERCIABILIDADE OU      }
{ ADEQUAÇÃO A UMA FINALIDADE ESPECÍFICA. Consulte a Licença Pública Geral Menor}
{ do GNU para mais detalhes. (Arquivo LICENÇA.TXT ou LICENSE.TXT)              }
{                                                                              }
{  Você deve ter recebido uma cópia da Licença Pública Geral Menor do GNU junto}
{ com esta biblioteca; se não, escreva para a Free Software Foundation, Inc.,  }
{ no endereço 59 Temple Street, Suite 330, Boston, MA 02111-1307 USA.          }
{ Você também pode obter uma copia da licença em:                              }
{ http://www.opensource.org/licenses/lgpl-license.php                          }
{                                                                              }
{ Daniel Simões de Almeida - daniel@projetoacbr.com.br - www.projetoacbr.com.br}
{       Rua Coronel Aureliano de Camargo, 963 - Tatuí - SP - 18270-170         }
{******************************************************************************}

unit NFeXmlTesteHelpers;

{ Rotinas de apoio aos testes de acentuação (porte de uXmlTesteHelpers).

  "String nativa" depende do compilador:
   - Delphi 7         : AnsiString em CP1252
   - Delphi 2009+     : UnicodeString
   - FPC/Lazarus      : AnsiString em UTF-8
  "String UTF8 ACBr" (XMLOriginal, XMLAssinado, RetornoWS...):
   - Delphi 2009+     : UnicodeString onde cada byte UTF-8 virou um char
   - Delphi 7 e FPC   : a própria string já contém os bytes UTF-8

  A classificação é feita sobre BYTES (AnsiString usada como buffer):
   - UTF-8 CORRETO: 'Ç' = C3 87
   - UTF-8 DUPLO  : 'Ç' = C3 83 E2 80 A1
   - ANSI/CP1252  : 'Ç' = C7
  As conversões CP1252 <-> UTF-8 são feitas aqui, byte a byte, para que o
  resultado seja o mesmo em todos os compiladores. }

{$I ACBr.inc}

interface

uses
  SysUtils, Classes;

type
  TCodificacao = (cdSemAcento, cdUTF8Correto, cdUTF8Duplo, cdANSI, cdMisto);

const
  NOMES_COD: array[TCodificacao] of string = (
    'SEM ACENTO', 'UTF-8 CORRETO', 'UTF-8 DUPLO (CORROMPIDO)', 'ANSI/CP1252 (CORROMPIDO)', 'MISTO');

{ Textos com acentos (fonte em CP1252 convertido com ACBrStr) }
function TXT_ACENTOS: string;
function TXT_NATOP: string;
function TXT_XPROD: string;

{ Bytes de uma string nativa }
function BytesUTF8(const ANativo: string): AnsiString;
function BytesUTF8Duplo(const ANativo: string): AnsiString;
function BytesANSI(const ANativo: string): AnsiString;

{ Conversões de bytes (independentes do compilador) }
function UTF8ParaCP1252(const AUTF8: AnsiString): AnsiString;
function CP1252ParaUTF8(const AAnsi: AnsiString): AnsiString;

{ Bytes de uma String na convenção "UTF8 ACBr" (mesma conversão que o ACBr usa ao gravar) }
function BytesDeStringACBr(const S: string): AnsiString;
function BytesDeArquivo(const AArquivo: string): AnsiString;
procedure GravarBytesEmArquivo(const AArquivo: string; const ABytes: AnsiString);
{ Substitui TStrings.SaveToFile(Arquivo, TEncoding.UTF8): grava UTF-8 com BOM }
procedure GravarLinhasUTF8(ALinhas: TStrings; const AArquivo: string);
{ Substitui TStrings.LoadFromFile(Arquivo, TEncoding.UTF8): lê UTF-8 (com ou sem BOM) }
procedure LerLinhasUTF8(ALinhas: TStrings; const AArquivo: string);

{$IFDEF UNICODE}
{ Monta uma string nativa a partir de code points Unicode (somente BMP).
  Usada para textos fora do CP1252, que não podem estar na fonte (CP1252).
  Só existe em compiladores Unicode (Delphi 2009+ e FPC). }
function TextoDeCodePoints(const ACodePoints: array of Word): string;

{ Texto com polonês, grego e símbolo de verificação, fora do CP1252
  (testa a limitação do caminho ANSI do writer) }
function TXT_FORA_CP1252: string;
{$ENDIF}

function ClassificarBytes(const B: AnsiString; const ATexto: string): TCodificacao;
{ S está na convenção "UTF8 ACBr" (XMLOriginal, XMLAssinado, RetornoWS...) }
function ClassificarStringACBr(const S, ATexto: string): TCodificacao;
{ S é string nativa (NFe.Ide.natOp, Content de nó...) }
function ClassificarStringNativa(const S, ATexto: string): TCodificacao;

function HexTrecho(const B: AnsiString; const ATexto: string): string;

procedure LogEtapa(const AEtapa, ADescricao: string; ACod: TCodificacao; const AExtra: string = '');
procedure LogLinha(const S: string);

function PastaBase: string;
function PastaDados: string;
function PastaSaida: string;
{ Raiz do ACBr (Fontes, Exemplos, DLLs). Variável de ambiente ACBR_DIR; se não
  existir, procura a raiz do repositório subindo a partir da pasta do executável. }
function DiretorioACBr: string;

implementation

uses
  {$IFDEF MSWINDOWS}Windows,{$ENDIF}
  ACBrUtil.Strings;

var
  GLog: TStringList;
  GDiretorioACBr: string;

const
  { Code points Unicode dos bytes $80..$9F do CP1252. Os bytes não definidos
    ($81, $8D, $8F, $90, $9D) mapeiam para o próprio valor, como no Windows. }
  CP1252_80_9F: array[$80..$9F] of Word = (
    $20AC, $0081, $201A, $0192, $201E, $2026, $2020, $2021,
    $02C6, $2030, $0160, $2039, $0152, $008D, $017D, $008F,
    $0090, $2018, $2019, $201C, $201D, $2022, $2013, $2014,
    $02DC, $2122, $0161, $203A, $0153, $009D, $017E, $0178);

function TXT_ACENTOS: string;
begin
  Result := ACBrStr('Ação Pão Lição: á é í ó ú â ê ô ã õ ç Á É Í Ó Ú Ã Õ Ç');
end;

function TXT_NATOP: string;
begin
  Result := ACBrStr('VENDA PRODUÇÃO DO ESTAB.');
end;

function TXT_XPROD: string;
begin
  Result := ACBrStr('Camisa Polo ACBr com Acentuação');
end;

function PastaBase: string;
begin
  Result := ExtractFilePath(ParamStr(0));
end;

function EhRaizACBr(const APasta: string): Boolean;
begin
  Result := FileExists(APasta + 'Fontes' + PathDelim + 'ACBrComum' + PathDelim + 'ACBr.inc');
end;

function DiretorioACBr: string;
var
  Pasta, Anterior: string;
begin
  if GDiretorioACBr <> '' then
  begin
    Result := GDiretorioACBr;
    Exit;
  end;

  Result := SysUtils.GetEnvironmentVariable('ACBR_DIR');
  if Result = '' then
  begin
    Pasta := IncludeTrailingPathDelimiter(PastaBase);
    Anterior := '';
    while (Pasta <> Anterior) and (not EhRaizACBr(Pasta)) do
    begin
      Anterior := Pasta;
      Pasta := IncludeTrailingPathDelimiter(ExtractFilePath(ExcludeTrailingPathDelimiter(Pasta)));
    end;
    if EhRaizACBr(Pasta) then
      Result := Pasta
    else
      Result := 'C:\ACBr';
  end;
  Result := IncludeTrailingPathDelimiter(Result);
  GDiretorioACBr := Result;
end;

function PastaDados: string;
begin
  Result := DiretorioACBr + 'Testes' + PathDelim + 'Recursos' + PathDelim + 'NFe' +
    PathDelim + 'TestesAtualizados' + PathDelim;
end;

function PastaSaida: string;
begin
  Result := PastaBase + 'saida' + PathDelim;
  ForceDirectories(Result);
end;

{ ---------------- Conversões de bytes ---------------- }

procedure AdicionarCodePointUTF8(var R: AnsiString; CP: Cardinal);
begin
  if CP < $80 then
    R := R + AnsiChar(CP)
  else if CP < $800 then
    R := R + AnsiChar($C0 or (CP shr 6)) + AnsiChar($80 or (CP and $3F))
  else if CP < $10000 then
    R := R + AnsiChar($E0 or (CP shr 12)) + AnsiChar($80 or ((CP shr 6) and $3F)) +
      AnsiChar($80 or (CP and $3F))
  else
    R := R + AnsiChar($F0 or (CP shr 18)) + AnsiChar($80 or ((CP shr 12) and $3F)) +
      AnsiChar($80 or ((CP shr 6) and $3F)) + AnsiChar($80 or (CP and $3F));
end;

function CodePointParaCP1252(CP: Cardinal): AnsiChar;
var
  B: Integer;
begin
  if (CP < $80) or ((CP >= $A0) and (CP <= $FF)) then
  begin
    Result := AnsiChar(CP);
    Exit;
  end;
  for B := Low(CP1252_80_9F) to High(CP1252_80_9F) do
    if CP1252_80_9F[B] = CP then
    begin
      Result := AnsiChar(B);
      Exit;
    end;
  Result := '?';
end;

function UTF8ParaCP1252(const AUTF8: AnsiString): AnsiString;
var
  I, N, Extra: Integer;
  B: Byte;
  CP: Cardinal;
begin
  Result := '';
  N := Length(AUTF8);
  I := 1;
  while I <= N do
  begin
    B := Ord(AUTF8[I]);
    if B < $80 then
    begin
      CP := B;
      Extra := 0;
    end
    else if (B and $E0) = $C0 then
    begin
      CP := B and $1F;
      Extra := 1;
    end
    else if (B and $F0) = $E0 then
    begin
      CP := B and $0F;
      Extra := 2;
    end
    else if (B and $F8) = $F0 then
    begin
      CP := B and $07;
      Extra := 3;
    end
    else
    begin
      Result := Result + '?';   // byte inválido em UTF-8
      Inc(I);
      Continue;
    end;
    Inc(I);
    while (Extra > 0) and (I <= N) and ((Ord(AUTF8[I]) and $C0) = $80) do
    begin
      CP := (CP shl 6) or (Ord(AUTF8[I]) and $3F);
      Inc(I);
      Dec(Extra);
    end;
    if Extra > 0 then
      Result := Result + '?'
    else
      Result := Result + CodePointParaCP1252(CP);
  end;
end;

function CP1252ParaUTF8(const AAnsi: AnsiString): AnsiString;
var
  I: Integer;
  B: Byte;
begin
  Result := '';
  for I := 1 to Length(AAnsi) do
  begin
    B := Ord(AAnsi[I]);
    if (B >= $80) and (B <= $9F) then
      AdicionarCodePointUTF8(Result, CP1252_80_9F[B])
    else
      AdicionarCodePointUTF8(Result, B);
  end;
end;

function BytesUTF8(const ANativo: string): AnsiString;
begin
  Result := NativeStringToUTF8(ANativo);
end;

function BytesUTF8Duplo(const ANativo: string): AnsiString;
begin
  // bytes UTF-8 lidos como CP1252 e codificados de novo em UTF-8
  Result := CP1252ParaUTF8(BytesUTF8(ANativo));
end;

function BytesANSI(const ANativo: string): AnsiString;
begin
  Result := UTF8ParaCP1252(BytesUTF8(ANativo));
end;

function BytesDeStringACBr(const S: string): AnsiString;
begin
  {$IFDEF FPC}
  // FPC: a string já contém os bytes (UTF-8); cópia direta, sem conversão
  SetLength(Result, Length(S));
  if Length(S) > 0 then
    Move(S[1], Result[1], Length(S));
  {$ELSE}
   {$IFDEF UNICODE}
  // Delphi 2009+: mesma conversão de WriteToTXT / WriteStrToStream do ACBr
  Result := AnsiString(S);
   {$ELSE}
  // Delphi 7: a string já contém os bytes
  Result := S;
   {$ENDIF}
  {$ENDIF}
end;

function BytesDeArquivo(const AArquivo: string): AnsiString;
var
  FS: TFileStream;
begin
  Result := '';
  FS := TFileStream.Create(AArquivo, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, FS.Size);
    if FS.Size > 0 then
      FS.ReadBuffer(Result[1], FS.Size);
  finally
    FS.Free;
  end;
end;

procedure GravarBytesEmArquivo(const AArquivo: string; const ABytes: AnsiString);
var
  FS: TFileStream;
begin
  if ExtractFilePath(AArquivo) <> '' then
    ForceDirectories(ExtractFilePath(AArquivo));
  FS := TFileStream.Create(AArquivo, fmCreate);
  try
    if Length(ABytes) > 0 then
      FS.WriteBuffer(ABytes[1], Length(ABytes));
  finally
    FS.Free;
  end;
end;

procedure GravarLinhasUTF8(ALinhas: TStrings; const AArquivo: string);
begin
  GravarBytesEmArquivo(AArquivo, AnsiChar($EF) + AnsiChar($BB) + AnsiChar($BF) +
    NativeStringToUTF8(ALinhas.Text));
end;

procedure LerLinhasUTF8(ALinhas: TStrings; const AArquivo: string);
var
  B: AnsiString;
begin
  B := BytesDeArquivo(AArquivo);
  if Copy(B, 1, 3) = AnsiChar($EF) + AnsiChar($BB) + AnsiChar($BF) then
    Delete(B, 1, 3);
  ALinhas.Text := UTF8ToNativeString(B);
end;

{$IFDEF UNICODE}
function TextoDeCodePoints(const ACodePoints: array of Word): string;
var
  I: Integer;
  {$IFDEF FPC}
  U: AnsiString;
  {$ENDIF}
begin
  {$IFDEF FPC}
  U := '';
  for I := Low(ACodePoints) to High(ACodePoints) do
    AdicionarCodePointUTF8(U, ACodePoints[I]);
  Result := U;
  {$ELSE}
  Result := '';
  for I := Low(ACodePoints) to High(ACodePoints) do
    Result := Result + WideChar(ACodePoints[I]);
  {$ENDIF}
end;

function TXT_FORA_CP1252: string;
begin
  // L com barra, o, d, z com acento, travessão, "Ellada" em grego, marca de verificação
  Result := TextoDeCodePoints([$0141, $00F3, $0064, $017A, $0020, $2013, $0020,
    $0395, $03BB, $03BB, $03AC, $03B4, $03B1, $0020, $2713]);
end;
{$ENDIF}

function PosRaw(const Sub, S: AnsiString): Integer;
begin
  Result := Pos(Sub, S);
end;

function ClassificarBytes(const B: AnsiString; const ATexto: string): TCodificacao;
var
  TemUTF8, TemDuplo, TemANSI: Boolean;
begin
  TemDuplo := PosRaw(BytesUTF8Duplo(ATexto), B) > 0;
  TemUTF8  := PosRaw(BytesUTF8(ATexto), B) > 0;
  TemANSI  := PosRaw(BytesANSI(ATexto), B) > 0;

  if TemDuplo and not TemUTF8 then
    Result := cdUTF8Duplo
  else if TemUTF8 and not TemDuplo and not TemANSI then
    Result := cdUTF8Correto
  else if TemANSI and not TemUTF8 and not TemDuplo then
    Result := cdANSI
  else if (TemUTF8 or TemDuplo or TemANSI) then
    Result := cdMisto
  else
    Result := cdSemAcento;   // trecho não encontrado em nenhuma forma
end;

function ClassificarStringACBr(const S, ATexto: string): TCodificacao;
begin
  Result := ClassificarBytes(BytesDeStringACBr(S), ATexto);
end;

function ClassificarStringNativa(const S, ATexto: string): TCodificacao;
begin
  // Se a string nativa estiver correta, seus bytes UTF-8 conterão o texto em UTF-8 simples
  Result := ClassificarBytes(BytesUTF8(S), ATexto);
end;

function HexTrecho(const B: AnsiString; const ATexto: string): string;
var
  P, I, Ini, Fim: Integer;
  Prefixo: AnsiString;
begin
  Result := '';
  // procura o início ASCII do texto (até o primeiro acento)
  I := 1;
  while (I <= Length(ATexto)) and (Ord(ATexto[I]) < 128) do
    Inc(I);
  Prefixo := AnsiString(Copy(ATexto, 1, I - 1));
  if Prefixo = '' then
    Exit;
  P := PosRaw(Prefixo, B);
  if P = 0 then
    Exit;
  Ini := P + Length(Prefixo);
  Fim := Ini + 11;
  if Fim > Length(B) then
    Fim := Length(B);
  for I := Ini to Fim do
    Result := Result + IntToHex(Ord(B[I]), 2) + ' ';
  Result := Trim(Result);
end;

procedure LogLinha(const S: string);
begin
  GLog.Add(S);
  if IsConsole then          // no runner gráfico não há console: Writeln geraria I/O error 105
    WriteLn(S);
end;

procedure LogEtapa(const AEtapa, ADescricao: string; ACod: TCodificacao; const AExtra: string);
var
  S: string;
begin
  S := Format('  [%-28s] %-48s => %s', [AEtapa, ADescricao, NOMES_COD[ACod]]);
  if AExtra <> '' then
    S := S + '  (' + AExtra + ')';
  LogLinha(S);
end;

{$IFDEF MSWINDOWS}
{ Coloca as DLLs do próprio ACBr (OpenSSL 3.1.3 e LibXml2) no PATH do processo,
  na arquitetura do executável. Nada é copiado nem alterado na pasta DLLs. }
procedure AjustarPathDLLs;
var
  Arq, PathAtual: string;
begin
  {$IF DEFINED(CPU64) OR DEFINED(WIN64)}
  Arq := 'x64';
  {$ELSE}
  Arq := 'x86';
  {$IFEND}
  PathAtual := SysUtils.GetEnvironmentVariable('PATH');
  SetEnvironmentVariable('PATH', PChar(
    DiretorioACBr + 'DLLs\OpenSSL\3.1.3\' + Arq + ';' +
    DiretorioACBr + 'DLLs\LibXml2\' + Arq + ';' + PathAtual));
end;
{$ENDIF}

initialization
  GLog := TStringList.Create;
  {$IFDEF MSWINDOWS}
  AjustarPathDLLs;
  {$ENDIF}

finalization
  try
    GravarLinhasUTF8(GLog, PastaBase + 'rastreio_etapas.log');
  except
  end;
  GLog.Free;

end.
