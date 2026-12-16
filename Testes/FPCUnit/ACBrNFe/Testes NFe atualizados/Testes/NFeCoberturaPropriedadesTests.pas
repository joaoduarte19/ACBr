unit NFeCoberturaPropriedadesTests;

{$I ACBr.inc}

{ Cobertura de propriedades (esquema híbrido).

  1) Configurações do componente (TACBrNFe.Configuracoes) - todos os compiladores:
       preenche todas as propriedades PUBLISHED via TypInfo (NFeCoberturaTypInfo)
       -> GravarIni (arquivo em disco) -> componente NOVO -> LerIni -> compara todas.
  2) Dados da NF-e (TNFe, com objetos aninhados e coleções) - somente Delphi 2010+:
       as classes da NF-e só têm propriedades public, visíveis apenas pela RTTI
       estendida (NFeCoberturaRTTI).
       cenário completo + preenche todas as propriedades restantes
       -> GerarNFeIni (arquivo em disco) -> LoadFromIni -> compara todas.
     Idem com GerarJSON/LoadFromJSON, como referência.
  3) NFref por tipo - todos os compiladores: no Delphi 2010+ lista o grupo via
     RTTI estendida; em Delphi 7/FPC compara explicitamente os campos de
     TNFrefCollectionItem (refNFe, refNFeSig, refCTe, RefNF, RefNFP, RefECF).

  Relatórios CSV (status;propriedade;esperado;obtido) em saida\cobertura\.
  Status: PRESERVADA | PERDIDA (voltou ao padrão) | ALTERADA. }

interface

uses
  ACBrTests.Util, SysUtils, Classes, IniFiles, ACBrNFe, NFeCoberturaTypInfo
  {$IFDEF DELPHI2010_UP}, NFeCoberturaRTTI{$ENDIF};

type
  TTestNFeCoberturaPropriedades = class(TTestCase)
  protected
    {$IFDEF DELPHI2010_UP}
    procedure NFe_GerarNFeIni_LoadFromIni_TodasPropriedades(const ACenario: string);
    procedure NFe_GerarJSON_LoadFromJSON_TodasPropriedades(const ACenario: string);
    {$ENDIF}
    procedure NFref_PorTipo(const AFormato, ATipo: string);
  private
    procedure Relatar(const ANome: string; const R: TResultadoComparacao;
      ARelatorio, AFalhas: TStrings);
    {$IFDEF DELPHI2010_UP}
    procedure CoberturaNFe(const ACenario, AFormato: string);
    {$ENDIF}
  published
    procedure Configuracoes_GravarIni_LerIni_TodasPropriedades;

    {$IFDEF DELPHI2010_UP}
    // Somente Delphi 2010+: exigem RTTI estendida (propriedades public da NF-e)
    procedure NFe_GerarNFeIni_LoadFromIni_TodasPropriedades_55_RTC_IES_CF_ENT_RET;
    procedure NFe_GerarNFeIni_LoadFromIni_TodasPropriedades_55_SemRTC_EXT_NCF;
    procedure NFe_GerarNFeIni_LoadFromIni_TodasPropriedades_65_RTC_INT_CF;

    procedure NFe_GerarJSON_LoadFromJSON_TodasPropriedades_55_RTC_IES_CF_ENT_RET;
    procedure NFe_GerarJSON_LoadFromJSON_TodasPropriedades_65_RTC_INT_CF;
    {$ENDIF}

    procedure NFref_PorTipo_INI_refNFe;
    procedure NFref_PorTipo_INI_refNFeSig;
    procedure NFref_PorTipo_INI_refCTe;
    procedure NFref_PorTipo_INI_RefNF;
    procedure NFref_PorTipo_INI_RefNFP;
    procedure NFref_PorTipo_INI_RefECF;
    procedure NFref_PorTipo_JSON_refNFe;
    procedure NFref_PorTipo_JSON_refNFeSig;
    procedure NFref_PorTipo_JSON_refCTe;
    procedure NFref_PorTipo_JSON_RefNF;
    procedure NFref_PorTipo_JSON_RefNFP;
    procedure NFref_PorTipo_JSON_RefECF;
  end;

implementation

uses
  ACBrUtil.Strings, StrUtils, ACBrNFeNotasFiscais, ACBrNFe.Classes, ACBrNFe.Conversao,
  NFeTesteBase, NFeXmlTesteHelpers;

const
  MAX_FALHAS_MSG = 40;

procedure TTestNFeCoberturaPropriedades.Relatar(const ANome: string;
  const R: TResultadoComparacao; ARelatorio, AFalhas: TStrings);
var
  Arq: string;
  i: Integer;
begin
  Arq := PastaSaidaTeste('cobertura') + ANome + '.csv';
  GravarLinhasUTF8(ARelatorio, Arq);
  LogLinha(Format('  [Cobertura %s] propriedades: %d | preservadas: %d | PERDIDAS: %d | ALTERADAS: %d  -> %s',
    [ANome, R.Total, R.Preservadas, R.Perdidas, R.Alteradas, ExtractFileName(Arq)]));
  for i := 0 to AFalhas.Count - 1 do
    LogLinha('      ' + AFalhas[i]);
end;

function MensagemFalhas(AFalhas: TStrings): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to AFalhas.Count - 1 do
  begin
    if i >= MAX_FALHAS_MSG then
    begin
      Result := Result + sLineBreak + Format('  ... e mais %d (ver CSV)', [AFalhas.Count - MAX_FALHAS_MSG]);
      Break;
    end;
    Result := Result + sLineBreak + '  ' + AFalhas[i];
  end;
end;

{ ------------------------------------------------------------------ Configurações }

function IgnorarConfiguracoes(const C: string): Boolean;
begin
  // dados binários / chave de criptografia do próprio INI
  Result := (C = 'Configuracoes.ChaveCryptINI') or (C = 'Configuracoes.Certificados.DadosPFX');
end;

function CriarIniUTF8(const AArquivo: string): TMemIniFile;
begin
  {$IFDEF DELPHI2009_UP}
  Result := TMemIniFile.Create(AArquivo, TEncoding.UTF8);
  {$ELSE}
  // Delphi 7: AnsiString (CP1252); FPC: string nativa já é UTF-8
  Result := TMemIniFile.Create(AArquivo);
  {$ENDIF}
end;

procedure TTestNFeCoberturaPropriedades.Configuracoes_GravarIni_LerIni_TodasPropriedades;
{ Usa TypInfo (propriedades published) em todos os compiladores. A suíte DUnitX
  original usava RTTI estendida, que também enxerga propriedades public; por
  isso o total de propriedades pode ser menor que o da suíte original. }
var
  N1, N2: TACBrNFe;
  Cob: TCoberturaTypInfo;
  Esp, Obt, Rel, Falhas: TStringList;
  Ini: TMemIniFile;
  Arq: string;
  R: TResultadoComparacao;
begin
  Arq := PastaSaidaTeste('cobertura') + 'configuracoes.ini';
  DeleteFile(Arq);
  N1 := TACBrNFe.Create(nil);
  N2 := TACBrNFe.Create(nil);
  Cob := TCoberturaTypInfo.Create(IgnorarConfiguracoes, False);
  Esp := nil; Obt := nil;
  Rel := TStringList.Create;
  Falhas := TStringList.Create;
  try
    Cob.Preencher(N1.Configuracoes, 'Configuracoes');
    LogLinha(Format(ACBrStr('  [Cobertura Configuracoes] %d propriedades preenchidas; %d recusaram o valor (mantêm o padrão)'),
      [Cob.Preenchidas, Cob.FalhasAtribuicao.Count]));
    Esp := Cob.Listar(N1.Configuracoes, 'Configuracoes');

    Ini := CriarIniUTF8(Arq);
    try
      N1.Configuracoes.GravarIni(Ini);
      Ini.UpdateFile;                     // grava em disco
    finally
      Ini.Free;
    end;
    CheckTrue(FileExists(Arq), ACBrStr('INI não gravado'));

    Ini := CriarIniUTF8(Arq);   // relê do disco
    try
      N2.Configuracoes.LerIni(Ini);
    finally
      Ini.Free;
    end;
    Obt := Cob.Listar(N2.Configuracoes, 'Configuracoes');

    R := CompararListas(Esp, Obt, Rel, Falhas);
    Relatar('configuracoes_ini', R, Rel, Falhas);
    CheckTrue(R.Total > 50, 'Poucas propriedades encontradas via TypInfo: ' + IntToStr(R.Total));
    CheckEquals(0, R.Perdidas + R.Alteradas,
      Format(ACBrStr('%d de %d propriedades das Configurações não sobrevivem a GravarIni/LerIni:%s'),
        [R.Perdidas + R.Alteradas, R.Total, MensagemFalhas(Falhas)]));
  finally
    Falhas.Free; Rel.Free; Obt.Free; Esp.Free;
    Cob.Free; N2.Free; N1.Free;
  end;
end;

{$IFDEF DELPHI2010_UP}
{ ------------------------------------------------------------------ NFe }

function IgnorarNFe(const C: string): Boolean;
begin
  { Campos que definem/derivam da chave e campos que não são dados de entrada }
  Result :=
    (C = 'NFe.infNFe.ID') or (C = 'NFe.infNFe.Versao') or
    (C = 'NFe.Ide.cUF') or (C = 'NFe.Ide.modelo') or (C = 'NFe.Ide.serie') or
    (C = 'NFe.Ide.nNF') or (C = 'NFe.Ide.cNF') or (C = 'NFe.Ide.cDV') or
    (C = 'NFe.Ide.tpEmis') or (C = 'NFe.Ide.tpAmb') or (C = 'NFe.Ide.dEmi') or
    (C = 'NFe.Emit.CNPJCPF') or
    (Pos('NFe.signature.', C) = 1) or        // assinatura não faz parte do INI
    (Pos('NFe.infNFeSupl.', C) = 1) or       // QR-Code: recalculado ao assinar
    (Pos('NFe.procNFe.', C) = 1) or          // protocolo: saída da SEFAZ (coberto no fixture 06)
    // NFref: cada item é de UM tipo (refNFe | refNFeSig | refCTe | RefNF | RefNFP | RefECF);
    // coberto tipo a tipo em NFref_PorTipo
    ((Pos('NFe.Ide.NFref[', C) = 1) and (Pos('.refNFe', C) = 0)) or
    // gIBSCredPres/gCBSCredPres: vCredPres e vCredPresCondSus são choice no schema (TCredPres);
    // a cobertura preenche só vCredPres (ACBR-10380)
    ((Pos('.gCredPresOper.g', C) > 0) and (Pos('CredPres.vCredPresCondSus', C) > 0)) or
    // PISST/COFINSST: vBC + alíquota ou qBCProd + vAliqProd são choice no schema;
    // a cobertura preenche só o cálculo por alíquota (ACBR-10381)
    (((Pos('.Imposto.PISST.', C) > 0) or (Pos('.Imposto.COFINSST.', C) > 0)) and
     ((Pos('.qBCProd', C) > 0) or (Pos('.vAliqProd', C) > 0)));
end;

procedure TTestNFeCoberturaPropriedades.CoberturaNFe(const ACenario, AFormato: string);
{ Usa o XML oficial como referência do que é aplicável ao cenário:
    APLICÁVEL     = propriedade preservada em GerarXML -> LoadFromString
    NÃO APLICÁVEL = o XML também não a carrega (ex.: campos de ICMS de outro CST)
  O formato testado (INI/JSON) deve preservar TODAS as aplicáveis. }
var
  C: TCenarioNFe;
  N1, NX, N2: TACBrNFe;
  NF: NotaFiscal;
  Cob: TCoberturaRTTI;
  Esp, LX, LF, Rel, Falhas, Arquivo: TStringList;
  ArqDisco, Conteudo, Nome, E, VX, VF, Status: string;
  i, Aplic, Preserv, Perd, Alter, NaoAplic, SoNoFormato: Integer;
begin
  C := CenarioPorCodigo(ACenario);
  N1 := CriarACBrNFe(C.Modelo, nil, 'cobertura');
  NX := CriarACBrNFe(C.Modelo, nil, 'cobertura');
  N2 := CriarACBrNFe(C.Modelo, nil, 'cobertura');
  Cob := TCoberturaRTTI.Create(IgnorarNFe, True);   // só preenche o que ainda está vazio
  Esp := nil; LX := nil; LF := nil;
  Rel := TStringList.Create;
  Falhas := TStringList.Create;
  Arquivo := TStringList.Create;
  try
    NF := PreencherNFe(N1, C);
    Cob.Preencher(NF.NFe, 'NFe');
    NF.GerarXML;          // calcula chave/DV (GerarNFeIni exige chave válida)
    LogLinha(Format('  [Cobertura NFe %s/%s] %d propriedades preenchidas; chave %s',
      [ACenario, AFormato, Cob.Preenchidas, NF.NumID]));
    Esp := Cob.Listar(NF.NFe, 'NFe');

    // Referência: XML oficial
    NX.NotasFiscais.LoadFromString(NF.XMLOriginal);
    LX := Cob.Listar(NX.NotasFiscais.Items[0].NFe, 'NFe');
    LX.Sorted := True;

    // Formato testado: grava em disco e relê
    if AFormato = 'INI' then Conteudo := NF.GerarNFeIni else Conteudo := NF.GerarJSON;
    ArqDisco := PastaSaidaTeste('cobertura') + 'nfe_' + ACenario + '.' + LowerCase(AFormato);
    Arquivo.Text := Conteudo;
    Arquivo.SaveToFile(ArqDisco, TEncoding.UTF8);
    Arquivo.Clear;
    Arquivo.LoadFromFile(ArqDisco, TEncoding.UTF8);
    if AFormato = 'INI' then
      N2.NotasFiscais.LoadFromIni(Arquivo.Text)
    else
      N2.NotasFiscais.LoadFromJSON(Arquivo.Text);
    CheckEquals(1, N2.NotasFiscais.Count, ACBrStr('nota não carregada'));
    LF := Cob.Listar(N2.NotasFiscais.Items[0].NFe, 'NFe');
    LF.Sorted := True;

    Aplic := 0; Preserv := 0; Perd := 0; Alter := 0; NaoAplic := 0; SoNoFormato := 0;
    Rel.Add('status;propriedade;esperado;xml;' + LowerCase(AFormato));
    for i := 0 to Esp.Count - 1 do
    begin
      Nome := Esp.Names[i];
      E := Esp.ValueFromIndex[i];
      if LX.IndexOfName(Nome) >= 0 then VX := LX.Values[Nome] else VX := '<ausente>';
      if LF.IndexOfName(Nome) >= 0 then VF := LF.Values[Nome] else VF := '<ausente>';
      if VX <> E then
      begin
        if VF = E then
        begin
          Status := 'SO_NO_' + AFormato;   // o formato preserva algo que o XML não carrega
          Inc(SoNoFormato);
        end
        else
        begin
          Status := 'NAO_APLICAVEL';
          Inc(NaoAplic);
        end;
      end
      else
      begin
        Inc(Aplic);
        if VF = E then
        begin
          Status := 'PRESERVADA';
          Inc(Preserv);
        end
        else if (VF = '') or (VF = '0') or (VF = 'False') or (VF = '<ausente>') then
        begin
          Status := 'PERDIDA';
          Inc(Perd);
          Falhas.Add(Format('PERDIDA   %s: esperado "%s" obtido "%s"', [Nome, E, VF]));
        end
        else
        begin
          Status := 'ALTERADA';
          Inc(Alter);
          Falhas.Add(Format('ALTERADA  %s: esperado "%s" obtido "%s"', [Nome, E, VF]));
        end;
      end;
      Rel.Add(Status + ';' + Nome + ';' + E + ';' + VX + ';' + VF);
    end;

    Rel.SaveToFile(PastaSaidaTeste('cobertura') + 'nfe_' + LowerCase(AFormato) + '_' + ACenario + '.csv', TEncoding.UTF8);
    LogLinha(Format(ACBrStr('  [Cobertura NFe %s/%s] propriedades: %d | aplicáveis (no XML): %d | ') +
      ACBrStr('preservadas: %d | PERDIDAS: %d | ALTERADAS: %d | não aplicáveis: %d | só no %s: %d'),
      [ACenario, AFormato, Esp.Count, Aplic, Preserv, Perd, Alter, NaoAplic, AFormato, SoNoFormato]));
    for i := 0 to Falhas.Count - 1 do
      LogLinha('      ' + Falhas[i]);

    CheckTrue(Aplic > 250, ACBrStr('Poucas propriedades aplicáveis: ') + IntToStr(Aplic));
    CheckEquals(0, Perd + Alter,
      Format(ACBrStr('%s: %d de %d propriedades aplicáveis (preservadas pelo XML) não sobrevivem a Gerar/Load:%s'),
        [AFormato, Perd + Alter, Aplic, MensagemFalhas(Falhas)]));
  finally
    Arquivo.Free; Falhas.Free; Rel.Free; LF.Free; LX.Free; Esp.Free;
    Cob.Free; N2.Free; NX.Free; N1.Free;
  end;
end;

{$ENDIF}

{$IFDEF DELPHI2010_UP}
function ListarNFref(ANFe: TNFe): TStringList;
var
  Cob: TCoberturaRTTI;
begin
  // RTTI estendida: lista TODAS as propriedades do grupo NFref
  Cob := TCoberturaRTTI.Create(
    function(const C: string): Boolean
    begin
      // só o grupo NFref. "NFe.Ide" (pai) não pode ser ignorado, senão a varredura
      // não chega ao NFref e a lista sai vazia (falso positivo da suíte DUnitX original)
      Result := (C <> 'NFe.Ide') and (Pos('NFe.Ide.NFref', C) <> 1);
    end, False);
  try
    Result := Cob.Listar(ANFe, 'NFe');
  finally
    Cob.Free;
  end;
end;
{$ELSE}
function ListarNFref(ANFe: TNFe): TStringList;
{ Delphi 7 / FPC: as classes da NF-e não têm RTTI published; os campos de
  TNFrefCollectionItem (ACBrNFe.Classes) são listados explicitamente.
  Ao incluir campos novos nessas classes, atualize esta lista. }
var
  i: Integer;
  P: string;
begin
  Result := TStringList.Create;
  for i := 0 to ANFe.Ide.NFref.Count - 1 do
    with ANFe.Ide.NFref[i] do
    begin
      P := 'NFe.Ide.NFref[' + IntToStr(i) + '].';
      Result.Add(P + 'refNFe=' + refNFe);
      Result.Add(P + 'refNFeSig=' + refNFeSig);
      Result.Add(P + 'refCTe=' + refCTe);
      Result.Add(P + 'RefNF.cUF=' + IntToStr(RefNF.cUF));
      Result.Add(P + 'RefNF.AAMM=' + RefNF.AAMM);
      Result.Add(P + 'RefNF.CNPJ=' + RefNF.CNPJ);
      Result.Add(P + 'RefNF.modelo=' + IntToStr(RefNF.modelo));
      Result.Add(P + 'RefNF.serie=' + IntToStr(RefNF.serie));
      Result.Add(P + 'RefNF.nNF=' + IntToStr(RefNF.nNF));
      Result.Add(P + 'RefNFP.cUF=' + IntToStr(RefNFP.cUF));
      Result.Add(P + 'RefNFP.AAMM=' + RefNFP.AAMM);
      Result.Add(P + 'RefNFP.CNPJCPF=' + RefNFP.CNPJCPF);
      Result.Add(P + 'RefNFP.IE=' + RefNFP.IE);
      Result.Add(P + 'RefNFP.modelo=' + RefNFP.modelo);
      Result.Add(P + 'RefNFP.serie=' + IntToStr(RefNFP.serie));
      Result.Add(P + 'RefNFP.nNF=' + IntToStr(RefNFP.nNF));
      Result.Add(P + 'RefECF.modelo=' + IntToStr(Ord(RefECF.modelo)));
      Result.Add(P + 'RefECF.nECF=' + RefECF.nECF);
      Result.Add(P + 'RefECF.nCOO=' + RefECF.nCOO);
    end;
end;
{$ENDIF}

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo(const AFormato, ATipo: string);
{ Uma nota referenciada de cada tipo; compara todos os campos do NFref[0]
  depois de Gerar(INI|JSON) -> disco -> Load. Referência: XML. }
var
  N1, NX, N2: TACBrNFe;
  NF: NotaFiscal;
  Esp, LX, LF, Arq: TStringList;
  i: Integer;
  Nome, Dif, NaoXML: string;
  ArqDisco: string;
begin
  N1 := CriarACBrNFe(55, nil, 'cobertura');
  NX := CriarACBrNFe(55, nil, 'cobertura');
  N2 := CriarACBrNFe(55, nil, 'cobertura');
  Esp := nil; LX := nil; LF := nil;
  Arq := TStringList.Create;
  try
    NF := PreencherNFe(N1, CenarioPorCodigo('55_RTC_INT_NCF'));
    with NF.NFe.Ide.NFref.New do
      if ATipo = 'refNFe' then
        refNFe := '35261118760540000139550010000000011000000016'
      else if ATipo = 'refNFeSig' then
        refNFeSig := '35261118760540000139550010000000011000000016'
      else if ATipo = 'refCTe' then
        refCTe := '35261118760540000139570010000000011000000013'
      else if ATipo = 'RefNF' then
      begin
        RefNF.cUF := 35; RefNF.AAMM := '2611'; RefNF.CNPJ := '11222333000181';
        RefNF.modelo := 1; RefNF.serie := 2; RefNF.nNF := 123;
      end
      else if ATipo = 'RefNFP' then
      begin
        RefNFP.cUF := 35; RefNFP.AAMM := '2611'; RefNFP.CNPJCPF := '12345678909';
        RefNFP.IE := '687097034118'; RefNFP.modelo := '04'; RefNFP.serie := 3; RefNFP.nNF := 456;
      end
      else if ATipo = 'RefECF' then
      begin
        RefECF.modelo := ECFModRef2D; RefECF.nECF := '001'; RefECF.nCOO := '000123';
      end;
    NF.GerarXML;
    Esp := ListarNFref(NF.NFe);
    CheckTrue(Esp.Count > 0, ACBrStr('Nenhum campo do NFref foi listado'));

    NX.NotasFiscais.LoadFromString(NF.XMLOriginal);
    LX := ListarNFref(NX.NotasFiscais.Items[0].NFe);

    ArqDisco := PastaSaidaTeste('cobertura') + 'nfref_' + ATipo + '.' + LowerCase(AFormato);
    if AFormato = 'INI' then Arq.Text := NF.GerarNFeIni else Arq.Text := NF.GerarJSON;
    GravarLinhasUTF8(Arq, ArqDisco);
    LerLinhasUTF8(Arq, ArqDisco);
    if AFormato = 'INI' then
      N2.NotasFiscais.LoadFromIni(Arq.Text)
    else
      N2.NotasFiscais.LoadFromJSON(Arq.Text);
    LF := ListarNFref(N2.NotasFiscais.Items[0].NFe);

    Dif := ''; NaoXML := '';
    for i := 0 to Esp.Count - 1 do
    begin
      Nome := Esp.Names[i];
      if LX.Values[Nome] <> Esp.ValueFromIndex[i] then
        NaoXML := NaoXML + ' ' + Nome
      else if LF.Values[Nome] <> Esp.ValueFromIndex[i] then
        Dif := Dif + sLineBreak + Format('  %s: esperado "%s" obtido "%s"',
          [Nome, Esp.ValueFromIndex[i], LF.Values[Nome]]);
    end;
    LogLinha(Format('  [NFref %s/%s] %s', [AFormato, ATipo,
      IfThen(Dif = '', 'preservado', ACBrStr('DIVERGÊNCIAS:') + Dif)]));
    CheckEquals('', NaoXML, ACBrStr('XML não preservou:') + NaoXML);
    CheckEquals('', Dif, AFormato + ' perdeu a nota referenciada ' + ATipo + ':' + Dif);
  finally
    Arq.Free; LF.Free; LX.Free; Esp.Free;
    N2.Free; NX.Free; N1.Free;
  end;
end;

{$IFDEF DELPHI2010_UP}
procedure TTestNFeCoberturaPropriedades.NFe_GerarNFeIni_LoadFromIni_TodasPropriedades(const ACenario: string);
begin
  CoberturaNFe(ACenario, 'INI');
end;

procedure TTestNFeCoberturaPropriedades.NFe_GerarJSON_LoadFromJSON_TodasPropriedades(const ACenario: string);
begin
  CoberturaNFe(ACenario, 'JSON');
end;
{$ENDIF}

{ Casos parametrizados ([TestCase] da suite DUnitX) }

{$IFDEF DELPHI2010_UP}
procedure TTestNFeCoberturaPropriedades.NFe_GerarNFeIni_LoadFromIni_TodasPropriedades_55_RTC_IES_CF_ENT_RET;
begin
  NFe_GerarNFeIni_LoadFromIni_TodasPropriedades('55_RTC_IES_CF_ENT_RET');
end;

procedure TTestNFeCoberturaPropriedades.NFe_GerarNFeIni_LoadFromIni_TodasPropriedades_55_SemRTC_EXT_NCF;
begin
  NFe_GerarNFeIni_LoadFromIni_TodasPropriedades('55_SemRTC_EXT_NCF');
end;

procedure TTestNFeCoberturaPropriedades.NFe_GerarNFeIni_LoadFromIni_TodasPropriedades_65_RTC_INT_CF;
begin
  NFe_GerarNFeIni_LoadFromIni_TodasPropriedades('65_RTC_INT_CF');
end;

procedure TTestNFeCoberturaPropriedades.NFe_GerarJSON_LoadFromJSON_TodasPropriedades_55_RTC_IES_CF_ENT_RET;
begin
  NFe_GerarJSON_LoadFromJSON_TodasPropriedades('55_RTC_IES_CF_ENT_RET');
end;

procedure TTestNFeCoberturaPropriedades.NFe_GerarJSON_LoadFromJSON_TodasPropriedades_65_RTC_INT_CF;
begin
  NFe_GerarJSON_LoadFromJSON_TodasPropriedades('65_RTC_INT_CF');
end;
{$ENDIF}

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_INI_refNFe;
begin
  NFref_PorTipo('INI', 'refNFe');
end;

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_INI_refNFeSig;
begin
  NFref_PorTipo('INI', 'refNFeSig');
end;

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_INI_refCTe;
begin
  NFref_PorTipo('INI', 'refCTe');
end;

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_INI_RefNF;
begin
  NFref_PorTipo('INI', 'RefNF');
end;

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_INI_RefNFP;
begin
  NFref_PorTipo('INI', 'RefNFP');
end;

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_INI_RefECF;
begin
  NFref_PorTipo('INI', 'RefECF');
end;

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_JSON_refNFe;
begin
  NFref_PorTipo('JSON', 'refNFe');
end;

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_JSON_refNFeSig;
begin
  NFref_PorTipo('JSON', 'refNFeSig');
end;

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_JSON_refCTe;
begin
  NFref_PorTipo('JSON', 'refCTe');
end;

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_JSON_RefNF;
begin
  NFref_PorTipo('JSON', 'RefNF');
end;

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_JSON_RefNFP;
begin
  NFref_PorTipo('JSON', 'RefNFP');
end;

procedure TTestNFeCoberturaPropriedades.NFref_PorTipo_JSON_RefECF;
begin
  NFref_PorTipo('JSON', 'RefECF');
end;

initialization
  _RegisterTest('ACBrNFe.Atualizados', TTestNFeCoberturaPropriedades);

end.
