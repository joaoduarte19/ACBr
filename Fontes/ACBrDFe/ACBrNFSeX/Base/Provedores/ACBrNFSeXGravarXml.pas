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

unit ACBrNFSeXGravarXml;

interface

uses
  SysUtils, Classes, StrUtils, IniFiles,
  ACBrXmlBase,
  ACBrDFe.Conversao,
  ACBrXmlDocument,
  ACBrXmlWriter,
  ACBrNFSeXInterface,
  ACBrNFSeXClass,
  ACBrNFSeXConversao,
  ACBrUtil.Base;

type

  TXmlWriterOptions = class(TACBrXmlWriterOptions)
  private
    FAjustarTagNro: boolean;
    FNormatizarMunicipios: boolean;
    FGerarTagAssinatura: TACBrTagAssinatura;
    FPathArquivoMunicipios: string;
    FValidarInscricoes: boolean;
    FValidarListaServicos: boolean;
    // Propriedades a serem utilizadas na geração do arquivo INI
    FGerarTodasSecoes: boolean;
    FDocumentar: boolean;

  public
    property AjustarTagNro: boolean read FAjustarTagNro write FAjustarTagNro;
    property NormatizarMunicipios: boolean read FNormatizarMunicipios write FNormatizarMunicipios;
    property GerarTagAssinatura: TACBrTagAssinatura read FGerarTagAssinatura write FGerarTagAssinatura;
    property PathArquivoMunicipios: string read FPathArquivoMunicipios write FPathArquivoMunicipios;
    property ValidarInscricoes: boolean read FValidarInscricoes write FValidarInscricoes;
    property ValidarListaServicos: boolean read FValidarListaServicos write FValidarListaServicos;
    // Propriedades a serem utilizadas na geração do arquivo INI
    property GerarTodasSecoes: boolean read FGerarTodasSecoes write FGerarTodasSecoes;
    property Documentar: boolean read FDocumentar write FDocumentar;
  end;

  TNFSeWClass = class(TACBrXmlWriter)
  private
    FNFSe: TNFSe;

    FVersaoNFSe: TVersaoNFSe;
    FAmbiente: TACBrTipoAmbiente;
    FCodMunEmit: Integer;
    FUsuario: string;
    FSenha: string;
    FChaveAcesso: string;
    FChaveAutoriz: string;
    FFraseSecreta: string;
    FCNPJPrefeitura: string;
    FProvedor: TnfseProvedor;
    FCNPJEmitente: string;

    FFormatoEmissao: TACBrTipoCampo;
    FFormatoCompetencia: TACBrTipoCampo;
    FFormItemLServico: TFormatoItemListaServico;
    FFormDiscriminacao: TFormatoDiscriminacao;
    FFormatoAliq: TACBrTipoCampo;
    FDivAliq100: Boolean;

    FNrMinExigISS: Integer;
    FNrMaxExigISS: Integer;

    FNrOcorrItemListaServico: Integer;

    // Gera ou não o atributo ID no grupo <Rps> da versão 2 do layout da ABRASF.
    FGerarIDRps: Boolean;
    // Gera ou não o NameSpace no grupo <Rps> da versão 2 do layout da ABRASF.
    FGerarNSRps: Boolean;
    FIniParams: TMemIniFile;
    // Reforma Tributária
    FNrOcorrtpOper: Integer;
    FNrOcorrindDest: Integer;
    FNrOcorrCST: Integer;
    FNrOcorrcCredPres: Integer;
    FNrOcorrCSTReg: Integer;
    FGerarDest: Boolean;
    FGerarImovel: Boolean;
    FGerargReeRepRes: Boolean;
    FGerarTribRegular: Boolean;
    FGerargDif: Boolean;
    FNrOcorrtpAmb: Integer;
    FNrOcorrindFinal: Integer;
    FNrOcorrcIndOp: Integer;
    FNrOcorrfinNFSe: Integer;
    FTagIBSCBS: string;
    FTagCST: string;
    FTagCSTReg: string;
    FIDNFSeVazio: Boolean;
    FIDDPSVazio: Boolean;
    FGerarIBSCBSNFSe: Boolean;
    FTamMinimo: Integer;

    FParamsTabW: TStrings;
    FIniParamsTabW: TMemIniFile;
    FNrOcorrnNFSe: Integer;

    function GetOpcoes: TXmlWriterOptions;
    procedure SetOpcoes(AValue: TXmlWriterOptions);
    procedure SetParamsTabW(const Value: TStrings);
  protected
    FpAOwner: IACBrNFSeXProvider;
    LSecao: string;
    FpIniParamsTabCarregado: Boolean;
    FpVersaoNT: TVersaoNTPadraoNacional;

    FConteudoTxt: TStringList;

    function CreateOptions: TACBrXmlWriterOptions; override;

    procedure Configuracao; virtual;

    procedure DefinirIDRps; virtual;
    procedure DefinirIDDeclaracao; virtual;
    procedure ConsolidarVariosItensServicosEmUmSo;

    function GerarTabulado(const xDescricao: string; const xCodigoItem: string;
      aQuantidade, aValorUnitario, aValorServico, aBaseCalculo,
      aAliquota: Double; aDescontoIncondicionado: Double): string;
    function GerarJson(const xDescricao: string; const xCodigoItem: string;
      aQuantidade, aValorUnitario, aValorServico, aBaseCalculo,
      aAliquota: Double): string;

    function GerarCNPJ(const CNPJ: string): TACBrXmlNode; virtual;
    function GerarCPFCNPJ(const CPFCNPJ: string): TACBrXmlNode; virtual;
    function NormatizarItemServico(const Codigo: string): string;
    function FormatarItemServico(const Codigo: string; Formato: TFormatoItemListaServico): string;
    function NormatizarAliquota(const Aliquota: Double; DivPor100: Boolean = False): Double;
    function ObterNomeMunicipioUF(ACodigoMunicipio: Integer; var xUF: string): string;

    // Reforma Tributária
    function GerarXMLIBSCBSNFSe: TACBrXmlNode;
    function GerarXMLIBSCBSValores(Valores: TvaloresIBSCBS): TACBrXmlNode;
    function GerarXMLIBSCBSValoresUF(ValoresUF: TUF): TACBrXmlNode;
    function GerarXMLIBSCBSValoresMun(ValoresMun: TMun): TACBrXmlNode;
    function GerarXMLIBSCBSValoresFed(ValoresFed: TFed): TACBrXmlNode;
    function GerarXMLIBSCBSTotCIBS(totCIBS: TtotCIBS): TACBrXmlNode;
    function GerarXMLIBSCBSTotCIBSgIBS(gIBS: TgIBS): TACBrXmlNode;
    function GerarXMLIBSCBSTotCIBSgIBSUFTot(gIBSUFTot: TgIBSUFTot): TACBrXmlNode;
    function GerarXMLIBSCBSTotCIBSgIBSMunTot(gIBSMunTot: TgIBSMunTot): TACBrXmlNode;
    function GerarXMLIBSCBSTotCIBSgCBS(gCBS: TgCBS): TACBrXmlNode;
    function GerarXMLIBSCBSTotCIBSgTribRegular(gTribRegular: TgTribRegularNFSe): TACBrXmlNode;
    function GerarXMLIBSCBSTotCIBSgTribCompraGov(gTribCompraGov: TgTribCompraGov): TACBrXmlNode;
    function GerarXMLIBSCBSTotCIBSgTribSN(gTribSN: TgTribSN): TACBrXmlNode;

    function GerarXMLIBSCBS(IBSCBS: TIBSCBSDPS): TACBrXmlNode; virtual;
    function GerarXMLgRefNFSe(gRefNFSe: TgRefNFSeCollection): TACBrXmlNode;

    function GerarXMLDestinatario(Dest: TDadosdaPessoa): TACBrXmlNode; virtual;
    function GerarXMLEnderecoDestinatario(ender: Tender): TACBrXmlNode;
    function GerarXMLEnderecoNacionalDestinatario(endNac: TendNac): TACBrXmlNode;
    function GerarXMLEnderecoExteriorDestinatario(endExt: TendExt): TACBrXmlNode;

    function GerarXMLImovel(Imovel: TDadosimovel): TACBrXmlNode; virtual;
    function GerarXMLEnderecoNacionalImovel(ender: TenderImovel): TACBrXmlNode; virtual;
    function GerarXMLEnderecoExteriorImovel(endExt: TendExt): TACBrXmlNode; virtual;

    function GerarXMLIBSCBSTribValores(valores: Tvalorestrib): TACBrXmlNode; virtual;
    function GerarXMLgReeRepRes(gReeRepRes: TgReeRepRes): TACBrXmlNode;
    function GerarXMLDocumentos: TACBrXmlNodeArray; virtual;
    function GerarXMLdFeNacional(dFeNacional: TdFeNacional): TACBrXmlNode;
    function GerarXMLdocFiscalOutro(docFiscalOutro: TdocFiscalOutro): TACBrXmlNode;
    function GerarXMLdocOutro(docOutro: TdocOutro): TACBrXmlNode;
    function GerarXMLfornec(fornec: Tfornec): TACBrXmlNode;

    function GerarXMLTributos(trib: Ttrib): TACBrXmlNode;
    function GerarXMLgIBSCBS(gIBSCBS: TgIBSCBS): TACBrXmlNode; virtual;
    function GerarXMLgTribRegular(gTribRegular: TgTribRegular): TACBrXmlNode; virtual;
    function GerarXMLgDif(gDif: TgDif): TACBrXmlNode;

    function Gerar_pgtoVinc(gpgtoVinc: TgPgtoVinc): TACBrXmlNode;
    function Gerar_pgto(pgto: TpgtoCollection): TACBrXmlNodeArray;
    function ItemListaServicoDescricao(const Codigo: string): string;
    function LerParamsTabIniServicos: AnsiString;
    function LerParamsTabInterno: AnsiString;
    function LerDescricaoServico(const ACodigo: string): string;
    procedure LerParamsTabIni(ApenasSeNaoLido: Boolean);
    procedure LerParamsTab;
 public
    constructor Create(AOwner: IACBrNFSeXProvider); virtual;
    destructor Destroy; override;

    function ObterNomeArquivo: String; overload;
    function ConteudoTxt: String;

    function GerarXml: Boolean; Override;
    function GerarIni: string; virtual;

    property Opcoes: TXmlWriterOptions read GetOpcoes write SetOpcoes;

    property NFSe: TNFSe                 read FNFSe           write FNFSe;
    property VersaoNFSe: TVersaoNFSe     read FVersaoNFSe     write FVersaoNFSe;
    property Ambiente: TACBrTipoAmbiente read FAmbiente       write FAmbiente default taHomologacao;
    property CodMunEmit: Integer         read FCodMunEmit     write FCodMunEmit;
    property Usuario: string             read FUsuario        write FUsuario;
    property Senha: string               read FSenha          write FSenha;
    property ChaveAcesso: string         read FChaveAcesso    write FChaveAcesso;
    property ChaveAutoriz: string        read FChaveAutoriz   write FChaveAutoriz;
    property FraseSecreta: string        read FFraseSecreta   write FFraseSecreta;
    property CNPJPrefeitura: string      read FCNPJPrefeitura write FCNPJPrefeitura;
    property Provedor: TnfseProvedor     read FProvedor       write FProvedor;
    property CNPJEmitente: string        read FCNPJEmitente   write FCNPJEmitente;

    property FormatoEmissao: TACBrTipoCampo     read FFormatoEmissao     write FFormatoEmissao;
    property FormatoCompetencia: TACBrTipoCampo read FFormatoCompetencia write FFormatoCompetencia;

    property FormatoItemListaServico: TFormatoItemListaServico read FFormItemLServico write FFormItemLServico;
    property FormatoDiscriminacao: TFormatoDiscriminacao read FFormDiscriminacao write FFormDiscriminacao;

    property FormatoAliq: TACBrTipoCampo read FFormatoAliq  write FFormatoAliq;
    property DivAliq100: Boolean         read FDivAliq100   write FDivAliq100;
    property NrMinExigISS: Integer       read FNrMinExigISS write FNrMinExigISS;
    property NrMaxExigISS: Integer       read FNrMaxExigISS write FNrMaxExigISS;

    property NrOcorrItemListaServico: Integer read FNrOcorrItemListaServico write FNrOcorrItemListaServico;

    property GerarIDRps: Boolean read FGerarIDRps write FGerarIDRps;
    property GerarNSRps: Boolean read FGerarNSRps write FGerarNSRps;
    property IniParams: TMemIniFile read FIniParams write FIniParams;
    // Reforma Tributária NFSe
    property NrOcorrtpOper: Integer read FNrOcorrtpOper write FNrOcorrtpOper;
    property NrOcorrindDest: Integer read FNrOcorrindDest write FNrOcorrindDest;
    property NrOcorrCST: Integer read FNrOcorrCST write FNrOcorrCST;
    property NrOcorrcCredPres: Integer read FNrOcorrcCredPres write FNrOcorrcCredPres;
    property NrOcorrCSTReg: Integer read FNrOcorrCSTReg write FNrOcorrCSTReg;
    property NrOcorrtpAmb: Integer read FNrOcorrtpAmb write FNrOcorrtpAmb;
    property NrOcorrfinNFSe: Integer read FNrOcorrfinNFSe write FNrOcorrfinNFSe;
    property NrOcorrindFinal: Integer read FNrOcorrindFinal write FNrOcorrindFinal;
    property NrOcorrcIndOp: Integer read FNrOcorrcIndOp write FNrOcorrcIndOp;
    property NrOcorrnNFSe: Integer read FNrOcorrnNFSe write FNrOcorrnNFSe;

    property TagIBSCBS: string read FTagIBSCBS write FTagIBSCBS;
    property TagCST: string read FTagCST write FTagCST;
    property TagCSTReg: string read FTagCSTReg write FTagCSTReg;

    property GerarDest: Boolean read FGerarDest write FGerarDest;
    property GerarImovel: Boolean read FGerarImovel write FGerarImovel;
    property GerargReeRepRes: Boolean read FGerargReeRepRes write FGerargReeRepRes;
    property GerarTribRegular: Boolean read FGerarTribRegular write FGerarTribRegular;
    property GerargDif: Boolean read FGerargDif write FGerargDif;
    property IDNFSeVazio: Boolean read FIDNFSeVazio write FIDNFSeVazio;
    property IDDPSVazio: Boolean read FIDDPSVazio write FIDDPSVazio;
    property GerarIBSCBSNFSe: Boolean read FGerarIBSCBSNFSe write FGerarIBSCBSNFSe;

    property TamMinimo: Integer read FTamMinimo write FTamMinimo;
    property ParamsTabW: TStrings read FParamsTabW write SetParamsTabW;
  end;

implementation

uses
  synautil, types,
  ACBrUtil.Strings,
  ACBrDFeUtil,
  ACBrDFeConsts,
  ACBrDFeException,
  ACBrNFSeX.GravarIni,
  ACBrNFSeX,
  ACBrNFSeXConsts;

{ TNFSeWClass }

constructor TNFSeWClass.Create(AOwner: IACBrNFSeXProvider);
begin
  inherited Create;

  FpAOwner := AOwner;

  TXmlWriterOptions(Opcoes).AjustarTagNro := True;
  TXmlWriterOptions(Opcoes).NormatizarMunicipios := False;
  TXmlWriterOptions(Opcoes).PathArquivoMunicipios := '';
  TXmlWriterOptions(Opcoes).ValidarInscricoes := False;
  TXmlWriterOptions(Opcoes).ValidarListaServicos := False;
  // Propriedades a serem utilizadas na geração do arquivo INI
  TXmlWriterOptions(Opcoes).GerarTodasSecoes := False;
  TXmlWriterOptions(Opcoes).Documentar := False;

  FConteudoTxt := TStringList.Create;
  FConteudoTxt.Clear;

  FParamsTabW := TStringList.Create;

  FIniParamsTabW := TMemIniFile.Create('');
  FpIniParamsTabCarregado := False;

  Configuracao;
end;

procedure TNFSeWClass.Configuracao;
begin
  // Propriedades de Formatação de informações
  FFormatoEmissao := tcDatHor;
  FFormatoCompetencia := tcDatHor;
  FFormItemLServico := filsComFormatacao;

  // Os 4 IF abaixo vão configurar o componente conforme a presença do
  // parâmetro no arquivo ACBrNFSeXServicos.ini
  // Ou seja, configuração a nível de cidade.
  if FpAOwner.ConfigGeral.Params.TemParametro('NaoFormatarItemServico') then
    FFormItemLServico := filsSemFormatacao;

  if FpAOwner.ConfigGeral.Params.TemParametro('NaoFormatarItemServicoSemZeroEsquerda') then
    FFormItemLServico := filsSemFormatacaoSemZeroEsquerda;

  if FpAOwner.ConfigGeral.Params.TemParametro('FormatarItemServicoSemZeroEsquerda') then
    FFormItemLServico := filsComFormatacaoSemZeroEsquerda;

  if FpAOwner.ConfigGeral.Params.TemParametro('FormatarItemServicoNaoSeAplica') then
    FFormItemLServico := filsNaoSeAplica;

  FFormatoAliq := tcDe4;

  if FpAOwner.ConfigGeral.Params.TemParametro('Aliquota2Casas') then
    FFormatoAliq := tcDe2;

  FDivAliq100  := False;

  if FpAOwner.ConfigGeral.Params.TemParametro('Dividir100') then
    FDivAliq100 := True;

  FNrMinExigISS := 1;
  FNrMaxExigISS := 1;

  FNrOcorrItemListaServico := 1;

  // Gera ou não o atributo ID no grupo <Rps> da versão 2 do layout da ABRASF.
  FGerarIDRps := False;
  // Gera ou não o NameSpace no grupo <Rps> da versão 2 do layout da ABRASF.
  FGerarNSRps := True;

  // Reforma Tributária
  FNrOcorrfinNFSe := 1;
  FNrOcorrindFinal := 0;
  FNrOcorrcIndOp := 1;
  FNrOcorrtpOper := 0;
  FNrOcorrindDest := 1;
  FNrOcorrCST := 1;
  FNrOcorrcCredPres := 0;
  FNrOcorrCSTReg := 1;
  FNrOcorrtpAmb := 1;
  FNrOcorrnNFSe := 1;

  FTagIBSCBS := 'IBSCBS';
  FTagCST := 'CST';
  FTagCSTReg := 'CSTReg';

  FGerarDest := True;
  FGerarImovel := True;
  FGerargReeRepRes := True;
  FGerarTribRegular := True;
  FGerargDif := True;
  FIDNFSeVazio := False;
  FIDDPSVazio := False;
  FGerarIBSCBSNFSe := False;

  FTamMinimo := 1;
end;

procedure TNFSeWClass.ConsolidarVariosItensServicosEmUmSo;
var
  i: Integer;
  xDiscriminacao: string;
  vQtdeDiaria, vValorTaxaTurismo, vValorRecebido,
  vValorDeducoes, vValorServicos, vDescontoCondicionado,
  vBaseCalculo, vDescontoIncondicionado, vValorPis, vValorCofins, vValorInss, vValorIr,
  vValorCsll, vValorIss,
  vValorIssRetido: Double;
begin
  if NFSe.Servico.ItemServico.Count > 0 then
  begin
    xDiscriminacao := '';

    vQtdeDiaria := 0;
    vValorTaxaTurismo := 0;
    vValorRecebido := 0;

    vValorDeducoes := 0;
    vValorServicos := 0;
    vDescontoCondicionado := 0;
    vDescontoIncondicionado := 0;
    vBaseCalculo := 0;
    vValorPis := 0;
    vValorCofins := 0;
    vValorInss := 0;
    vValorIr := 0;
    vValorCsll := 0;
    vValorIss := 0;
    vValorIssRetido := 0;

    with FNFSe.Servico do
    begin
      for i := 0 to ItemServico.Count -1 do
      begin
        vQtdeDiaria := vQtdeDiaria + ItemServico[i].QtdeDiaria;
        vValorTaxaTurismo := vValorTaxaTurismo + ItemServico[i].ValorTaxaTurismo;
        vValorDeducoes := vValorDeducoes + ItemServico[i].ValorDeducoes;
        vValorRecebido := vValorRecebido + ItemServico[i].ValorRecebido;
        vValorServicos := vValorServicos + ItemServico[i].ValorTotal;
        vDescontoCondicionado := vDescontoCondicionado + ItemServico[i].DescontoCondicionado;
        vDescontoIncondicionado := vDescontoIncondicionado + ItemServico[i].DescontoIncondicionado;
        vBaseCalculo := vBaseCalculo + ItemServico[i].BaseCalculo;
        vValorPis := vValorPis + ItemServico[i].ValorPis;
        vValorCofins := vValorCofins + ItemServico[i].ValorCofins;
        vValorInss := vValorInss + ItemServico[i].ValorInss;
        vValorIr := vValorIr + ItemServico[i].ValorIRRF;
        vValorCsll := vValorCsll + ItemServico[i].ValorCsll;
        vValorIss := vValorIss + ItemServico[i].ValorIss;
        vValorIssRetido := vValorIssRetido + ItemServico[i].ValorIssRetido;

        case FormatoDiscriminacao of
          fdTabulado:
            xDiscriminacao := xDiscriminacao +
                                GerarTabulado(ItemServico[i].Descricao,
                                  ItemServico[i].ItemListaServico,
                                  ItemServico[i].Quantidade,
                                  ItemServico[i].ValorUnitario,
                                  ItemServico[i].ValorTotal,
                                  ItemServico[i].BaseCalculo,
                                  ItemServico[i].Aliquota,
                                  ItemServico[i].DescontoIncondicionado);

          fdJson:
            begin
              if i > 0 then
                xDiscriminacao := xDiscriminacao + ',';

              xDiscriminacao := xDiscriminacao +
                                  GerarJson(ItemServico[i].Descricao,
                                    ItemServico[i].ItemListaServico,
                                    ItemServico[i].Quantidade,
                                    ItemServico[i].ValorUnitario,
                                    ItemServico[i].ValorTotal,
                                    ItemServico[i].BaseCalculo,
                                    ItemServico[i].Aliquota);
            end;
        else
          xDiscriminacao := xDiscriminacao +
                  FpAOwner.ConfigGeral.QuebradeLinha + ItemServico[i].Descricao;
        end;
      end;
    end;

    // Consolida todos os itens da lista.
    case FormatoDiscriminacao of
      fdTabulado:
        NFSe.Servico.Discriminacao := '{' + xDiscriminacao + '}';

      fdJson:
        NFSe.Servico.Discriminacao := '[' + xDiscriminacao + ']';
    else
      NFSe.Servico.Discriminacao := xDiscriminacao;
    end;
    {Comentado para finalizar os ajustes que estão sendo realizados nas classes
    // Leva em consideração a informação do ultimo item da lista.
    UltimoItem := FNFSe.Servico.ItemServico.Count -1;
    NFSe.Servico.CodigoMunicipio := IntToStr(FNFSe.Servico.ItemServico[UltimoItem].CodigoMunicipio);
    NFSe.Servico.CodigoPais := FNFSe.Servico.ItemServico[UltimoItem].CodigoPais;
    NFSe.Servico.ItemListaServico := FNFSe.Servico.ItemServico[UltimoItem].ItemListaServico;
    NFSe.Servico.xItemListaServico := FNFSe.Servico.ItemServico[UltimoItem].xItemListaServico;
    NFSe.Servico.CodigoTributacaoMunicipio := FNFSe.Servico.ItemServico[UltimoItem].CodigoTributacaoMunicipio;
    NFSe.Servico.CodigoNBS := FNFSe.Servico.ItemServico[UltimoItem].CodigoNBS;
    NFSe.infNFSe.xNBS := FNFSe.Servico.ItemServico[UltimoItem].xNBS;
    NFSe.Servico.CodigoInterContr := FNFSe.Servico.ItemServico[UltimoItem].CodigoInterContr;
    NFSe.Servico.CodigoCnae := FNFSe.Servico.ItemServico[UltimoItem].CodigoCnae;
    NFSe.Servico.ResponsavelRetencao := FNFSe.Servico.ItemServico[UltimoItem].ResponsavelRetencao;
    NFSe.Servico.ExigibilidadeISS := FNFSe.Servico.ItemServico[UltimoItem].ExigibilidadeISS;
    NFSe.Servico.MunicipioIncidencia := FNFSe.Servico.ItemServico[UltimoItem].MunicipioIncidencia;
    NFSe.Servico.xMunicipioIncidencia := FNFSe.Servico.ItemServico[UltimoItem].xMunicipioIncidencia;
    NFSe.Servico.NumeroProcesso := FNFSe.Servico.ItemServico[UltimoItem].NumeroProcesso;
    NFSe.Servico.InfAdicional := FNFSe.Servico.ItemServico[UltimoItem].InfAdicional;
    NFSe.Servico.CodigoServicoNacional := FNFSe.Servico.ItemServico[UltimoItem].CodigoServicoNacional;
    NFSe.Servico.CodigoTributacaoNacional := FNFSe.Servico.ItemServico[UltimoItem].CodigoTributacaoNacional;

    NFSe.Servico.Valores.Aliquota := FNFSe.Servico.ItemServico[UltimoItem].Aliquota;
    NFSe.Servico.Valores.AliquotaDeducoes := FNFSe.Servico.ItemServico[UltimoItem].AliqDeducoes;
    NFSe.Servico.Valores.AliquotaPis := FNFSe.Servico.ItemServico[UltimoItem].AliqRetPIS;
    NFSe.Servico.Valores.AliquotaCofins := FNFSe.Servico.ItemServico[UltimoItem].AliqRetCOFINS;
    NFSe.Servico.Valores.AliquotaInss := FNFSe.Servico.ItemServico[UltimoItem].AliqRetINSS;
    NFSe.Servico.Valores.AliquotaIr := FNFSe.Servico.ItemServico[UltimoItem].AliqRetIRRF;
    NFSe.Servico.Valores.AliquotaCsll := FNFSe.Servico.ItemServico[UltimoItem].AliqRetCSLL;
    NFSe.Servico.Valores.RetidoCSLL := FNFSe.Servico.ItemServico[UltimoItem].RetidoCSLL;
    NFSe.Servico.Valores.RetidoPIS := FNFSe.Servico.ItemServico[UltimoItem].RetidoPIS;
    NFSe.Servico.Valores.RetidoCOFINS := FNFSe.Servico.ItemServico[UltimoItem].RetidoCOFINS;
    NFSe.Servico.Valores.RetidoINSS := FNFSe.Servico.ItemServico[UltimoItem].RetidoINSS;
    NFSe.Servico.Valores.RetidoIR := FNFSe.Servico.ItemServico[UltimoItem].RetidoIRRF;
    NFSe.Servico.Valores.RetidoCPP := FNFSe.Servico.ItemServico[UltimoItem].RetidoCPP;

    // Realiza a totalização dos valores
    if NFSe.Servico.Valores.QtdeDiaria = 0 then
      NFSe.Servico.Valores.QtdeDiaria := vQtdeDiaria;
    if NFSe.Servico.Valores.ValorTaxaTurismo = 0 then
      NFSe.Servico.Valores.ValorTaxaTurismo := vValorTaxaTurismo;
    if NFSe.Servico.Valores.ValorDeducoes = 0 then
      NFSe.Servico.Valores.ValorDeducoes := vValorDeducoes;
    if NFSe.Servico.Valores.ValorRecebido = 0 then
      NFSe.Servico.Valores.ValorRecebido := vValorRecebido;
    if NFSe.Servico.Valores.ValorServicos = 0 then
      NFSe.Servico.Valores.ValorServicos := vValorServicos;
    if NFSe.Servico.Valores.DescontoCondicionado = 0 then
      NFSe.Servico.Valores.DescontoCondicionado := vDescontoCondicionado;
    if NFSe.Servico.Valores.DescontoIncondicionado = 0 then
      NFSe.Servico.Valores.DescontoIncondicionado := vDescontoIncondicionado;
    if NFSe.Servico.Valores.BaseCalculo = 0 then
      NFSe.Servico.Valores.BaseCalculo := vBaseCalculo;
    if NFSe.Servico.Valores.ValorPis = 0 then
      NFSe.Servico.Valores.ValorPis := vValorPis;
    if NFSe.Servico.Valores.ValorCofins = 0 then
      NFSe.Servico.Valores.ValorCofins := vValorCofins;
    if NFSe.Servico.Valores.ValorInss = 0 then
      NFSe.Servico.Valores.ValorInss := vValorInss;
    if NFSe.Servico.Valores.ValorIr = 0 then
      NFSe.Servico.Valores.ValorIr := vValorIr;
    if NFSe.Servico.Valores.ValorCsll = 0 then
      NFSe.Servico.Valores.ValorCsll := vValorCsll;
    if NFSe.Servico.Valores.ValorIss = 0 then
      NFSe.Servico.Valores.ValorIss := vValorIss;
    if NFSe.Servico.Valores.ValorIssRetido = 0 then
      NFSe.Servico.Valores.ValorIssRetido := vValorIssRetido;
      }
  end;
end;

function TNFSeWClass.GerarTabulado(const xDescricao, xCodigoItem: string;
  aQuantidade, aValorUnitario, aValorServico, aBaseCalculo,
  aAliquota: Double; aDescontoIncondicionado: Double): string;
begin
  Result := '[[Descricao=' + xDescricao + ']' +
             '[ItemServico=' + xCodigoItem + ']' +
             '[Quantidade=' + FloatToString(aQuantidade, Opcoes.DecimalChar) + ']' +
             '[ValorUnitario=' + FloatToString(aValorUnitario, Opcoes.DecimalChar) + ']' +
             '[ValorServico=' + FloatToString(aValorServico, Opcoes.DecimalChar) + ']' +
             '[ValorBaseCalculo=' + FloatToString(aBaseCalculo, Opcoes.DecimalChar) + ']' +
             '[Aliquota=' + FloatToString(aAliquota, Opcoes.DecimalChar) + ']' +
             '[DescontoIncondicionado=' + FloatToString(aDescontoIncondicionado, Opcoes.DecimalChar) + ']]';
end;

function TNFSeWClass.GerarJson(const xDescricao, xCodigoItem: string;
  aQuantidade, aValorUnitario, aValorServico, aBaseCalculo,
  aAliquota: Double): string;
begin
  Result := '{"Descricao":"' + xDescricao + '",' +
             '"ItemServico":"' + xCodigoItem + '",' +
             '"Quantidade":' + FloatToStr(aQuantidade) + ',' +
             '"ValorUnitario":' + FloatToStr(aValorUnitario) + ',' +
             '"ValorServico":' + FloatToStr(aValorServico) + ',' +
             '"ValorBaseCalculo":' + FloatToStr(aBaseCalculo) + ',' +
             '"Aliquota":' + FloatToStr(aAliquota) + '}';
end;

function TNFSeWClass.ConteudoTxt: String;
begin
  Result := FConteudoTxt.Text;
end;

procedure TNFSeWClass.DefinirIDRps;
begin
  FNFSe.InfID.ID := 'Rps_' + OnlyNumber(FNFSe.IdentificacaoRps.Numero) +
                    FNFSe.IdentificacaoRps.Serie;
end;

destructor TNFSeWClass.Destroy;
begin
  FConteudoTxt.Free;
  FParamsTabW.Free;
  FIniParamsTabW.Free;

  inherited Destroy;
end;

function TNFSeWClass.FormatarItemServico(const Codigo: string;
  Formato: TFormatoItemListaServico): string;
var
  item: string;
begin
  item := Codigo;

  if Formato <> filsNaoSeAplica then
    item := NormatizarItemServico(item);

  case Formato of
    filsSemFormatacao:
      Result := OnlyNumber(item);

    filsComFormatacaoSemZeroEsquerda:
      if Copy(item, 1, 1) = '0' then
        Result := Copy(item, 2, Length(item))
      else
        Result := item;

    filsSemFormatacaoSemZeroEsquerda:
      begin
        Result := OnlyNumber(item);

        if Copy(Result, 1, 1) = '0' then
          Result := Copy(Result, 2, Length(Result));
      end
  else
    Result := item;
  end;
end;

procedure TNFSeWClass.DefinirIDDeclaracao;
begin
  FNFSe.InfID.ID := 'Dec_' + OnlyNumber(FNFSe.IdentificacaoRps.Numero) +
                    FNFSe.IdentificacaoRps.Serie;
end;

function TNFSeWClass.CreateOptions: TACBrXmlWriterOptions;
begin
  Result := TXmlWriterOptions.Create();
end;

function TNFSeWClass.ObterNomeArquivo: String;
begin
  Result := RemoverLiteralChave(NFSe.infID.ID) + '.xml';
end;

function TNFSeWClass.ObterNomeMunicipioUF(ACodigoMunicipio: Integer;
  var xUF: string): string;
var
  CodIBGE: string;
begin
  CodIBGE := IntToStr(ACodigoMunicipio);

  xUF := IniParams.ReadString(CodIBGE, 'UF', '');
  Result := IniParams.ReadString(CodIBGE, 'Nome', '');
end;

function TNFSeWClass.NormatizarAliquota(const Aliquota: Double; DivPor100: Boolean = False): Double;
var
  Aliq: Double;
begin
  if Aliquota < 1 then
    Aliq := Aliquota * 100
  else
    Aliq := Aliquota;

  if DivPor100 then
    Result := Aliq / 100
  else
    Result := Aliq;
end;

function TNFSeWClass.NormatizarItemServico(const Codigo: string): string;
var
  i: Integer;
  item: string;
begin
  item := OnlyNumber(Codigo);

  if Length(item) >= 5 then
  begin
    i := StrToIntDef(item, 0);
    item := Poem_Zeros(i, 6);

    Result := Copy(item, 1, 2) + '.' + Copy(item, 3, 2) + '.' + Copy(item, 5, 2);
  end;

  if Length(item) <= 4 then
  begin
    i := StrToIntDef(item, 0);
    item := Poem_Zeros(i, 4);

    Result := Copy(item, 1, 2) + '.' + Copy(item, 3, 2);
  end;
end;

function TNFSeWClass.GetOpcoes: TXmlWriterOptions;
begin
  Result := TXmlWriterOptions(FOpcoes);
end;

procedure TNFSeWClass.LerParamsTab;
var
  ConteudoParams: AnsiString;
begin
  ConteudoParams := LerParamsTabIniServicos;

  if ConteudoParams = '' then
    ConteudoParams := LerParamsTabInterno;

  FParamsTabW.Text := ConteudoParams;
end;

function TNFSeWClass.LerParamsTabIniServicos: AnsiString;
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

function TNFSeWClass.LerParamsTabInterno: AnsiString;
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

procedure TNFSeWClass.LerParamsTabIni(ApenasSeNaoLido: Boolean);
begin
  if ApenasSeNaoLido and FpIniParamsTabCarregado then
    exit;

  if ParamsTabW.Count = 0 then
    LerParamsTab;

  FIniParamsTabW.SetStrings(ParamsTabW);
  FpIniParamsTabCarregado := True;
end;

function TNFSeWClass.ItemListaServicoDescricao(const Codigo: string): string;
var
  xCodigo: string;
begin
  xCodigo := OnlyNumber(Codigo);

  if FpAOwner.ConfigGeral.TabServicosExt then
    Result := ObterDescricaoServico(xCodigo)
  else
    Result := LerDescricaoServico(xCodigo);
end;

function TNFSeWClass.LerDescricaoServico(const ACodigo: string): string;
begin
  FIniParamsTabW.SetStrings(ParamsTabW);

  Result := ACBrStr(FIniParamsTabW.ReadString(OnlyNumber(ACodigo), 'Descricao', ''));
end;

procedure TNFSeWClass.SetOpcoes(AValue: TXmlWriterOptions);
begin
  FOpcoes := AValue;
end;

procedure TNFSeWClass.SetParamsTabW(const Value: TStrings);
begin
  FParamsTabW := Value;
end;

function TNFSeWClass.GerarCNPJ(const CNPJ: string): TACBrXmlNode;
begin
  Result := AddNode(tcStr, '#34', 'Cnpj', 14, 14, 1, OnlyCPFCNPJAlphaNum(CNPJ), DSC_CNPJ);
end;

function TNFSeWClass.GerarCPFCNPJ(const CPFCNPJ: string): TACBrXmlNode;
var
  aDoc: string;
begin
  aDoc := OnlyAlphaNum(CPFCNPJ);

  Result := CreateElement('CpfCnpj');

  if length(aDoc) <= 11 then
    Result.AppendChild(AddNode(tcStr, '#34', 'Cpf ', 11, 11, 1, aDoc, DSC_CPF))
  else
    Result.AppendChild(AddNode(tcStr, '#34', 'Cnpj', 14, 14, 1, aDoc, DSC_CNPJ));
end;

function TNFSeWClass.GerarXml: Boolean;
begin
  Result := False;
  raise EACBrNFSeException.Create(ClassName + '.GerarXml, não implementado');
end;

function TNFSeWClass.GerarIni: string;
var
  WIni: TNFSeIniWriter;
  Ok: Boolean;
begin
  // Usar o FpAOwner em vez de  FProvider
  if Ambiente = taProducao then
    FpVersaoNT := StrToVersaoNTPadraoNacional(Ok, FpAOwner.ConfigWebServices.Producao.VersaoNT)
  else
    FpVersaoNT := StrToVersaoNTPadraoNacional(Ok, FpAOwner.ConfigWebServices.Homologacao.VersaoNT);

  WIni := TNFSeIniWriter.Create(NFSe, FpAOwner);

  try
    WIni.IniParams := IniParams;
    WIni.GerarSecaoOpcional := Opcoes.GerarTodasSecoes;
    WIni.Documentar := Opcoes.Documentar;

    Result := WIni.GerarArquivoIni;
  finally
    WIni.Free;
  end;
end;

// Reforma Tributária
function TNFSeWClass.GerarXMLIBSCBSNFSe: TACBrXmlNode;
begin
  Result := CreateElement('IBSCBS');

  Result.AppendChild(AddNode(tcInt, '#1', 'cLocalidadeIncid', 7, 7, 1,
                                     NFSe.infNFSe.IBSCBS.cLocalidadeIncid, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xLocalidadeIncid', 1, 15, 1,
                                     NFSe.infNFSe.IBSCBS.xLocalidadeIncid, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pRedutor', 1, 15, 0,
                                             NFSe.infNFSe.IBSCBS.pRedutor, ''));

  Result.AppendChild(GerarXMLIBSCBSValores(NFSe.infNFSe.IBSCBS.Valores));
  Result.AppendChild(GerarXMLIBSCBSTotCIBS(NFSe.infNFSe.IBSCBS.totCIBS));
end;

function TNFSeWClass.GerarXMLIBSCBSValores(
  Valores: TvaloresIBSCBS): TACBrXmlNode;
begin
  Result := CreateElement('valores');

  Result.AppendChild(AddNode(tcDe2, '#1', 'vBC', 1, 15, 1, Valores.vBC, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vCalcAjusteBCIBSCBS', 1, 15, 0,
                                              Valores.vCalcAjusteBCIBSCBS, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vCalcAjusteBCLocImoveis', 1, 15, 0,
                                          Valores.vCalcAjusteBCLocImoveis, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vReceitaBrutaSN', 1, 15, 0,
                                                  Valores.vReceitaBrutaSN, ''));

  Result.AppendChild(GerarXMLIBSCBSValoresUF(Valores.uf));
  Result.AppendChild(GerarXMLIBSCBSValoresMun(Valores.mun));
  Result.AppendChild(GerarXMLIBSCBSValoresFed(Valores.fed));
end;

function TNFSeWClass.GerarXMLIBSCBSValoresUF(
  ValoresUF: TUF): TACBrXmlNode;
begin
  Result := CreateElement('uf');

  Result.AppendChild(AddNode(tcDe2, '#1', 'pIBSUF', 1, 7, 1,
                                                         ValoresUF.pIBSUF, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pRedAliqUF', 1, 7, 0,
                                                     ValoresUF.pRedAliqUF, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pAliqEfetUF', 1, 7, 1,
                                                    ValoresUF.pAliqEfetUF, ''));
end;

function TNFSeWClass.GerarXMLIBSCBSValoresMun(
  ValoresMun: TMun): TACBrXmlNode;
begin
  Result := CreateElement('mun');

  Result.AppendChild(AddNode(tcDe2, '#1', 'pIBSMun', 1, 7, 1,
                                                       ValoresMun.pIBSMun, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pRedAliqMun', 1, 7, 0,
                                                   ValoresMun.pRedAliqMun, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pAliqEfetMun', 1, 7, 1,
                                                  ValoresMun.pAliqEfetMun, ''));
end;

function TNFSeWClass.GerarXMLIBSCBSValoresFed(
  ValoresFed: TFed): TACBrXmlNode;
begin
  Result := CreateElement('fed');

  Result.AppendChild(AddNode(tcDe2, '#1', 'pCBS', 1, 7, 1,
                                                          ValoresFed.pCBS, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pRedAliqCBS', 1, 7, 0,
                                                   ValoresFed.pRedAliqCBS, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pAliqEfetCBS', 1, 7, 1,
                                                  ValoresFed.pAliqEfetCBS, ''));
end;

function TNFSeWClass.GerarXMLIBSCBSTotCIBS(
  totCIBS: TtotCIBS): TACBrXmlNode;
begin
  Result := CreateElement('totCIBS');

  Result.AppendChild(AddNode(tcDe2, '#1', 'vTotNF', 1, 15, 1,
                                                           totCIBS.vTotNF, ''));

  Result.AppendChild(GerarXMLIBSCBSTotCIBSgIBS(totCIBS.gIBS));
  Result.AppendChild(GerarXMLIBSCBSTotCIBSgCBS(totCIBS.gCBS));
  Result.AppendChild(GerarXMLIBSCBSTotCIBSgTribRegular(totCIBS.gTribRegular));
  Result.AppendChild(GerarXMLIBSCBSTotCIBSgTribCompraGov(totCIBS.gTribCompraGov));
  Result.AppendChild(GerarXMLIBSCBSTotCIBSgTribSN(totCIBS.gTribSN));
end;

function TNFSeWClass.GerarXMLIBSCBSTotCIBSgIBS(
  gIBS: TgIBS): TACBrXmlNode;
begin
  Result := CreateElement('gIBS');

  Result.AppendChild(AddNode(tcDe2, '#1', 'vIBSTot', 1, 15, 1,
                                                             gIBS.vIBSTot, ''));

  Result.AppendChild(GerarXMLIBSCBSTotCIBSgIBSUFTot(gIBS.gIBSUFTot));
  Result.AppendChild(GerarXMLIBSCBSTotCIBSgIBSMunTot(gIBS.gIBSMunTot));
end;

function TNFSeWClass.GerarXMLIBSCBSTotCIBSgIBSUFTot(
  gIBSUFTot: TgIBSUFTot): TACBrXmlNode;
begin
  Result := CreateElement('gIBSUFTot');

  Result.AppendChild(AddNode(tcDe2, '#1', 'vIBSUF', 1, 15, 1,
                                                         gIBSUFTot.vIBSUF, ''));
end;

function TNFSeWClass.GerarXMLIBSCBSTotCIBSgIBSMunTot(
  gIBSMunTot: TgIBSMunTot): TACBrXmlNode;
begin
  Result := CreateElement('gIBSMunTot');

  Result.AppendChild(AddNode(tcDe2, '#1', 'vIBSMun', 1, 15, 1,
                                                       gIBSMunTot.vIBSMun, ''));
end;

function TNFSeWClass.GerarXMLIBSCBSTotCIBSgCBS(
  gCBS: TgCBS): TACBrXmlNode;
begin
  Result := CreateElement('gCBS');

  Result.AppendChild(AddNode(tcDe2, '#1', 'vCBS', 1, 15, 1, gCBS.vCBS, ''));
end;

function TNFSeWClass.GerarXMLIBSCBSTotCIBSgTribRegular(
  gTribRegular: TgTribRegularNFSe): TACBrXmlNode;
begin
  Result := CreateElement('gTribRegular');

  Result.AppendChild(AddNode(tcDe2, '#1', 'pAliqEfeRegIBSUF', 1, 15, 1,
                                            gTribRegular.pAliqEfeRegIBSUF, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vTribRegIBSUF', 1, 15, 1,
                                               gTribRegular.vTribRegIBSUF, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pAliqEfeRegIBSMun', 1, 15, 1,
                                           gTribRegular.pAliqEfeRegIBSMun, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vTribRegIBSMun', 1, 15, 1,
                                              gTribRegular.vTribRegIBSMun, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pAliqEfeRegCBS', 1, 15, 1,
                                              gTribRegular.pAliqEfeRegCBS, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vTribRegCBS', 1, 15, 1,
                                              gTribRegular.vTribRegCBS, ''));
end;

function TNFSeWClass.GerarXMLIBSCBSTotCIBSgTribCompraGov(
  gTribCompraGov: TgTribCompraGov): TACBrXmlNode;
begin
  Result := CreateElement('gTribCompraGov');

  Result.AppendChild(AddNode(tcDe2, '#1', 'pIBSUF', 1, 15, 1,
                                                    gTribCompraGov.pIBSUF, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vIBSUF', 1, 15, 1,
                                                    gTribCompraGov.vIBSUF, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pIBSMun', 1, 15, 1,
                                                   gTribCompraGov.pIBSMun, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vIBSMun', 1, 15, 1,
                                                   gTribCompraGov.vIBSMun, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pCBS', 1, 15, 1,
                                                      gTribCompraGov.pCBS, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vCBS', 1, 15, 1,
                                                      gTribCompraGov.vCBS, ''));
end;

function TNFSeWClass.GerarXMLIBSCBSTotCIBSgTribSN(
  gTribSN: TgTribSN): TACBrXmlNode;
begin
  Result := CreateElement('gTribSN');

  Result.AppendChild(AddNode(tcDe2, '#1', 'pIBSSN', 1, 15, 0,
                                                           gTribSN.pIBSSN, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vIBSSN', 1, 15, 0,
                                                           gTribSN.vIBSSN, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pCBSSN', 1, 15, 1,
                                                           gTribSN.pCBSSN, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vCBSSN', 1, 15, 1,
                                                           gTribSN.vCBSSN, ''));
end;

function TNFSeWClass.GerarXMLIBSCBS(IBSCBS: TIBSCBSDPS): TACBrXmlNode;
begin
  Result := CreateElement(TagIBSCBS);

  if FpVersaoNT = ntPNNenhuma then
  begin
    Result.AppendChild(AddNode(tcStr, '#1', 'finNFSe', 1, 1, NrOcorrfinNFSe,
                                             finNFSeToStr(IBSCBS.finNFSe), ''));
  end;

  Result.AppendChild(AddNode(tcStr, '#1', 'indFinal', 1, 1, NrOcorrindFinal,
                                           indFinalToStr(IBSCBS.indFinal), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cIndOp', 6, 6, NrOcorrcIndOp,
                                                            IBSCBS.cIndOp, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'tpOper', 1, 1, NrOcorrtpOper,
                                        tpOperGovNFSeToStr(IBSCBS.tpOper), ''));

  if IBSCBS.gRefNFSe.Count > 0 then
    Result.AppendChild(GerarXMLgRefNFSe(IBSCBS.gRefNFSe));

  Result.AppendChild(AddNode(tcStr, '#1', 'tpEnteGov', 1, 1, 0,
                                         tpEnteGovToStr(IBSCBS.tpEnteGov), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'indDest', 1, 1, NrOcorrindDest,
                                             indDestToStr(IBSCBS.indDest), ''));

  if (IBSCBS.dest.xNome <> '') and GerarDest then
    Result.AppendChild(GerarXMLDestinatario(IBSCBS.dest));

  if ((IBSCBS.imovel.cCIB <> '') or (IBSCBS.imovel.ender.xLgr <> '')) and
     GerarImovel then
    Result.AppendChild(GerarXMLImovel(IBSCBS.imovel));

  Result.AppendChild(GerarXMLIBSCBSTribValores(IBSCBS.valores));
end;

function TNFSeWClass.GerarXMLgRefNFSe(
  gRefNFSe: TgRefNFSeCollection): TACBrXmlNode;
var
  i: Integer;
begin
  Result := nil;

  if gRefNFSe.Count > 0 then
  begin
    if gRefNFSe.Count > 99 then
      wAlerta('BB02', 'gRefNFSe', DSC_REFNFSE, ERR_MSG_MAIOR_MAXIMO + '99');

    Result := FDocument.CreateElement('gRefNFSe');

    for i := 0 to gRefNFSe.Count - 1 do
    begin
      Result.AppendChild(AddNode(tcStr, '#1','refNFSe', 50, 50, 1,
                                             gRefNFSe[i].refNFSe, DSC_REFNFSE));
    end;
  end;
end;

function TNFSeWClass.GerarXMLDestinatario(Dest: TDadosdaPessoa): TACBrXmlNode;
begin
  Result := CreateElement('dest');

  if Dest.CNPJCPF <> '' then
    Result.AppendChild(AddNodeCNPJCPF('#1', '#1', Dest.CNPJCPF))
  else
  if Dest.Nif <> '' then
    Result.AppendChild(AddNode(tcStr, '#1', 'NIF', 1, 40, 1, Dest.Nif, ''))
  else
    Result.AppendChild(AddNode(tcStr, '#1', 'cNaoNIF', 1, 1, 1,
                                                NaoNIFToStr(Dest.cNaoNIF), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xNome', 1, 300, 1, Dest.xNome, ''));

  Result.AppendChild(GerarXMLEnderecoDestinatario(Dest.ender));

  Result.AppendChild(AddNode(tcStr, '#1', 'fone', 6, 20, 0, Dest.fone, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'email', 1, 80, 0, Dest.email, ''));
end;

function TNFSeWClass.GerarXMLEnderecoDestinatario(
  ender: Tender): TACBrXmlNode;
begin
  Result := nil;

  if (ender.endNac.cMun <> 0) or (ender.endExt.cPais <> 0) then
  begin
    Result := CreateElement('end');

    if (ender.endNac.cMun <> 0) then
      Result.AppendChild(GerarXMLEnderecoNacionalDestinatario(ender.endNac))
    else
      Result.AppendChild(GerarXMLEnderecoExteriorDestinatario(ender.endExt));

    Result.AppendChild(AddNode(tcStr, '#1', 'xLgr', 1, 255, 1, ender.xLgr, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nro', 1, 60, 1, ender.nro, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xCpl', 1, 156, 0, ender.xCpl, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xBairro', 1, 60, 1,
                                                            ender.xBairro, ''));
  end;
end;

function TNFSeWClass.GerarXMLEnderecoNacionalDestinatario(
  endNac: TendNac): TACBrXmlNode;
begin
  Result := nil;

  if endNac.CEP <> '' then
  begin
    Result := CreateElement('endNac');

    Result.AppendChild(AddNode(tcInt, '#1', 'cMun', 7, 7, 1, endNac.cMun, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'CEP', 8, 8, 1, endNac.CEP, ''));
  end;
end;

function TNFSeWClass.GerarXMLEnderecoExteriorDestinatario(
  endExt: TendExt): TACBrXmlNode;
begin
  Result := CreateElement('endExt');

  Result.AppendChild(AddNode(tcStr, '#1', 'cPais', 2, 2, 1,
                                     CodIBGEPaisToSiglaISO2(endExt.cPais), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cEndPost', 1, 11, 1,
                                                          endExt.cEndPost, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xCidade', 1, 60, 1,
                                                           endExt.xCidade, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xEstProvReg', 1, 60, 1,
                                                       endExt.xEstProvReg, ''));
end;

function TNFSeWClass.GerarXMLImovel(Imovel: TDadosimovel): TACBrXmlNode;
begin
  Result := nil;

  if (Imovel.cCIB <> '') or (Imovel.ender.CEP <> '') or
     (Imovel.ender.endExt.cEndPost <> '') then
  begin
    Result := CreateElement('imovel');

    Result.AppendChild(AddNode(tcStr, '#1', 'inscImobFisc', 1, 30, 0,
                                                      Imovel.inscImobFisc, ''));

    if (Imovel.cCIB <> '') then
      Result.AppendChild(AddNode(tcStr, '#1', 'cCIB', 1, 8, 1,
                                                               Imovel.cCIB, ''))
    else
      Result.AppendChild(GerarXMLEnderecoNacionalImovel(Imovel.ender));
  end;
end;

function TNFSeWClass.GerarXMLEnderecoNacionalImovel(
  ender: TenderImovel): TACBrXmlNode;
begin
  Result := nil;

  if (ender.CEP <> '') or (ender.endExt.cEndPost <> '') then
  begin
    Result := CreateElement('end');

    if (ender.CEP <> '') then
      Result.AppendChild(AddNode(tcStr, '#1', 'CEP', 8, 8, 1, ender.CEP, ''))
    else
      Result.AppendChild(GerarXMLEnderecoExteriorImovel(ender.endExt));

    Result.AppendChild(AddNode(tcStr, '#1', 'xLgr', 1, 255, 1, ender.xLgr, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nro', 1, 60, 1, ender.nro, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xCpl', 1, 156, 0, ender.xCpl, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xBairro', 1, 60, 1,
                                                            ender.xBairro, ''));
  end;
end;

function TNFSeWClass.GerarXMLEnderecoExteriorImovel(
  endExt: TendExt): TACBrXmlNode;
begin
  Result := CreateElement('endExt');

  Result.AppendChild(AddNode(tcStr, '#1', 'cEndPost', 1, 11, 1,
                                                          endExt.cEndPost, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xCidade', 1, 60, 1,
                                                           endExt.xCidade, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xEstProvReg', 1, 60, 1,
                                                       endExt.xEstProvReg, ''));
end;

function TNFSeWClass.GerarXMLIBSCBSTribValores(
  valores: Tvalorestrib): TACBrXmlNode;
begin
  Result := CreateElement('valores');

  if (valores.gReeRepRes.documentos.Count > 0) and GerargReeRepRes then
    Result.AppendChild(GerarXMLgReeRepRes(valores.gReeRepRes));

  Result.AppendChild(GerarXMLTributos(valores.trib));
end;

function TNFSeWClass.GerarXMLgReeRepRes(
  gReeRepRes: TgReeRepRes): TACBrXmlNode;
var
  nodeArray: TACBrXmlNodeArray;
  i: Integer;
begin
  Result := CreateElement('gReeRepRes');

  nodeArray := GerarXMLDocumentos;

  if nodeArray <> nil then
  begin
    for i := 0 to Length(nodeArray) - 1 do
    begin
      Result.AppendChild(nodeArray[i]);
    end;
  end;
end;

function TNFSeWClass.GerarXMLDocumentos: TACBrXmlNodeArray;
var
  i: integer;
begin
  Result := nil;
  SetLength(Result, NFSe.IBSCBS.valores.gReeRepRes.documentos.Count);

  for i := 0 to NFSe.IBSCBS.valores.gReeRepRes.documentos.Count - 1 do
  begin
    Result[i] := CreateElement('documentos');

    if NFSe.IBSCBS.valores.gReeRepRes.documentos[i].dFeNacional.chaveDFe <> '' then
      Result[i].AppendChild(GerarXMLdFeNacional(NFSe.IBSCBS.valores.gReeRepRes.documentos[i].dFeNacional))
    else
    begin
      if NFSe.IBSCBS.valores.gReeRepRes.documentos[i].docFiscalOutro.cMunDocFiscal > 0 then
        Result[i].AppendChild(GerarXMLdocFiscalOutro(NFSe.IBSCBS.valores.gReeRepRes.documentos[i].docFiscalOutro))
      else
      if NFSe.IBSCBS.valores.gReeRepRes.documentos[i].docOutro.nDoc <> '' then
        Result[i].AppendChild(GerarXMLdocOutro(NFSe.IBSCBS.valores.gReeRepRes.documentos[i].docOutro));
    end;

    if NFSe.IBSCBS.valores.gReeRepRes.documentos[i].fornec.xNome <> '' then
      Result[i].AppendChild(GerarXMLfornec(NFSe.IBSCBS.valores.gReeRepRes.documentos[i].fornec));

    Result[i].AppendChild(AddNode(tcDat, '#1', 'dtEmiDoc', 10, 10, 1,
                    NFSe.IBSCBS.valores.gReeRepRes.documentos[i].dtEmiDoc, ''));

    Result[i].AppendChild(AddNode(tcDat, '#1', 'dtCompDoc', 10, 10, 1,
                   NFSe.IBSCBS.valores.gReeRepRes.documentos[i].dtCompDoc, ''));

    Result[i].AppendChild(AddNode(tcStr, '#1', 'tpReeRepRes', 2, 2, 1,
      tpReeRepResToStr(NFSe.IBSCBS.valores.gReeRepRes.documentos[i].tpReeRepRes), ''));

    Result[i].AppendChild(AddNode(tcStr, '#1', 'xTpReeRepRes', 0, 150, 0,
                NFSe.IBSCBS.valores.gReeRepRes.documentos[i].xTpReeRepRes, ''));

    Result[i].AppendChild(AddNode(tcDe2, '#1', 'vlrReeRepRes', 1, 15, 1,
                NFSe.IBSCBS.valores.gReeRepRes.documentos[i].vlrReeRepRes, ''));
  end;

  if NFSe.Servico.Valores.DocDeducao.Count > 1000 then
    wAlerta('#1', 'documentos', '', ERR_MSG_MAIOR_MAXIMO + '1000');
end;

function TNFSeWClass.GerarXMLdFeNacional(
  dFeNacional: TdFeNacional): TACBrXmlNode;
begin
  Result := CreateElement('dFeNacional');

  Result.AppendChild(AddNode(tcStr, '#1', 'tipoChaveDFe', 1, 1, 1,
                              tipoChaveDFeToStr(dFeNacional.tipoChaveDFe), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xTipoChaveDFe', 1, 255, 0,
                                                dFeNacional.xTipoChaveDFe, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'chaveDFe', 1, 50, 1,
                                                     dFeNacional.chaveDFe, ''));
end;

function TNFSeWClass.GerarXMLdocFiscalOutro(
  docFiscalOutro: TdocFiscalOutro): TACBrXmlNode;
begin
  Result := CreateElement('docFiscalOutro');

  Result.AppendChild(AddNode(tcInt, '#1', 'cMunDocFiscal', 7, 7, 1,
                                             docFiscalOutro.cMunDocFiscal, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nDocFiscal', 1, 255, 1,
                                                docFiscalOutro.nDocFiscal, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xDocFiscal', 1, 255, 1,
                                                docFiscalOutro.xDocFiscal, ''));
end;

function TNFSeWClass.GerarXMLdocOutro(docOutro: TdocOutro): TACBrXmlNode;
begin
  Result := CreateElement('docOutro');

  Result.AppendChild(AddNode(tcStr, '#1', 'nDoc', 1, 255, 1,
                                                            docOutro.nDoc, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xDoc', 1, 255, 1,
                                                            docOutro.xDoc, ''));
end;

function TNFSeWClass.GerarXMLfornec(fornec: Tfornec): TACBrXmlNode;
begin
  Result := CreateElement('fornec');

  if fornec.CNPJCPF <> '' then
    Result.AppendChild(AddNodeCNPJCPF('#1', '#1', fornec.CNPJCPF))
  else
  if fornec.Nif <> '' then
    Result.AppendChild(AddNode(tcStr, '#1', 'NIF', 1, 40, 1,
                                                     fornec.Nif, ''))
  else
    Result.AppendChild(AddNode(tcStr, '#1', 'cNaoNIF', 1, 1, 1,
                                   NaoNIFToStr(fornec.cNaoNIF), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xNome', 1, 150, 1,
                                                             fornec.xNome, ''));
end;

function TNFSeWClass.GerarXMLTributos(
  trib: Ttrib): TACBrXmlNode;
begin
  Result := CreateElement('trib');

  Result.AppendChild(GerarXMLgIBSCBS(trib.gIBSCBS));
end;

function TNFSeWClass.GerarXMLgIBSCBS(
  gIBSCBS: TgIBSCBS): TACBrXmlNode;
begin
  Result := CreateElement('gIBSCBS');

  Result.AppendChild(AddNode(tcStr, '#1', TagCST, 3, 3, NrOcorrCST,
                                              CSTIBSCBSToStr(gIBSCBS.CST), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cClassTrib', 6, 6, 1,
                                                       gIBSCBS.cClassTrib, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cCredPres', 2, 2, NrOcorrcCredPres,
                                        cCredPresToStr(gIBSCBS.cCredPres), ''));

  if (gIBSCBS.gTribRegular.CSTReg <> cstNenhum) and
     (gIBSCBS.gTribRegular.cClassTribReg <> '') and GerarTribRegular then
    Result.AppendChild(GerarXMLgTribRegular(gIBSCBS.gTribRegular));

  if ((gIBSCBS.gDif.pDifUF > 0) or (gIBSCBS.gDif.pDifMun > 0) or
     (gIBSCBS.gDif.pDifCBS > 0)) and GerargDif then
    Result.AppendChild(GerarXMLgDif(gIBSCBS.gDif));
end;

function TNFSeWClass.GerarXMLgTribRegular(
  gTribRegular: TgTribRegular): TACBrXmlNode;
begin
  Result := CreateElement('gTribRegular');

  Result.AppendChild(AddNode(tcStr, '#1', TagCSTReg, 3, 3, NrOcorrCSTReg,
                                      CSTIBSCBSToStr(gTribRegular.CSTReg), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cClassTribReg', 6, 6, 1,
                                               gTribRegular.cClassTribReg, ''));
end;

function TNFSeWClass.GerarXMLgDif(gDif: TgDif): TACBrXmlNode;
begin
  Result := CreateElement('gDif');

  Result.AppendChild(AddNode(tcDe2, '#1', 'pDifUF', 1, 15, 1,
                                                              gDif.pDifUF, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pDifMun', 1, 15, 1,
                                                             gDif.pDifMun, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pDifCBS', 1, 15, 1,
                                                             gDif.pDifCBS, ''));
end;

function TNFSeWClass.Gerar_pgtoVinc(gpgtoVinc: TgPgtoVinc): TACBrXmlNode;
var
  nodeArray: TACBrXmlNodeArray;
  i: integer;
begin
  Result := nil;

  if gpgtoVinc.pgto.Count > 0 then
  begin
    Result := CreateElement('gPgtoVinc');

    nodeArray := Gerar_pgto(gpgtoVinc.pgto);
    for i := 0 to gpgtoVinc.pgto.Count - 1 do
    begin
      Result.AppendChild(nodeArray[i]);
    end;
  end;
end;

function TNFSeWClass.Gerar_pgto(pgto: TpgtoCollection): TACBrXmlNodeArray;
var
  i: integer;
begin
  Result := nil;

  SetLength(Result, pgto.Count);

  for i := 0 to pgto.Count - 1 do
  begin
    Result[i] := CreateElement('pgto');

    Result[i].SetAttribute('nPag', IntToStr(pgto[i].nPag));

    Result[i].SetAttribute('idTransacao', pgto[i].idTransacao);

    Result[i].AppendChild(AddNode(tcStr, '#44', 'tpMeioPgto', 2, 2, 1,
                                           pgto[i].tpMeioPgto, DSC_TPMEIOPGTO));

    Result[i].AppendChild(AddNode(tcStr, '#44', 'CNPJReceb', 14, 14, 1,
                        OnlyCPFCNPJAlphaNum(pgto[i].CNPJReceb), DSC_CNPJRECEB));

    Result[i].AppendChild(AddNode(tcStr, '#44', 'CNPJBasePSP', 8, 8, 1,
                    OnlyCPFCNPJAlphaNum(pgto[i].CNPJBasePSP), DSC_CNPJBASEPSP));
  end;

  if pgto.Count > 99 then
    wAlerta('#42', 'pgto', '', ERR_MSG_MAIOR_MAXIMO + '99');

  if pgto.Count < 1 then
    wAlerta('#42', 'pgto', '', ERR_MSG_MENOR_MINIMO + '1');
end;

end.
