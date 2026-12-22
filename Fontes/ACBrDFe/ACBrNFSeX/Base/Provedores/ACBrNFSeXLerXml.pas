{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2020 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Italo Giurizzato Junior                         }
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

{$I ACBr.inc}

unit ACBrNFSeXLerXml;

interface

uses
  SysUtils, Classes, IniFiles, types,
  ACBrBase,
  ACBrXmlBase,
  ACBrDFe.Conversao,
  ACBrXmlReader,
  ACBrXmlDocument,
  ACBrNFSeXInterface,
  ACBrNFSeXClass,
  ACBrNFSeXConversao;

type
  { TNFSeRClass }

  TNFSeRClass = class(TACBrXmlReader)
  private
    FNFSe: TNFSe;
    FProvedor: TnfseProvedor;
    FtpXML: TtpXML;
    FAmbiente: TACBrTipoAmbiente;
    FIniParams: TMemIniFile;
    FParamsTab: TStrings;
    FIniParamsTab: TMemIniFile;

    procedure SetParamsTab(const Value: TStrings);
  protected
    FpAOwner: IACBrNFSeXProvider;
    FpQuebradeLinha: string;
    FpIniParamsTabCarregado: Boolean;
    FpVersaoNT: TVersaoNTPadraoNacional;

    procedure Configuracao; virtual;

    function NormatizarItemListaServico(const Codigo: string): string;
    function ItemListaServicoDescricao(const Codigo: string): string;
    function TipodeXMLLeitura(const aArquivo: string): TtpXML; virtual;
    function NormatizarXml(const aXml: string): string; virtual;
    function NormatizarAliquota(const Aliquota: Double): Double;
    function LerLinkURL: string;
    function ObterNomeMunicipioUF(ACodigoMunicipio: Integer; var xUF: string): string;
    function LerParamsTabIniServicos: AnsiString;
    function LerParamsTabInterno: AnsiString;
    function LerDescricaoServico(const ACodigo: string): string;
    function NormatizarCodigoMunicipio(const Codigo: string): string;

    function ExtrairLista(const ADiscriminacao: string): string;
    procedure VerificarSeConteudoEhLista(const aDiscriminacao: string);
    procedure LerListaJson(const aDiscriminacao: string);
    procedure LerListaTabulada(const aDiscriminacao: string);
    procedure AlimentarListaComDadosServicoValores;

    procedure LerParamsTabIni(ApenasSeNaoLido: Boolean);
    procedure LerParamsTab;

    // Reforma Tributária
    procedure LerXMLIBSCBSDPS(const ANode: TACBrXmlNode; IBSCBS: TIBSCBSDPS); virtual;
    procedure LerXMLgRefNFSe(const ANode: TACBrXmlNode); virtual;

    procedure LerXMLDestinatario(const ANode: TACBrXmlNode; Dest: TDadosdaPessoa); virtual;
    procedure LerXMLEnderecoDestinatario(const ANode: TACBrXmlNode; ender: Tender); virtual;
    procedure LerXMLEnderecoNacionalDestinatario(const ANode: TACBrXmlNode; endNac: TendNac);
    procedure LerXMLEnderecoExteriorDestinatario(const ANode: TACBrXmlNode; endExt: TendExt);

    procedure LerXMLImovel(const ANode: TACBrXmlNode; Imovel: TDadosimovel); virtual;
    procedure LerXMLEnderecoNacionalImovel(const ANode: TACBrXmlNode; ender: TenderImovel); virtual;
    procedure LerXMLEnderecoExteriorImovel(const ANode: TACBrXmlNode; endExt: TendExt);

    procedure LerXMLIBSCBSValores(const ANode: TACBrXmlNode; valores: Tvalorestrib); virtual;
    procedure LerXMLgReeRepRes(const ANode: TACBrXmlNode; gReeRepRes: TgReeRepRes); virtual;
    procedure LerXMLdFeNacional(const ANode: TACBrXmlNode; dFeNacional: TdFeNacional); virtual;
    procedure LerXMLdocFiscalOutro(const ANode: TACBrXmlNode; docFiscalOutro: TdocFiscalOutro); virtual;
    procedure LerXMLdocOutro(const ANode: TACBrXmlNode; docOutro: TdocOutro); virtual;
    procedure LerXMLfornec(const ANode: TACBrXmlNode; fornec: Tfornec); virtual;

    procedure LerXMLTributos(const ANode: TACBrXmlNode; trib: Ttrib); virtual;
    procedure LerXMLgIBSCBS(const ANode: TACBrXmlNode; gIBSCBS: TgIBSCBS); virtual;
    procedure LerXMLgTribRegular(const ANode: TACBrXmlNode; gTribRegular: TgTribRegular); virtual;
    procedure LerXMLgDif(const ANode: TACBrXmlNode; gDif: TgDif); virtual;

    procedure LerXMLIBSCBSNFSe(const ANode: TACBrXmlNode; IBSCBS: TIBSCBSNfse);
    procedure LerXMLValoresIBSCBSNFSe(const ANode: TACBrXmlNode; valores: TvaloresIBSCBS);
    procedure LerXMLUF(const ANode: TACBrXmlNode; uf: TUF);
    procedure LerXMLMun(const ANode: TACBrXmlNode; mun: TMun);
    procedure LerXMLFed(const ANode: TACBrXmlNode; Fed: TFed);

    procedure LerXMLTotCIBS(const ANode: TACBrXmlNode; totCIBS: TtotCIBS);
    procedure LerXMLgTribRegularNFSe(const ANode: TACBrXmlNode; gTribRegular: TgTribRegularNFSe);
    procedure LerXMLgTribCompraGov(const ANode: TACBrXmlNode; gTribCompraGov: TgTribCompraGov);

    procedure LerXMLTotgIBS(const ANode: TACBrXmlNode; gIBS: TgIBS);
    procedure LerXMLgIBSCredPres(const ANode: TACBrXmlNode; gIBSCredPres: TgIBSCredPres);

    procedure LerXMLTotgIBSUFTot(const ANode: TACBrXmlNode; gIBSUFTot: TgIBSUFTot);
    procedure LerXMLTotgIBSMunTot(const ANode: TACBrXmlNode; gIBSMunTot: TgIBSMunTot);

    procedure LerXMLTotgCBS(const ANode: TACBrXmlNode; gCBS: TgCBS);
    procedure LerXMLgCBSCredPres(const ANode: TACBrXmlNode; gCBSCredPres: TgCBSCredPres);

    procedure LerXMLpgtoVinc(const ANode: TACBrXmlNode; gpgtoVinc: TgPgtoVinc);
    procedure LerXMLpgto(const ANode: TACBrXmlNode; pgto: TpgtoCollection);
  public
    constructor Create(AOwner: IACBrNFSeXProvider);
    destructor Destroy; override;

    function LerXml: Boolean; Override;
    function LerIni: Boolean; virtual;

    procedure LerCampoLink;

    property NFSe: TNFSe             read FNFSe     write FNFSe;
    property Provedor: TnfseProvedor read FProvedor write FProvedor;
    property tpXML: TtpXML           read FtpXML    write FtpXML;
    property Ambiente: TACBrTipoAmbiente read FAmbiente write FAmbiente default taHomologacao;
    property IniParams: TMemIniFile read FIniParams write FIniParams;
    property ParamsTab: TStrings read FParamsTab write SetParamsTab;
  end;

implementation

uses
  synautil,
  StrUtils, StrUtilsEx,
  ACBrNFSeX,
  ACBrJSON,
  ACBrNFSeX.LerIni,
  ACBrUtil.Strings,
  ACBrUtil.XMLHTML,
  ACBrUtil.FilesIO,
  ACBrUtil.DateTime,
  ACBrUtil.Base,
  ACBrDFeException,
  ACBrDFeUtil;

{ TNFSeRClass }

procedure TNFSeRClass.Configuracao;
begin
  FpQuebradeLinha := FpAOwner.ConfigGeral.QuebradeLinha;

  FpAOwner.ConfigGeral.ImprimirLocalPrestServ := not FpAOwner.ConfigGeral.Params.TemParametro('NaoImprimirLocalPrestServ');
end;

constructor TNFSeRClass.Create(AOwner: IACBrNFSeXProvider);
begin
  FpAOwner := AOwner;
  FParamsTab := TStringList.Create;

  FIniParamsTab := TMemIniFile.Create('');
  FpIniParamsTabCarregado := False;

  Configuracao;
end;

destructor TNFSeRClass.Destroy;
begin
  FParamsTab.Free;
  FIniParamsTab.Free;
  inherited;
end;

function TNFSeRClass.ItemListaServicoDescricao(const Codigo: string): string;
var
  xCodigo: string;
begin
  xCodigo := OnlyNumber(Codigo);

  if FpAOwner.ConfigGeral.TabServicosExt then
    Result := ObterDescricaoServico(xCodigo)
  else
    Result := LerDescricaoServico(xCodigo);
end;

function TNFSeRClass.LerXml: Boolean;
begin
  Result := False;
  raise EACBrDFeException.Create(ClassName + '.LerXml, não implementado');
end;

function TNFSeRClass.NormatizarAliquota(const Aliquota: Double): Double;
begin
  if Aliquota < 1 then
    Result := Aliquota * 100
  else
    Result := Aliquota;
end;

function TNFSeRClass.NormatizarCodigoMunicipio(const Codigo: string): string;
begin
  if length(Codigo) < 7 then
    Result := Copy(Codigo, 1, 2) +
        FormatFloat('00000', StrToIntDef(Copy(Codigo, 3, 5), 0))
  else
    Result := Codigo;
end;

function TNFSeRClass.NormatizarItemListaServico(const Codigo: string): string;
var
  Item: Integer;
  xCodigo, lResultProprio, lResultNacional: string;
begin
  Result := Codigo;

  if Length(Codigo) <= 5 then
  begin
    xCodigo := Codigo;

    Item := StrToIntDef(OnlyNumber(xCodigo), 0);
    if Item < 100 then
      Item := Item * 100 + 1;

    xCodigo := FormatFloat('0000', Item);

    lResultProprio := Copy(xCodigo, 1, 2) + '.' + Copy(xCodigo, 3, 2);

    xCodigo := PadLeft(IntToStr(Item), 6, '0');
    lResultNacional := Copy(xCodigo, 1, 2) + '.' + Copy(xCodigo, 3, 2) + '.' + Copy(xCodigo, 5, 2);

    if ItemListaServicoDescricao(lResultNacional) <> '' then
      Result := lResultNacional
    else
      Result := lResultProprio;
  end;
end;

function TNFSeRClass.NormatizarXml(const aXml: string): string;
begin
  Result := aXml;
end;

function TNFSeRClass.ObterNomeMunicipioUF(ACodigoMunicipio: Integer; var xUF: string): string;
var
  CodIBGE: string;
begin
  CodIBGE := IntToStr(ACodigoMunicipio);

  xUF := IniParams.ReadString(CodIBGE, 'UF', '');
  Result := IniParams.ReadString(CodIBGE, 'Nome', '');
end;

procedure TNFSeRClass.SetParamsTab(const Value: TStrings);
begin
  FParamsTab.Assign(Value);
end;

function TNFSeRClass.TipodeXMLLeitura(const aArquivo: string): TtpXML;
var
  aXML: string;
begin
  aXML := RemoverPrefixosDesnecessarios(aArquivo);

  if (Pos('/infnfse>', LowerCase(aXML)) > 0) or
     (Pos('/identificacaonfse>', LowerCase(aXML)) > 0) then
    Result := txmlNFSe
  else
    Result := txmlRPS;
end;

function TNFSeRClass.ExtrairLista(const ADiscriminacao: string): string;
var
  I, LContador: Integer;
  LInicio, LFim: Integer;
  LCaractereInicial, LCaractereFinal: Char;
begin
  Result := EmptyStr;

  if ADiscriminacao = EmptyStr then
    Exit;

  LInicio := 0;
  LCaractereInicial := ' ';
  LCaractereFinal := ' ';

  for I := 1 to Length(ADiscriminacao) do
  begin
    if ADiscriminacao[I] in ['{', '['] then
    begin
      LInicio := I;
      LCaractereInicial := ADiscriminacao[I];
      if LCaractereInicial = '{' then
        LCaractereFinal := '}'
      else
        LCaractereFinal := ']';
      Break;
    end;
  end;

  if LInicio = 0 then
  begin
    Result := ADiscriminacao;
    Exit;
  end;

  LContador := 1;
  LFim := LInicio + 1;
  while (LFim <= Length(ADiscriminacao)) and (LContador > 0) do
  begin
    if ADiscriminacao[LFim] = LCaractereInicial then
      Inc(LContador)
    else if ADiscriminacao[LFim] = LCaractereFinal then
      Dec(LContador);
    Inc(LFim);
  end;

  if LContador = 0 then
    Result := Copy(ADiscriminacao, LInicio, LFim - LInicio)
  else
    Result := ADiscriminacao;
end;

procedure TNFSeRClass.VerificarSeConteudoEhLista(const aDiscriminacao: string);
var
  LDiscriminacao: string;
begin
  FpAOwner.ConfigGeral.DetalharServico := False;

  LDiscriminacao := ExtrairLista(aDiscriminacao);
  if (Pos('[', LDiscriminacao) > 0) and (Pos(']', LDiscriminacao) > 0) and
     (Pos('{', LDiscriminacao) > 0) and (Pos('}', LDiscriminacao) > 0) then
  begin
    FpAOwner.ConfigGeral.DetalharServico := True;
    // Limpa a lista para evitar duplicidade ao fazer a leitura do XML com o
    // componente já carregado.
    NFSe.Servico.ItemServico.Clear;

    if Pos('":', LDiscriminacao) > 0 then
      LerListaJson(LDiscriminacao)
    else
      LerListaTabulada(LDiscriminacao);

//    AlimentarListaComDadosServicoValores;
  end;
end;

function TNFSeRClass.LerLinkURL: string;
var
  LinkNFSeParam: TLinkNFSeParam;
begin
  LinkNFSeParam := TLinkNFSeParam.Create;
  try
    LinkNFSeParam.Ambiente := Integer(FpAOwner.ConfigGeral.Ambiente);
    LinkNFSeParam.ProLinkURL := FpAOwner.ConfigWebServices.Producao.LinkURL;
    LinkNFSeParam.HomLinkURL := FpAOwner.ConfigWebServices.Homologacao.LinkURL;
    LinkNFSeParam.xMunicipio := FpAOwner.ConfigGeral.xMunicipio;

    Result := NFSe.LinkNFSe(LinkNFSeParam);
  finally
    LinkNFSeParam.Free;
  end;
end;

procedure TNFSeRClass.LerListaJson(const aDiscriminacao: string);
var
  xItemServico, xDiscriminacao: string;
  json, jsonItem: TACBrJsonObject;
  i: Integer;
begin
  xDiscriminacao := '{"a": ' + aDiscriminacao + '}';
  Json := TACBrJsonObject.Parse(xDiscriminacao);

  for i := 0 to json.AsJSONArray['a'].Count -1 do
  begin
    jsonItem := json.AsJSONArray['a'].ItemAsJSONObject[i];

    with NFSe.Servico.ItemServico.New do
    begin
      xItemServico := jsonItem.AsString['ItemServico'];

      if xItemServico = '' then
        xItemServico := NFSe.Servico.ItemListaServico;

      ItemListaServico := NormatizarItemListaServico(xItemServico);
      xItemListaServico := ItemListaServicoDescricao(ItemListaServico);
      Descricao := jsonItem.AsString['Descricao'];
      Quantidade := jsonItem.AsCurrency['Quantidade'];
      ValorUnitario := jsonItem.AsCurrency['ValorUnitario'];
      ValorTotal := jsonItem.AsCurrency['ValorServico'];
      BaseCalculo := jsonItem.AsCurrency['ValorBaseCalculo'];
      Aliquota := jsonItem.AsCurrency['Aliquota'];
      ValorISS := jsonItem.AsCurrency['ValorISS'];

      if ValorTotal = 0 then
        ValorTotal := ValorUnitario * Quantidade;

      if BaseCalculo = 0 then
        BaseCalculo := ValorTotal;

      ValorBCINSS := BaseCalculo;

      if ValorISS = 0 then
        ValorISS := BaseCalculo * Aliquota/100;
    end;
  end;
end;

procedure TNFSeRClass.LerListaTabulada(const aDiscriminacao: string);
var
  xDiscriminacao, xDescricao, xItemServico: string;
  fQuantidade, fValorUnitario, fValorServico, fValorBC, fAliquota,
  fValorISS: Double;
  i, j, Idx: Integer;

  function ExtraiValorCampo(aCampo: string; aCampoNumerico: Boolean): string;
  begin
    i := PosEx(aCampo, xDiscriminacao, j) + Length(aCampo) + 1;

    if i = Length(aCampo) + 1 then
      Result := ''
    else
    begin
      j := PosEx(']', xDiscriminacao, i);
      Result := Copy(xDiscriminacao, i, j-i);

      if aCampoNumerico then
        Result := StringReplace(Result, '.', ',', [rfReplaceAll])
    end;
  end;
begin
  xDiscriminacao := aDiscriminacao;

  if Pos('{[[Descricao={[[Descricao=', xDiscriminacao) > 0 then
    xDiscriminacao := StringReplace(xDiscriminacao, '{[[Descricao={[[Descricao=',
                       '{[[Descricao=', [rfReplaceAll]);

  Idx := Pos(']]}][', xDiscriminacao);
  if Idx > 0 then
    xDiscriminacao := Copy(xDiscriminacao, 1, Idx + 2);

  J := 1;

  while true do
  begin
    xDescricao := ExtraiValorCampo('Descricao', False);

    if xDescricao = '' then
      Break;

    xItemServico := ExtraiValorCampo('ItemServico', False);

    if xItemServico = '' then
      xItemServico := NFSe.Servico.ItemListaServico;

    fQuantidade := StringToFloatDef(ExtraiValorCampo('Quantidade', True), 0);
    fValorUnitario := StringToFloatDef(ExtraiValorCampo('ValorUnitario', True), 0);
    fValorServico := StringToFloatDef(ExtraiValorCampo('ValorServico', True), 0);
    fValorBC := StringToFloatDef(ExtraiValorCampo('ValorBaseCalculo', True), 0);
    fAliquota := StringToFloatDef(ExtraiValorCampo('Aliquota', True), 0);
    fValorISS := StringToFloatDef(ExtraiValorCampo('ValorISS', True), 0);

    with NFSe.Servico.ItemServico.New do
    begin
      Descricao := xDescricao;
      ItemListaServico := NormatizarItemListaServico(xItemServico);
      xItemListaServico := ItemListaServicoDescricao(ItemListaServico);
      Quantidade := fQuantidade;
      ValorUnitario := fValorUnitario;
      ValorTotal := fValorServico;
      Aliquota := fAliquota;
      ValorISS := fValorISS;

      if ValorTotal = 0 then
        ValorTotal := ValorUnitario * Quantidade;

      if fValorBC = 0 then
        fValorBC := ValorTotal;

      ValorBCINSS := fValorBC;
      BaseCalculo := fValorBC;

      if ValorISS = 0 then
        ValorISS := BaseCalculo * Aliquota/100;
    end;
  end;
end;

procedure TNFSeRClass.AlimentarListaComDadosServicoValores;
begin
  // Servico
  NFSe.Servico.ItemServico[0].CodigoMunicipio := StrToIntDef(NFSe.Servico.CodigoMunicipio, 0);
  NFSe.Servico.ItemServico[0].CodigoPais := NFSe.Servico.CodigoPais;
  NFSe.Servico.ItemServico[0].ItemListaServico := NFSe.Servico.ItemListaServico;
  NFSe.Servico.ItemServico[0].xItemListaServico := NFSe.Servico.xItemListaServico;
  NFSe.Servico.ItemServico[0].CodigoServicoNacional := NFSe.Servico.CodigoServicoNacional;
  NFSe.Servico.ItemServico[0].CodigoTributacaoNacional := NFSe.Servico.CodigoTributacaoNacional;
  NFSe.Servico.ItemServico[0].CodigoTributacaoMunicipio := NFSe.Servico.CodigoTributacaoMunicipio;
  NFSe.Servico.ItemServico[0].xCodigoTributacaoMunicipio := NFSe.Servico.xCodigoTributacaoMunicipio;
  NFSe.Servico.ItemServico[0].CodigoNBS := NFSe.Servico.CodigoNBS;
  NFSe.Servico.ItemServico[0].xNBS := NFSe.infNFSe.xNBS;
  NFSe.Servico.ItemServico[0].CodigoInterContr := NFSe.Servico.CodigoInterContr;
  NFSe.Servico.ItemServico[0].CodigoCnae := NFSe.Servico.CodigoCnae;
  NFSe.Servico.ItemServico[0].ExigibilidadeISS := NFSe.Servico.ExigibilidadeISS;
  NFSe.Servico.ItemServico[0].IdentifNaoExigibilidade := NFSe.Servico.IdentifNaoExigibilidade;
  NFSe.Servico.ItemServico[0].MunicipioIncidencia := NFSe.Servico.MunicipioIncidencia;
  NFSe.Servico.ItemServico[0].xMunicipioIncidencia := NFSe.Servico.xMunicipioIncidencia;
  NFSe.Servico.ItemServico[0].NumeroProcesso := NFSe.Servico.NumeroProcesso;
  NFSe.Servico.ItemServico[0].ResponsavelRetencao := NFSe.Servico.ResponsavelRetencao;
  NFSe.Servico.ItemServico[0].TipoLancamento := NFSe.Servico.TipoLancamento;

  if NFSe.Servico.ValorTotalRecebido > 0 then
  NFSe.Servico.ItemServico[0].ValorRecebido := NFSe.Servico.ValorTotalRecebido;

  if NFSe.Servico.Valores.ValorRecebido > 0 then
  NFSe.Servico.ItemServico[0].ValorRecebido := NFSe.Servico.Valores.ValorRecebido;

  NFSe.Servico.ItemServico[0].PercentualCargaTributaria := 0;

  if NFSe.PercentualCargaTributaria > 0 then
    NFSe.Servico.ItemServico[0].PercentualCargaTributaria := NFSe.PercentualCargaTributaria;

  if NFSe.Servico.PercentualCargaTributaria > 0 then
    NFSe.Servico.ItemServico[0].PercentualCargaTributaria := NFSe.Servico.PercentualCargaTributaria;

  NFSe.Servico.ItemServico[0].ValorCargaTributaria := 0;

  if NFSe.ValorCargaTributaria > 0 then
  NFSe.Servico.ItemServico[0].ValorCargaTributaria := NFSe.ValorCargaTributaria;

  if NFSe.Servico.ValorCargaTributaria > 0 then
  NFSe.Servico.ItemServico[0].ValorCargaTributaria := NFSe.Servico.ValorCargaTributaria;

  NFSe.Servico.ItemServico[0].FonteCargaTributaria := NFSe.Servico.FonteCargaTributaria;

  NFSe.Servico.ItemServico[0].Operacao := NFSe.Servico.Operacao;
  NFSe.Servico.ItemServico[0].Tributacao := NFSe.Servico.Tributacao;
  NFSe.Servico.ItemServico[0].CFPS := NFSe.Servico.CFPS;

  NFSe.Servico.ItemServico[0].Endereco.Bairro := NFSe.Servico.Endereco.Bairro;
  NFSe.Servico.ItemServico[0].Endereco.CEP := NFSe.Servico.Endereco.CEP;
  NFSe.Servico.ItemServico[0].Endereco.xMunicipio := NFSe.Servico.Endereco.xMunicipio;
  NFSe.Servico.ItemServico[0].Endereco.Complemento := NFSe.Servico.Endereco.Complemento;
  NFSe.Servico.ItemServico[0].Endereco.Endereco := NFSe.Servico.Endereco.Endereco;
  NFSe.Servico.ItemServico[0].Endereco.Numero := NFSe.Servico.Endereco.Numero;
  NFSe.Servico.ItemServico[0].Endereco.xPais := NFSe.Servico.Endereco.xPais;
  NFSe.Servico.ItemServico[0].Endereco.UF := NFSe.Servico.Endereco.UF;

  NFSe.Servico.ItemServico[0].ResponsavelRetencao := NFSe.Servico.ResponsavelRetencao;
  NFSe.Servico.ItemServico[0].LocalPrestacao := NFSe.Servico.LocalPrestacao;
  NFSe.Servico.ItemServico[0].PrestadoEmViasPublicas := NFSe.Servico.PrestadoEmViasPublicas;

  NFSe.Servico.ItemServico[0].InfAdicional := NFSe.Servico.InfAdicional;
  NFSe.Servico.ItemServico[0].xFormaPagamento := NFSe.Servico.xFormaPagamento;
  NFSe.Servico.ItemServico[0].cClassTrib := NFSe.Servico.cClassTrib;
  NFSe.Servico.ItemServico[0].INDOP := NFSe.Servico.INDOP;

  // Valores
  NFSe.Servico.ItemServico[0].ValorTotal := NFSe.Servico.Valores.ValorServicos;
  NFSe.Servico.ItemServico[0].Aliquota := NFSe.Servico.Valores.Aliquota;
  NFSe.Servico.ItemServico[0].AliquotaSN := NFSe.Servico.Valores.AliquotaSN;
  NFSe.Servico.ItemServico[0].AliqDeducoes := NFSe.Servico.Valores.AliquotaDeducoes;
  NFSe.Servico.ItemServico[0].AliqRetPIS := NFSe.Servico.Valores.AliquotaPis;
  NFSe.Servico.ItemServico[0].AliqRetCOFINS := NFSe.Servico.Valores.AliquotaCofins;
  NFSe.Servico.ItemServico[0].AliqRetINSS := NFSe.Servico.Valores.AliquotaInss;
  NFSe.Servico.ItemServico[0].AliqRetIRRF := NFSe.Servico.Valores.AliquotaIr;
  NFSe.Servico.ItemServico[0].AliqRetCSLL := NFSe.Servico.Valores.AliquotaCsll;
  NFSe.Servico.ItemServico[0].AliqRetCPP := NFSe.Servico.Valores.AliquotaCpp;

  NFSe.Servico.ItemServico[0].RetidoCSLL := NFSe.Servico.Valores.RetidoCSLL;
  NFSe.Servico.ItemServico[0].RetidoPIS := NFSe.Servico.Valores.RetidoPIS;
  NFSe.Servico.ItemServico[0].RetidoCOFINS := NFSe.Servico.Valores.RetidoCOFINS;
  NFSe.Servico.ItemServico[0].RetidoINSS := NFSe.Servico.Valores.RetidoINSS;
  NFSe.Servico.ItemServico[0].RetidoIRRF := NFSe.Servico.Valores.RetidoIR;
  NFSe.Servico.ItemServico[0].RetidoCPP := NFSe.Servico.Valores.RetidoCPP;

  NFSe.Servico.ItemServico[0].ValorRecebido := NFSe.Servico.Valores.ValorRecebido;
  NFSe.Servico.ItemServico[0].DescontoIncondicionado := NFSe.Servico.Valores.DescontoIncondicionado;
  NFSe.Servico.ItemServico[0].DescontoCondicionado := NFSe.Servico.Valores.DescontoCondicionado;
  NFSe.Servico.ItemServico[0].ValorDeducoes := NFSe.Servico.Valores.ValorDeducoes;
  NFSe.Servico.ItemServico[0].xJustDeducao := NFSe.Servico.Valores.JustificativaDeducao;
  NFSe.Servico.ItemServico[0].ValorBCPIS := NFSe.Servico.Valores.BaseCalculoPisCofins;
  NFSe.Servico.ItemServico[0].ValorBCCOFINS := NFSe.Servico.Valores.BaseCalculoPisCofins;
  NFSe.Servico.ItemServico[0].ValorPis := NFSe.Servico.Valores.ValorPis;
  NFSe.Servico.ItemServico[0].ValorCofins := NFSe.Servico.Valores.ValorCofins;
  NFSe.Servico.ItemServico[0].ValorInss := NFSe.Servico.Valores.ValorInss;
  NFSe.Servico.ItemServico[0].ValorIRRF := NFSe.Servico.Valores.ValorIr;
  NFSe.Servico.ItemServico[0].ValorCsll := NFSe.Servico.Valores.ValorCsll;
  NFSe.Servico.ItemServico[0].ISSRetido := NFSe.Servico.Valores.ISSRetido;
  NFSe.Servico.ItemServico[0].ValorCpp := NFSe.Servico.Valores.ValorCpp;
  NFSe.Servico.ItemServico[0].OutrasRetencoes := NFSe.Servico.Valores.valorOutrasRetencoes;
  NFSe.Servico.ItemServico[0].DescricaoOutrasRetencoes := NFSe.Servico.Valores.DescricaoOutrasRetencoes;
  NFSe.Servico.ItemServico[0].OutrosDescontos := NFSe.Servico.Valores.OutrosDescontos;
  NFSe.Servico.ItemServico[0].ValorRepasse := NFSe.Servico.Valores.ValorRepasse;
  NFSe.Servico.ItemServico[0].ValorIssRetido := NFSe.Servico.Valores.ValorIssRetido;
  NFSe.Servico.ItemServico[0].ValorLiquidoNfse := NFSe.Servico.Valores.ValorLiquidoNfse;
  NFSe.Servico.ItemServico[0].ValorTributavel := NFSe.Servico.Valores.ValorTotalTributos;
  NFSe.Servico.ItemServico[0].IrrfIndenizacao := NFSe.Servico.Valores.IrrfIndenizacao;
  NFSe.Servico.ItemServico[0].RetencoesFederais := NFSe.Servico.Valores.RetencoesFederais;
  NFSe.Servico.ItemServico[0].ValorIPI := NFSe.Servico.Valores.ValorIPI;
  NFSe.Servico.ItemServico[0].ValorInicialCobrado := NFSe.Servico.Valores.ValorInicialCobrado;
  NFSe.Servico.ItemServico[0].ValorFinalCobrado := NFSe.Servico.Valores.ValorFinalCobrado;
  NFSe.Servico.ItemServico[0].totalAproxTribServ := NFSe.Servico.Valores.totalAproxTrib;
end;

procedure TNFSeRClass.LerParamsTab;
var
  ConteudoParams: AnsiString;
begin
  ConteudoParams := LerParamsTabIniServicos;

  if ConteudoParams = '' then
    ConteudoParams := LerParamsTabInterno;

  FParamsTab.Text := ConteudoParams;
end;

procedure TNFSeRClass.LerParamsTabIni(ApenasSeNaoLido: Boolean);
begin
  if ApenasSeNaoLido and FpIniParamsTabCarregado then
    exit;

  if ParamsTab.Count = 0 then
    LerParamsTab;

  FIniParamsTab.SetStrings(ParamsTab);
  FpIniParamsTabCarregado := True;
end;

function TNFSeRClass.LerParamsTabIniServicos: AnsiString;
var
  ArqIni: String;
  FS: TFileStream;
begin
  Result := '';
  ArqIni := Trim(FpAOwner.ConfigGeral.IniTabServicos);

  if (ArqIni <> '') and FileExists(ArqIni) then
  begin
    FS := TFileStream.Create(ArqIni, fmOpenRead or fmShareDenyNone);  // Thread Safe
    try
      FS.Position := 0;
      Result := ReadStrFromStream(FS, FS.Size);
    finally
      FS.Free;
    end;
  end;
end;

function TNFSeRClass.LerParamsTabInterno: AnsiString;
var
  RS: TResourceStream;
begin
  Result := '';

  RS := TResourceStream.Create(HInstance, 'TabServicos', RT_RCDATA);
  try
    RS.Position := 0;
    Result := ReadStrFromStream(RS, RS.Size);
  finally
    RS.Free;
  end;
end;

function TNFSeRClass.LerDescricaoServico(const ACodigo: string): string;
begin
  FIniParamsTab.SetStrings(ParamsTab);

  Result := ACBrStr(FIniParamsTab.ReadString(OnlyNumber(ACodigo), 'Descricao', ''));
end;

procedure TNFSeRClass.LerCampoLink;
var
  Link: string;
  i: Integer;

function ExtrairURL(PosIni: Integer; Texto: string): string;
var
  j: Integer;
  Url: string;
begin
  Url := '';
  j := PosIni;

  while (j <= Length(Texto)) and (Texto[j] <> ' ') do
  begin
    Url := Url + Texto[j];
    Inc(j);
  end;

  Result := Url;
end;

begin
  if NFSe.Link = '' then
  begin
    Link := '';

    i := pos('http://', LowerCase(NFSe.OutrasInformacoes));

    if i > 0 then
      Link := ExtrairURL(i, NFSe.OutrasInformacoes)
    else
    begin
      i := pos('https://', LowerCase(NFSe.OutrasInformacoes));

      if i > 0 then
        Link := ExtrairURL(i, NFSe.OutrasInformacoes);
    end;

    if Link = '' then
      Link := LerLinkURL;

    NFSe.Link := Trim(Link);
  end;
end;

function TNFSeRClass.LerIni: Boolean;
var
  Ok: Boolean;
  RIni: TNFSeIniReader;
begin
  // Usar o FpAOwner em vez de  FProvider
  if FpAOwner.ConfigGeral.Ambiente = taProducao then
    FpVersaoNT := StrToVersaoNTPadraoNacional(Ok, FpAOwner.ConfigWebServices.Producao.VersaoNT)
  else
    FpVersaoNT := StrToVersaoNTPadraoNacional(Ok, FpAOwner.ConfigWebServices.Homologacao.VersaoNT);

  RIni := TNFSeIniReader.Create(NFSe, FpAOwner);

  try
    RIni.IniParams := IniParams;

    RIni.LerArquivoIni(Arquivo);

    NFSe := RIni.NFSe;
  finally
    RIni.Free;
  end;

  Result := True;
end;

// Reforma Tributária
procedure TNFSeRClass.LerXMLIBSCBSDPS(const ANode: TACBrXmlNode;
  IBSCBS: TIBSCBSDPS);
var
  ANodeAux: TACBrXmlNode;
  ANodes: TACBrXmlNodeArray;
  i: Integer;
  aValor: string;
begin
  if not Assigned(ANode) then Exit;

  if FpVersaoNT = ntPNNenhuma then
  begin
    aValor := ObterConteudo(ANode.Childrens.FindAnyNs('finNFSe'), tcStr);
    if aValor <> '' then
      IBSCBS.finNFSe := StrTofinNFSe(aValor);
  end;

  IBSCBS.indFinal := StrToindFinal(ObterConteudo(ANode.Childrens.FindAnyNs('indFinal'), tcStr));
  IBSCBS.cIndOp := ObterConteudo(ANode.Childrens.FindAnyNs('cIndOp'), tcStr);
  IBSCBS.tpOper := StrTotpOperGovNFSe(ObterConteudo(ANode.Childrens.FindAnyNs('tpOper'), tcStr));

  ANodeAux := ANode.Childrens.Find('gRefNFSe');

  if Assigned(ANodeAux) then
  begin
    ANodes := ANodeAux.Childrens.FindAll('refNFSe');
    for i := 0 to Length(ANodes) - 1 do
      LerXMLgRefNFSe(ANodes[i]);
  end;

  IBSCBS.tpEnteGov := StrTotpEnteGov(ObterConteudo(ANode.Childrens.FindAnyNs('tpEnteGov'), tcStr));

  aValor := ObterConteudo(ANode.Childrens.FindAnyNs('indDest'), tcStr);
  if aValor <> '' then
    IBSCBS.indDest := StrToindDest(aValor);

  LerXMLDestinatario(ANode.Childrens.FindAnyNs('dest'), IBSCBS.dest);
  LerXMLImovel(ANode.Childrens.FindAnyNs('imovel'), IBSCBS.imovel);
  LerXMLIBSCBSValores(ANode.Childrens.FindAnyNs('valores'), IBSCBS.valores);
end;

procedure TNFSeRClass.LerXMLgRefNFSe(const ANode: TACBrXmlNode);
var
  Item: TgRefNFSeCollectionItem;
begin
  if not Assigned(ANode) then Exit;

  Item := NFSe.IBSCBS.gRefNFSe.New;

  Item.refNFSe := ANode.Content;
end;

procedure TNFSeRClass.LerXMLDestinatario(const ANode: TACBrXmlNode;
  Dest: TDadosdaPessoa);
var
  oK: Boolean;
begin
  if not Assigned(ANode) then Exit;

  Dest.CNPJCPF := ObterCNPJCPF(ANode);
  Dest.NIF := ObterConteudo(ANode.Childrens.FindAnyNs('NIF'), tcStr);
  Dest.cNaoNIF := StrToNaoNIF(Ok, ObterConteudo(ANode.Childrens.FindAnyNs('cNaoNIF'), tcStr));

  Dest.xNome := ObterConteudo(ANode.Childrens.FindAnyNs('xNome'), tcStr);

  LerXMLEnderecoDestinatario(ANode.Childrens.FindAnyNs('end'), Dest.ender);

  Dest.fone := ObterConteudo(ANode.Childrens.FindAnyNs('fone'), tcStr);
  Dest.email := ObterConteudo(ANode.Childrens.FindAnyNs('email'), tcStr);
end;

procedure TNFSeRClass.LerXMLEnderecoDestinatario(
  const ANode: TACBrXmlNode; ender: Tender);
var
  xUF: String;
begin
  if not Assigned(ANode) then Exit;

  LerXMLEnderecoNacionalDestinatario(ANode.Childrens.FindAnyNs('endNac'), ender.endNac);
  LerXMLEnderecoExteriorDestinatario(ANode.Childrens.FindAnyNs('endExt'), ender.endExt);

  ender.xLgr := ObterConteudo(ANode.Childrens.FindAnyNs('xLgr'), tcStr);
  ender.nro := ObterConteudo(ANode.Childrens.FindAnyNs('nro'), tcStr);
  ender.xCpl := ObterConteudo(ANode.Childrens.FindAnyNs('xCpl'), tcStr);
  ender.xBairro := ObterConteudo(ANode.Childrens.FindAnyNs('xBairro'), tcStr);

  ender.DescricaoMunicipio := ObterNomeMunicipioUF(ender.endNac.cMun, xUF);

  if ender.UF = '' then
  begin
    ender.UF := xUF;
    ender.endNac.UF := xUF;
  end;
end;

procedure TNFSeRClass.LerXMLEnderecoNacionalDestinatario(
  const ANode: TACBrXmlNode; endNac: TendNac);
begin
  if not Assigned(ANode) then Exit;

  endNac.cMun := ObterConteudo(ANode.Childrens.FindAnyNs('cMun'), tcInt);
  endNac.CEP := ObterConteudo(ANode.Childrens.FindAnyNs('CEP'), tcStr);
end;

procedure TNFSeRClass.LerXMLEnderecoExteriorDestinatario(
  const ANode: TACBrXmlNode; endExt: TendExt);
begin
  if not Assigned(ANode) then Exit;

  endExt.cPais := SiglaISO2ToCodIBGEPais(ObterConteudo(ANode.Childrens.FindAnyNs('cPais'), tcStr));
  endExt.cEndPost := ObterConteudo(ANode.Childrens.FindAnyNs('cEndPost'), tcStr);
  endExt.xCidade := ObterConteudo(ANode.Childrens.FindAnyNs('xCidade'), tcStr);
  endExt.xEstProvReg := ObterConteudo(ANode.Childrens.FindAnyNs('xEstProvReg'), tcStr);
end;

procedure TNFSeRClass.LerXMLImovel(const ANode: TACBrXmlNode;
  Imovel: TDadosimovel);
begin
  if not Assigned(ANode) then Exit;

  Imovel.inscImobFisc := ObterConteudo(ANode.Childrens.FindAnyNs('inscImobFisc'), tcStr);
  Imovel.cCIB := ObterConteudo(ANode.Childrens.FindAnyNs('cCIB'), tcStr);

  LerXMLEnderecoNacionalImovel(ANode.Childrens.FindAnyNs('end'), Imovel.ender);
end;

procedure TNFSeRClass.LerXMLEnderecoNacionalImovel(
  const ANode: TACBrXmlNode; ender: TenderImovel);
begin
  if not Assigned(ANode) then Exit;

  ender.CEP := ObterConteudo(ANode.Childrens.FindAnyNs('CEP'), tcStr);

  LerXMLEnderecoExteriorImovel(ANode.Childrens.FindAnyNs('endExt'), ender.endExt);

  ender.xLgr := ObterConteudo(ANode.Childrens.FindAnyNs('xLgr'), tcStr);
  ender.nro := ObterConteudo(ANode.Childrens.FindAnyNs('nro'), tcStr);
  ender.xCpl := ObterConteudo(ANode.Childrens.FindAnyNs('xCpl'), tcStr);
  ender.xBairro := ObterConteudo(ANode.Childrens.FindAnyNs('xBairro'), tcStr);
end;

procedure TNFSeRClass.LerXMLEnderecoExteriorImovel(
  const ANode: TACBrXmlNode; endExt: TendExt);
begin
  if not Assigned(ANode) then Exit;

  endExt.cEndPost := ObterConteudo(ANode.Childrens.FindAnyNs('cEndPost'), tcStr);
  endExt.xCidade := ObterConteudo(ANode.Childrens.FindAnyNs('xCidade'), tcStr);
  endExt.xEstProvReg := ObterConteudo(ANode.Childrens.FindAnyNs('xEstProvReg'), tcStr);
end;

procedure TNFSeRClass.LerXMLIBSCBSValores(const ANode: TACBrXmlNode;
  valores: Tvalorestrib);
begin
  if not Assigned(ANode) then Exit;

  LerXMLgReeRepRes(ANode.Childrens.FindAnyNs('gReeRepRes'), valores.gReeRepRes);
  LerXMLTributos(ANode.Childrens.FindAnyNs('trib'), valores.trib);
end;

procedure TNFSeRClass.LerXMLgReeRepRes(const ANode: TACBrXmlNode;
  gReeRepRes: TgReeRepRes);
var
  ANodes: TACBrXmlNodeArray;
  i: Integer;
  aDado: string;
  Item: TDocumentosCollectionItem;
begin
  if not Assigned(ANode) then Exit;

  ANodes := ANode.Childrens.FindAllAnyNs('documentos');

  for i := 0 to Length(ANodes) - 1 do
  begin
    Item := gReeRepRes.documentos.New;

    LerXMLdFeNacional(ANodes[i].Childrens.FindAnyNs('dFeNacional'), Item.dFeNacional);
    LerXMLdocFiscalOutro(ANodes[i].Childrens.FindAnyNs('docFiscalOutro'), Item.docFiscalOutro);
    LerXMLdocOutro(ANodes[i].Childrens.FindAnyNs('docOutro'), Item.docOutro);
    LerXMLfornec(ANodes[i].Childrens.FindAnyNs('fornec'), Item.fornec);

    Item.dtEmiDoc := ObterConteudo(ANodes[i].Childrens.FindAnyNs('dtEmiDoc'), tcDat);
    Item.dtCompDoc := ObterConteudo(ANodes[i].Childrens.FindAnyNs('dtCompDoc'), tcDat);

    aDado := ObterConteudo(ANodes[i].Childrens.FindAnyNs('tpReeRepRes'), tcStr);

    if aDado <> '' then
      Item.tpReeRepRes := StrTotpReeRepRes(aDado)
    else
      Item.tpReeRepRes := trrr01;

    Item.xTpReeRepRes := ObterConteudo(ANodes[i].Childrens.FindAnyNs('xTpReeRepRes'), tcStr);
    Item.vlrReeRepRes := ObterConteudo(ANodes[i].Childrens.FindAnyNs('vlrReeRepRes'), tcDe2);
  end;
end;

procedure TNFSeRClass.LerXMLdFeNacional(const ANode: TACBrXmlNode;
  dFeNacional: TdFeNacional);
begin
  if not Assigned(ANode) then Exit;

  dFeNacional.tipoChaveDFe := StrTotipoChaveDFe(ObterConteudo(ANode.Childrens.FindAnyNs('tipoChaveDFe'), tcStr));
  dFeNacional.xTipoChaveDFe := ObterConteudo(ANode.Childrens.FindAnyNs('xTipoChaveDFe'), tcStr);
  dFeNacional.chaveDFe := ObterConteudo(ANode.Childrens.FindAnyNs('chaveDFe'), tcStr);
end;

procedure TNFSeRClass.LerXMLdocFiscalOutro(const ANode: TACBrXmlNode;
  docFiscalOutro: TdocFiscalOutro);
begin
  if not Assigned(ANode) then Exit;

  docFiscalOutro.cMunDocFiscal := ObterConteudo(ANode.Childrens.FindAnyNs('cMunDocFiscal'), tcInt);
  docFiscalOutro.nDocFiscal := ObterConteudo(ANode.Childrens.FindAnyNs('nDocFiscal'), tcStr);
  docFiscalOutro.xDocFiscal := ObterConteudo(ANode.Childrens.FindAnyNs('xDocFiscal'), tcStr);
end;

procedure TNFSeRClass.LerXMLdocOutro(const ANode: TACBrXmlNode;
  docOutro: TdocOutro);
begin
  if not Assigned(ANode) then Exit;

  docOutro.nDoc := ObterConteudo(ANode.Childrens.FindAnyNs('nDoc'), tcStr);
  docOutro.xDoc := ObterConteudo(ANode.Childrens.FindAnyNs('xDoc'), tcStr);
end;

procedure TNFSeRClass.LerXMLfornec(const ANode: TACBrXmlNode;
  fornec: Tfornec);
var
  Ok: Boolean;
begin
  if not Assigned(ANode) then Exit;

  fornec.CNPJCPF := ObterCNPJCPF(ANode);
  fornec.NIF := ObterConteudo(ANode.Childrens.FindAnyNs('NIF'), tcStr);
  fornec.cNaoNIF := StrToNaoNIF(Ok, ObterConteudo(ANode.Childrens.FindAnyNs('cNaoNIF'), tcStr));
  fornec.NIF := ObterConteudo(ANode.Childrens.FindAnyNs('NIF'), tcStr);
  fornec.xNome := ObterConteudo(ANode.Childrens.FindAnyNs('xNome'), tcStr);
end;

procedure TNFSeRClass.LerXMLTributos(const ANode: TACBrXmlNode;
  trib: Ttrib);
begin
  if not Assigned(ANode) then Exit;

  LerXMLgIBSCBS(ANode.Childrens.FindAnyNs('gIBSCBS'), trib.gIBSCBS);
end;

procedure TNFSeRClass.LerXMLgIBSCBS(const ANode: TACBrXmlNode;
  gIBSCBS: TgIBSCBS);
begin
  if not Assigned(ANode) then Exit;

  gIBSCBS.CST := StrToCSTIBSCBS(ObterConteudo(ANode.Childrens.FindAnyNs('CST'), tcStr));
  gIBSCBS.cClassTrib := ObterConteudo(ANode.Childrens.FindAnyNs('cClassTrib'), tcStr);
  gIBSCBS.cCredPres := StrTocCredPres(ObterConteudo(ANode.Childrens.FindAnyNs('cCredPres'), tcStr));

  LerXMLgTribRegular(ANode.Childrens.FindAnyNs('gTribRegular'), gIBSCBS.gTribRegular);
  LerXMLgDif(ANode.Childrens.FindAnyNs('gDif'), gIBSCBS.gDif);
end;

procedure TNFSeRClass.LerXMLgTribRegular(const ANode: TACBrXmlNode;
  gTribRegular: TgTribRegular);
begin
  if not Assigned(ANode) then Exit;

  gTribRegular.CSTReg := StrToCSTIBSCBS(ObterConteudo(ANode.Childrens.FindAnyNs('CSTReg'), tcStr));
  gTribRegular.cClassTribReg := ObterConteudo(ANode.Childrens.FindAnyNs('cClassTribReg'), tcStr);
end;

procedure TNFSeRClass.LerXMLgDif(const ANode: TACBrXmlNode;
  gDif: TgDif);
begin
  if not Assigned(ANode) then Exit;

  gDif.pDifUF := ObterConteudo(ANode.Childrens.FindAnyNs('pDifUF'), tcDe2);
  gDif.pDifMun := ObterConteudo(ANode.Childrens.FindAnyNs('pDifMun'), tcDe2);
  gDif.pDifCBS := ObterConteudo(ANode.Childrens.FindAnyNs('pDifCBS'), tcDe2);
end;

procedure TNFSeRClass.LerXMLIBSCBSNFSe(const ANode: TACBrXmlNode;
  IBSCBS: TIBSCBSNfse);
var
  xUF: string;
begin
  if not Assigned(ANode) then Exit;

  IBSCBS.cLocalidadeIncid := ObterConteudo(ANode.Childrens.FindAnyNs('cLocalidadeIncid'), tcInt);
  IBSCBS.xLocalidadeIncid := ObterConteudo(ANode.Childrens.FindAnyNs('xLocalidadeIncid'), tcStr);
  ObterNomeMunicipioUF(IBSCBS.cLocalidadeIncid, xUF);
  IBSCBS.UFLocalidadeIncid := xUF;
  IBSCBS.pRedutor := ObterConteudo(ANode.Childrens.FindAnyNs('pRedutor'), tcDe2);

  LerXMLValoresIBSCBSNFSe(ANode.Childrens.FindAnyNs('valores'), IBSCBS.valores);

  LerXMLTotCIBS(ANode.Childrens.FindAnyNs('totCIBS'), IBSCBS.totCIBS);
end;

procedure TNFSeRClass.LerXMLValoresIBSCBSNFSe(const ANode: TACBrXmlNode;
  valores: TvaloresIBSCBS);
begin
  if not Assigned(ANode) then Exit;

  valores.vBC := ObterConteudo(ANode.Childrens.FindAnyNs('vBC'), tcDe2);
  valores.vCalcReeRepRes := ObterConteudo(ANode.Childrens.FindAnyNs('vCalcReeRepRes'), tcDe2);
  // PadraoNacional - NT 009
  valores.vCalcAjusteBCIBSCBS := ObterConteudo(ANode.Childrens.FindAnyNs('vCalcAjusteBCIBSCBS'), tcDe2);
  valores.vCalcAjusteBCLocImoveis := ObterConteudo(ANode.Childrens.FindAnyNs('vCalcAjusteBCLocImoveis'), tcDe2);

  if valores.vCalcReeRepRes = 0 then
    valores.vCalcReeRepRes := valores.vCalcAjusteBCIBSCBS;

  LerXMLUF(ANode.Childrens.FindAnyNs('uf'), valores.uf);
  LerXMLMun(ANode.Childrens.FindAnyNs('mun'), valores.mun);
  LerXMLFed(ANode.Childrens.FindAnyNs('fed'), valores.fed);
end;

procedure TNFSeRClass.LerXMLUF(const ANode: TACBrXmlNode; uf: TUF);
begin
  if not Assigned(ANode) then Exit;

  uf.pIBSUF := ObterConteudo(ANode.Childrens.FindAnyNs('pIBSUF'), tcDe2);
  uf.pRedAliqUF := ObterConteudo(ANode.Childrens.FindAnyNs('pRedAliqUF'), tcDe2);
  uf.pAliqEfetUF := ObterConteudo(ANode.Childrens.FindAnyNs('pAliqEfetUF'), tcDe2);
end;

procedure TNFSeRClass.LerXMLMun(const ANode: TACBrXmlNode; mun: TMun);
begin
  if not Assigned(ANode) then Exit;

  mun.pIBSMun := ObterConteudo(ANode.Childrens.FindAnyNs('pIBSMun'), tcDe2);
  mun.pRedAliqMun := ObterConteudo(ANode.Childrens.FindAnyNs('pRedAliqMun'), tcDe2);
  mun.pAliqEfetMun := ObterConteudo(ANode.Childrens.FindAnyNs('pAliqEfetMun'), tcDe2);
end;

procedure TNFSeRClass.LerXMLFed(const ANode: TACBrXmlNode; Fed: TFed);
begin
  if not Assigned(ANode) then Exit;

  Fed.pCBS := ObterConteudo(ANode.Childrens.FindAnyNs('pCBS'), tcDe2);
  Fed.pRedAliqCBS := ObterConteudo(ANode.Childrens.FindAnyNs('pRedAliqCBS'), tcDe2);
  Fed.pAliqEfetCBS := ObterConteudo(ANode.Childrens.FindAnyNs('pAliqEfetCBS'), tcDe2);
end;

procedure TNFSeRClass.LerXMLTotCIBS(const ANode: TACBrXmlNode;
  totCIBS: TtotCIBS);
begin
  if not Assigned(ANode) then Exit;

  totCIBS.vTotNF := ObterConteudo(ANode.Childrens.FindAnyNs('vTotNF'), tcDe2);

  LerXMLgTribRegularNFSe(ANode.Childrens.FindAnyNs('gTribRegular'), totCIBS.gTribRegular);
  LerXMLgTribCompraGov(ANode.Childrens.FindAnyNs('gTribCompraGov'), totCIBS.gTribCompraGov);
  LerXMLTotgIBS(ANode.Childrens.FindAnyNs('gIBS'), totCIBS.gIBS);
  LerXMLTotgCBS(ANode.Childrens.FindAnyNs('gCBS'), totCIBS.gCBS);
end;

procedure TNFSeRClass.LerXMLgTribRegularNFSe(const ANode: TACBrXmlNode;
  gTribRegular: TgTribRegularNFSe);
begin
  if not Assigned(ANode) then Exit;

  gTribRegular.pAliqEfeRegIBSUF := ObterConteudo(ANode.Childrens.FindAnyNs('pAliqEfeRegIBSUF'), tcDe2);
  gTribRegular.vTribRegIBSUF := ObterConteudo(ANode.Childrens.FindAnyNs('vTribRegIBSUF'), tcDe2);
  gTribRegular.pAliqEfeRegIBSMun := ObterConteudo(ANode.Childrens.FindAnyNs('pAliqEfeRegIBSMun'), tcDe2);
  gTribRegular.vTribRegIBSMun := ObterConteudo(ANode.Childrens.FindAnyNs('vTribRegIBSMun'), tcDe2);
  gTribRegular.pAliqEfeRegCBS := ObterConteudo(ANode.Childrens.FindAnyNs('pAliqEfeRegCBS'), tcDe2);
  gTribRegular.vTribRegCBS := ObterConteudo(ANode.Childrens.FindAnyNs('vTribRegCBS'), tcDe2);
end;

procedure TNFSeRClass.LerXMLgTribCompraGov(const ANode: TACBrXmlNode;
  gTribCompraGov: TgTribCompraGov);
begin
  if not Assigned(ANode) then Exit;

  gTribCompraGov.pIBSUF := ObterConteudo(ANode.Childrens.FindAnyNs('pIBSUF'), tcDe2);
  gTribCompraGov.vIBSUF := ObterConteudo(ANode.Childrens.FindAnyNs('vIBSUF'), tcDe2);
  gTribCompraGov.pIBSMun := ObterConteudo(ANode.Childrens.FindAnyNs('pIBSMun'), tcDe2);
  gTribCompraGov.vIBSMun := ObterConteudo(ANode.Childrens.FindAnyNs('vIBSMun'), tcDe2);
  gTribCompraGov.pCBS := ObterConteudo(ANode.Childrens.FindAnyNs('pCBS'), tcDe2);
  gTribCompraGov.vCBS := ObterConteudo(ANode.Childrens.FindAnyNs('vCBS'), tcDe2);
end;

procedure TNFSeRClass.LerXMLTotgIBS(
  const ANode: TACBrXmlNode; gIBS: TgIBS);
begin
  if not Assigned(ANode) then Exit;

  gIBS.vIBSTot := ObterConteudo(ANode.Childrens.FindAnyNs('vIBSTot'), tcDe2);

  LerXMLgIBSCredPres(ANode.Childrens.FindAnyNs('gIBSCredPres'), gIBS.gIBSCredPres);
  LerXMLTotgIBSUFTot(ANode.Childrens.FindAnyNs('gIBSUFTot'), gIBS.gIBSUFTot);
  LerXMLTotgIBSMunTot(ANode.Childrens.FindAnyNs('gIBSMunTot'), gIBS.gIBSMunTot);
end;

procedure TNFSeRClass.LerXMLgIBSCredPres(const ANode: TACBrXmlNode;
  gIBSCredPres: TgIBSCredPres);
begin
  if not Assigned(ANode) then Exit;

  gIBSCredPres.pCredPresIBS := ObterConteudo(ANode.Childrens.FindAnyNs('pCredPresIBS'), tcDe2);
  gIBSCredPres.vCredPresIBS := ObterConteudo(ANode.Childrens.FindAnyNs('vCredPresIBS'), tcDe2);
end;

procedure TNFSeRClass.LerXMLTotgIBSUFTot(
  const ANode: TACBrXmlNode; gIBSUFTot: TgIBSUFTot);
begin
  if not Assigned(ANode) then Exit;

  gIBSUFTot.vDifUF := ObterConteudo(ANode.Childrens.FindAnyNs('vDifUF'), tcDe2);
  gIBSUFTot.vIBSUF := ObterConteudo(ANode.Childrens.FindAnyNs('vIBSUF'), tcDe2);
end;

procedure TNFSeRClass.LerXMLTotgIBSMunTot(
  const ANode: TACBrXmlNode; gIBSMunTot: TgIBSMunTot);
begin
  if not Assigned(ANode) then Exit;

  gIBSMunTot.vDifMun := ObterConteudo(ANode.Childrens.FindAnyNs('vDifMun'), tcDe2);
  gIBSMunTot.vIBSMun := ObterConteudo(ANode.Childrens.FindAnyNs('vIBSMun'), tcDe2);
end;

procedure TNFSeRClass.LerXMLTotgCBS(
  const ANode: TACBrXmlNode; gCBS: TgCBS);
begin
  if not Assigned(ANode) then Exit;

  LerXMLgCBSCredPres(ANode.Childrens.FindAnyNs('gCBSCredPres'), gCBS.gCBSCredPres);

  gCBS.vDifCBS := ObterConteudo(ANode.Childrens.FindAnyNs('vDifCBS'), tcDe2);
  gCBS.vCBS := ObterConteudo(ANode.Childrens.FindAnyNs('vCBS'), tcDe2);
end;

procedure TNFSeRClass.LerXMLgCBSCredPres(const ANode: TACBrXmlNode;
  gCBSCredPres: TgCBSCredPres);
begin
  if not Assigned(ANode) then Exit;

  gCBSCredPres.pCredPresCBS := ObterConteudo(ANode.Childrens.FindAnyNs('pCredPresCBS'), tcDe2);
  gCBSCredPres.vCredPresCBS := ObterConteudo(ANode.Childrens.FindAnyNs('vCredPresCBS'), tcDe2);
end;

procedure TNFSeRClass.LerXMLpgtoVinc(const ANode: TACBrXmlNode;
  gpgtoVinc: TgPgtoVinc);
var
  i: Integer;
  ANodes: TACBrXmlNodeArray;
begin
  if not Assigned(ANode) then Exit;

  ANodes := ANode.Childrens.FindAll('pgto');

  for i := 0 to Length(ANodes) - 1 do
  begin
    LerXMLpgto(ANodes[i], gpgtoVinc.pgto);
  end;
end;

procedure TNFSeRClass.LerXMLpgto(const ANode: TACBrXmlNode;
  pgto: TpgtoCollection);
var
  Item: TpgtoCollectionItem;
begin
  if not Assigned(ANode) then Exit;

  Item := pgto.New;

  Item.nPag := StrToInt(ObterConteudoTag(ANode.Attributes.Items['nPag']));
  Item.idTransacao := ObterConteudoTag(ANode.Attributes.Items['idTransacao']);

  Item.tpMeioPgto := ObterConteudo(ANode.Childrens.Find('tpMeioPgto'), tcStr);
  Item.CNPJReceb := ObterConteudo(ANode.Childrens.Find('CNPJReceb'), tcStr);
  Item.CNPJBasePSP := ObterConteudo(ANode.Childrens.Find('CNPJBasePSP'), tcStr);
end;

end.
