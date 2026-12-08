{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2022 Daniel Simoes de Almeida               }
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

unit PadraoNacional.GravarXml;

interface

uses
  SysUtils, Classes, StrUtils, IniFiles,
  ACBrXmlBase,
  ACBrXmlDocument,
  ACBrNFSeXClass,
  ACBrDFe.Conversao,
  ACBrNFSeXConversao,
  ACBrNFSeXGravarXml;

type
  { TNFSeW_PadraoNacional }

  TNFSeW_PadraoNacional = class(TNFSeWClass)
  private
    function DevoGerarXMLObra: Boolean;

  protected
    FpVersao: string;
    LSecao: string;
//    FpVersaoNT: TVersaoNTPadraoNacional;

    function GerarChaveDPS(const AcMun, ACNPJCPF, ASerie, ANumero: string): string;
    function GerarChaveNFSe(const AcMun, AAmbGer, ACNPJCPF,
      ANumero, AUF: string; ADataEmis: TDateTime; ACodNum: Int64): string;
    function CodigoLocalEmissao: Integer;

    function GerarXMLNFSe: TACBrXmlNode;
    function GerarXMLInfNFSe: TACBrXmlNode;
    function GerarXMLEmitente: TACBrXmlNode;
    function GerarXMLEnderecoEmitente: TACBrXmlNode;
    function GerarXMLValoresNFSe: TACBrXmlNode;

    function GerarXMLDPS: TACBrXmlNode; virtual;

    function GerarXMLInfDps: TACBrXmlNode; virtual;
    function GerarXMLIBSCBS(IBSCBS: TIBSCBSDPS): TACBrXmlNode; override;
    function GerarXMLIBSCBSTribValores(valores: Tvalorestrib): TACBrXmlNode; override;
    function GerarXMLgIBSCBS(gIBSCBS: TgIBSCBS): TACBrXmlNode; override;

    // NT 009
    function GerarXMLImovelNT009(Imovel: TDadosimovel): TACBrXmlNode;
    function GerarXMLgLocacao(gLocacao: TgLocacao): TACBrXmlNode;
    function GerarXMLgUnidImob(gUnidImob: TgUnidImobCollectionItem): TACBrXmlNode;
    function GerarXMLEnderImovel(ender: TenderImovel): TACBrXmlNode;
    function GerarXMLgAjusteBCLocImoveis(gAjusteBCLocImoveis: TgAjusteBCLocImoveisCollectionItem): TACBrXmlNode;
    function GerarXMLbensMoveis(bensMoveis: TbensMoveisCollectionItem): TACBrXmlNode;
    function GerarXMLcondominios(condominios: Tcondominios): TACBrXmlNode;
    function GerarXMLgCobranca(gCobranca: TgCobrancaCollectionItem): TACBrXmlNode;
    function GerarXMLgDetCobranca(gDetCobranca: TgDetCobrancaCollectionItem): TACBrXmlNode;
    function GerarXMLgDesconto(gDesconto: TgDescontoCollectionItem): TACBrXmlNode;

    function GerarXMLSubstituicao: TACBrXmlNode;

    function GerarXMLPrestador: TACBrXmlNode; virtual;
    function GerarXMLEnderecoPrestador: TACBrXmlNode;
    function GerarXMLEnderecoNacionalPrestador: TACBrXmlNode;
    function GerarXMLEnderecoExteriorPrestador: TACBrXmlNode;
    function GerarXMLRegimeTributacaoPrestador: TACBrXmlNode;

    function GerarXMLTomador: TACBrXmlNode;
    function GerarXMLEnderecoTomador: TACBrXmlNode;
    function GerarXMLEnderecoNacionalTomador: TACBrXmlNode; virtual;
    function GerarXMLEnderecoExteriorTomador: TACBrXmlNode;

    function GerarXMLIntermediario: TACBrXmlNode;
    function GerarXMLEnderecoIntermediario: TACBrXmlNode;
    function GerarXMLEnderecoNacionalIntermediario: TACBrXmlNode;
    function GerarXMLEnderecoExteriorIntermediario: TACBrXmlNode;

    function GerarXMLServico: TACBrXmlNode; virtual;
    function GerarXMLLocalPrestacao: TACBrXmlNode;
    function GerarXMLCodigoServico: TACBrXmlNode; virtual;
    function GerarXMLComercioExterior: TACBrXmlNode;
    function GerarXMLLocacaoSubLocacao: TACBrXmlNode;
    function GerarXMLObra: TACBrXmlNode; virtual;
    function GerarXMLEnderecoObra: TACBrXmlNode;
    function GerarXMLEnderecoExteriorObra: TACBrXmlNode; virtual;
    function GerarXMLAtividadeEvento: TACBrXmlNode; virtual;
    function GerarXMLEnderecoEvento: TACBrXmlNode; virtual;
    function GerarXMLEnderecoExteriorEvento: TACBrXmlNode; virtual;
    function GerarXMLExploracaoRodoviaria: TACBrXmlNode;
    function GerarXMLInformacoesComplementares: TACBrXmlNode;
    function GerarXMLgItemPed: TACBrXMLNode;

    function GerarXMLValores: TACBrXmlNode;

    function GerarXMLServicoPrestado: TACBrXmlNode;
    function GerarXMLDescontos: TACBrXmlNode;
    function GerarXMLAjusteBC: TACBrXmlNode;
    function GerarXMLDocAjusteBC: TACBrXmlNode;
    function GerarXMLListaDocAjusteBC: TACBrXmlNodeArray;
    function GerarXMLFornecAjusteBC(fornec: TInfoPessoa): TACBrXmlNode;
    function GerarXMLEnderecoFornecAjusteBC(Endereco: TEndereco): TACBrXmlNode;
    function GerarXMLEnderecoNacionalFornecAjusteBC(Endereco: TEndereco): TACBrXmlNode;
    function GerarXMLEnderecoExteriorFornecAjusteBC(Endereco: TEndereco): TACBrXmlNode;
    function GerarXMLDeducoes: TACBrXmlNode;
    function GerarXMLDocDeducoes: TACBrXmlNode;
    function GerarXMLListaDocDeducoes: TACBrXmlNodeArray;
    function GerarXMLNFSeMunicipio(Item: Integer): TACBrXmlNode;
    function GerarXMLNFNFS(Item: Integer): TACBrXmlNode;

    function GerarXMLFornecedor(Item: Integer): TACBrXmlNode; virtual;
    function GerarXMLEnderecoFornecedor(Item: Integer): TACBrXmlNode;
    function GerarXMLEnderecoNacionalFornecedor(Item: Integer): TACBrXmlNode;
    function GerarXMLEnderecoExteriorFornecedor(Item: Integer): TACBrXmlNode;

    function GerarXMLTributacao: TACBrXmlNode;
    function GerarXMLTributacaoMunicipal: TACBrXmlNode; virtual;
    function GerarXMLBeneficioMunicipal: TACBrXmlNode;
    function GerarXMLExigibilidadeSuspensa: TACBrXmlNode;
    function GerarXMLTributacaoFederal: TACBrXmlNode;
    function GerarXMLTributacaoOutrosPisCofins: TACBrXmlNode;
    function GerarXMLTotalTributos: TACBrXmlNode;
    function GerarXMLValorTotalTributos: TACBrXmlNode;
    function GerarXMLPercentualTotalTributos: TACBrXmlNode;

    //====== Gerar o Arquivo INI=========================================
    procedure GerarINIIdentificacaoNFSe(const AINIRec: TMemIniFile);
    procedure GerarINIIdentificacaoRps(AINIRec: TMemIniFile);
    procedure GerarININFSeSubstituicao(AINIRec: TMemIniFile);
    procedure GerarINIDadosPrestador(AINIRec: TMemIniFile);
    procedure GerarINIDadosTomador(AINIRec: TMemIniFile);
    procedure GerarINIDadosIntermediario(AINIRec: TMemIniFile);
    procedure GerarINIDadosServico(AINIRec: TMemIniFile);
    procedure GerarINIComercioExterior(AINIRec: TMemIniFile);
    procedure GerarINILocacaoSubLocacao(AINIRec: TMemIniFile);
    procedure GerarINIConstrucaoCivil(AINIRec: TMemIniFile);
    procedure GerarINIEvento(AINIRec: TMemIniFile);
    procedure GerarINIRodoviaria(AINIRec: TMemIniFile);
    procedure GerarINIInformacoesComplementares(AINIRec: TMemIniFile);
    procedure GerarINIInformacoesComplementaresgItemPed(AINIRec: TMemIniFile);
    procedure GerarINIValores(AINIRec: TMemIniFile);
    procedure GerarINIDocumentosDeducoes(AINIRec: TMemIniFile);
    procedure GerarINIDocumentosDeducoesFornecedor(AINIRec: TMemIniFile;
      fornec: TInfoPessoa; Indice: Integer);
    procedure GerarINIDocAjusteBC(AINIRec: TMemIniFile);
    procedure GerarINIDocAjusteBCFornec(AINIRec: TMemIniFile;
      fornec: TInfoPessoa; Indice: Integer);
    procedure GerarINIValoresTribMun(AINIRec: TMemIniFile);
    procedure GerarINIValoresTribFederal(AINIRec: TMemIniFile);
    procedure GerarINIValoresTotalTrib(AINIRec: TMemIniFile);
    // NFS-e
    procedure GerarINIDadosEmitente(const AINIRec: TMemIniFile);
    procedure GerarINIValoresNFSe(const AINIRec: TMemIniFile);

    procedure GerarIniRps(AINIRec: TMemIniFile);
    procedure GerarIniNfse(AINIRec: TMemIniFile);
  public
    function GerarXml: Boolean; override;
    function GerarIni: string; override;
  end;

implementation

uses
  ACBrUtil.Base,
  ACBrUtil.DateTime,
  ACBrUtil.Strings,
  ACBrNFSeXConsts,
  ACBrNFSeX,
  ACBrValidador;

//==============================================================================
// Essa unit tem por finalidade exclusiva gerar o XML do RPS do provedor:
//     PadraoNacional
//==============================================================================

{ TNFSeW_PadraoNacional }

function TNFSeW_PadraoNacional.CodigoLocalEmissao: Integer;
begin
  Result := StrToIntDef(NFSe.cLocEmi, 0);

  if Result = 0 then
  begin
    case NFSe.tpEmit of
      teTomador:
        Result := StrToIntDef(NFSe.Tomador.Endereco.CodigoMunicipio, 0);
      teIntermediario:
        Result := StrToIntDef(NFSe.Intermediario.Endereco.CodigoMunicipio, 0);
    else
      Result := StrToIntDef(NFSe.Prestador.Endereco.CodigoMunicipio, 0);
    end;
  end;
end;

function TNFSeW_PadraoNacional.DevoGerarXMLObra: Boolean;
begin
  Result := (NFSe.ConstrucaoCivil.CodigoObra <> '') or
            (NFSE.ConstrucaoCivil.Cib <> '') or
            (NFSe.ConstrucaoCivil.Endereco.CEP <> '');
end;

function TNFSeW_PadraoNacional.GerarChaveDPS(const AcMun, ACNPJCPF, ASerie,
  ANumero: string): string;
var
  cMun, vSerie, vNumero, vCNPJ, tpInsc: string;
begin
  {
  A regra de formação do identificador de 45 posições da DPS é:
  "DPS" + Cód.Mun (7) + Tipo de Inscrição Federal (1) +
  Inscrição Federal (14 - CPF completar com 000 à esquerda) + Série DPS (5)+
  Núm. DPS (15)
  }
  cMun  := Poem_Zeros(AcMun, 7);
  vCNPJ := OnlyCPFCNPJAlphaNum(ACNPJCPF);

  if Length(vCNPJ) = 11 then
    tpInsc := '1'
  else
    tpInsc := '2';

  vCNPJ   := PadLeft(vCNPJ, 14, '0');
  vSerie  := Poem_Zeros(ASerie, 5);
  vNumero := Poem_Zeros(ANumero, 15);

  Result := cMun + tpInsc + vCNPJ + vSerie + vNumero;
end;

function TNFSeW_PadraoNacional.GerarChaveNFSe(const AcMun, AAmbGer, ACNPJCPF,
  ANumero, AUF: string; ADataEmis: TDateTime; ACodNum: Int64): string;
var
  cMun, vCodNum, vNumero, vCNPJ, tpInsc, vDataEmis: string;
begin
    {
    A formação do identificador de 53 posições da NFS é:

    "NFS" + Cód.Mun. (7) + Amb.Ger. (1) + Tipo de Inscrição Federal (1) +
    Inscrição Federal (14 - CPF completar com 000 à esquerda) +
    nNFSe (13) + AnoMes Emis. da DPS (4) + Cód.Num. (9) + DV (1)

    Código numérico de 9 Posições numérico, aleatório,
    gerado automaticamente pelo sistema gerador da NFS-e.
    }

  cMun  := Poem_Zeros(AcMun, 7);
  vCNPJ := OnlyCPFCNPJAlphaNum(ACNPJCPF);

  if Length(vCNPJ) = 11 then
    tpInsc := '1'
  else
    tpInsc := '2';

  vCNPJ   := PadLeft(vCNPJ, 14, '0');
  vNumero := Poem_Zeros(ANumero, 13);
  vDataEmis := FormatDateTime('YYMM', AjustarDataHoraParaUf(ADataEmis, AUF));
  vCodNum  := Poem_Zeros(ACodNum, 9);

  Result := cMun + AAmbGer + tpInsc + vCNPJ + vNumero + vDataEmis + vCodNum;
  Result := Result + Modulo11(Result);
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoEmitente: TACBrXmlNode;
var
  Endereco, Numero, Complemento, Bairro, CodigoMunicipio, UF, CEP: string;
begin
  case NFSe.tpEmit of
    tePrestador:
      begin
        Endereco := NFSe.Prestador.Endereco.Endereco;
        Numero := NFSe.Prestador.Endereco.Numero;
        Complemento := NFSe.Prestador.Endereco.Complemento;
        Bairro := NFSe.Prestador.Endereco.Bairro;
        CodigoMunicipio := NFSe.Prestador.Endereco.CodigoMunicipio;
        UF := NFSe.Prestador.Endereco.UF;
        CEP := NFSe.Prestador.Endereco.CEP;
      end;

    teTomador:
      begin
        Endereco := NFSe.Tomador.Endereco.Endereco;
        Numero := NFSe.Tomador.Endereco.Numero;
        Complemento := NFSe.Tomador.Endereco.Complemento;
        Bairro := NFSe.Tomador.Endereco.Bairro;
        CodigoMunicipio := NFSe.Tomador.Endereco.CodigoMunicipio;
        UF := NFSe.Tomador.Endereco.UF;
        CEP := NFSe.Tomador.Endereco.CEP;
      end;

    teIntermediario:
      begin
        Endereco := NFSe.Intermediario.Endereco.Endereco;
        Numero := NFSe.Intermediario.Endereco.Numero;
        Complemento := NFSe.Intermediario.Endereco.Complemento;
        Bairro := NFSe.Intermediario.Endereco.Bairro;
        CodigoMunicipio := NFSe.Intermediario.Endereco.CodigoMunicipio;
        UF := NFSe.Intermediario.Endereco.UF;
        CEP := NFSe.Intermediario.Endereco.CEP;
      end;
  end;

  Result := CreateElement('enderNac');

  Result.AppendChild(AddNode(tcStr, '#1', 'xLgr', 1, 255, 1, Endereco, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nro', 1, 60, 1, Numero, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xCpl', 1, 156, 0, Complemento, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xBairro', 1, 60, 1, Bairro, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cMun', 7, 7, 1, CodigoMunicipio, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'UF', 2, 2, 1, UF, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'CEP', 8, 8, 1, CEP, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLEmitente: TACBrXmlNode;
var
  CPFCNPJ, NIF, CAEPF, IM, Nome, Fantasia, Telefone, Email: string;
  cNaoNIF: TNaoNIF;
begin
  Result := CreateElement('emit');

  case NFSe.tpEmit of
    tePrestador:
      begin
        CPFCNPJ := NFSe.Prestador.IdentificacaoPrestador.CpfCnpj;
        NIF := NFSe.Prestador.IdentificacaoPrestador.Nif;
        cNaoNIF := NFSe.Prestador.IdentificacaoPrestador.cNaoNIF;
        CAEPF := NFSe.Prestador.IdentificacaoPrestador.CAEPF;
        IM := NFSe.Prestador.IdentificacaoPrestador.InscricaoMunicipal;
        Nome := NFSe.Prestador.RazaoSocial;
        Fantasia := NFSe.Prestador.NomeFantasia;
        Telefone := NFSe.Prestador.Contato.Telefone;
        Email := NFSe.Prestador.Contato.Email;
      end;

    teTomador:
      begin
        CPFCNPJ := NFSe.Tomador.IdentificacaoTomador.CpfCnpj;
        NIF := NFSe.Tomador.IdentificacaoTomador.Nif;
        cNaoNIF := NFSe.Tomador.IdentificacaoTomador.cNaoNIF;
        CAEPF := NFSe.Tomador.IdentificacaoTomador.CAEPF;
        IM := NFSe.Tomador.IdentificacaoTomador.InscricaoMunicipal;
        Nome := NFSe.Tomador.RazaoSocial;
        Fantasia := NFSe.Tomador.NomeFantasia;
        Telefone := NFSe.Tomador.Contato.Telefone;
        Email := NFSe.Tomador.Contato.Email;
      end;

  else
    // Intermediario
    begin
      CPFCNPJ := NFSe.Intermediario.Identificacao.CpfCnpj;
      NIF := NFSe.Intermediario.Identificacao.Nif;
      cNaoNIF := NFSe.Intermediario.Identificacao.cNaoNIF;
      CAEPF := NFSe.Intermediario.Identificacao.CAEPF;
      IM := NFSe.Intermediario.Identificacao.InscricaoMunicipal;
      Nome := NFSe.Intermediario.RazaoSocial;
      Fantasia := '';
      Telefone := NFSe.Intermediario.Contato.Telefone;
      Email := NFSe.Intermediario.Contato.Email;
    end;
  end;

  if CPFCNPJ <> '' then
    Result.AppendChild(AddNodeCNPJCPF('#1', '#1', CPFCNPJ))
  else
  begin
    if NIF <> '' then
      Result.AppendChild(AddNode(tcStr, '#1', 'NIF', 1, 40, 1, NIF, ''))
    else
      Result.AppendChild(AddNode(tcStr, '#1', 'cNaoNIF', 1, 1, 1,
                                                     NaoNIFToStr(cNaoNIF), ''));
  end;

  Result.AppendChild(AddNode(tcStr, '#1', 'CAEPF', 1, 14, 0, CAEPF, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'IM', 1, 15, 0, IM, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xNome', 1, 300, 0, Nome, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xFant', 1, 150, 0, Fantasia, ''));

  Result.AppendChild(GerarXMLEnderecoEmitente);

  Result.AppendChild(AddNode(tcStr, '#1', 'fone', 6, 20, 0, Telefone, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'email', 1, 80, 0, Email, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLValoresNFSe: TACBrXmlNode;
var
  LValor: double;
begin
  Result := CreateElement('valores');

  Result.AppendChild(AddNode(tcDe2, '#1', 'vCalcDR', 1, 15, 0,
                                       NFSe.Servico.Valores.ValorDeducoes, ''));

  if NFSe.Servico.Valores.tribMun.tpBM <> tbNenhum then
  begin
    Result.AppendChild(AddNode(tcStr, '#1', 'tpBM', 1, 1, 0,
                             tpBMToStr(NFSe.Servico.Valores.tribMun.tpBM), ''));

    case NFSe.Servico.Valores.tribMun.tpBM of
      tbIsencao:
        Result.AppendChild(AddNode(tcDe2, '#1', 'vCalcBM', 1, 15, 0, 0, ''));

      tbReducaoBCvalor:
        Result.AppendChild(AddNode(tcDe2, '#1', 'vCalcBM', 1, 15, 0,
                                    NFSe.Servico.Valores.tribMun.vRedBCBM, ''));

      tbReducaoBCperc,
      tbAliquota:
        Result.AppendChild(AddNode(tcDe2, '#1', 'vCalcBM', 1, 15, 0,
                                    NFSe.Servico.Valores.tribMun.pRedBCBM, ''));
    end;
  end;

  Result.AppendChild(AddNode(tcDe2, '#1', 'vBC', 1, 15, 0,
                                         NFSe.Servico.Valores.BaseCalculo, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pAliqAplic', 1, 3, 0,
                                            NFSe.Servico.Valores.Aliquota, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vISSQN', 1, 15, 0,
                                            NFSe.Servico.Valores.ValorIss, ''));

  if NFSe.infNFSe.valores.vTotalRet > 0 then
    LValor := NFSe.infNFSe.valores.vTotalRet
  else
    LValor := NFSe.Servico.Valores.ValorIssRetido;

  Result.AppendChild(AddNode(tcDe2, '#1', 'vTotalRet', 1, 15, 0, LValor, ''));

  if NFSe.infNFSe.valores.ValorLiquidoNfse > 0 then
    LValor := NFSe.infNFSe.valores.ValorLiquidoNfse
  else
    LValor := NFSe.Servico.Valores.ValorLiquidoNfse;

  Result.AppendChild(AddNode(tcDe2, '#1', 'vLiq', 1, 15, 1, LValor, ''));

  if VersaoNFSe = ve100 then
    Result.AppendChild(AddNode(tcStr, '#1', 'xOutInf', 1, 2000, 0,
                                                   NFSe.OutrasInformacoes, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLDPS: TACBrXmlNode;
var
  chave, CodigoMun, CNPJ: string;
  xmlNode: TACBrXmlNode;
begin
  if CodMunEmit <> 0 then
    CodigoMun := IntToStr(CodMunEmit)
  else
    CodigoMun := IntToStr(CodigoLocalEmissao);

  CNPJ := Trim(CNPJEmitente);

  if CNPJ = '' then
    CNPJ := Trim(NFSe.Prestador.IdentificacaoPrestador.CpfCnpj);

  chave := GerarChaveDPS(CodigoMun,
                         CNPJ,
                         NFSe.IdentificacaoRps.Serie,
                         NFSe.IdentificacaoRps.Numero);

  NFSe.InfID.ID := 'DPS' + chave;

  if IDDPSVazio then
    NFSe.InfID.ID := '';

  Result := CreateElement('DPS');
  Result.SetAttribute('versao', FpVersao);
  Result.SetNamespace(FpAOwner.ConfigMsgDados.LoteRps.xmlns, Self.PrefixoPadrao);

  xmlNode := GerarXMLInfDps;
  Result.AppendChild(xmlNode);
end;

function TNFSeW_PadraoNacional.GerarXMLInfNFSe: TACBrXmlNode;
var
  chave, xLocEmi, xUF, xLocPrestacao, xLocIncid, CodigoMun, CNPJ, ldhProc,
  lnDFSe: string;
  cLocIncid: Integer;
  xmlNode: TACBrXmlNode;
begin
  if CodMunEmit <> 0 then
    CodigoMun := IntToStr(CodMunEmit)
  else
    CodigoMun := IntToStr(CodigoLocalEmissao);

  CNPJ := Trim(CNPJEmitente);

  if CNPJ = '' then
    CNPJ := Trim(NFSe.Prestador.IdentificacaoPrestador.CpfCnpj);

  if NFSe.infNFSe.nDFSe <> '' then
    lnDFSe := NFSe.infNFSe.nDFSe
  else
    lnDFSe := NFSe.IdentificacaoRps.Numero;

  chave := GerarChaveNFSe(CodigoMun,
                          '1', //ambGerToStr(NFSe.infNFSe.ambGer),
                          CNPJ,
                          NFSe.IdentificacaoRps.Numero,
                          NFSe.Prestador.Endereco.UF,
                          NFSe.DataEmissaoRps,
                          StrToInt64Def(lnDFSe, 1));

  chave := 'NFS' + chave;

  if IDNFSeVazio then
    chave := '';

  Result := CreateElement('infNFSe');
  Result.SetAttribute(FpAOwner.ConfigGeral.Identificador, chave);

  xLocEmi := ObterNomeMunicipioUF(CodigoLocalEmissao, xUF);

  Result.AppendChild(AddNode(tcStr, '#1', 'xLocEmi', 1, 150, 1, xLocEmi, ''));

  xLocPrestacao := ObterNomeMunicipioUF(StrToIntDef(NFSe.Servico.CodigoMunicipio, 0), xUF);

  Result.AppendChild(AddNode(tcStr, '#1', 'xLocPrestacao', 1, 150, 1,
                                                            xLocPrestacao, ''));

  if NrOcorrnNFSe = -1 then
    Result.AppendChild(AddNode(tcStr, '#1', 'nNFSe', 1, 13, 1, 0, ''))
  else
    Result.AppendChild(AddNode(tcStr, '#1', 'nNFSe', 1, 13, 1,
                                             NFSe.IdentificacaoRps.Numero, ''));

  if NFSe.infNFSe.cLocIncid > 0 then
  begin
    cLocIncid := NFSe.infNFSe.cLocIncid;
    xLocIncid := NFSe.infNFSe.xLocIncid;
  end
  else if NFSe.infNFSe.IBSCBS.cLocalidadeIncid > 0 then
  begin
    cLocIncid := NFSe.infNFSe.IBSCBS.cLocalidadeIncid;
    xLocIncid := NFSe.infNFSe.IBSCBS.xLocalidadeIncid;
  end
  else if NFSe.Servico.MunicipioIncidencia > 0 then
    cLocIncid := NFSe.Servico.MunicipioIncidencia
  else
    cLocIncid := StrToIntDef(NFSe.Prestador.Endereco.CodigoMunicipio, 0);

  if xLocIncid = '' then
    xLocIncid := ObterNomeMunicipioUF(cLocIncid, xUF);

  Result.AppendChild(AddNode(tcStr, '#1', 'cLocIncid', 7, 7, 0, cLocIncid, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xLocIncid', 1, 150, 0, xLocIncid, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xTribNac', 1, 600, 1,
                 ItemListaServicoDescricao(NFSe.Servico.ItemListaServico), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xNBS', 1, 600, 0,
                                                        NFSe.infNFSe.xNBS, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'verAplic', 1, 20, 1,
                                                            NFSe.verAplic, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'ambGer', 1, 1, 1, '1', ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'verCalcIBSCBS', 1, 20, 0,
                                               NFSe.infNFSe.verCalcIBSCBS, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'tpEmis', 1, 1, 1, '2'
                                       {tpEmisToStr(NFSe.infNFSe.tpEmis)}, ''));

  {
        Situações possíveis:
        100 - NFS-e Gerada;
        102 - NFS-e de Decisão Judicial;
        103 - NFS-e Avulsa;
        107 - NFS-e MEI;
  }
  Result.AppendChild(AddNode(tcInt, '#1', 'cStat', 1, 3, 1, '100', ''));

//  Result.AppendChild(AddNode(tcStr, '#1', 'tpAmb', 1, 1, NrOcorrtpAmb,
//                                              TipoAmbienteToStr(Ambiente), ''));

  if NFSe.infNFSe.dhProc > 0 then
    ldhProc := DateTimeTodh(NFSe.infNFSe.dhProc) + GetUTC(NFSe.Prestador.Endereco.UF, NFSe.infNFSe.dhProc)
  else
    ldhProc := DateTimeTodh(NFSe.DataEmissaoRps) + GetUTC(NFSe.Prestador.Endereco.UF, NFSe.DataEmissaoRps);

  Result.AppendChild(AddNode(tcStr, '#1', 'dhProc', 25, 25, 1, ldhProc, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nDFSe', 1, 9, 1, lnDFSe, ''));

  xmlNode := GerarXMLEmitente;
  Result.AppendChild(xmlNode);

  xmlNode := GerarXMLValoresNFSe;
  Result.AppendChild(xmlNode);

  {Uso da Administração Tributária Municipal}
  if VersaoNFSe = ve101 then
    Result.AppendChild(AddNode(tcStr, '#1', 'xOutInf', 1, 2000, 0,
                                                   NFSe.OutrasInformacoes, ''));

//  if GerarIBSCBSNFSe and (NFSe.OptanteSN = osnNaoOptante) then

  if (NFSe.IBSCBS.dest.xNome <> '') or (NFSe.IBSCBS.imovel.cCIB <> '') or
     (NFSe.IBSCBS.imovel.ender.CEP <> '') or
     (NFSe.IBSCBS.imovel.ender.endExt.cEndPost <> '') or
     (NFSe.IBSCBS.valores.trib.gIBSCBS.CST <> cstNenhum) then
  begin
    if NFSe.infNFSe.IBSCBS.cLocalidadeIncid = 0 then
    begin
      NFSe.infNFSe.IBSCBS.cLocalidadeIncid := cLocIncid;
      NFSe.infNFSe.IBSCBS.xLocalidadeIncid := xLocIncid;
    end;
    xmlNode := GerarXMLIBSCBSNFSe;
    Result.AppendChild(xmlNode);
  end;

  xmlNode := GerarXMLDPS;
  Result.AppendChild(xmlNode);
end;

function TNFSeW_PadraoNacional.GerarXMLNFSe: TACBrXmlNode;
var
  xmlNode: TACBrXmlNode;
begin
  FpVersao := VersaoNTPadraoNacionalToVersaoXML(FpVersaoNT,
                                                VersaoNFSeToStr(VersaoNFSe));

  Result := CreateElement('NFSe');
  Result.SetAttribute('versao', FpVersao);
  Result.SetNamespace(FpAOwner.ConfigMsgDados.LoteRps.xmlns, Self.PrefixoPadrao);

  xmlNode := GerarXMLInfNFSe;
  Result.AppendChild(xmlNode);
end;

function TNFSeW_PadraoNacional.GerarXMLInfDps: TACBrXmlNode;
var
  dhEmissao: TdateTime;
begin
  Result := CreateElement('infDPS');

  if (FpAOwner.ConfigGeral.Identificador <> '') then
    Result.SetAttribute(FpAOwner.ConfigGeral.Identificador, NFSe.infID.ID);

  Result.AppendChild(AddNode(tcStr, '#1', 'tpAmb', 1, 1, 1,
                                              TipoAmbienteToStr(Ambiente), ''));

  dhEmissao := NFSe.DataEmissaoRps;
  if dhEmissao = 0 then
    dhEmissao := NFSe.DataEmissao;

  Result.AppendChild(AddNode(tcStr, '#1', 'dhEmi', 25, 25, 1,
    DateTimeTodh(dhEmissao) + GetUTC(NFSe.Prestador.Endereco.UF, dhEmissao), DSC_DEMI));

  Result.AppendChild(AddNode(tcStr, '#1', 'verAplic', 1, 20, 1,
                                                            NFSe.verAplic, ''));

  Result.AppendChild(AddNode(tcInt, '#1', 'serie', TamMinimo, 5, 1,
                              StrToIntDef(NFSe.IdentificacaoRps.Serie, 0), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nDPS', 1, 15, 1,
                                             NFSe.IdentificacaoRps.Numero, ''));

  Result.AppendChild(AddNode(tcDat, '#1', 'dCompet', 10, 10, 1,
                                                         NFSe.Competencia, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'tpEmit', 1, 1, 1,
                                                 tpEmitToStr(NFSe.tpEmit), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cMotivoEmisTI', 1, 1, 0,
                                   cMotivoEmisTIToStr(NFSe.cMotivoEmisTI), ''));

  if FpVersaoNT >= ntPN009v101 then
    Result.AppendChild(AddNode(tcStr, '#1', 'finNFSe', 1, 1, 1,
                                        finNFSeToStr(NFSe.IBSCBS.finNFSe), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'chNFSeRej', 50, 50, 0,
                                                           NFSe.chNFSeRej, ''));

  Result.AppendChild(AddNode(tcInt, '#1', 'cLocEmi', 7, 7, 1,
                                                       CodigoLocalEmissao, ''));

  Result.AppendChild(GerarXMLSubstituicao);
  Result.AppendChild(GerarXMLPrestador);
  Result.AppendChild(GerarXMLTomador);

  if FpVersaoNT >= ntPN009v101 then
  begin
    Result.AppendChild(AddNode(tcStr, '#1', 'indDest', 1, 1, 1,
                                        indDestToStr(NFSe.IBSCBS.indDest), ''));

    if (NFSe.IBSCBS.dest.xNome <> '') and GerarDest then
      Result.AppendChild(GerarXMLDestinatario(NFSe.IBSCBS.dest));

    if Length(NFSe.IBSCBS.dest.xNome) > 150 then
      wAlerta('#1', 'xNome', '', ERR_MSG_MAIOR);
  end;

  Result.AppendChild(GerarXMLIntermediario);
  Result.AppendChild(GerarXMLServico);
  Result.AppendChild(GerarXMLValores);

  // Reforma Tributária
  if ((FpVersaoNT = ntPNNenhuma) and (NFSe.IBSCBS.dest.xNome <> '')) or
     (NFSe.IBSCBS.imovel.cCIB <> '') or
     (NFSe.IBSCBS.imovel.ender.CEP <> '') or
     (NFSe.IBSCBS.imovel.ender.endExt.cEndPost <> '') or
     ((FpVersaoNT >= ntPN009v101) and (NFSe.IBSCBS.imovel.cMun > 0)) or
     ((FpVersaoNT >= ntPN009v101) and (NFSe.IBSCBS.bensMoveis.Count > 0)) or
     ((FpVersaoNT >= ntPN009v101) and (NFSe.IBSCBS.condominios.gCobranca.Count > 0)) or
     (NFSe.IBSCBS.valores.trib.gIBSCBS.CST <> cstNenhum) then
    Result.AppendChild(GerarXMLIBSCBS(NFSe.IBSCBS));
end;

function TNFSeW_PadraoNacional.GerarXMLIBSCBS(IBSCBS: TIBSCBSDPS): TACBrXmlNode;
var
  i: Integer;
begin
  if FpVersaoNT = ntPNNenhuma then
  begin
    Result := inherited GerarXMLIBSCBS(IBSCBS);
    Exit;
  end;

  Result := CreateElement(TagIBSCBS);

  Result.AppendChild(AddNode(tcStr, '#1', 'indFinal', 1, 1, NrOcorrindFinal,
                                           indFinalToStr(IBSCBS.indFinal), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cIndOp', 6, 6, 0, IBSCBS.cIndOp, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'tpOper', 1, 1, NrOcorrtpOper,
                                        tpOperGovNFSeToStr(IBSCBS.tpOper), ''));

  if IBSCBS.gRefNFSe.Count > 0 then
    Result.AppendChild(GerarXMLgRefNFSe(IBSCBS.gRefNFSe));

  Result.AppendChild(AddNode(tcStr, '#1', 'tpEnteGov', 1, 1, 0,
                                         tpEnteGovToStr(IBSCBS.tpEnteGov), ''));

  if IBSCBS.tpEnteGov in [tcgConsorcioPublico, tcgComiteGestorIBS] then
    wAlerta('#1', 'tpEnteGov', '', ERR_MSG_INVALIDO);

  if (IBSCBS.imovel.cMun > 0) and GerarImovel then
    Result.AppendChild(GerarXMLImovelNT009(IBSCBS.imovel))
  else
  if ((IBSCBS.imovel.cCIB <> '') or (IBSCBS.imovel.ender.xLgr <> '')) and GerarImovel then
    Result.AppendChild(GerarXMLImovel(IBSCBS.imovel));

  for i := 0 to IBSCBS.bensMoveis.Count - 1 do
    Result.AppendChild(GerarXMLbensMoveis(IBSCBS.bensMoveis[i]));

  if IBSCBS.bensMoveis.Count > 1000 then
    wAlerta('#1', 'bensMoveis', '', ERR_MSG_MAIOR_MAXIMO + '1000');

  if IBSCBS.condominios.gCobranca.Count > 0 then
    Result.AppendChild(GerarXMLcondominios(IBSCBS.condominios));

  Result.AppendChild(GerarXMLIBSCBSTribValores(IBSCBS.valores));
end;

function TNFSeW_PadraoNacional.GerarXMLIBSCBSTribValores(valores: Tvalorestrib): TACBrXmlNode;
var
  TribNode: TACBrXmlNode;
begin
  if FpVersaoNT = ntPNNenhuma then
  begin
    Result := inherited GerarXMLIBSCBSTribValores(valores);
    Exit;
  end;

  Result := CreateElement('valores');

  TribNode := CreateElement('trib');

  TribNode.AppendChild(AddNode(tcStr, '#1', 'CST', 3, 3, 1,
                                 CSTIBSCBSToStr(valores.trib.gIBSCBS.CST), ''));

  TribNode.AppendChild(AddNode(tcStr, '#1', 'cClassTrib', 6, 6, 1,
                                          valores.trib.gIBSCBS.cClassTrib, ''));

  if (valores.trib.gIBSCBS.cCredPres <> cpNenhum) or
     (valores.trib.gIBSCBS.gTribRegular.CSTReg <> cstNenhum)  or
     ((valores.trib.gIBSCBS.gDif.pDifUF > 0) or (valores.trib.gIBSCBS.gDif.pDifMun > 0) or
     (valores.trib.gIBSCBS.gDif.pDifCBS > 0)) then
    TribNode.AppendChild(GerarXMLgIBSCBS(valores.trib.gIBSCBS))
  else
  if valores.trib.gIBSCBS.CST in [cst000, cst010, cst011, cst200, cst221,
                                  cst515, cst550] then
    TribNode.AppendChild(CreateElement('gIBSCBS'));

  Result.AppendChild(TribNode);
end;

function TNFSeW_PadraoNacional.GerarXMLgIBSCBS(gIBSCBS: TgIBSCBS): TACBrXmlNode;
begin
  if FpVersaoNT = ntPNNenhuma then
  begin
    Result := inherited GerarXMLgIBSCBS(gIBSCBS);
    Exit;
  end;

  Result := CreateElement('gIBSCBS');

  Result.AppendChild(AddNode(tcStr, '#1', 'cCredPres', 2, 2, NrOcorrcCredPres,
                                        cCredPresToStr(gIBSCBS.cCredPres), ''));

  if (gIBSCBS.gTribRegular.CSTReg <> cstNenhum) and
     (gIBSCBS.gTribRegular.cClassTribReg <> '') and GerarTribRegular then
    Result.AppendChild(GerarXMLgTribRegular(gIBSCBS.gTribRegular));

  if ((gIBSCBS.gDif.pDifUF > 0) or (gIBSCBS.gDif.pDifMun > 0) or
     (gIBSCBS.gDif.pDifCBS > 0)) and GerargDif then
    Result.AppendChild(GerarXMLgDif(gIBSCBS.gDif));
end;

function TNFSeW_PadraoNacional.GerarXMLImovelNT009(
  Imovel: TDadosimovel): TACBrXmlNode;
var
  i: Integer;
begin
  Result := CreateElement('imovel');

  Result.AppendChild(AddNode(tcInt, '#1', 'cMun', 7, 7, 1, Imovel.cMun, ''));

  if (Imovel.gLocacao.pCopropriedade > 0) or (Imovel.gLocacao.vTotOper > 0) then
    Result.AppendChild(GerarXMLgLocacao(Imovel.gLocacao));

  for i := 0 to Imovel.gUnidImob.Count - 1 do
    Result.AppendChild(GerarXMLgUnidImob(Imovel.gUnidImob[i]));

  if Imovel.gUnidImob.Count > 99 then
    wAlerta('#1', 'gUnidImob', '', ERR_MSG_MAIOR_MAXIMO + '99');
end;

function TNFSeW_PadraoNacional.GerarXMLgLocacao(
  gLocacao: TgLocacao): TACBrXmlNode;
begin
  Result := CreateElement('gLocacao');

  Result.AppendChild(AddNode(tcDe2, '#1', 'pCopropriedade', 1, 6, 1,
                                                gLocacao.pCopropriedade, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vTotOper', 1, 15, 1,
                                                      gLocacao.vTotOper, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vDescIncondTot', 1, 15, 0,
                                                gLocacao.vDescIncondTot, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vDescCondTot', 1, 15, 0,
                                                  gLocacao.vDescCondTot, ''));

  Result.AppendChild(AddNode(tcDat, '#1', 'dVencOrig', 10, 10, 0,
                                                     gLocacao.dVencOrig, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLgUnidImob(
  gUnidImob: TgUnidImobCollectionItem): TACBrXmlNode;
var
  i: Integer;
begin
  Result := CreateElement('gUnidImob');

  Result.AppendChild(AddNode(tcStr, '#1', 'inscImobFisc', 1, 30, 0,
                                                 gUnidImob.inscImobFisc, ''));

  if gUnidImob.cCIB <> '' then
    Result.AppendChild(AddNode(tcStr, '#1', 'cCIB', 8, 8, 1,
                                                         gUnidImob.cCIB, ''))
  else
    Result.AppendChild(GerarXMLEnderImovel(gUnidImob.ender));

  for i := 0 to gUnidImob.gAjusteBCLocImoveis.Count - 1 do
    Result.AppendChild(GerarXMLgAjusteBCLocImoveis(
                                           gUnidImob.gAjusteBCLocImoveis[i]));

  if gUnidImob.gAjusteBCLocImoveis.Count > 1000 then
    wAlerta('#1', 'gAjusteBCLocImoveis', '', ERR_MSG_MAIOR_MAXIMO + '1000');
end;

function TNFSeW_PadraoNacional.GerarXMLEnderImovel(
  ender: TenderImovel): TACBrXmlNode;
begin
  Result := CreateElement('end');

  Result.AppendChild(AddNode(tcStr, '#1', 'CEP', 8, 8, 1, ender.CEP, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xLgr', 1, 255, 1, ender.xLgr, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nro', 1, 60, 1, ender.nro, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xCpl', 1, 156, 0, ender.xCpl, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xBairro', 1, 60, 0,
                                                            ender.xBairro, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLgAjusteBCLocImoveis(
  gAjusteBCLocImoveis: TgAjusteBCLocImoveisCollectionItem): TACBrXmlNode;
begin
  Result := CreateElement('gAjusteBCLocImoveis');

  Result.AppendChild(AddNode(tcStr, '#1', 'tpAjusteBCLocImoveis', 2, 2, 1,
    tpAjusteBCLocImoveisToStr(gAjusteBCLocImoveis.tpAjusteBCLocImoveis), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xTpAjusteBCLocImoveis', 1, 150, 0,
                             gAjusteBCLocImoveis.xTpAjusteBCLocImoveis, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vAjusteBCLocImoveis', 1, 15, 1,
                               gAjusteBCLocImoveis.vAjusteBCLocImoveis, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLbensMoveis(
  bensMoveis: TbensMoveisCollectionItem): TACBrXmlNode;
begin
  Result := CreateElement('bensMoveis');

  Result.AppendChild(AddNode(tcStr, '#1', 'cNCMBemMovel', 8, 8, 1,
                                                 bensMoveis.cNCMBemMovel, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xNCMBemMovel', 1, 150, 1,
                                                 bensMoveis.xNCMBemMovel, ''));

  Result.AppendChild(AddNode(tcInt, '#1', 'qtdNCMBemMovel', 1, 3, 1,
                                               bensMoveis.qtdNCMBemMovel, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLcondominios(
  condominios: Tcondominios): TACBrXmlNode;
var
  i: Integer;
begin
  Result := CreateElement('condominios');

  Result.AppendChild(AddNode(tcDat, '#1', 'dVencOrig', 10, 10, 1,
                                                    condominios.dVencOrig, ''));

  for i := 0 to condominios.gCobranca.Count - 1 do
    Result.AppendChild(GerarXMLgCobranca(condominios.gCobranca[i]));

  if condominios.gCobranca.Count > 20 then
    wAlerta('#1', 'gCobranca', '', ERR_MSG_MAIOR_MAXIMO + '20');

  for i := 0 to condominios.gDesconto.Count - 1 do
    Result.AppendChild(GerarXMLgDesconto(condominios.gDesconto[i]));

  if condominios.gDesconto.Count > 10 then
    wAlerta('#1', 'gDesconto', '', ERR_MSG_MAIOR_MAXIMO + '10');
end;

function TNFSeW_PadraoNacional.GerarXMLgCobranca(
  gCobranca: TgCobrancaCollectionItem): TACBrXmlNode;
var
  i: Integer;
begin
  Result := CreateElement('gCobranca');

  Result.AppendChild(AddNode(tcStr, '#1', 'tpCobranca', 2, 2, 1,
                                                     gCobranca.tpCobranca, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xTpCobranca', 1, 150, 0,
                                                    gCobranca.xTpCobranca, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vCobranca', 1, 15, 1,
                                                      gCobranca.vCobranca, ''));

  for i := 0 to gCobranca.gDetCobranca.Count - 1 do
    Result.AppendChild(GerarXMLgDetCobranca(gCobranca.gDetCobranca[i]));

  if gCobranca.gDetCobranca.Count > 20 then
    wAlerta('#1', 'gDetCobranca', '', ERR_MSG_MAIOR_MAXIMO + '20');
end;

function TNFSeW_PadraoNacional.GerarXMLgDetCobranca(
  gDetCobranca: TgDetCobrancaCollectionItem): TACBrXmlNode;
begin
  Result := CreateElement('gDetCobranca');

  Result.AppendChild(AddNode(tcStr, '#1', 'tpDetCobranca', 3, 3, 1,
                                               gDetCobranca.tpDetCobranca, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xTpDetCobranca', 1, 150, 0,
                                              gDetCobranca.xTpDetCobranca, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vDetCobranca', 1, 15, 1,
                                                gDetCobranca.vDetCobranca, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLgDesconto(
  gDesconto: TgDescontoCollectionItem): TACBrXmlNode;
begin
  Result := CreateElement('gDesconto');

  Result.AppendChild(AddNode(tcStr, '#1', 'tpDesconto', 1, 1, 1,
                                                     gDesconto.tpDesconto, ''));

  if FpVersaoNT >= ntPN009v102 then
  begin
    Result.AppendChild(AddNode(tcStr, '#1', 'xTpDesconto', 1, 150, 1,
                                                    gDesconto.xTpDesconto, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'vDesconto', 1, 15, 1,
                                                      gDesconto.vDesconto, ''));
  end
  else
  begin
    Result.AppendChild(AddNode(tcDe2, '#1', 'vDesconto', 1, 15, 1,
                                                      gDesconto.vDesconto, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xTpDesconto', 1, 150, 1,
                                                    gDesconto.xTpDesconto, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLSubstituicao: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.subst.chSubstda <> '' then
  begin
    Result := CreateElement('subst');

    Result.AppendChild(AddNode(tcStr, '#1', 'chSubstda', 1, 50, 1,
                                                     NFSe.subst.chSubstda, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'cMotivo', 2, 2, 1,
                                         cMotivoToStr(NFSe.subst.cMotivo), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xMotivo', 15, 255, 0,
                                                       NFSe.subst.xMotivo, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLPrestador: TACBrXmlNode;
begin
  Result := CreateElement('prest');

  if NFSe.Prestador.IdentificacaoPrestador.CpfCnpj <> '' then
    Result.AppendChild(AddNodeCNPJCPF('#1', '#1',
                                 NFSe.Prestador.IdentificacaoPrestador.CpfCnpj))
  else
  begin
    if NFSe.Prestador.IdentificacaoPrestador.Nif <> '' then
      Result.AppendChild(AddNode(tcStr, '#1', 'NIF', 1, 40, 1,
                                 NFSe.Prestador.IdentificacaoPrestador.Nif, ''))
    else
      Result.AppendChild(AddNode(tcStr, '#1', 'cNaoNIF', 1, 1, 1,
               NaoNIFToStr(NFSe.Prestador.IdentificacaoPrestador.cNaoNIF), ''));
  end;

  Result.AppendChild(AddNode(tcStr, '#1', 'CAEPF', 1, 14, 0,
                              NFSe.Prestador.IdentificacaoPrestador.CAEPF, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'IM', 1, 15, 0,
                 NFSe.Prestador.IdentificacaoPrestador.InscricaoMunicipal, ''));

  if NFSe.tpEmit <> tePrestador then
  begin
    Result.AppendChild(AddNode(tcStr, '#1', 'xNome', 1, 300, 0,
                                               NFSe.Prestador.RazaoSocial, ''));

    Result.AppendChild(GerarXMLEnderecoPrestador);
  end;

  Result.AppendChild(AddNode(tcStr, '#1', 'fone', 6, 20, 0,
                                          NFSe.Prestador.Contato.Telefone, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'email', 1, 80, 0,
                                             NFSe.Prestador.Contato.Email, ''));

  Result.AppendChild(GerarXMLRegimeTributacaoPrestador);
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoPrestador: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Prestador.Endereco.Endereco <> '' then
  begin
    Result := CreateElement('end');

    if (NFSe.Prestador.Endereco.CodigoMunicipio <> '') then
      Result.AppendChild(GerarXMLEnderecoNacionalPrestador)
    else
      Result.AppendChild(GerarXMLEnderecoExteriorPrestador);

    Result.AppendChild(AddNode(tcStr, '#1', 'xLgr', 1, 255, 1,
                                         NFSe.Prestador.Endereco.Endereco, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nro', 1, 60, 1,
                                           NFSe.Prestador.Endereco.Numero, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xCpl', 1, 156, 0,
                                      NFSe.Prestador.Endereco.Complemento, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xBairro', 1, 60, 1,
                                           NFSe.Prestador.Endereco.Bairro, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoNacionalPrestador: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Prestador.Endereco.CEP <> '' then
  begin
    Result := CreateElement('endNac');

    Result.AppendChild(AddNode(tcStr, '#1', 'cMun', 7, 7, 1,
                                  NFSe.Prestador.Endereco.CodigoMunicipio, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'CEP', 8, 8, 1,
                                              NFSe.Prestador.Endereco.CEP, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoExteriorPrestador: TACBrXmlNode;
begin
  Result := CreateElement('endExt');

  Result.AppendChild(AddNode(tcStr, '#1', 'cPais', 2, 2, 1,
               CodIBGEPaisToSiglaISO2(NFSe.Prestador.Endereco.CodigoPais), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cEndPost', 1, 11, 1,
                                              NFSe.Prestador.Endereco.CEP, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xCidade', 1, 60, 1,
                                       NFSe.Prestador.Endereco.xMunicipio, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xEstProvReg', 1, 60, 1,
                                               NFSe.Prestador.Endereco.UF, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLRegimeTributacaoPrestador: TACBrXmlNode;
begin
  Result := CreateElement('regTrib');

  Result.AppendChild(AddNode(tcStr, '#1', 'opSimpNac', 1, 1, 1,
                                  OptanteSNToStr(NFSe.OptanteSN), DSC_INDOPSN));

  if NFSe.OptanteSN = osnOptanteMEEPP then
    Result.AppendChild(AddNode(tcStr, '#1', 'regApTribSN', 1, 1, 1,
                             RegimeApuracaoSNToStr(NFSe.RegimeApuracaoSN), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'regEspTrib', 1, 1, 1,
   FpAOwner.RegimeEspecialTributacaoToStr(NFSe.RegimeEspecialTributacao), DSC_REGISSQN));
end;

function TNFSeW_PadraoNacional.GerarXMLTomador: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Tomador.RazaoSocial <> '' then
  begin
    Result := CreateElement('toma');

    if NFSe.Tomador.IdentificacaoTomador.CpfCnpj <> '' then
      Result.AppendChild(AddNodeCNPJCPF('#1', '#1',
                                     NFSe.Tomador.IdentificacaoTomador.CpfCnpj))
    else
    if NFSe.Tomador.IdentificacaoTomador.Nif <> '' then
      Result.AppendChild(AddNode(tcStr, '#1', 'NIF', 1, 40, 1,
                                     NFSe.Tomador.IdentificacaoTomador.Nif, ''))
    else
      Result.AppendChild(AddNode(tcStr, '#1', 'cNaoNIF', 1, 1, 1,
                   NaoNIFToStr(NFSe.Tomador.IdentificacaoTomador.cNaoNIF), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'CAEPF', 1, 14, 0,
                                  NFSe.Tomador.IdentificacaoTomador.CAEPF, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'IM', 1, 15, 0,
                     NFSe.Tomador.IdentificacaoTomador.InscricaoMunicipal, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xNome', 1, 300, 1,
                                                 NFSe.Tomador.RazaoSocial, ''));

    Result.AppendChild(GerarXMLEnderecoTomador);

    Result.AppendChild(AddNode(tcStr, '#1', 'fone', 6, 20, 0,
                                            NFSe.Tomador.Contato.Telefone, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'email', 1, 80, 0,
                                               NFSe.Tomador.Contato.Email, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoTomador: TACBrXmlNode;
begin
  Result := nil;

  if (NFSe.Tomador.Endereco.CodigoMunicipio <> '') or
     (NFSe.Tomador.Endereco.CodigoPais <> 0) then
  begin
    Result := CreateElement('end');

    if (NFSe.Tomador.Endereco.CodigoMunicipio <> '') then
      Result.AppendChild(GerarXMLEnderecoNacionalTomador)
    else
      Result.AppendChild(GerarXMLEnderecoExteriorTomador);

    Result.AppendChild(AddNode(tcStr, '#1', 'xLgr', 1, 255, 1,
                                           NFSe.Tomador.Endereco.Endereco, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nro', 1, 60, 1,
                                             NFSe.Tomador.Endereco.Numero, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xCpl', 1, 156, 0,
                                        NFSe.Tomador.Endereco.Complemento, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xBairro', 1, 60, 1,
                                             NFSe.Tomador.Endereco.Bairro, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoNacionalTomador: TACBrXmlNode;
begin
  Result := CreateElement('endNac');

  Result.AppendChild(AddNode(tcStr, '#1', 'cMun', 7, 7, 1,
                                    NFSe.Tomador.Endereco.CodigoMunicipio, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'CEP', 8, 8, 1,
                                                NFSe.Tomador.Endereco.CEP, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoExteriorTomador: TACBrXmlNode;
begin
  Result := CreateElement('endExt');

  Result.AppendChild(AddNode(tcStr, '#1', 'cPais', 2, 2, 1,
                 CodIBGEPaisToSiglaISO2(NFSe.Tomador.Endereco.CodigoPais), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cEndPost', 1, 11, 1,
                                                NFSe.Tomador.Endereco.CEP, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xCidade', 1, 60, 1,
                                         NFSe.Tomador.Endereco.xMunicipio, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xEstProvReg', 1, 60, 1,
                                                 NFSe.Tomador.Endereco.UF, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLIntermediario: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Intermediario.RazaoSocial <> '' then
  begin
    Result := CreateElement('interm');

    if NFSe.Intermediario.Identificacao.CpfCnpj <> '' then
      Result.AppendChild(AddNodeCNPJCPF('#1', '#1',
                                      NFSe.Intermediario.Identificacao.CpfCnpj))
    else
    if NFSe.Intermediario.Identificacao.Nif <> '' then
      Result.AppendChild(AddNode(tcStr, '#1', 'NIF', 1, 40, 1,
                                      NFSe.Intermediario.Identificacao.Nif, ''))
    else
      Result.AppendChild(AddNode(tcStr, '#1', 'cNaoNIF', 1, 1, 1,
                    NaoNIFToStr(NFSe.Intermediario.Identificacao.cNaoNIF), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'CAEPF', 1, 14, 0,
                                   NFSe.Intermediario.Identificacao.CAEPF, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'IM', 1, 15, 0,
                      NFSe.Intermediario.Identificacao.InscricaoMunicipal, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xNome', 1, 300, 1,
                                           NFSe.Intermediario.RazaoSocial, ''));

    Result.AppendChild(GerarXMLEnderecoIntermediario);

    Result.AppendChild(AddNode(tcStr, '#1', 'fone', 6, 20, 0,
                                      NFSe.Intermediario.Contato.Telefone, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'email', 1, 80, 0,
                                         NFSe.Intermediario.Contato.Email, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoIntermediario: TACBrXmlNode;
begin
  Result := nil;

  if (NFSe.Intermediario.Endereco.CodigoMunicipio <> '') or
     (NFSe.Intermediario.Endereco.CodigoPais <> 0) then
  begin
    Result := CreateElement('end');

    if (NFSe.Intermediario.Endereco.CodigoMunicipio <> '') then
      Result.AppendChild(GerarXMLEnderecoNacionalIntermediario)
    else
      Result.AppendChild(GerarXMLEnderecoExteriorIntermediario);

    Result.AppendChild(AddNode(tcStr, '#1', 'xLgr', 1, 255, 1,
                                     NFSe.Intermediario.Endereco.Endereco, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nro', 1, 60, 1,
                                       NFSe.Intermediario.Endereco.Numero, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xCpl', 1, 156, 0,
                                  NFSe.Intermediario.Endereco.Complemento, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xBairro', 1, 60, 1,
                                       NFSe.Intermediario.Endereco.Bairro, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoNacionalIntermediario: TACBrXmlNode;
begin
  Result := CreateElement('endNac');

  Result.AppendChild(AddNode(tcStr, '#1', 'cMun', 7, 7, 1,
                              NFSe.Intermediario.Endereco.CodigoMunicipio, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'CEP', 8, 8, 1,
                                          NFSe.Intermediario.Endereco.CEP, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoExteriorIntermediario: TACBrXmlNode;
begin
  Result := CreateElement('endExt');

  Result.AppendChild(AddNode(tcStr, '#1', 'cPais', 2, 2, 1,
           CodIBGEPaisToSiglaISO2(NFSe.Intermediario.Endereco.CodigoPais), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cEndPost', 1, 11, 1,
                                          NFSe.Intermediario.Endereco.CEP, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xCidade', 1, 60, 1,
                                   NFSe.Intermediario.Endereco.xMunicipio, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xEstProvReg', 1, 60, 1,
                                           NFSe.Intermediario.Endereco.UF, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLServico: TACBrXmlNode;
begin
  Result := CreateElement('serv');

  Result.AppendChild(GerarXMLLocalPrestacao);
  Result.AppendChild(GerarXMLCodigoServico);
  Result.AppendChild(GerarXMLComercioExterior);

  if VersaoNFSe = ve100 then
    Result.AppendChild(GerarXMLLocacaoSubLocacao);

  if DevoGerarXMLObra then
    Result.AppendChild(GerarXMLObra);

  Result.AppendChild(GerarXMLAtividadeEvento);
  Result.AppendChild(GerarXMLInformacoesComplementares);
end;

function TNFSeW_PadraoNacional.GerarXMLLocalPrestacao: TACBrXmlNode;
begin
  Result := CreateElement('locPrest');

  if NFSe.Servico.CodigoMunicipio <> '' then
    Result.AppendChild(AddNode(tcStr, '#1', 'cLocPrestacao', 7, 7, 1,
                                              NFSe.Servico.CodigoMunicipio, ''))
  else
    Result.AppendChild(AddNode(tcStr, '#1', 'cPaisPrestacao', 2, 2, 1,
                          CodIBGEPaisToSiglaISO2(NFSe.Servico.CodigoPais), ''));
end;

function TNFSeW_PadraoNacional.GerarXMLCodigoServico: TACBrXmlNode;
var
  Descricao: TACBrXmlNode;
begin
  Result := CreateElement('cServ');

  Result.AppendChild(AddNode(tcStr, '#1', 'cTribNac', 6, 6, 1,
                                            NFSe.Servico.ItemListaServico, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cTribMun', 3, 3, 0,
                                   NFSe.Servico.CodigoTributacaoMunicipio, ''));

  // The 20/10/2026 restricted-production XSD places the description last.
  Descricao := AddNode(tcStr, '#1', 'xDescServ', 1, 2000, 1,
    StringReplace(NFSe.Servico.Discriminacao, Opcoes.QuebraLinha,
    FpAOwner.ConfigGeral.QuebradeLinha, [rfReplaceAll]));

  if FpVersaoNT = ntPNNenhuma then
    Result.AppendChild(Descricao);

  Result.AppendChild(AddNode(tcStr, '#1', 'cNBS', 9, 9, 0,
                                                   NFSe.Servico.CodigoNBS, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cIntContrib', 1, 20, 0,
                                            NFSe.Servico.CodigoInterContr, ''));

  if FpVersaoNT >= ntPN009v101 then
    Result.AppendChild(Descricao);
end;

function TNFSeW_PadraoNacional.GerarXMLComercioExterior: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Servico.comExt.tpMoeda > 0 then
  begin
    Result := CreateElement('comExt');

    Result.AppendChild(AddNode(tcStr, '#1', 'mdPrestacao', 1, 1, 1,
                        mdPrestacaoToStr(NFSe.Servico.comExt.mdPrestacao), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'vincPrest', 1, 1, 1,
                            vincPrestToStr(NFSe.Servico.comExt.vincPrest), ''));

    Result.AppendChild(AddNode(tcInt, '#1', 'tpMoeda', 3, 3, 1,
                                              NFSe.Servico.comExt.tpMoeda, ''));

    if FpVersaoNT >= ntPN009v101 then
    begin
      Result.AppendChild(AddNode(tcStr, '#1', 'nFatura', 1, 20, 0,
                                              NFSe.Servico.comExt.nFatura, ''));

      Result.AppendChild(AddNode(tcDe2, '#1', 'vFatura', 1, 15, 0,
                                              NFSe.Servico.comExt.vFatura, ''));
    end
    else
      Result.AppendChild(AddNode(tcDe2, '#1', 'vServMoeda', 1, 15, 1,
                                           NFSe.Servico.comExt.vServMoeda, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'mecAFComexP', 2, 2, 1,
                        mecAFComexPToStr(NFSe.Servico.comExt.mecAFComexP), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'mecAFComexT', 2, 2, 1,
                        mecAFComexTToStr(NFSe.Servico.comExt.mecAFComexT), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'movTempBens', 1, 1, 1,
                        movTempBensToStr(NFSe.Servico.comExt.movTempBens), ''));

    if FpVersaoNT >= ntPN009v101 then
    begin
      Result.AppendChild(AddNode(tcStr, '#1', 'nDUIMP', 15, 15, 0,
                                               NFSe.Servico.comExt.nDUIMP, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'nDUE', 14, 14, 0,
                                                 NFSe.Servico.comExt.nDUE, ''));
    end
    else
    begin
      Result.AppendChild(AddNode(tcStr, '#1', 'nDI', 1, 12, 0,
                                                  NFSe.Servico.comExt.nDI, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'nRE', 1, 12, 0,
                                                  NFSe.Servico.comExt.nRE, ''));
    end;

    Result.AppendChild(AddNode(tcInt, '#1', 'mdic', 1, 1, 1,
                                                 NFSe.Servico.comExt.mdic, ''));

    if FpVersaoNT >= ntPN009v101 then
      Result.AppendChild(AddNode(tcStr, '#1', 'nContCambio', 1, 20, 0,
                                          NFSe.Servico.comExt.nContCambio, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLLocacaoSubLocacao: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Servico.Locacao.extensao <> '' then
  begin
    Result := CreateElement('lsadppu');

    Result.AppendChild(AddNode(tcStr, '#1', 'categ', 1, 1, 1,
                                   categToStr(NFSe.Servico.Locacao.categ), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'objeto', 1, 1, 1,
                                 objetoToStr(NFSe.Servico.Locacao.objeto), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'extensao', 1, 5, 1,
                                            NFSe.Servico.Locacao.extensao, ''));

    Result.AppendChild(AddNode(tcInt, '#1', 'nPostes', 1, 6, 1,
                                             NFSe.Servico.Locacao.nPostes, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLObra: TACBrXmlNode;
begin
  Result := CreateElement('obra');

  Result.AppendChild(AddNode(tcStr, '#1', 'inscImobFisc', 1, 30, 0,
                                      NFSe.ConstrucaoCivil.inscImobFisc, ''));

  if NFSe.ConstrucaoCivil.CodigoObra <> '' then
    Result.AppendChild(AddNode(tcStr, '#1', 'cObra', 1, 30, 1,
                                          NFSe.ConstrucaoCivil.CodigoObra, ''))

  else if NFSe.ConstrucaoCivil.Cib <> '' then
    Result.AppendChild(AddNode(tcStr, '#1', 'cCIB', 1, 8, 1,
                                                  NFSe.ConstrucaoCivil.Cib, ''))
  else
    Result.AppendChild(GerarXMLEnderecoObra);
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoObra: TACBrXmlNode;
begin
  Result := CreateElement('end');

  if (NFSe.ConstrucaoCivil.Endereco.CodigoPais = 0) or
     (NFSe.ConstrucaoCivil.Endereco.CodigoPais = 1058) then
    Result.AppendChild(AddNode(tcStr, '#1', 'CEP', 8, 8, 1,
                                         NFSe.ConstrucaoCivil.Endereco.CEP, ''))
  else
    Result.AppendChild(GerarXMLEnderecoExteriorObra);

  Result.AppendChild(AddNode(tcStr, '#1', 'xLgr', 1, 255, 1,
                                   NFSe.ConstrucaoCivil.Endereco.Endereco, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nro', 1, 60, 1,
                                     NFSe.ConstrucaoCivil.Endereco.Numero, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xCpl', 1, 156, 0,
                                NFSe.ConstrucaoCivil.Endereco.Complemento, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xBairro', 1, 60, 1,
                                     NFSe.ConstrucaoCivil.Endereco.Bairro, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoExteriorObra: TACBrXmlNode;
begin
  Result := CreateElement('endExt');

  Result.AppendChild(AddNode(tcStr, '#1', 'cEndPost', 1, 11, 1,
                                        NFSe.ConstrucaoCivil.Endereco.CEP, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xCidade', 1, 60, 1,
                                 NFSe.ConstrucaoCivil.Endereco.xMunicipio, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xEstProvReg', 1, 60, 1,
                                         NFSe.ConstrucaoCivil.Endereco.UF, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLAtividadeEvento: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Servico.Evento.xNome <> '' then
  begin
    Result := CreateElement('atvEvento');

    Result.AppendChild(AddNode(tcStr, '#1', 'xNome', 1, 255, 1,
                                                NFSe.Servico.Evento.xNome, ''));

    Result.AppendChild(AddNode(tcDat, '#1', 'dtIni', 10, 10, 1,
                                                NFSe.Servico.Evento.dtIni, ''));

    Result.AppendChild(AddNode(tcDat, '#1', 'dtFim', 10, 10, 1,
                                                NFSe.Servico.Evento.dtFim, ''));

    if (FpVersaoNT >= ntPN009v101) and (NFSe.Servico.Evento.cMun > 0) then
      Result.AppendChild(AddNode(tcInt, '#1', 'cMun', 7, 7, 1,
                                                 NFSe.Servico.Evento.cMun, ''));

    if NFSe.Servico.Evento.idAtvEvt <> '' then
      Result.AppendChild(AddNode(tcStr, '#1', 'idAtvEvt', 1, 30, 1,
                                              NFSe.Servico.Evento.idAtvEvt, ''))
    else
      Result.AppendChild(GerarXMLEnderecoEvento);
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoEvento: TACBrXmlNode;
begin
  Result := CreateElement('end');

  if (NFSe.Servico.Evento.Endereco.UF = '') then
    Result.AppendChild(AddNode(tcStr, '#1', 'CEP', 8, 8, 1,
                                          NFSe.Servico.Evento.Endereco.CEP, ''))
  else
    Result.AppendChild(GerarXMLEnderecoExteriorEvento);

  Result.AppendChild(AddNode(tcStr, '#1', 'xLgr', 1, 255, 1,
                                    NFSe.Servico.Evento.Endereco.Endereco, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nro', 1, 60, 1,
                                      NFSe.Servico.Evento.Endereco.Numero, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xCpl', 1, 156, 0,
                                 NFSe.Servico.Evento.Endereco.Complemento, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xBairro', 1, 60, 1,
                                      NFSe.Servico.Evento.Endereco.Bairro, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoExteriorEvento: TACBrXmlNode;
begin
  Result := CreateElement('endExt');

  Result.AppendChild(AddNode(tcStr, '#1', 'cEndPost', 1, 11, 1,
                                         NFSe.Servico.Evento.Endereco.CEP, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xCidade', 1, 60, 1,
                                  NFSe.Servico.Evento.Endereco.xMunicipio, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'xEstProvReg', 1, 60, 1,
                                          NFSe.Servico.Evento.Endereco.UF, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLExploracaoRodoviaria: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Servico.explRod.nEixos > 0 then
  begin
    Result := CreateElement('explRod');

    Result.AppendChild(AddNode(tcStr, '#1', 'categVeic', 2, 2, 1,
                           categVeicToStr(NFSe.Servico.explRod.categVeic), ''));

    Result.AppendChild(AddNode(tcInt, '#1', 'nEixos', 1, 2, 1,
                                              NFSe.Servico.explRod.nEixos, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'rodagem', 1, 1, 1,
                               rodagemToStr(NFSe.Servico.explRod.rodagem), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'sentido', 1, 3, 1,
                                             NFSe.Servico.explRod.sentido, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'placa', 7, 7, 1,
                                               NFSe.Servico.explRod.placa, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'codAcessoPed', 10, 10, 1,
                                        NFSe.Servico.explRod.codAcessoPed, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'codContrato', 4, 4, 1,
                                         NFSe.Servico.explRod.codContrato, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLInformacoesComplementares: TACBrXmlNode;
begin
  Result := nil;

  if (NFSe.Servico.infoCompl.idDocTec <> '') or
     (NFSe.Servico.infoCompl.docRef <> '') or
     (NFSe.Servico.infoCompl.xInfComp <> '') or
     (NFSe.Servico.infoCompl.xPed <> '') or
     (NFSe.Servico.infoCompl.gItemPed.Count > 0) then
  begin
    Result := CreateElement('infoCompl');

    Result.AppendChild(AddNode(tcStr, '#1', 'idDocTec', 1, 40, 0,
                                          NFSe.Servico.infoCompl.idDocTec, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'docRef', 1, 255, 0,
                                            NFSe.Servico.infoCompl.docRef, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xPed', 1, 60, 0,
                                            NFSe.Servico.infoCompl.xPed, ''));

    Result.AppendChild(GerarXMLgItemPed);

    Result.AppendChild(AddNode(tcStr, '#1', 'xInfComp', 1, 2000, 0,
      StringReplace(NFSe.Servico.infoCompl.xInfComp, Opcoes.QuebraLinha,
                          FpAOwner.ConfigGeral.QuebradeLinha, [rfReplaceAll])));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLgItemPed: TACBrXMLNode;
var
  i: Integer;
begin
  Result := nil;

  if NFSe.Servico.infoCompl.gItemPed.Count > 0 then
  begin
    Result := CreateElement('gItemPed');

    for i := 0 to NFSe.Servico.infoCompl.gItemPed.Count - 1 do
    begin
      Result.AppendChild(AddNode(tcStr, '#1', 'xItemPed', 1, 60, 1,
                                NFSe.Servico.infoCompl.gItemPed[i].xItemPed));
    end;

    if NFSe.Servico.infoCompl.gItemPed.Count > 99 then
      wAlerta('#1', 'xItemPed', '', ERR_MSG_MAIOR_MAXIMO + '99');
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLValores: TACBrXmlNode;
begin
  Result := CreateElement('valores');

  Result.AppendChild(GerarXMLServicoPrestado);
  Result.AppendChild(GerarXMLDescontos);

  if FpVersaoNT >= ntPN009v101 then
    Result.AppendChild(GerarXMLAjusteBC)
  else
    Result.AppendChild(GerarXMLDeducoes);

  Result.AppendChild(GerarXMLTributacao);
end;

function TNFSeW_PadraoNacional.GerarXMLServicoPrestado: TACBrXmlNode;
begin
  Result := CreateElement('vServPrest');

  Result.AppendChild(AddNode(tcDe2, '#1', 'vReceb', 1, 15, 0,
                                       NFSe.Servico.Valores.ValorRecebido, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vServ', 1, 15, 1,
                                       NFSe.Servico.Valores.ValorServicos, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLDescontos: TACBrXmlNode;
begin
  Result := nil;

  if (NFSe.Servico.Valores.DescontoIncondicionado > 0) or
     (NFSe.Servico.Valores.DescontoCondicionado > 0) then
  begin
    Result := CreateElement('vDescCondIncond');

    Result.AppendChild(AddNode(tcDe2, '#1', 'vDescIncond', 1, 15, 0,
                              NFSe.Servico.Valores.DescontoIncondicionado, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'vDescCond', 1, 15, 0,
                                NFSe.Servico.Valores.DescontoCondicionado, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLDeducoes: TACBrXmlNode;
begin
  Result := nil;

  if (NFSe.Servico.Valores.AliquotaDeducoes > 0) then
  begin
    Result := CreateElement('vDedRed');
    Result.AppendChild(AddNode(tcDe2, '#1', 'pDR', 1, 5, 1,
                                    NFSe.Servico.Valores.AliquotaDeducoes, ''));
    exit;
  end;

  if (NFSe.Servico.Valores.ValorDeducoes > 0) then
  begin
    Result := CreateElement('vDedRed');
    Result.AppendChild(AddNode(tcDe2, '#1', 'vDR', 1, 15, 1,
                                       NFSe.Servico.Valores.ValorDeducoes, ''));
    exit;
  end;

  if (NFSe.Servico.Valores.DocDeducao.Count > 0) then
  begin
    Result := CreateElement('vDedRed');
    Result.AppendChild(GerarXMLDocDeducoes);
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLAjusteBC: TACBrXmlNode;
begin
  Result := nil;

  if (NFSe.Servico.Valores.pAjusteBCISSQN > 0) or
     (NFSe.Servico.Valores.vAjusteBCISSQN > 0) or
     (NFSe.Servico.Valores.docAjusteBC.Count > 0) or
     (NFSe.Servico.Valores.vAjusteBCIBSCBSComExt <> 0) then
  begin
    Result := CreateElement('vAjusteBC');

    if NFSe.Servico.Valores.vAjusteBCISSQN > 0 then
      Result.AppendChild(AddNode(tcDe2, '#1', 'vAjusteBCISSQN', 1, 15, 1,
                                      NFSe.Servico.Valores.vAjusteBCISSQN, ''))
    else
    if NFSe.Servico.Valores.pAjusteBCISSQN > 0 then
      Result.AppendChild(AddNode(tcDe2, '#1', 'pAjusteBCISSQN', 3, 5, 1,
                                      NFSe.Servico.Valores.pAjusteBCISSQN, ''));

    if NFSe.Servico.Valores.docAjusteBC.Count > 0 then
      Result.AppendChild(GerarXMLDocAjusteBC);

    if NFSe.Servico.Valores.vAjusteBCIBSCBSComExt <> 0 then
      Result.AppendChild(AddNode(tcDe2, '#1', 'vAjusteBCIBSCBSComExt', 1, 16, 1,
                               NFSe.Servico.Valores.vAjusteBCIBSCBSComExt, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLDocAjusteBC: TACBrXmlNode;
var
  nodeArray: TACBrXmlNodeArray;
  i: Integer;
begin
  Result := CreateElement('documentos');

  nodeArray := GerarXMLListaDocAjusteBC;

  if nodeArray <> nil then
  begin
    for i := 0 to Length(nodeArray) - 1 do
    begin
      Result.AppendChild(nodeArray[i]);
    end;
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLListaDocAjusteBC: TACBrXmlNodeArray;
var
  i: integer;
begin
  Result := nil;
  SetLength(Result, NFSe.Servico.Valores.docAjusteBC.Count);

  for i := 0 to NFSe.Servico.Valores.docAjusteBC.Count - 1 do
  begin
    Result[i] := CreateElement('docAjusteBC');

    with NFSe.Servico.Valores.docAjusteBC.Items[i] do
    begin
      Result[i].AppendChild(AddNode(tcStr, '#1', 'tpAjusteBC', 1, 3, 1,
                                              tpAjusteBCToStr(tpAjusteBC), ''));

      Result[i].AppendChild(AddNode(tcStr, '#1', 'xTpAjusteBC', 1, 150, 0,
                                                              xTpAjusteBC, ''));

      Result[i].AppendChild(AddNode(tcDe2, '#1', 'vTotDoc', 1, 15, 1,
                                                                  vTotDoc, ''));

      Result[i].AppendChild(AddNode(tcDe2, '#1', 'vAjusteAplic', 1, 15, 1,
                                                             vAjusteAplic, ''));

      Result[i].AppendChild(AddNode(tcDat, '#1', 'dtEmiDoc', 10, 10, 0,
                                                                 dtEmiDoc, ''));

      Result[i].AppendChild(AddNode(tcDat, '#1', 'dtCompDoc', 10, 10, 0,
                                                                dtCompDoc, ''));

      if dFeNacional.chaveDFe <> '' then
        Result[i].AppendChild(GerarXMLdFeNacional(dFeNacional))
      else
      if docFiscalOutro.nDocFiscal <> '' then
        Result[i].AppendChild(GerarXMLdocFiscalOutro(docFiscalOutro))
      else
        Result[i].AppendChild(GerarXMLdocOutro(docOutro));

      Result[i].AppendChild(GerarXMLFornecAjusteBC(fornec));
    end;
  end;

  if NFSe.Servico.Valores.docAjusteBC.Count > 1000 then
    wAlerta('#1', 'docAjusteBC', '', ERR_MSG_MAIOR_MAXIMO + '1000');
end;

function TNFSeW_PadraoNacional.GerarXMLFornecAjusteBC(
  fornec: TInfoPessoa): TACBrXmlNode;
begin
  Result := nil;

  with fornec do
  begin
    if (Identificacao.CpfCnpj <> '') or (Identificacao.Nif <> '') or
       (RazaoSocial <> '') then
    begin
      Result := CreateElement('fornec');

      if Identificacao.CpfCnpj <> '' then
        Result.AppendChild(AddNodeCNPJCPF('#1', '#1', Identificacao.CpfCnpj))
      else
      if Identificacao.Nif <> '' then
        Result.AppendChild(AddNode(tcStr, '#1', 'NIF', 1, 40, 1,
                                                         Identificacao.Nif, ''))
      else
        Result.AppendChild(AddNode(tcStr, '#1', 'cNaoNIF', 1, 1, 1,
                                       NaoNIFToStr(Identificacao.cNaoNIF), ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'CAEPF', 1, 14, 0,
                                                      Identificacao.CAEPF, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'IM', 1, 15, 0,
                                         Identificacao.InscricaoMunicipal, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'xNome', 1, 300, 0,
                                                              RazaoSocial, ''));

      Result.AppendChild(GerarXMLEnderecoFornecAjusteBC(Endereco));

      Result.AppendChild(AddNode(tcStr, '#1', 'fone', 6, 20, 0,
                                                         Contato.Telefone, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'email', 1, 80, 0,
                                                            Contato.Email, ''));
    end;
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoFornecAjusteBC(
  Endereco: TEndereco): TACBrXmlNode;
begin
  Result := nil;

  if (Endereco.CodigoMunicipio <> '') or (Endereco.CodigoPais <> 0) then
  begin
    Result := CreateElement('end');

    if (Endereco.CodigoMunicipio <> '') then
      Result.AppendChild(GerarXMLEnderecoNacionalFornecAjusteBC(Endereco))
    else
      Result.AppendChild(GerarXMLEnderecoExteriorFornecAjusteBC(Endereco));

    Result.AppendChild(AddNode(tcStr, '#1', 'xLgr', 1, 255, 1, Endereco.Endereco, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nro', 1, 60, 1, Endereco.Numero, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xCpl', 1, 156, 0, Endereco.Complemento, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xBairro', 1, 60, 1, Endereco.Bairro, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoNacionalFornecAjusteBC(
  Endereco: TEndereco): TACBrXmlNode;
begin
  Result := CreateElement('endNac');

  with Endereco do
  begin
    Result.AppendChild(AddNode(tcStr, '#1', 'cMun', 7, 7, 1, CodigoMunicipio, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'CEP', 8, 8, 1, CEP, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoExteriorFornecAjusteBC(
  Endereco: TEndereco): TACBrXmlNode;
begin
  Result := CreateElement('endExt');

  with Endereco do
  begin
    Result.AppendChild(AddNode(tcStr, '#1', 'cPais', 2, 2, 1,
                                       CodIBGEPaisToSiglaISO2(CodigoPais), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'cEndPost', 1, 11, 1, CEP, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xCidade', 1, 60, 1, xMunicipio, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xEstProvReg', 1, 60, 1, UF, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLDocDeducoes: TACBrXmlNode;
var
  nodeArray: TACBrXmlNodeArray;
  i: Integer;
begin
  Result := CreateElement('documentos');

  nodeArray := GerarXMLListaDocDeducoes;

  if nodeArray <> nil then
  begin
    for i := 0 to Length(nodeArray) - 1 do
    begin
      Result.AppendChild(nodeArray[i]);
    end;
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLListaDocDeducoes: TACBrXmlNodeArray;
var
  i: integer;
begin
  Result := nil;
  SetLength(Result, NFSe.Servico.Valores.DocDeducao.Count);

  for i := 0 to NFSe.Servico.Valores.DocDeducao.Count - 1 do
  begin
    Result[i] := CreateElement('docDedRed');

    if NFSe.Servico.Valores.DocDeducao.Items[i].chNFSe <> '' then
      Result[i].AppendChild(AddNode(tcStr, '#1', 'chNFSe', 50, 50, 1,
                           NFSe.Servico.Valores.DocDeducao.Items[i].chNFSe, ''))
    else
    begin
      if NFSe.Servico.Valores.DocDeducao.Items[i].chNFe <> '' then
        Result[i].AppendChild(AddNode(tcStr, '#1', 'chNFe', 44, 44, 1,
                            NFSe.Servico.Valores.DocDeducao.Items[i].chNFe, ''))
      else
      begin
        if NFSe.Servico.Valores.DocDeducao.Items[i].NFSeMun.cMunNFSeMun <> '' then
          Result[i].AppendChild(GerarXMLNFSeMunicipio(i))
        else
        begin
          if NFSe.Servico.Valores.DocDeducao.Items[i].NFNFS.nNFS <> '' then
            Result[i].AppendChild(GerarXMLNFNFS(i))
          else
          begin
            if NFSe.Servico.Valores.DocDeducao.Items[i].nDocFisc <> '' then
              Result[i].AppendChild(AddNode(tcStr, '#1', 'nDocFisc', 1, 255, 1,
                         NFSe.Servico.Valores.DocDeducao.Items[i].nDocFisc, ''))
            else
              Result[i].AppendChild(AddNode(tcStr, '#1', 'nDoc', 1, 255, 0,
                            NFSe.Servico.Valores.DocDeducao.Items[i].nDoc, ''));
          end;
        end;
      end;
    end;

    Result[i].AppendChild(AddNode(tcStr, '#1', 'tpDedRed', 1, 2, 1,
         FpAOwner.tpDedRedToStr(NFSe.Servico.Valores.DocDeducao.Items[i].tpDedRed), ''));

    Result[i].AppendChild(AddNode(tcStr, '#1', 'xDescOutDed', 1, 150, 0,
                     NFSe.Servico.Valores.DocDeducao.Items[i].xDescOutDed, ''));

    Result[i].AppendChild(AddNode(tcDat, '#1', 'dtEmiDoc', 10, 10, 1,
                        NFSe.Servico.Valores.DocDeducao.Items[i].dtEmiDoc, ''));

    Result[i].AppendChild(AddNode(tcDe2, '#1', 'vDedutivelRedutivel', 1, 15, 1,
             NFSe.Servico.Valores.DocDeducao.Items[i].vDedutivelRedutivel, ''));

    Result[i].AppendChild(AddNode(tcDe2, '#1', 'vDeducaoReducao', 1, 15, 1,
                 NFSe.Servico.Valores.DocDeducao.Items[i].vDeducaoReducao, ''));

    Result[i].AppendChild(GerarXMLFornecedor(i))
  end;

  if NFSe.Servico.Valores.DocDeducao.Count > 1000 then
    wAlerta('#1', 'docDedRed', '', ERR_MSG_MAIOR_MAXIMO + '1000');
end;

function TNFSeW_PadraoNacional.GerarXMLNFSeMunicipio(Item: Integer): TACBrXmlNode;
begin
  Result := CreateElement('NFSeMun');

  Result.AppendChild(AddNode(tcStr, '#1', 'cMunNFSeMun', 7, 7, 1,
          NFSe.Servico.Valores.DocDeducao.Items[item].NFSeMun.cMunNFSeMun, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nNFSeMun', 15, 15, 1,
             NFSe.Servico.Valores.DocDeducao.Items[item].NFSeMun.nNFSeMun, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cVerifNFSeMun', 1, 9, 1,
        NFSe.Servico.Valores.DocDeducao.Items[item].NFSeMun.cVerifNFSeMun, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLNFNFS(Item: Integer): TACBrXmlNode;
begin
  Result := CreateElement('NFNFS');

  Result.AppendChild(AddNode(tcStr, '#1', 'nNFS', 7, 7, 1,
                   NFSe.Servico.Valores.DocDeducao.Items[item].NFNFS.nNFS, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'modNFS', 15, 15, 1,
                 NFSe.Servico.Valores.DocDeducao.Items[item].NFNFS.modNFS, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'serieNFS', 1, 15, 1,
               NFSe.Servico.Valores.DocDeducao.Items[item].NFNFS.serieNFS, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLFornecedor(Item: Integer): TACBrXmlNode;
begin
  Result := nil;

  with NFSe.Servico.Valores.DocDeducao.Items[Item].fornec do
  begin
    if RazaoSocial <> '' then
    begin
      Result := CreateElement('fornec');

      if Identificacao.CpfCnpj <> '' then
        Result.AppendChild(AddNodeCNPJCPF('#1', '#1', Identificacao.CpfCnpj))
      else
      if Identificacao.Nif <> '' then
        Result.AppendChild(AddNode(tcStr, '#1', 'NIF', 1, 40, 1,
                                                         Identificacao.Nif, ''))
      else
        Result.AppendChild(AddNode(tcStr, '#1', 'cNaoNIF', 1, 1, 1,
                                       NaoNIFToStr(Identificacao.cNaoNIF), ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'CAEPF', 1, 14, 0,
                                                      Identificacao.CAEPF, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'IM', 1, 15, 0,
                                         Identificacao.InscricaoMunicipal, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'xNome', 1, 300, 1,
                                                              RazaoSocial, ''));

      Result.AppendChild(GerarXMLEnderecoFornecedor(Item));

      Result.AppendChild(AddNode(tcStr, '#1', 'fone', 6, 20, 0,
                                                         Contato.Telefone, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'email', 1, 80, 0,
                                                            Contato.Email, ''));
    end;
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoFornecedor(
  Item: Integer): TACBrXmlNode;
begin
  Result := nil;

  with NFSe.Servico.Valores.DocDeducao.Items[Item].fornec.Endereco do
  begin
    if (CodigoMunicipio <> '') or (CodigoPais <> 0) then
    begin
      Result := CreateElement('end');

      if (CodigoMunicipio <> '') then
        Result.AppendChild(GerarXMLEnderecoNacionalFornecedor(Item))
      else
        Result.AppendChild(GerarXMLEnderecoExteriorFornecedor(Item));

      Result.AppendChild(AddNode(tcStr, '#1', 'xLgr', 1, 255, 1, Endereco, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'nro', 1, 60, 1, Numero, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'xCpl', 1, 156, 0, Complemento, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'xBairro', 1, 60, 1, Bairro, ''));
    end;
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoNacionalFornecedor(
  Item: Integer): TACBrXmlNode;
begin
  Result := CreateElement('endNac');

  with NFSe.Servico.Valores.DocDeducao.Items[Item].fornec.Endereco do
  begin
    Result.AppendChild(AddNode(tcStr, '#1', 'cMun', 7, 7, 1, CodigoMunicipio, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'CEP', 8, 8, 1, CEP, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLEnderecoExteriorFornecedor(
  Item: Integer): TACBrXmlNode;
begin
  Result := CreateElement('endExt');

  with NFSe.Servico.Valores.DocDeducao.Items[Item].fornec.Endereco do
  begin
    Result.AppendChild(AddNode(tcStr, '#1', 'cPais', 2, 2, 1,
                                       CodIBGEPaisToSiglaISO2(CodigoPais), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'cEndPost', 1, 11, 1, CEP, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xCidade', 1, 60, 1, xMunicipio, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'xEstProvReg', 1, 60, 1, UF, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLTributacao: TACBrXmlNode;
begin
  Result := CreateElement('trib');

  Result.AppendChild(GerarXMLTributacaoMunicipal);

  if NFSe.OptanteSN <> osnOptanteMEI then
    Result.AppendChild(GerarXMLTributacaoFederal);

  Result.AppendChild(GerarXMLTotalTributos);
end;

function TNFSeW_PadraoNacional.GerarXMLTributacaoMunicipal: TACBrXmlNode;
begin
  Result := CreateElement('tribMun');

  Result.AppendChild(AddNode(tcStr, '#1', 'tribISSQN', 1, 1, 1,
                   tribISSQNToStr(NFSe.Servico.Valores.tribMun.tribISSQN), ''));

  if NFSe.Servico.Valores.tribMun.cPaisResult > 0 then
    Result.AppendChild(AddNode(tcStr, '#1', 'cPaisResult', 2, 2, 0,
         CodIBGEPaisToSiglaISO2(NFSe.Servico.Valores.tribMun.cPaisResult), ''));

  if NFSe.Servico.Valores.tribMun.tribISSQN = tiImunidade then
    Result.AppendChild(AddNode(tcStr, '#1', 'tpImunidade', 1, 1, 0,
               tpImunidadeToStr(NFSe.Servico.Valores.tribMun.tpImunidade), ''));

  Result.AppendChild(GerarXMLExigibilidadeSuspensa);
  Result.AppendChild(GerarXMLBeneficioMunicipal);

  Result.AppendChild(AddNode(tcStr, '#1', 'tpRetISSQN', 2, 2, 1,
                 tpRetISSQNToStr(NFSe.Servico.Valores.tribMun.tpRetISSQN), ''));


  Result.AppendChild(AddNode(tcDe2, '#1', 'pAliq', 1, 3, 0,
                                       NFSe.Servico.Valores.tribMun.pAliq, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLBeneficioMunicipal: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Servico.Valores.tribMun.nBM <> '' then
  begin
    Result := CreateElement('BM');

    Result.AppendChild(AddNode(tcStr, '#1', 'nBM', 14, 14, 1,
                                         NFSe.Servico.Valores.tribMun.nBM, ''));

    if NFSe.Servico.Valores.tribMun.vRedBCBM > 0 then
      Result.AppendChild(AddNode(tcDe2, '#1', 'vRedBCBM', 1, 15, 1,
                                     NFSe.Servico.Valores.tribMun.vRedBCBM, ''))
    else
      Result.AppendChild(AddNode(tcDe2, '#1', 'pRedBCBM', 1, 5, 0,
                                    NFSe.Servico.Valores.tribMun.pRedBCBM, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLExigibilidadeSuspensa: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Servico.Valores.tribMun.nProcesso <> '' then
  begin
    Result := CreateElement('exigSusp');

    Result.AppendChild(AddNode(tcStr, '#1', 'tpSusp', 1, 1, 1,
                         tpSuspToStr(NFSe.Servico.Valores.tribMun.tpSusp), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nProcesso', 30, 30, 1,
                                   NFSe.Servico.Valores.tribMun.nProcesso, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLTributacaoFederal: TACBrXmlNode;
var
  NrOcorrvRetCSLL: Integer;
begin
  Result := nil;

  if (NFSe.Servico.Valores.tribFed.vRetCP > 0) or
     (NFSe.Servico.Valores.tribFed.vRetIRRF > 0) or
     (NFSe.Servico.Valores.tribFed.vRetCSLL > 0) or
     (NFSe.Servico.Valores.tribFed.CST <> cstVazio) then
  begin
    Result := CreateElement('tribFed');

    if NFSe.Servico.Valores.tribFed.CST <> cstVazio then
      Result.AppendChild(GerarXMLTributacaoOutrosPisCofins);

    Result.AppendChild(AddNode(tcDe2, '#1', 'vRetCP', 1, 15, 0,
                                      NFSe.Servico.Valores.tribFed.vRetCP, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'vRetIRRF', 1, 15, 0,
                                    NFSe.Servico.Valores.tribFed.vRetIRRF, ''));

    NrOcorrvRetCSLL := 0;
    if NFSe.Servico.Valores.tribFed.vRetCSLL > 0 then
      NrOcorrvRetCSLL := 1;

    Result.AppendChild(AddNode(tcDe2, '#1', 'vRetCSLL', 1, 15, NrOcorrvRetCSLL,
                                    NFSe.Servico.Valores.tribFed.vRetCSLL, ''));
  end;
end;

function TNFSeW_PadraoNacional.GerarXMLTributacaoOutrosPisCofins: TACBrXmlNode;
begin
  Result := CreateElement('piscofins');

  Result.AppendChild(AddNode(tcStr, '#1', 'CST', 2, 2, 1,
                               CSTToStr(NFSe.Servico.Valores.tribFed.CST), ''));

  if not (NFSe.Servico.Valores.tribFed.CST in [cst00, cst08, cst09]) then
  begin
    //futuramente acredito que o cst07 tambem entre nessa condição
    Result.AppendChild(AddNode(tcDe2, '#1', 'vBCPisCofins', 1, 15, 1,
                                NFSe.Servico.Valores.tribFed.vBCPisCofins, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'pAliqPis', 1, 5, 1,
                                    NFSe.Servico.Valores.tribFed.pAliqPis, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'pAliqCofins', 1, 5, 1,
                                 NFSe.Servico.Valores.tribFed.pAliqCofins, ''));

    {
      As tags vPis e vCofins foram alteradas para opcionais conforme esta nos
      schemas, segundo testes realizados pelo usuário Ao3 Tech o XML só foi
      processado com sucesso quando as tags foram omitidas por estarem com os
      valores zerados.
    }
    Result.AppendChild(AddNode(tcDe2, '#1', 'vPis', 1, 15, 0,
                                        NFSe.Servico.Valores.tribFed.vPis, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'vCofins', 1, 15, 0,
                                     NFSe.Servico.Valores.tribFed.vCofins, ''));
  end;

  Result.AppendChild(AddNode(tcStr, '#1', 'tpRetPisCofins', 1, 1, 0,
         tpRetPisCofinsToStr(NFSe.Servico.Valores.tribFed.tpRetPisCofins), ''));
end;

function TNFSeW_PadraoNacional.GerarXMLTotalTributos: TACBrXmlNode;

  procedure PercentualouValor;
  begin
    if (NFSe.Servico.Valores.totTrib.pTotTribFed > 0) or
       (NFSe.Servico.Valores.totTrib.pTotTribEst > 0) or
       (NFSe.Servico.Valores.totTrib.pTotTribMun > 0) then
      Result.AppendChild(GerarXMLPercentualTotalTributos)
    else
      Result.AppendChild(GerarXMLValorTotalTributos);
  end;
begin
  Result := CreateElement('totTrib');

  case NFSe.OptanteSN of
    osnOptanteMEI:
      begin
        if (NFSe.Servico.Valores.totTrib.indTotTrib <> indSim) then
          Result.AppendChild(AddNode(tcStr, '#1', 'indTotTrib', 1, 1, 1,
                  indTotTribToStr(NFSe.Servico.Valores.totTrib.indTotTrib), ''))
        else
          PercentualouValor;
      end;

    osnOptanteMEEPP:
      begin
        if NFSe.Servico.Valores.totTrib.pTotTribSN > 0 then
          Result.AppendChild(AddNode(tcDe2, '#1', 'pTotTribSN', 1, 5, 1,
                                   NFSe.Servico.Valores.totTrib.pTotTribSN, ''))
        else
          PercentualouValor;
      end;
  else
    begin
      PercentualouValor;
    end;
  end;
  (*
  if (NFSe.Servico.Valores.totTrib.pTotTribFed > 0) or
     (NFSe.Servico.Valores.totTrib.pTotTribEst > 0) or
     (NFSe.Servico.Valores.totTrib.pTotTribMun > 0) then
    Result.AppendChild(GerarXMLPercentualTotalTributos)
  else
    if (NFSe.OptanteSN = osnOptanteMEEPP) then
      Result.AppendChild(AddNode(tcDe2, '#1', 'pTotTribSN', 1, 5, 1,
                                   NFSe.Servico.Valores.totTrib.pTotTribSN, ''))
    else
      if (NFSe.Servico.Valores.totTrib.indTotTrib <> indSim) then
        Result.AppendChild(AddNode(tcStr, '#1', 'indTotTrib', 1, 1, 1,
                  indTotTribToStr(NFSe.Servico.Valores.totTrib.indTotTrib), ''))
      else
        Result.AppendChild(GerarXMLValorTotalTributos);
  *)
end;

function TNFSeW_PadraoNacional.GerarXMLValorTotalTributos: TACBrXmlNode;
begin
  Result := CreateElement('vTotTrib');

  Result.AppendChild(AddNode(tcDe2, '#1', 'vTotTribFed', 1, 15, 1,
                                 NFSe.Servico.Valores.totTrib.vTotTribFed, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vTotTribEst', 1, 15, 1,
                                 NFSe.Servico.Valores.totTrib.vTotTribEst, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vTotTribMun', 1, 15, 1,
                                 NFSe.Servico.Valores.totTrib.vTotTribMun, ''));
end;

function TNFSeW_PadraoNacional.GerarXMLPercentualTotalTributos: TACBrXmlNode;
begin
  Result := CreateElement('pTotTrib');

  Result.AppendChild(AddNode(tcDe2, '#1', 'pTotTribFed', 1, 5, 1,
                                 NFSe.Servico.Valores.totTrib.pTotTribFed, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pTotTribEst', 1, 5, 1,
                                 NFSe.Servico.Valores.totTrib.pTotTribEst, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'pTotTribMun', 1, 5, 1,
                                 NFSe.Servico.Valores.totTrib.pTotTribMun, ''));
end;

function TNFSeW_PadraoNacional.GerarXml: Boolean;
var
  NFSeNode, xmlNode: TACBrXmlNode;
  chave, CodigoMun, CNPJ, xVersaoNT: string;
  Ok: Boolean;
begin
  Configuracao;
  LerParamsTabIni(True);

  if Ambiente = taProducao then
    xVersaoNT := FpAOwner.ConfigWebServices.Producao.VersaoNT
  else
    xVersaoNT := FpAOwner.ConfigWebServices.Homologacao.VersaoNT;

  FpVersaoNT := StrToVersaoNTPadraoNacional(Ok, xVersaoNT);

  ListaDeAlertas.Clear;

  if (not Ok) and (Trim(xVersaoNT) <> '') then
    raise EACBrNFSeException.Create('VersaoNT do Padrao Nacional nao suportada: ' +
                                    xVersaoNT);

  if FpVersaoNT >= ntPN009v101 then
  begin
    if VersaoNFSe <> ve101 then
      raise EACBrNFSeException.Create('NT009 exige a versao XML 1.01 da DPS.');

    // O pacote de producao restrita de 20/10/2026 admite apenas finNFSe=0.
    if NFSe.IBSCBS.finNFSe <> fnfsRegular then
      raise EACBrNFSeException.Create('NT009: finalidade nao suportada pelo pacote de producao restrita de 20/10/2026.');

    if ((NFSe.IBSCBS.indDest = idTomadorAdquirenteDestinatarioIguais) and
        (NFSe.IBSCBS.dest.xNome <> '')) or
       ((NFSe.IBSCBS.indDest = idTomadorAdquirenteIguais) and
        (NFSe.IBSCBS.dest.xNome = '')) then
      raise EACBrNFSeException.Create('NT009: informe o destinatario conforme indDest.');
    {
    if not NFSe.GerarGrupoIBSCBS and
       ((cCredPresToStr(NFSe.IBSCBS.valores.trib.gIBSCBS.cCredPres) <> '') or
        (NFSe.IBSCBS.valores.trib.gIBSCBS.gTribRegular.cClassTribReg <> '') or
        (NFSe.IBSCBS.valores.trib.gIBSCBS.gDif.pDifUF <> 0) or
        (NFSe.IBSCBS.valores.trib.gIBSCBS.gDif.pDifMun <> 0) or
        (NFSe.IBSCBS.valores.trib.gIBSCBS.gDif.pDifCBS <> 0)) then
      raise EACBrNFSeException.Create('NT009: o detalhamento IBS/CBS possui valores e nao pode ser omitido.');
    }
    // Evita descartar valores de grupos substituidos por vAjusteBC.
    if ((NFSe.Servico.Valores.ValorDeducoes <> 0) and
        (NFSe.Servico.Valores.ValorDeducoes <> NFSe.infNFSe.valores.vCalcDR)) or
       (NFSe.Servico.Valores.DocDeducao.Count > 0) or
       (NFSe.IBSCBS.valores.gReeRepRes.documentos.Count > 0) then
      raise EACBrNFSeException.Create('NT009: vDedRed e gReeRepRes nao existem no leiaute NT 009; use vAjusteBCISSQN, pAjusteBCISSQN ou docAjusteBC.');
  end;

  FDocument.Clear();

  FpVersao := VersaoNTPadraoNacionalToVersaoXML(FpVersaoNT,
                                                VersaoNFSeToStr(VersaoNFSe));

  CodigoMun := IntToStr(CodMunEmit);
  CNPJ := CNPJEmitente;

  if CNPJ = '' then
    CNPJ := NFSe.Prestador.IdentificacaoPrestador.CpfCnpj;

  chave := GerarChaveDPS(CodigoMun,
                         CNPJ,
                         NFSe.IdentificacaoRps.Serie,
                         NFSe.IdentificacaoRps.Numero);

  NFSe.InfID.ID := 'DPS' + chave;

  NFSeNode := CreateElement('DPS');
  NFSeNode.SetAttribute('versao', FpVersao);
  NFSeNode.SetNamespace(FpAOwner.ConfigMsgDados.LoteRps.xmlns, Self.PrefixoPadrao);

  FDocument.Root := NFSeNode;

  if FormatoDiscriminacao <> fdNenhum then
    ConsolidarVariosItensServicosEmUmSo;
//    CampoDiscriminacaoFormatado;

  xmlNode := GerarXMLInfDps;
  NFSeNode.AppendChild(xmlNode);

  Result := True;
end;

//====== Gerar o Arquivo INI=========================================

function TNFSeW_PadraoNacional.GerarIni: string;
var
  INIRec: TMemIniFile;
  IniNFSe: TStringList;
begin
  Result:= '';
// Usar FpAOwner no lugar de FProvider

  INIRec := TMemIniFile.Create('');
  try
    if NFSe.tpXML = txmlRPS then
      GerarIniRps(INIRec)
    else
      GerarIniNfse(INIRec);
  finally
    IniNFSe := TStringList.Create;
    try
      INIRec.GetStrings(IniNFSe);
      INIRec.Free;

      Result := StringReplace(IniNFSe.Text, sLineBreak + sLineBreak, sLineBreak, [rfReplaceAll]);
    finally
      IniNFSe.Free;
    end;
  end;
end;

procedure TNFSeW_PadraoNacional.GerarIniNfse(AINIRec: TMemIniFile);
begin
  GerarINIIdentificacaoNFSe(AINIRec);
  GerarINIDadosEmitente(AINIRec);
  GerarINIValoresNFSe(AINIRec);
  // Gerar dados do DPS que esta na NFSe
  GerarINIIdentificacaoRps(AINIRec);
  GerarININFSeSubstituicao(AINIRec);
  GerarINIDadosPrestador(AINIRec);
  GerarINIDadosTomador(AINIRec);
  GerarINIDadosIntermediario(AINIRec);
  GerarINIDadosServico(AINIRec);
  GerarINIComercioExterior(AINIRec);
  GerarINILocacaoSubLocacao(AINIRec);
  GerarINIConstrucaoCivil(AINIRec);
  GerarINIEvento(AINIRec);
  GerarINIRodoviaria(AINIRec);
  GerarINIInformacoesComplementares(AINIRec);
  GerarINIInformacoesComplementaresgItemPed(AINIRec);
  GerarINIValores(AINIRec);
  GerarINIDocumentosDeducoes(AINIRec);
  GerarINIDocAjusteBC(AINIRec);
  GerarINIValoresTribMun(AINIRec);
  GerarINIValoresTribFederal(AINIRec);
  GerarINIValoresTotalTrib(AINIRec);

  // Reforma Tributária
  if (FpVersaoNT >= ntPN009v101) or (NFSe.IBSCBS.dest.xNome <> '') or
     (NFSe.IBSCBS.imovel.cCIB <> '') or
     (NFSe.IBSCBS.imovel.ender.CEP <> '') or
     (NFSe.IBSCBS.imovel.ender.endExt.cEndPost <> '') or
     (NFSe.IBSCBS.imovel.cMun > 0) or
     (NFSe.IBSCBS.bensMoveis.Count > 0) or
     (NFSe.IBSCBS.condominios.gCobranca.Count > 0) or
     (NFSe.IBSCBS.valores.trib.gIBSCBS.CST <> cstNenhum) then
  begin
    GerarINIIBSCBS(AINIRec, NFSe.IBSCBS);
    GerarINIIBSCBSNFSe(AINIRec, NFSe.infNFSe.IBSCBS);
  end;
end;

procedure TNFSeW_PadraoNacional.GerarIniRps(AINIRec: TMemIniFile);
begin
  GerarINIIdentificacaoNFSe(AINIRec);
  GerarINIIdentificacaoRps(AINIRec);
  GerarININFSeSubstituicao(AINIRec);
  GerarINIDadosPrestador(AINIRec);
  GerarINIDadosTomador(AINIRec);
  GerarINIDadosIntermediario(AINIRec);
  GerarINIDadosServico(AINIRec);
  GerarINIComercioExterior(AINIRec);
  GerarINILocacaoSubLocacao(AINIRec);
  GerarINIConstrucaoCivil(AINIRec);
  GerarINIEvento(AINIRec);
  GerarINIRodoviaria(AINIRec);
  GerarINIInformacoesComplementares(AINIRec);
  GerarINIInformacoesComplementaresgItemPed(AINIRec);
  GerarINIValores(AINIRec);
  GerarINIDocumentosDeducoes(AINIRec);
  GerarINIDocAjusteBC(AINIRec);
  GerarINIValoresTribMun(AINIRec);
  GerarINIValoresTribFederal(AINIRec);
  GerarINIValoresTotalTrib(AINIRec);

  // Reforma Tributária
  if (FpVersaoNT >= ntPN009v101) or (NFSe.IBSCBS.dest.xNome <> '') or
     (NFSe.IBSCBS.imovel.cCIB <> '') or
     (NFSe.IBSCBS.imovel.ender.CEP <> '') or
     (NFSe.IBSCBS.imovel.ender.endExt.cEndPost <> '') or
     (NFSe.IBSCBS.imovel.cMun > 0) or
     (NFSe.IBSCBS.bensMoveis.Count > 0) or
     (NFSe.IBSCBS.condominios.gCobranca.Count > 0) or
     (NFSe.IBSCBS.valores.trib.gIBSCBS.CST <> cstNenhum) then
    GerarINIIBSCBS(AINIRec, NFSe.IBSCBS);
end;

procedure TNFSeW_PadraoNacional.GerarINIIdentificacaoNFSe(
  const AINIRec: TMemIniFile);
begin
  LSecao:= 'IdentificacaoNFSe';

  if NFSe.tpXML = txmlRPS then
    AINIRec.WriteString(LSecao, 'TipoXML', 'RPS')
  else
  begin
    AINIRec.WriteString(LSecao, 'TipoXML', 'NFSE');

    AINIRec.WriteString(LSecao, 'Id', NFSe.infNFSe.ID);
    AINIRec.WriteString(LSecao, 'xLocEmi', NFSe.infNFSe.xLocEmi);
    AINIRec.WriteString(LSecao, 'xLocPrestacao', NFSe.infNFSe.xLocPrestacao);
    AINIRec.WriteString(LSecao, 'nNFSe', NFSe.infNFSe.nNFSe);
    AINIRec.WriteInteger(LSecao, 'cLocIncid', NFSe.infNFSe.cLocIncid);
    AINIRec.WriteString(LSecao, 'xLocIncid', NFSe.infNFSe.xLocIncid);
    AINIRec.WriteString(LSecao, 'xTribNac', NFSe.infNFSe.xTribNac);
    AINIRec.WriteString(LSecao, 'xTribMun', NFSe.infNFSe.xTribMun);
    AINIRec.WriteString(LSecao, 'xNBS', NFSe.infNFSe.xNBS);
    AINIRec.WriteString(LSecao, 'verAplic', NFSe.infNFSe.verAplic);
    AINIRec.WriteString(LSecao, 'ambGer', ambGerToStr(NFSe.infNFSe.ambGer));

    if NFSe.infNFSe.verCalcIBSCBS <> '' then
      AINIRec.WriteString(LSecao, 'verCalcIBSCBS', NFSe.infNFSe.verCalcIBSCBS);

    if NFSe.infNFSe.emitRepres.indRepres <> '' then
    begin
      AINIRec.WriteString(LSecao, 'indRepres', NFSe.infNFSe.emitRepres.indRepres);
      AINIRec.WriteString(LSecao, 'CNPJRepres', NFSe.infNFSe.emitRepres.CNPJ);
      AINIRec.WriteString(LSecao, 'CPFRepres', NFSe.infNFSe.emitRepres.CPF);
    end;

    AINIRec.WriteString(LSecao, 'tpEmis', tpEmisToStr(NFSe.infNFSe.tpEmis));
    AINIRec.WriteString(LSecao, 'procEmi', procEmisToStr(NFSe.infNFSe.procEmi));
    AINIRec.WriteInteger(LSecao, 'cStat', NFSe.infNFSe.cStat);
    AINIRec.WriteString(LSecao, 'dhProc', DateTimeTodh(NFSe.infNFSe.dhProc));
    AINIRec.WriteString(LSecao, 'nDFSe', NFSe.infNFSe.nDFSe);
  end;
end;

procedure TNFSeW_PadraoNacional.GerarINIIdentificacaoRps(AINIRec: TMemIniFile);
begin
  LSecao := 'IdentificacaoRps';

  AINIRec.WriteString(LSecao, 'Numero', NFSe.IdentificacaoRps.Numero);
  AINIRec.WriteString(LSecao, 'Serie', NFSe.IdentificacaoRps.Serie);
  AINIRec.WriteString(LSecao, 'DataEmissaoRPS', DateTimeToStr(NFSe.DataEmissaoRps));
  AINIRec.WriteString(LSecao, 'Competencia', DateTimeToStr(NFSe.Competencia));
  AINIRec.WriteString(LSecao, 'verAplic', NFSe.verAplic);
  AINIRec.WriteString(LSecao, 'tpEmit', tpEmitToStr(NFSe.tpEmit));
  AINIRec.WriteString(LSecao, 'cMotivoEmisTI', cMotivoEmisTIToStr(NFSe.cMotivoEmisTI));
  AINIRec.WriteString(LSecao, 'cLocEmi', NFSe.cLocEmi);
  AINIRec.WriteString(LSecao, 'chNFSeRej', NFSe.chNFSeRej);

  if FpVersaoNT >= ntPN009v101 then
    AINIRec.WriteString(LSecao, 'finNFSe', finNFSeToStr(NFSe.IBSCBS.finNFSe));
end;

procedure TNFSeW_PadraoNacional.GerarININFSeSubstituicao(AINIRec: TMemIniFile);
begin
  LSecao := 'NFSeSubstituicao';

  AINIRec.WriteString(LSecao, 'chSubstda', NFSe.subst.chSubstda);
  AINIRec.WriteString(LSecao, 'cMotivo', cMotivoToStr(NFSe.subst.cMotivo));
  AINIRec.WriteString(LSecao, 'xMotivo', NFSe.subst.xMotivo);
end;

procedure TNFSeW_PadraoNacional.GerarINIDadosPrestador(AINIRec: TMemIniFile);
begin
  LSecao := 'Prestador';

  AINIRec.WriteString(LSecao, 'CNPJCPF', NFSe.Prestador.IdentificacaoPrestador.CpfCnpj);
  AINIRec.WriteString(LSecao, 'InscricaoMunicipal', NFSe.Prestador.IdentificacaoPrestador.InscricaoMunicipal);
  AINIRec.WriteString(LSecao, 'NIF', NFSe.Prestador.IdentificacaoPrestador.NIF);
  AINIRec.WriteString(LSecao, 'cNaoNIF', NaoNIFToStr(NFSe.Prestador.IdentificacaoPrestador.cNaoNIF));
  AINIRec.WriteString(LSecao, 'CAEPF', NFSe.Prestador.IdentificacaoPrestador.CAEPF);

  AINIRec.WriteString(LSecao, 'RazaoSocial', NFSe.Prestador.RazaoSocial);

  AINIRec.WriteString(LSecao, 'CodigoMunicipio', NFSe.Prestador.Endereco.CodigoMunicipio);
  AINIRec.WriteString(LSecao, 'CEP', NFSe.Prestador.Endereco.CEP);
  AINIRec.WriteInteger(LSecao, 'CodigoPais', NFSe.Prestador.Endereco.CodigoPais);
  AINIRec.WriteString(LSecao, 'xMunicipio', NFSe.Prestador.Endereco.xMunicipio);
  AINIRec.WriteString(LSecao, 'UF', NFSe.Prestador.Endereco.UF);
  AINIRec.WriteString(LSecao, 'Logradouro', NFSe.Prestador.Endereco.Endereco);
  AINIRec.WriteString(LSecao, 'Numero', NFSe.Prestador.Endereco.Numero);
  AINIRec.WriteString(LSecao, 'Complemento', NFSe.Prestador.Endereco.Complemento);
  AINIRec.WriteString(LSecao, 'Bairro', NFSe.Prestador.Endereco.Bairro);

  AINIRec.WriteString(LSecao, 'Telefone', NFSe.Prestador.Contato.Telefone);
  AINIRec.WriteString(LSecao, 'Email', NFSe.Prestador.Contato.Email);

  AINIRec.WriteString(LSecao, 'opSimpNac', OptanteSNToStr(NFSe.OptanteSN));
  AINIRec.WriteString(LSecao, 'RegimeApuracaoSN', RegimeApuracaoSNToStr(NFSe.RegimeApuracaoSN));
  AINIRec.WriteString(LSecao, 'RegimeEspTrib', FpAOwner.RegimeEspecialTributacaoToStr(NFSe.RegimeEspecialTributacao));
end;

procedure TNFSeW_PadraoNacional.GerarINIDadosTomador(AINIRec: TMemIniFile);
begin
  LSecao := 'Tomador';

  AINIRec.WriteString(LSecao, 'CNPJCPF', NFSe.Tomador.IdentificacaoTomador.CpfCnpj);
  AINIRec.WriteString(LSecao, 'InscricaoMunicipal', NFSe.Tomador.IdentificacaoTomador.InscricaoMunicipal);
  AINIRec.WriteString(LSecao, 'NIF', NFSe.Tomador.IdentificacaoTomador.NIF);
  AINIRec.WriteString(LSecao, 'cNaoNIF', NaoNIFToStr(NFSe.Tomador.IdentificacaoTomador.cNaoNIF));
  AINIRec.WriteString(LSecao, 'CAEPF', NFSe.Tomador.IdentificacaoTomador.CAEPF);

  AINIRec.WriteString(LSecao, 'RazaoSocial', NFSe.Tomador.RazaoSocial);

  AINIRec.WriteString(LSecao, 'CodigoMunicipio', NFSe.Tomador.Endereco.CodigoMunicipio);
  AINIRec.WriteString(LSecao, 'CEP', NFSe.Tomador.Endereco.CEP);
  AINIRec.WriteInteger(LSecao, 'CodigoPais', NFSe.Tomador.Endereco.CodigoPais);
  AINIRec.WriteString(LSecao, 'xMunicipio', NFSe.Tomador.Endereco.xMunicipio);
  AINIRec.WriteString(LSecao, 'UF', NFSe.Tomador.Endereco.UF);
  AINIRec.WriteString(LSecao, 'Logradouro', NFSe.Tomador.Endereco.Endereco);
  AINIRec.WriteString(LSecao, 'Numero', NFSe.Tomador.Endereco.Numero);
  AINIRec.WriteString(LSecao, 'Complemento', NFSe.Tomador.Endereco.Complemento);
  AINIRec.WriteString(LSecao, 'Bairro', NFSe.Tomador.Endereco.Bairro);

  AINIRec.WriteString(LSecao, 'Telefone', NFSe.Tomador.Contato.Telefone);
  AINIRec.WriteString(LSecao, 'Email', NFSe.Tomador.Contato.Email);
end;

procedure TNFSeW_PadraoNacional.GerarINIDadosIntermediario(
  AINIRec: TMemIniFile);
begin
  LSecao := 'Intermediario';

  AINIRec.WriteString(LSecao, 'CNPJCPF', NFSe.Intermediario.Identificacao.CpfCnpj);
  AINIRec.WriteString(LSecao, 'InscricaoMunicipal', NFSe.Intermediario.Identificacao.InscricaoMunicipal);
  AINIRec.WriteString(LSecao, 'NIF', NFSe.Intermediario.Identificacao.NIF);
  AINIRec.WriteString(LSecao, 'cNaoNIF', NaoNIFToStr(NFSe.Intermediario.Identificacao.cNaoNIF));
  AINIRec.WriteString(LSecao, 'CAEPF', NFSe.Intermediario.Identificacao.CAEPF);

  AINIRec.WriteString(LSecao, 'RazaoSocial', NFSe.Intermediario.RazaoSocial);

  AINIRec.WriteString(LSecao, 'CodigoMunicipio', NFSe.Intermediario.Endereco.CodigoMunicipio);
  AINIRec.WriteString(LSecao, 'CEP', NFSe.Intermediario.Endereco.CEP);
  AINIRec.WriteInteger(LSecao, 'CodigoPais', NFSe.Intermediario.Endereco.CodigoPais);
  AINIRec.WriteString(LSecao, 'xMunicipio', NFSe.Intermediario.Endereco.xMunicipio);
  AINIRec.WriteString(LSecao, 'UF', NFSe.Intermediario.Endereco.UF);
  AINIRec.WriteString(LSecao, 'Logradouro', NFSe.Intermediario.Endereco.Endereco);
  AINIRec.WriteString(LSecao, 'Numero', NFSe.Intermediario.Endereco.Numero);
  AINIRec.WriteString(LSecao, 'Complemento', NFSe.Intermediario.Endereco.Complemento);
  AINIRec.WriteString(LSecao, 'Bairro', NFSe.Intermediario.Endereco.Bairro);

  AINIRec.WriteString(LSecao, 'Telefone', NFSe.Intermediario.Contato.Telefone);
  AINIRec.WriteString(LSecao, 'Email', NFSe.Intermediario.Contato.Email);
end;

procedure TNFSeW_PadraoNacional.GerarINIDadosServico(AINIRec: TMemIniFile);
begin
  LSecao := 'Servico';

  AINIRec.WriteString(LSecao, 'CodigoMunicipio', NFSe.Servico.CodigoMunicipio);
  AINIRec.WriteInteger(LSecao, 'CodigoPais', NFSe.Servico.CodigoPais);
  AINIRec.WriteString(LSecao, 'ItemListaServico', NFSe.Servico.ItemListaServico);
  AINIRec.WriteString(LSecao, 'CodigoTributacaoMunicipio', NFSe.Servico.CodigoTributacaoMunicipio);
  AINIRec.WriteString(LSecao, 'Discriminacao', NFSe.Servico.Discriminacao);
  AINIRec.WriteString(LSecao, 'CodigoNBS', NFSe.Servico.CodigoNBS);
  AINIRec.WriteString(LSecao, 'CodigoInterContr', NFSe.Servico.CodigoInterContr);
end;

procedure TNFSeW_PadraoNacional.GerarINIComercioExterior(AINIRec: TMemIniFile);
begin
  LSecao := 'ComercioExterior';

  AINIRec.WriteString(LSecao, 'mdPrestacao', mdPrestacaoToStr(NFSe.Servico.comExt.mdPrestacao));
  AINIRec.WriteString(LSecao, 'vincPrest', vincPrestToStr(NFSe.Servico.comExt.vincPrest));
  AINIRec.WriteInteger(LSecao, 'tpMoeda', NFSe.Servico.comExt.tpMoeda);
  AINIRec.WriteFloat(LSecao, 'vServMoeda', NFSe.Servico.comExt.vServMoeda);
  AINIRec.WriteString(LSecao, 'mecAFComexP', mecAFComexPToStr(NFSe.Servico.comExt.mecAFComexP));
  AINIRec.WriteString(LSecao, 'mecAFComexT', mecAFComexTToStr(NFSe.Servico.comExt.mecAFComexT));
  AINIRec.WriteString(LSecao, 'movTempBens', MovTempBensToStr(NFSe.Servico.comExt.movTempBens));
  AINIRec.WriteString(LSecao, 'nDI', NFSe.Servico.comExt.nDI);
  AINIRec.WriteString(LSecao, 'nRE', NFSe.Servico.comExt.nRE);
  AINIRec.WriteInteger(LSecao, 'mdic', NFSe.Servico.comExt.mdic);
  AINIRec.WriteString(LSecao, 'nFatura', NFSe.Servico.comExt.nFatura);
  AINIRec.WriteFloat(LSecao, 'vFatura', NFSe.Servico.comExt.vFatura);
  AINIRec.WriteString(LSecao, 'nDUIMP', NFSe.Servico.comExt.nDUIMP);
  AINIRec.WriteString(LSecao, 'nDUE', NFSe.Servico.comExt.nDUE);
  AINIRec.WriteString(LSecao, 'nContCambio', NFSe.Servico.comExt.nContCambio);
end;

procedure TNFSeW_PadraoNacional.GerarINILocacaoSubLocacao(AINIRec: TMemIniFile);
begin
  LSecao := 'LocacaoSubLocacao';

  AINIRec.WriteString(LSecao, 'categ', categToStr(NFSe.Servico.Locacao.categ));
  AINIRec.WriteString(LSecao, 'objeto', objetoToStr(NFSe.Servico.Locacao.objeto));
  AINIRec.WriteString(LSecao, 'extensao', NFSe.Servico.Locacao.extensao);
  AINIRec.WriteInteger(LSecao, 'nPostes', NFSe.Servico.Locacao.nPostes);
end;

procedure TNFSeW_PadraoNacional.GerarINIConstrucaoCivil(AINIRec: TMemIniFile);
begin
  LSecao := 'ConstrucaoCivil';

  AINIRec.WriteString(LSecao, 'CodigoObra', NFSe.ConstrucaoCivil.CodigoObra);
  AINIRec.WriteString(LSecao, 'inscImobFisc', NFSe.ConstrucaoCivil.inscImobFisc);
  AINIRec.WriteString(LSecao, 'Cib', NFSe.ConstrucaoCivil.Cib);

  AINIRec.WriteString(LSecao, 'CEP', NFSe.ConstrucaoCivil.Endereco.CEP);
  AINIRec.WriteString(LSecao, 'xMunicipio', NFSe.ConstrucaoCivil.Endereco.xMunicipio);
  AINIRec.WriteString(LSecao, 'CodigoMunicipio', NFSe.ConstrucaoCivil.Endereco.CodigoMunicipio);
  AINIRec.WriteString(LSecao, 'UF', NFSe.ConstrucaoCivil.Endereco.UF);
  AINIRec.WriteString(LSecao, 'Logradouro', NFSe.ConstrucaoCivil.Endereco.Endereco);
  AINIRec.WriteString(LSecao, 'Numero', NFSe.ConstrucaoCivil.Endereco.Numero);
  AINIRec.WriteString(LSecao, 'Complemento', NFSe.ConstrucaoCivil.Endereco.Complemento);
  AINIRec.WriteString(LSecao, 'Bairro', NFSe.ConstrucaoCivil.Endereco.Bairro);
end;

procedure TNFSeW_PadraoNacional.GerarINIEvento(AINIRec: TMemIniFile);
begin
  LSecao := 'Evento';

  AINIRec.WriteString(LSecao, 'xNome', NFSe.Servico.Evento.xNome);
  AINIRec.WriteString(LSecao, 'dtIni', DateToStr(NFSe.Servico.Evento.dtIni));
  AINIRec.WriteString(LSecao, 'dtFim', DateToStr(NFSe.Servico.Evento.dtFim));
  AINIRec.WriteString(LSecao, 'idAtvEvt', NFSe.Servico.Evento.idAtvEvt);

  if NFSe.Servico.Evento.cMun > 0 then
    AINIRec.WriteInteger(LSecao, 'cMun', NFSe.Servico.Evento.cMun);

  AINIRec.WriteString(LSecao, 'CEP', NFSe.Servico.Evento.Endereco.CEP);
  AINIRec.WriteString(LSecao, 'xMunicipio', NFSe.Servico.Evento.Endereco.xMunicipio);
  AINIRec.WriteString(LSecao, 'UF', NFSe.Servico.Evento.Endereco.UF);
  AINIRec.WriteString(LSecao, 'Logradouro', NFSe.Servico.Evento.Endereco.Endereco);
  AINIRec.WriteString(LSecao, 'Numero', NFSe.Servico.Evento.Endereco.Numero);
  AINIRec.WriteString(LSecao, 'Complemento', NFSe.Servico.Evento.Endereco.Complemento);
  AINIRec.WriteString(LSecao, 'Bairro', NFSe.Servico.Evento.Endereco.Bairro);
end;

procedure TNFSeW_PadraoNacional.GerarINIRodoviaria(AINIRec: TMemIniFile);
begin
  LSecao := 'Rodoviaria';

  AINIRec.WriteString(LSecao, 'categVeic', categVeicToStr(NFSe.Servico.explRod.categVeic));
  AINIRec.WriteInteger(LSecao, 'nEixos', NFSe.Servico.explRod.nEixos);
  AINIRec.WriteString(LSecao, 'rodagem', rodagemToStr(NFSe.Servico.explRod.rodagem));
  AINIRec.WriteString(LSecao, 'sentido', NFSe.Servico.explRod.sentido);
  AINIRec.WriteString(LSecao, 'placa', NFSe.Servico.explRod.placa);
  AINIRec.WriteString(LSecao, 'codAcessoPed', NFSe.Servico.explRod.codAcessoPed);
  AINIRec.WriteString(LSecao, 'codContrato', NFSe.Servico.explRod.codContrato);
end;

procedure TNFSeW_PadraoNacional.GerarINIInformacoesComplementares(
  AINIRec: TMemIniFile);
begin
  LSecao := 'InformacoesComplementares';

  AINIRec.WriteString(LSecao, 'idDocTec', NFSe.Servico.infoCompl.idDocTec);
  AINIRec.WriteString(LSecao, 'docRef', NFSe.Servico.infoCompl.docRef);
  AINIRec.WriteString(LSecao, 'xPed', NFSe.Servico.infoCompl.xPed);
  AINIRec.WriteString(LSecao, 'xInfComp', NFSe.Servico.infoCompl.xInfComp);
end;

procedure TNFSeW_PadraoNacional.GerarINIInformacoesComplementaresgItemPed(AINIRec: TMemIniFile);
var
  i: Integer;
begin
  for i := 0 to NFSe.Servico.infoCompl.gItemPed.Count-1 do
  begin
    LSecao := 'gItemPed' + IntToStrZero(i+1, 2);
    AINIRec.WriteString(LSecao, 'xItemPed', NFSe.Servico.infoCompl.gItemPed[i].xItemPed);
  end;
end;

procedure TNFSeW_PadraoNacional.GerarINIValores(AINIRec: TMemIniFile);
begin
  LSecao := 'Valores';

  AINIRec.WriteFloat(LSecao, 'ValorRecebido', NFSe.Servico.Valores.ValorRecebido);
  AINIRec.WriteFloat(LSecao, 'ValorServicos', NFSe.Servico.Valores.ValorServicos);
  AINIRec.WriteFloat(LSecao, 'DescontoIncondicionado', NFSe.Servico.Valores.DescontoIncondicionado);
  AINIRec.WriteFloat(LSecao, 'DescontoCondicionado', NFSe.Servico.Valores.DescontoCondicionado);
  AINIRec.WriteFloat(LSecao, 'AliquotaDeducoes', NFSe.Servico.Valores.AliquotaDeducoes);
  AINIRec.WriteFloat(LSecao, 'ValorDeducoes', NFSe.Servico.Valores.ValorDeducoes);
  AINIRec.WriteFloat(LSecao, 'pAjusteBCISSQN', NFSe.Servico.Valores.pAjusteBCISSQN);
  AINIRec.WriteFloat(LSecao, 'vAjusteBCISSQN', NFSe.Servico.Valores.vAjusteBCISSQN);

  if NFSe.Servico.Valores.vAjusteBCIBSCBSComExt <> 0 then
    AINIRec.WriteFloat(LSecao, 'vAjusteBCIBSCBSComExt', NFSe.Servico.Valores.vAjusteBCIBSCBSComExt);
end;

procedure TNFSeW_PadraoNacional.GerarINIDocumentosDeducoes(
  AINIRec: TMemIniFile);
var
  i: Integer;
begin
  for i := 0 to NFSe.Servico.Valores.DocDeducao.Count - 1 do
  begin
    LSecao := 'DocumentosDeducoes' + IntToStrZero(i+1, 3);

    AINIRec.WriteString(LSecao, 'chNFSe', NFSe.Servico.Valores.DocDeducao[i].chNFSe);
    AINIRec.WriteString(LSecao, 'chNFe', NFSe.Servico.Valores.DocDeducao[i].chNFe);
    AINIRec.WriteString(LSecao, 'nDocFisc', NFSe.Servico.Valores.DocDeducao[i].nDocFisc);
    AINIRec.WriteString(LSecao, 'nDoc', NFSe.Servico.Valores.DocDeducao[i].nDoc);
    AINIRec.WriteString(LSecao, 'tpDedRed', FpAOwner.tpDedRedToStr(NFSe.Servico.Valores.DocDeducao[i].tpDedRed));
    AINIRec.WriteString(LSecao, 'xDescOutDed', NFSe.Servico.Valores.DocDeducao[i].xDescOutDed);
    AINIRec.WriteString(LSecao, 'dtEmiDoc', DateToStr(NFSe.Servico.Valores.DocDeducao[i].dtEmiDoc));
    AINIRec.WriteFloat(LSecao, 'vDedutivelRedutivel', NFSe.Servico.Valores.DocDeducao[i].vDedutivelRedutivel);
    AINIRec.WriteFloat(LSecao, 'vDeducaoReducao', NFSe.Servico.Valores.DocDeducao[i].vDeducaoReducao);

    AINIRec.WriteString(LSecao, 'cMunNFSeMun', NFSe.Servico.Valores.DocDeducao[i].NFSeMun.cMunNFSeMun);
    AINIRec.WriteString(LSecao, 'nNFSeMun', NFSe.Servico.Valores.DocDeducao[i].NFSeMun.nNFSeMun);
    AINIRec.WriteString(LSecao, 'cVerifNFSeMun', NFSe.Servico.Valores.DocDeducao[i].NFSeMun.cVerifNFSeMun);

    AINIRec.WriteString(LSecao, 'nNFS', NFSe.Servico.Valores.DocDeducao[i].NFNFS.nNFS);
    AINIRec.WriteString(LSecao, 'modNFS', NFSe.Servico.Valores.DocDeducao[i].NFNFS.modNFS);
    AINIRec.WriteString(LSecao, 'serieNFS', NFSe.Servico.Valores.DocDeducao[i].NFNFS.serieNFS);

    GerarINIDocumentosDeducoesFornecedor(AINIRec, NFSe.Servico.Valores.DocDeducao[i].fornec, i);
  end;
end;

procedure TNFSeW_PadraoNacional.GerarINIDocumentosDeducoesFornecedor(
  AINIRec: TMemIniFile; fornec: TInfoPessoa; Indice: Integer);
begin
  LSecao := 'DocumentosDeducoesFornecedor' + IntToStrZero(Indice+1, 3);

  AINIRec.WriteString(LSecao, 'CNPJCPF', fornec.Identificacao.CpfCnpj);
  AINIRec.WriteString(LSecao, 'InscricaoMunicipal', fornec.Identificacao.InscricaoMunicipal);
  AINIRec.WriteString(LSecao, 'NIF', fornec.Identificacao.NIF);
  AINIRec.WriteString(LSecao, 'cNaoNIF', NaoNIFToStr(fornec.Identificacao.cNaoNIF));
  AINIRec.WriteString(LSecao, 'CAEPF', fornec.Identificacao.CAEPF);
  AINIRec.WriteString(LSecao, 'RazaoSocial', fornec.RazaoSocial);

  AINIRec.WriteString(LSecao, 'CEP', fornec.Endereco.CEP);
  AINIRec.WriteString(LSecao, 'xMunicipio', fornec.Endereco.xMunicipio);
  AINIRec.WriteString(LSecao, 'UF', fornec.Endereco.UF);
  AINIRec.WriteString(LSecao, 'Logradouro', fornec.Endereco.Endereco);
  AINIRec.WriteString(LSecao, 'Numero', fornec.Endereco.Numero);
  AINIRec.WriteString(LSecao, 'Complemento', fornec.Endereco.Complemento);
  AINIRec.WriteString(LSecao, 'Bairro', fornec.Endereco.Bairro);

  AINIRec.WriteString(LSecao, 'Telefone', fornec.Contato.Telefone);
  AINIRec.WriteString(LSecao, 'Email', fornec.Contato.Email);
end;

procedure TNFSeW_PadraoNacional.GerarINIDocAjusteBC(AINIRec: TMemIniFile);
var
  i: Integer;
begin
  for i := 0 to NFSe.Servico.Valores.docAjusteBC.Count - 1 do
  begin
    if i > 998 then
      Break;

    LSecao := 'docAjusteBC' + IntToStrZero(i+1, 3);

    AINIRec.WriteString(LSecao, 'tpAjusteBC', tpAjusteBCToStr(NFSe.Servico.Valores.docAjusteBC[i].tpAjusteBC));
    AINIRec.WriteString(LSecao, 'xTpAjusteBC', NFSe.Servico.Valores.docAjusteBC[i].xTpAjusteBC);
    AINIRec.WriteFloat(LSecao, 'vTotDoc', NFSe.Servico.Valores.docAjusteBC[i].vTotDoc);
    AINIRec.WriteFloat(LSecao, 'vAjusteAplic', NFSe.Servico.Valores.docAjusteBC[i].vAjusteAplic);

    if NFSe.Servico.Valores.docAjusteBC[i].dtEmiDoc > 0 then
      AINIRec.WriteString(LSecao, 'dtEmiDoc', DateToStr(NFSe.Servico.Valores.docAjusteBC[i].dtEmiDoc));

    if NFSe.Servico.Valores.docAjusteBC[i].dtCompDoc > 0 then
      AINIRec.WriteString(LSecao, 'dtCompDoc', DateToStr(NFSe.Servico.Valores.docAjusteBC[i].dtCompDoc));

    AINIRec.WriteString(LSecao, 'tipoChaveDFe', tipoChaveDFeToStr(NFSe.Servico.Valores.docAjusteBC[i].dFeNacional.tipoChaveDFe));
    AINIRec.WriteString(LSecao, 'xTipoChaveDFe', NFSe.Servico.Valores.docAjusteBC[i].dFeNacional.xTipoChaveDFe);
    AINIRec.WriteString(LSecao, 'chaveDFe', NFSe.Servico.Valores.docAjusteBC[i].dFeNacional.chaveDFe);

    AINIRec.WriteInteger(LSecao, 'cMunDocFiscal', NFSe.Servico.Valores.docAjusteBC[i].docFiscalOutro.cMunDocFiscal);
    AINIRec.WriteString(LSecao, 'nDocFiscal', NFSe.Servico.Valores.docAjusteBC[i].docFiscalOutro.nDocFiscal);
    AINIRec.WriteString(LSecao, 'xDocFiscal', NFSe.Servico.Valores.docAjusteBC[i].docFiscalOutro.xDocFiscal);

    AINIRec.WriteString(LSecao, 'nDoc', NFSe.Servico.Valores.docAjusteBC[i].docOutro.nDoc);
    AINIRec.WriteString(LSecao, 'xDoc', NFSe.Servico.Valores.docAjusteBC[i].docOutro.xDoc);

    GerarINIDocAjusteBCFornec(AINIRec, NFSe.Servico.Valores.docAjusteBC[i].fornec, i);
  end;
end;

procedure TNFSeW_PadraoNacional.GerarINIDocAjusteBCFornec(
  AINIRec: TMemIniFile; fornec: TInfoPessoa; Indice: Integer);
begin
  if (fornec.Identificacao.CpfCnpj <> '') or (fornec.Identificacao.Nif <> '') or
     (fornec.RazaoSocial <> '') then
  begin
    LSecao := 'docAjusteBCFornec' + IntToStrZero(Indice+1, 3);

    AINIRec.WriteString(LSecao, 'CNPJCPF', fornec.Identificacao.CpfCnpj);
    AINIRec.WriteString(LSecao, 'InscricaoMunicipal', fornec.Identificacao.InscricaoMunicipal);
    AINIRec.WriteString(LSecao, 'NIF', fornec.Identificacao.NIF);
    AINIRec.WriteString(LSecao, 'cNaoNIF', NaoNIFToStr(fornec.Identificacao.cNaoNIF));
    AINIRec.WriteString(LSecao, 'CAEPF', fornec.Identificacao.CAEPF);
    AINIRec.WriteString(LSecao, 'RazaoSocial', fornec.RazaoSocial);

    AINIRec.WriteString(LSecao, 'CodigoMunicipio', fornec.Endereco.CodigoMunicipio);
    AINIRec.WriteInteger(LSecao, 'CodigoPais', fornec.Endereco.CodigoPais);
    AINIRec.WriteString(LSecao, 'CEP', fornec.Endereco.CEP);
    AINIRec.WriteString(LSecao, 'xMunicipio', fornec.Endereco.xMunicipio);
    AINIRec.WriteString(LSecao, 'UF', fornec.Endereco.UF);
    AINIRec.WriteString(LSecao, 'Logradouro', fornec.Endereco.Endereco);
    AINIRec.WriteString(LSecao, 'Numero', fornec.Endereco.Numero);
    AINIRec.WriteString(LSecao, 'Complemento', fornec.Endereco.Complemento);
    AINIRec.WriteString(LSecao, 'Bairro', fornec.Endereco.Bairro);

    AINIRec.WriteString(LSecao, 'Telefone', fornec.Contato.Telefone);
    AINIRec.WriteString(LSecao, 'Email', fornec.Contato.Email);
  end;
end;

procedure TNFSeW_PadraoNacional.GerarINIValoresTribMun(AINIRec: TMemIniFile);
begin
  LSecao := 'tribMun';

  AINIRec.WriteString(LSecao, 'tribISSQN', tribISSQNToStr(NFSe.Servico.Valores.tribMun.tribISSQN));
  AINIRec.WriteInteger(LSecao, 'cPaisResult', NFSe.Servico.Valores.tribMun.cPaisResult);
//  AINIRec.WriteString(LSecao, 'tpBM', tpBMToStr(NFSe.Servico.Valores.tribMun.tpBM));
  AINIRec.WriteString(LSecao, 'nBM', NFSe.Servico.Valores.tribMun.nBM);
  AINIRec.WriteFloat(LSecao, 'vRedBCBM', NFSe.Servico.Valores.tribMun.vRedBCBM);
  AINIRec.WriteFloat(LSecao, 'pRedBCBM', NFSe.Servico.Valores.tribMun.pRedBCBM);
  AINIRec.WriteString(LSecao, 'tpSusp', tpSuspToStr(NFSe.Servico.Valores.tribMun.tpSusp));
  AINIRec.WriteString(LSecao, 'nProcesso', NFSe.Servico.Valores.tribMun.nProcesso);
  AINIRec.WriteString(LSecao, 'tpImunidade', tpImunidadeToStr(NFSe.Servico.Valores.tribMun.tpImunidade));
  AINIRec.WriteFloat(LSecao, 'pAliq', NFSe.Servico.Valores.tribMun.pAliq);
  AINIRec.WriteString(LSecao, 'tpRetISSQN', tpRetISSQNToStr(NFSe.Servico.Valores.tribMun.tpRetISSQN));
end;

procedure TNFSeW_PadraoNacional.GerarINIValoresTribFederal(
  AINIRec: TMemIniFile);
begin
  LSecao := 'tribFederal';

  AINIRec.WriteString(LSecao, 'CST', CSTToStr(NFSe.Servico.Valores.tribFed.CST));
  AINIRec.WriteFloat(LSecao, 'vBCPisCofins', NFSe.Servico.Valores.tribFed.vBCPisCofins);
  AINIRec.WriteFloat(LSecao, 'pAliqPis', NFSe.Servico.Valores.tribFed.pAliqPis);
  AINIRec.WriteFloat(LSecao, 'pAliqCofins', NFSe.Servico.Valores.tribFed.pAliqCofins);
  AINIRec.WriteFloat(LSecao, 'vPis', NFSe.Servico.Valores.tribFed.vPis);
  AINIRec.WriteFloat(LSecao, 'vCofins', NFSe.Servico.Valores.tribFed.vCofins);
  AINIRec.WriteString(LSecao, 'tpRetPisCofins', tpRetPisCofinsToStr(NFSe.Servico.Valores.tribFed.tpRetPisCofins));
  AINIRec.WriteFloat(LSecao, 'vRetCP', NFSe.Servico.Valores.tribFed.vRetCP);
  AINIRec.WriteFloat(LSecao, 'vRetIRRF', NFSe.Servico.Valores.tribFed.vRetIRRF);
  AINIRec.WriteFloat(LSecao, 'vRetCSLL', NFSe.Servico.Valores.tribFed.vRetCSLL);
end;

procedure TNFSeW_PadraoNacional.GerarINIValoresTotalTrib(AINIRec: TMemIniFile);
begin
  LSecao := 'totTrib';

  AINIRec.WriteString(LSecao, 'indTotTrib', indTotTribToStr(NFSe.Servico.Valores.totTrib.indTotTrib));
  AINIRec.WriteFloat(LSecao, 'pTotTribSN', NFSe.Servico.Valores.totTrib.pTotTribSN);
  AINIRec.WriteFloat(LSecao, 'vTotTribFed', NFSe.Servico.Valores.totTrib.vTotTribFed);
  AINIRec.WriteFloat(LSecao, 'vTotTribEst', NFSe.Servico.Valores.totTrib.vTotTribEst);
  AINIRec.WriteFloat(LSecao, 'vTotTribMun', NFSe.Servico.Valores.totTrib.vTotTribMun);
  AINIRec.WriteFloat(LSecao, 'pTotTribFed', NFSe.Servico.Valores.totTrib.pTotTribFed);
  AINIRec.WriteFloat(LSecao, 'pTotTribEst', NFSe.Servico.Valores.totTrib.pTotTribEst);
  AINIRec.WriteFloat(LSecao, 'pTotTribMun', NFSe.Servico.Valores.totTrib.pTotTribMun);
end;

procedure TNFSeW_PadraoNacional.GerarINIDadosEmitente(
  const AINIRec: TMemIniFile);
begin
  LSecao := 'Emitente';

  AINIRec.WriteString(LSecao, 'CNPJCPF', NFSe.infNFSe.emit.Identificacao.CpfCnpj);
  AINIRec.WriteString(LSecao, 'InscricaoMunicipal', NFSe.infNFSe.emit.Identificacao.InscricaoMunicipal);

  AINIRec.WriteString(LSecao, 'RazaoSocial', NFSe.infNFSe.emit.RazaoSocial);
  AINIRec.WriteString(LSecao, 'NomeFantasia', NFSe.infNFSe.emit.NomeFantasia);

  AINIRec.WriteString(LSecao, 'Logradouro', NFSe.infNFSe.emit.Endereco.Endereco);
  AINIRec.WriteString(LSecao, 'Numero', NFSe.infNFSe.emit.Endereco.Numero);
  AINIRec.WriteString(LSecao, 'Complemento', NFSe.infNFSe.emit.Endereco.Complemento);
  AINIRec.WriteString(LSecao, 'Bairro', NFSe.infNFSe.emit.Endereco.Bairro);
  AINIRec.WriteString(LSecao, 'CodigoMunicipio', NFSe.infNFSe.emit.Endereco.CodigoMunicipio);
  AINIRec.WriteString(LSecao, 'CEP', NFSe.infNFSe.emit.Endereco.CEP);
  AINIRec.WriteString(LSecao, 'xMunicipio', NFSe.infNFSe.emit.Endereco.xMunicipio);
  AINIRec.WriteString(LSecao, 'UF', NFSe.infNFSe.emit.Endereco.UF);

  AINIRec.WriteString(LSecao, 'Telefone', NFSe.infNFSe.emit.Contato.Telefone);
  AINIRec.WriteString(LSecao, 'Email', NFSe.infNFSe.emit.Contato.Email);
end;

procedure TNFSeW_PadraoNacional.GerarINIValoresNFSe(const AINIRec: TMemIniFile);
begin
  LSecao := 'ValoresNFSe';

  AINIRec.WriteFloat(LSecao, 'vCalcDR', NFSe.infNFSe.valores.vCalcDR);
  AINIRec.WriteString(LSecao, 'tpBM', NFSe.infNFSe.valores.tpBM);
  AINIRec.WriteFloat(LSecao, 'vCalcBM', NFSe.infNFSe.valores.vCalcBM);
  AINIRec.WriteFloat(LSecao, 'vBC', NFSe.infNFSe.valores.BaseCalculo);
  AINIRec.WriteFloat(LSecao, 'pAliqAplic', NFSe.infNFSe.valores.Aliquota);
  AINIRec.WriteFloat(LSecao, 'vISSQN', NFSe.infNFSe.valores.ValorIss);
  AINIRec.WriteFloat(LSecao, 'vTotalRet', NFSe.infNFSe.valores.vTotalRet);
  AINIRec.WriteFloat(LSecao, 'vLiq', NFSe.infNFSe.valores.ValorLiquidoNfse);

  AINIRec.WriteString(LSecao, 'xOutInf', NFSe.OutrasInformacoes);
end;

end.
