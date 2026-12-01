{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo:                                                 }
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

unit NFeCoberturaTypInfo;

{ Cobertura de propriedades PUBLISHED via TypInfo (RTTI clássica).

  Funciona em Delphi 7, Delphi moderno e FPC. Só enxerga propriedades
  published de classes compiladas com RTTI (TPersistent ou diretiva M+), como as
  Configurações do TACBrNFe. As classes de dados da NF-e (TNFe, TIde...) só
  têm propriedades public e são cobertas pela unit NFeCoberturaRTTI
  (RTTI estendida, Delphi 2010+).

   - Preencher : atribui um valor distinto e diferente do padrão a cada
                 propriedade (strings com acento, números, datas, enums, boolean)
   - Listar    : gera "caminho=valor" de todas as propriedades simples

  CompararListas aponta, para cada propriedade, se foi PRESERVADA, PERDIDA
  (voltou ao valor padrão) ou ALTERADA, gerando um relatório CSV. }

{$I ACBr.inc}

interface

uses
  SysUtils, Classes, TypInfo;

type
  { Retorna True para IGNORAR o caminho (ex.: chave, assinatura) }
  TFiltroCaminhoTypInfo = function(const ACaminho: string): Boolean;

  TResultadoComparacao = record
    Total, Preservadas, Perdidas, Alteradas: Integer;
  end;

  TCoberturaTypInfo = class
  private
    FSemente: Integer;
    FVisitados: TList;
    FIgnorar: TFiltroCaminhoTypInfo;
    FSoPadrao: Boolean;
    FProfMax: Integer;
    FPreenchidas: Integer;
    FFalhasAtribuicao: TStringList;
    function Ignorado(const ACaminho: string): Boolean;
    function EhPadrao(Obj: TObject; P: PPropInfo): Boolean;
    function TextoParaNome(const ANome: string): string;
    function AtribuirNovoValor(Obj: TObject; P: PPropInfo): Boolean;
    function ValorTexto(Obj: TObject; P: PPropInfo): string;
    procedure PreencherObj(Obj: TObject; const Caminho: string; Prof: Integer);
    procedure ListarObj(Obj: TObject; const Caminho: string; Prof: Integer; L: TStrings);
  public
    { ASoPadrao = True: só preenche propriedades que ainda estão no valor padrão }
    constructor Create(AIgnorar: TFiltroCaminhoTypInfo; ASoPadrao: Boolean; AProfMax: Integer = 14);
    destructor Destroy; override;
    procedure Preencher(Obj: TObject; const ARaiz: string);
    function Listar(Obj: TObject; const ARaiz: string): TStringList;
    property Preenchidas: Integer read FPreenchidas;
    property FalhasAtribuicao: TStringList read FFalhasAtribuicao;
  end;

{ Compara as listas "caminho=valor". ARelatorio recebe linhas CSV
  (status;caminho;esperado;obtido). AResumoFalhas recebe as divergências. }
function CompararListas(AEsperado, AObtido: TStrings; ARelatorio, AResumoFalhas: TStrings): TResultadoComparacao;

implementation

uses
  ACBrUtil.Strings;

type
  TArrayPropInfo = array of PPropInfo;

function TipoDaPropriedade(P: PPropInfo): PTypeInfo;
begin
  {$IFDEF FPC}
  Result := P^.PropType;
  {$ELSE}
  Result := P^.PropType^;
  {$ENDIF}
end;

function NomeDaPropriedade(P: PPropInfo): string;
begin
  Result := string(P^.Name);
end;

function NomeDoTipo(T: PTypeInfo): string;
begin
  Result := LowerCase(string(T^.Name));
end;

function PropriedadesDe(Obj: TObject): TArrayPropInfo;
var
  Qtd: Integer;
  Lista: PPropList;
  i: Integer;
begin
  SetLength(Result, 0);
  if (Obj = nil) or (Obj.ClassInfo = nil) then
    Exit;
  Qtd := GetPropList(PTypeInfo(Obj.ClassInfo), Lista);
  try
    SetLength(Result, Qtd);
    for i := 0 to Qtd - 1 do
      Result[i] := Lista^[i];
  finally
    if Qtd > 0 then
      FreeMem(Lista);
  end;
end;

function EhTexto(K: TTypeKind): Boolean;
begin
  Result := K in [tkString, tkLString, tkWString
    {$IFDEF FPC}, tkAString, tkUString{$ELSE}{$IFDEF UNICODE}, tkUString{$ENDIF}{$ENDIF}];
end;

function EhEditavel(K: TTypeKind): Boolean;
begin
  Result := EhTexto(K) or (K in [tkInteger, tkInt64, tkEnumeration, tkFloat
    {$IFDEF FPC}, tkBool, tkQWord{$ENDIF}]);
end;

{ TCoberturaTypInfo }

constructor TCoberturaTypInfo.Create(AIgnorar: TFiltroCaminhoTypInfo; ASoPadrao: Boolean; AProfMax: Integer);
begin
  inherited Create;
  FVisitados := TList.Create;
  FFalhasAtribuicao := TStringList.Create;
  FIgnorar := AIgnorar;
  FSoPadrao := ASoPadrao;
  FProfMax := AProfMax;
  FSemente := 10;
end;

destructor TCoberturaTypInfo.Destroy;
begin
  FFalhasAtribuicao.Free;
  FVisitados.Free;
  inherited;
end;

function TCoberturaTypInfo.Ignorado(const ACaminho: string): Boolean;
const
  // propriedades internas de TComponent/TPersistent (não são configuração)
  INTERNAS: array[0..11] of string = ('.Owner', '.Name', '.Tag', '.ComObject', '.VCLComObject',
    '.DesignInfo', '.ComponentIndex', '.ComponentCount', '.ComponentState', '.Observers',
    '.Capacity', '.OwnsObjects');
var
  i: Integer;
  S: string;
begin
  Result := True;
  for i := Low(INTERNAS) to High(INTERNAS) do
  begin
    S := INTERNAS[i];
    if (Length(ACaminho) >= Length(S)) and
       (Copy(ACaminho, Length(ACaminho) - Length(S) + 1, MaxInt) = S) then
      Exit;
  end;
  Result := Assigned(FIgnorar) and FIgnorar(ACaminho);
end;

function TCoberturaTypInfo.EhPadrao(Obj: TObject; P: PPropInfo): Boolean;
var
  K: TTypeKind;
begin
  K := TipoDaPropriedade(P)^.Kind;
  if EhTexto(K) then
    Result := GetStrProp(Obj, P) = ''
  else if (K = tkInt64) {$IFDEF FPC}or (K = tkQWord){$ENDIF} then
    Result := GetInt64Prop(Obj, P) = 0
  else if K = tkFloat then
    Result := GetFloatProp(Obj, P) = 0
  else if K in [tkInteger, tkEnumeration {$IFDEF FPC}, tkBool{$ENDIF}] then
    Result := GetOrdProp(Obj, P) = 0
  else
    Result := False;
end;

function TCoberturaTypInfo.TextoParaNome(const ANome: string): string;
var
  N: string;
begin
  { Campos numéricos/identificadores recebem dígitos (CNPJ/CPF válidos);
    os demais recebem texto livre com acentos }
  N := LowerCase(ANome);
  if (N = 'cnpj') or (N = 'cnpjcpf') or (Pos('cnpj', N) = 1) or (Copy(N, Length(N) - 3, 4) = 'cnpj') then
    Result := '11222333000181'
  else if (N = 'cpf') or (Copy(N, Length(N) - 2, 3) = 'cpf') then
    Result := '12345678909'
  else if (Pos('fone', N) > 0) then
    Result := '1532599' + Format('%.3d', [FSemente mod 1000])
  else if (N = 'uf') or (Copy(N, Length(N) - 1, 2) = 'uf') then
    Result := 'MG'
  else
    Result := 'V' + IntToStr(FSemente) + ACBrStr(' ação ç');
end;

function TCoberturaTypInfo.AtribuirNovoValor(Obj: TObject; P: PPropInfo): Boolean;
var
  T: PTypeInfo;
  TD: PTypeData;
  K: TTypeKind;
  Atual, NovoOrd, Min, Max: Int64;
  Nome: string;
begin
  Result := True;
  Inc(FSemente);
  T := TipoDaPropriedade(P);
  K := T^.Kind;
  TD := GetTypeData(T);

  if EhTexto(K) then
  begin
    if K = tkString then   // ShortString
      SetStrProp(Obj, P, 'V' + IntToStr(FSemente))
    else
      SetStrProp(Obj, P, TextoParaNome(NomeDaPropriedade(P)));
    Exit;
  end;

  case K of
    tkInteger:
      begin
        Min := TD^.MinValue;
        Max := TD^.MaxValue;
        if TD^.OrdType = otULong then
        begin
          // Cardinal/LongWord: MaxValue vem como Integer com sinal (-1)
          Min := 0;
          Max := High(Cardinal);
        end;
        Atual := GetOrdProp(Obj, P);
        NovoOrd := (FSemente mod 89) + 2;
        if NovoOrd > Max then NovoOrd := Max;
        if NovoOrd < Min then NovoOrd := Min;
        if NovoOrd = Atual then
          if NovoOrd < Max then Inc(NovoOrd) else Dec(NovoOrd);
        SetOrdProp(Obj, P, NovoOrd);
      end;

    tkInt64 {$IFDEF FPC}, tkQWord{$ENDIF}:
      SetInt64Prop(Obj, P, FSemente + 1000);

    tkEnumeration {$IFDEF FPC}, tkBool{$ENDIF}:
      begin
        Atual := GetOrdProp(Obj, P);
        if (T = TypeInfo(Boolean)) {$IFDEF FPC}or (K = tkBool){$ENDIF} then
          SetOrdProp(Obj, P, Ord(Atual = 0))
        else
        begin
          Min := TD^.MinValue;
          Max := TD^.MaxValue;
          if Max <= Min then
          begin
            Result := False;
            Exit;
          end;
          NovoOrd := Atual + 1 + (FSemente mod 3);
          NovoOrd := Min + ((NovoOrd - Min) mod (Max - Min + 1));
          if NovoOrd = Atual then
            NovoOrd := Min + ((NovoOrd - Min + 1) mod (Max - Min + 1));
          SetOrdProp(Obj, P, NovoOrd);
        end;
      end;

    tkFloat:
      begin
        Nome := NomeDoTipo(T);
        if (Nome = 'tdatetime') or (Nome = 'tdate') then
          SetFloatProp(Obj, P, EncodeDate(2026, 11, 10) + (FSemente mod 20))
        else if Nome = 'ttime' then
          SetFloatProp(Obj, P, EncodeTime(10, FSemente mod 60, 0, 0))
        else
          SetFloatProp(Obj, P, FSemente + 0.25);
      end;
  else
    Result := False;
  end;
end;

function TCoberturaTypInfo.ValorTexto(Obj: TObject; P: PPropInfo): string;
var
  T: PTypeInfo;
  K: TTypeKind;
  F: Extended;
  Nome: string;
  FS: TFormatSettings;
begin
  T := TipoDaPropriedade(P);
  K := T^.Kind;
  if EhTexto(K) then
    Result := GetStrProp(Obj, P)
  else if K = tkFloat then
  begin
    F := GetFloatProp(Obj, P);
    Nome := NomeDoTipo(T);
    if (Nome = 'tdatetime') or (Nome = 'tdate') or (Nome = 'ttime') then
    begin
      if F = 0 then
        Result := ''
      else
        Result := FormatDateTime('yyyy-mm-dd hh:nn:ss', F);
    end
    else
    begin
      FS.DecimalSeparator := '.';
      FS.ThousandSeparator := ',';
      Result := FormatFloat('0.########', F, FS);
    end;
  end
  else if K in [tkEnumeration {$IFDEF FPC}, tkBool{$ENDIF}] then
    Result := GetEnumName(T, GetOrdProp(Obj, P))
  else if (K = tkInt64) {$IFDEF FPC}or (K = tkQWord){$ENDIF} then
    Result := IntToStr(GetInt64Prop(Obj, P))
  else
    Result := IntToStr(GetOrdProp(Obj, P));
end;

procedure TCoberturaTypInfo.PreencherObj(Obj: TObject; const Caminho: string; Prof: Integer);
var
  Props: TArrayPropInfo;
  P: PPropInfo;
  K: TTypeKind;
  Cam: string;
  i: Integer;
begin
  if (Obj = nil) or (Prof > FProfMax) or (FVisitados.IndexOf(Obj) >= 0) or (Obj is TStrings) then
    Exit;    // TStrings: estado interno de lista, não é dado
  FVisitados.Add(Obj);

  Props := PropriedadesDe(Obj);
  for i := 0 to Length(Props) - 1 do
  begin
    P := Props[i];
    if P^.GetProc = nil then Continue;
    Cam := Caminho + '.' + NomeDaPropriedade(P);
    if Ignorado(Cam) then Continue;
    K := TipoDaPropriedade(P)^.Kind;

    if K = tkClass then
    begin
      PreencherObj(GetObjectProp(Obj, P), Cam, Prof + 1);
      Continue;
    end;

    if (P^.SetProc = nil) or (not EhEditavel(K)) then Continue;
    try
      if FSoPadrao and not EhPadrao(Obj, P) then Continue;
      if AtribuirNovoValor(Obj, P) then
        Inc(FPreenchidas);
    except
      on E: Exception do
        FFalhasAtribuicao.Add(Cam + ': ' + E.Message);
    end;
  end;
end;

procedure TCoberturaTypInfo.ListarObj(Obj: TObject; const Caminho: string; Prof: Integer; L: TStrings);
var
  Props: TArrayPropInfo;
  P: PPropInfo;
  K: TTypeKind;
  Cam, V: string;
  i: Integer;
begin
  if (Obj = nil) or (Prof > FProfMax) or (FVisitados.IndexOf(Obj) >= 0) or (Obj is TStrings) then
    Exit;    // TStrings: estado interno de lista, não é dado
  FVisitados.Add(Obj);

  Props := PropriedadesDe(Obj);
  for i := 0 to Length(Props) - 1 do
  begin
    P := Props[i];
    if P^.GetProc = nil then Continue;
    Cam := Caminho + '.' + NomeDaPropriedade(P);
    if Ignorado(Cam) then Continue;
    K := TipoDaPropriedade(P)^.Kind;

    if K = tkClass then
      ListarObj(GetObjectProp(Obj, P), Cam, Prof + 1, L)
    else if (P^.SetProc <> nil) and EhEditavel(K) then
    begin
      try
        V := ValorTexto(Obj, P);
      except
        Continue;
      end;
      L.Add(Cam + '=' + V);
    end;
  end;
end;

procedure TCoberturaTypInfo.Preencher(Obj: TObject; const ARaiz: string);
begin
  FVisitados.Clear;
  PreencherObj(Obj, ARaiz, 0);
end;

function TCoberturaTypInfo.Listar(Obj: TObject; const ARaiz: string): TStringList;
begin
  Result := TStringList.Create;
  FVisitados.Clear;
  ListarObj(Obj, ARaiz, 0, Result);
end;

function CompararListas(AEsperado, AObtido: TStrings; ARelatorio, AResumoFalhas: TStrings): TResultadoComparacao;
var
  i: Integer;
  Nome, E, O, Status: string;
  Obt: TStringList;
begin
  FillChar(Result, SizeOf(Result), 0);
  Obt := TStringList.Create;
  try
    Obt.Assign(AObtido);
    Obt.Sorted := True;
    ARelatorio.Add('status;propriedade;esperado;obtido');
    for i := 0 to AEsperado.Count - 1 do
    begin
      Nome := AEsperado.Names[i];
      E := AEsperado.ValueFromIndex[i];
      if Obt.IndexOfName(Nome) >= 0 then
        O := Obt.Values[Nome]
      else
        O := '<ausente>';
      Inc(Result.Total);
      if E = O then
      begin
        Status := 'PRESERVADA';
        Inc(Result.Preservadas);
      end
      else if (O = '') or (O = '0') or (O = '<ausente>') or (O = 'False') then
      begin
        Status := 'PERDIDA';
        Inc(Result.Perdidas);
      end
      else
      begin
        Status := 'ALTERADA';
        Inc(Result.Alteradas);
      end;
      ARelatorio.Add(Status + ';' + Nome + ';' + E + ';' + O);
      if Status <> 'PRESERVADA' then
        AResumoFalhas.Add(Format('%-9s %s: esperado "%s" obtido "%s"', [Status, Nome, E, O]));
    end;
  finally
    Obt.Free;
  end;
end;

end.
