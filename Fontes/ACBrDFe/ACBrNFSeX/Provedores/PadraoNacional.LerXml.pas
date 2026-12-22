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

unit PadraoNacional.LerXml;

interface

uses
  SysUtils, Classes, StrUtils,
  ACBrXmlBase,
  ACBrXmlDocument,
  ACBrNFSeXClass,
  ACBrDFe.Conversao,
  ACBrNFSeXConversao,
  ACBrNFSeXLerXml;

type
  { TNFSeR_PadraoNacional }

  TNFSeR_PadraoNacional = class(TNFSeRClass)
  protected
    FpTipoXML: string;

    procedure LerXMLinfNFSe(const ANode: TACBrXmlNode);
    procedure LerXMLEmitente(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoEmitente(const ANode: TACBrXmlNode);

    procedure LerXMLValoresNFSe(const ANode: TACBrXmlNode);
    procedure LerXMLDPS(const ANode: TACBrXmlNode);

    procedure LerXMLinfDPS(const ANode: TACBrXmlNode);
    procedure LerXMLTributos(const ANode: TACBrXmlNode; trib: Ttrib); override;
    procedure LerXMLImovel(const ANode: TACBrXmlNode; Imovel: TDadosimovel); override;
    procedure LerXMLIBSCBSDPS(const ANode: TACBrXmlNode; IBSCBS: TIBSCBSDPS); override;
    procedure LerXMLcondominios(const ANode: TACBrXmlNode; condominios: Tcondominios);
    procedure LerXMLemitRepres(const ANode: TACBrXmlNode);
    procedure LerXMLSubstituicao(const ANode: TACBrXmlNode);

    procedure LerXMLPrestador(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoPrestador(const ANode: TACBrXmlNode);
    procedure LerXMLRegimeTributacaoPrestador(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoNacionalPrestador(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoExteriorPrestador(const ANode: TACBrXmlNode);

    procedure LerXMLTomador(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoTomador(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoNacionalTomador(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoExteriorTomador(const ANode: TACBrXmlNode);

    procedure LerXMLIntermediario(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoItermediario(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoNacionalIntermediario(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoExteriorIntermediario(const ANode: TACBrXmlNode);

    procedure LerXMLServico(const ANode: TACBrXmlNode);
    procedure LerXMLLocalPrestacao(const ANode: TACBrXmlNode);
    procedure LerXMLCodigoServico(const ANode: TACBrXmlNode);
    procedure LerXMLComercioExterior(const ANode: TACBrXmlNode);
    procedure LerXMLLocacaoSubLocacao(const ANode: TACBrXmlNode);
    procedure LerXMLObra(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoObra(const ANode: TACBrXmlNode); virtual;
    procedure LerXMLEnderecoExteriorObra(const ANode: TACBrXmlNode); virtual;
    procedure LerXMLAtividadeEvento(const ANode: TACBrXmlNode);
    procedure LerXMLEnderecoEvento(const ANode: TACBrXmlNode); virtual;
    procedure LerXMLEnderecoExteriorEvento(const ANode: TACBrXmlNode); virtual;
    procedure LerXMLExploracaoRodoviaria(const ANode: TACBrXmlNode);
    procedure LerXMLInformacoesComplementares(const ANode: TACBrXmlNode);
    procedure LerXMLInformacoesComplementaresgItemPed(const ANode: TACBrXMLNode);

    procedure LerXMLValores(const ANode: TACBrXmlNode);
    procedure LerXMLServicoPrestado(const ANode: TACBrXmlNode);
    procedure LerXMLDescontos(const ANode: TACBrXmlNode);
    procedure LerXMLDeducoes(const ANode: TACBrXmlNode);
    procedure LerXMLAjusteBC(const ANode: TACBrXmlNode);
    procedure LerXMLDocDeducoes(const ANode: TACBrXmlNode);
    procedure LerXMLDocAjusteBC(const ANode: TACBrXmlNode);
    procedure LerXMLNFSeMunicipio(const ANode: TACBrXmlNode; Item: Integer);
    procedure LerXMLNFNFS(const ANode: TACBrXmlNode; Item: Integer);
    procedure LerXMLFornecedor(const ANode: TACBrXmlNode; Item: Integer);
    procedure LerXMLEnderecoFornecedor(const ANode: TACBrXmlNode; Item: Integer);
    procedure LerXMLEnderecoNacionalFornecedor(const ANode: TACBrXmlNode; Item: Integer);
    procedure LerXMLEnderecoExteriorFornecedr(const ANode: TACBrXmlNode; Item: Integer);
    procedure LerXMLFornecAjusteBC(const ANode: TACBrXmlNode; fornec: TInfoPessoa);
    procedure LerXMLEnderecoFornecAjusteBC(const ANode: TACBrXmlNode; Endereco: TEndereco);
    procedure LerXMLEnderecoNacionalFornecAjusteBC(const ANode: TACBrXmlNode; Endereco: TEndereco);
    procedure LerXMLEnderecoExteriorFornecAjusteBC(const ANode: TACBrXmlNode; Endereco: TEndereco);

    procedure LerXMLTributacao(const ANode: TACBrXmlNode);
    procedure LerXMLTributacaoMunicipal(const ANode: TACBrXmlNode);
    procedure LerXMLBeneficioMunicipal(const ANode: TACBrXmlNode);
    procedure LerXMLExigibilidadeSuspensa(const ANode: TACBrXmlNode);
    procedure LerXMLTributacaoFederal(const ANode: TACBrXmlNode);
    procedure LerXMLTributacaoOutrosPisCofins(const ANode: TACBrXmlNode);
    procedure LerXMLTotalTributos(const ANode: TACBrXmlNode);
    procedure LerXMLValorTotalTributos(const ANode: TACBrXmlNode);
    procedure LerXMLPercentualTotalTributos(const ANode: TACBrXmlNode);

    function LerXmlRps(const ANode: TACBrXmlNode): Boolean;
    function LerXmlNfse(const ANode: TACBrXmlNode): Boolean;
  public
    function LerXml: Boolean; override;
  end;

implementation

uses
  ACBrNFSeX,
  ACBrDFeUtil,
  ACBrUtil.Base,
  ACBrUtil.XMLHTML,
  ACBrUtil.DateTime,
  ACBrUtil.Strings,
  ACBrUtil.FilesIO;

//==============================================================================
// Essa unit tem por finalidade exclusiva ler o XML do provedor:
//     PadraoNacional
//==============================================================================

{ TNFSeR_PadraoNacional }

procedure TNFSeR_PadraoNacional.LerXMLAtividadeEvento(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('atvEvento');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Evento do
    begin
      xNome := ObterConteudo(AuxNode.Childrens.FindAnyNs('xNome'), tcStr);
      dtIni := ObterConteudo(AuxNode.Childrens.FindAnyNs('dtIni'), tcDat);
      dtFim := ObterConteudo(AuxNode.Childrens.FindAnyNs('dtFim'), tcDat);
      cMun := ObterConteudo(AuxNode.Childrens.FindAnyNs('cMun'), tcInt);
      idAtvEvt := ObterConteudo(AuxNode.Childrens.FindAnyNs('idAtvEvt'), tcStr);

      LerXMLEnderecoEvento(AuxNode);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLBeneficioMunicipal(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('BM');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores.tribMun do
    begin
//      tpBM := StrTotpBM(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('tpBM'), tcStr));
      nBM := ObterConteudo(AuxNode.Childrens.FindAnyNs('nBM'), tcStr);
      vRedBCBM := ObterConteudo(AuxNode.Childrens.FindAnyNs('vRedBCBM'), tcDe2);
      pRedBCBM := ObterConteudo(AuxNode.Childrens.FindAnyNs('pRedBCBM'), tcDe2);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLCodigoServico(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('cServ');

  if AuxNode <> nil then
  begin
    with NFSe.Servico do
    begin
      ItemListaServico := ObterConteudo(AuxNode.Childrens.FindAnyNs('cTribNac'), tcStr);

      if NFSe.infNFSe.xTribNac = '' then
        xItemListaServico := ItemListaServicoDescricao(ItemListaServico)
      else
        xItemListaServico := NFSe.infNFSe.xTribNac;

      CodigoTributacaoMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('cTribMun'), tcStr);
      Discriminacao := ObterConteudo(AuxNode.Childrens.FindAnyNs('xDescServ'), tcStr);
      Discriminacao := StringReplace(Discriminacao, FpQuebradeLinha,
                                                    sLineBreak, [rfReplaceAll]);

      CodigoNBS := ObterConteudo(AuxNode.Childrens.FindAnyNs('cNBS'), tcStr);
      CodigoInterContr := ObterConteudo(AuxNode.Childrens.FindAnyNs('cIntContrib'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLComercioExterior(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('comExt');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.comExt do
    begin
      mdPrestacao := StrTomdPrestacao(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('mdPrestacao'), tcStr));
      vincPrest := StrTovincPrest(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('vincPrest'), tcStr));
      tpMoeda := ObterConteudo(AuxNode.Childrens.FindAnyNs('tpMoeda'), tcInt);
      vServMoeda := ObterConteudo(AuxNode.Childrens.FindAnyNs('vServMoeda'), tcDe2);
      mecAFComexP := StrTomecAFComexP(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('mecAFComexP'), tcStr));
      mecAFComexT := StrTomecAFComexT(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('mecAFComexT'), tcStr));
      movTempBens := StrTomovTempBens(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('movTempBens'), tcStr));
      nDI := ObterConteudo(AuxNode.Childrens.FindAnyNs('nDI'), tcStr);
      nRE := ObterConteudo(AuxNode.Childrens.FindAnyNs('nRE'), tcStr);
      mdic := ObterConteudo(AuxNode.Childrens.FindAnyNs('mdic'), tcInt);
      nFatura := ObterConteudo(AuxNode.Childrens.FindAnyNs('nFatura'), tcStr);
      vFatura := ObterConteudo(AuxNode.Childrens.FindAnyNs('vFatura'), tcDe2);
      nDUIMP := ObterConteudo(AuxNode.Childrens.FindAnyNs('nDUIMP'), tcStr);
      nDUE := ObterConteudo(AuxNode.Childrens.FindAnyNs('nDUE'), tcStr);
      nContCambio := ObterConteudo(AuxNode.Childrens.FindAnyNs('nContCambio'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLDeducoes(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('vDedRed');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores do
    begin
      AliquotaDeducoes := ObterConteudo(AuxNode.Childrens.FindAnyNs('pDR'), tcDe2);
      ValorDeducoes := ObterConteudo(AuxNode.Childrens.FindAnyNs('vDR'), tcDe2);

      if (ValorDeducoes = 0) and (NFSe.infNFSe.valores.vCalcDR > 0) then
        ValorDeducoes := NFSe.infNFSe.valores.vCalcDR;

      LerXMLDocDeducoes(AuxNode);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLDescontos(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('vDescCondIncond');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores do
    begin
      DescontoIncondicionado := ObterConteudo(AuxNode.Childrens.FindAnyNs('vDescIncond'), tcDe2);
      DescontoCondicionado := ObterConteudo(AuxNode.Childrens.FindAnyNs('vDescCond'), tcDe2);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLAjusteBC(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('vAjusteBC');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores do
    begin
      pAjusteBCISSQN := ObterConteudo(AuxNode.Childrens.FindAnyNs('pAjusteBCISSQN'), tcDe2);
      vAjusteBCISSQN := ObterConteudo(AuxNode.Childrens.FindAnyNs('vAjusteBCISSQN'), tcDe2);
      vAjusteBCIBSCBSComExt := ObterConteudo(AuxNode.Childrens.FindAnyNs('vAjusteBCIBSCBSComExt'), tcDe2);

      if (ValorDeducoes = 0) and (NFSe.infNFSe.valores.vCalcDR > 0) then
        ValorDeducoes := NFSe.infNFSe.valores.vCalcDR;

      LerXMLDocAjusteBC(AuxNode);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLDocAjusteBC(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  ANodes: TACBrXmlNodeArray;
  i: Integer;
begin
  AuxNode := ANode.Childrens.FindAnyNs('documentos');

  if AuxNode <> nil then
  begin
    ANodes := AuxNode.Childrens.FindAllAnyNs('docAjusteBC');

    for i := 0 to Length(ANodes) - 1 do
    begin
      NFSe.Servico.Valores.docAjusteBC.New;
      with NFSe.Servico.Valores.docAjusteBC[i] do
      begin
        tpAjusteBC := StrTotpAjusteBC(ObterConteudo(ANodes[i].Childrens.FindAnyNs('tpAjusteBC'), tcStr));
        xTpAjusteBC := ObterConteudo(ANodes[i].Childrens.FindAnyNs('xTpAjusteBC'), tcStr);
        vTotDoc := ObterConteudo(ANodes[i].Childrens.FindAnyNs('vTotDoc'), tcDe2);
        vAjusteAplic := ObterConteudo(ANodes[i].Childrens.FindAnyNs('vAjusteAplic'), tcDe2);
        dtEmiDoc := ObterConteudo(ANodes[i].Childrens.FindAnyNs('dtEmiDoc'), tcDat);
        dtCompDoc := ObterConteudo(ANodes[i].Childrens.FindAnyNs('dtCompDoc'), tcDat);

        LerXMLdFeNacional(ANodes[i].Childrens.FindAnyNs('dFeNacional'), dFeNacional);
        LerXMLdocFiscalOutro(ANodes[i].Childrens.FindAnyNs('docFiscalOutro'), docFiscalOutro);
        LerXMLdocOutro(ANodes[i].Childrens.FindAnyNs('docOutro'), docOutro);

        LerXMLFornecAjusteBC(ANodes[i].Childrens.FindAnyNs('fornec'), fornec);
      end;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLDocDeducoes(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  ANodes: TACBrXmlNodeArray;
  i: Integer;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('documentos');

  if AuxNode <> nil then
  begin
    ANodes := AuxNode.Childrens.FindAllAnyNs('docDedRed');

    for i := 0 to Length(ANodes) - 1 do
    begin
      NFSe.Servico.Valores.DocDeducao.New;
      with NFSe.Servico.Valores.DocDeducao[i] do
      begin
        chNFSe := ObterConteudo(ANodes[i].Childrens.FindAnyNs('chNFSe'), tcStr);
        chNFe := ObterConteudo(ANodes[i].Childrens.FindAnyNs('chNFe'), tcStr);

        LerXMLNFSeMunicipio(ANodes[i].Childrens.FindAnyNs('NFSeMun'), I);
        LerXMLNFNFS(ANodes[i].Childrens.FindAnyNs('NFNFS'), I);

        nDocFisc := ObterConteudo(ANodes[i].Childrens.FindAnyNs('nDocFisc'), tcStr);
        nDoc := ObterConteudo(ANodes[i].Childrens.FindAnyNs('nDoc'), tcStr);
        tpDedRed := FpAOwner.StrTotpDedRed(Ok, ObterConteudo(ANodes[i].Childrens.FindAnyNs('tpDedRed'), tcStr));
        xDescOutDed := ObterConteudo(ANodes[i].Childrens.FindAnyNs('xDescOutDed'), tcStr);
        dtEmiDoc := ObterConteudo(ANodes[i].Childrens.FindAnyNs('dtEmiDoc'), tcDat);
        vDedutivelRedutivel := ObterConteudo(ANodes[i].Childrens.FindAnyNs('vDedutivelRedutivel'), tcDe2);
        vDeducaoReducao := ObterConteudo(ANodes[i].Childrens.FindAnyNs('vDeducaoReducao'), tcDe2);

        LerXMLFornecedor(ANodes[i].Childrens.FindAnyNs('fornec'), I);
      end;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLDPS(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('DPS');

  if AuxNode <> nil then
    LerXMLinfDPS(AuxNode);
end;

procedure TNFSeR_PadraoNacional.LerXMLEmitente(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('emit');

  if AuxNode <> nil then
  begin
    with NFSe.infNFSe.emit do
    begin
      Identificacao.CpfCnpj := ObterCNPJCPF(AuxNode);
      Identificacao.InscricaoMunicipal := ObterConteudo(AuxNode.Childrens.FindAnyNs('IM'), tcStr);

      RazaoSocial := ObterConteudo(AuxNode.Childrens.FindAnyNs('xNome'), tcStr);
      NomeFantasia := ObterConteudo(AuxNode.Childrens.FindAnyNs('xFant'), tcStr);

      LerXMLEnderecoEmitente(AuxNode);

      Contato.Telefone := ObterConteudo(AuxNode.Childrens.FindAnyNs('fone'), tcStr);
      Contato.Email := ObterConteudo(AuxNode.Childrens.FindAnyNs('email'), tcStr);
    end;

    with NFSe.Prestador do
    begin
      IdentificacaoPrestador.CpfCnpj := NFSe.infNFSe.emit.Identificacao.CpfCnpj;
      IdentificacaoPrestador.InscricaoMunicipal := NFSe.infNFSe.emit.Identificacao.InscricaoMunicipal;

      RazaoSocial := NFSe.infNFSe.emit.RazaoSocial;
      NomeFantasia := NFSe.infNFSe.emit.NomeFantasia;

      Endereco.Endereco := NFSe.infNFSe.emit.Endereco.Endereco;
      Endereco.Numero := NFSe.infNFSe.emit.Endereco.Numero;
      Endereco.Complemento := NFSe.infNFSe.emit.Endereco.Complemento;
      Endereco.Bairro := NFSe.infNFSe.emit.Endereco.Bairro;
      Endereco.UF := NFSe.infNFSe.emit.Endereco.UF;
      Endereco.CEP := NFSe.infNFSe.emit.Endereco.CEP;
      Endereco.CodigoMunicipio := NFSe.infNFSe.emit.Endereco.CodigoMunicipio;
      Endereco.xMunicipio := NFSe.infNFSe.emit.Endereco.xMunicipio;

      Contato.Telefone := NFSe.infNFSe.emit.Contato.Telefone;
      Contato.Email := NFSe.infNFSe.emit.Contato.Email;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoEmitente(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  xUF: string;
begin
  AuxNode := ANode.Childrens.FindAnyNs('enderNac');

  if AuxNode <> nil then
  begin
    with NFSe.infNFSe.emit.Endereco do
    begin
      Endereco := ObterConteudo(AuxNode.Childrens.FindAnyNs('xLgr'), tcStr);
      Numero := ObterConteudo(AuxNode.Childrens.FindAnyNs('nro'), tcStr);
      Complemento := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCpl'), tcStr);
      Bairro := ObterConteudo(AuxNode.Childrens.FindAnyNs('xBairro'), tcStr);
      CodigoMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('cMun'), tcStr);
      UF := ObterConteudo(AuxNode.Childrens.FindAnyNs('UF'), tcStr);
      CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('CEP'), tcStr);
      xMunicipio := ObterNomeMunicipioUF(StrToIntDef(CodigoMunicipio, 0), xUF);

      if UF = '' then
        UF := xUF;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoEvento(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('end');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Evento.Endereco do
    begin
      CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('CEP'), tcStr);

      LerXMLEnderecoExteriorEvento(AuxNode);

      Endereco := ObterConteudo(AuxNode.Childrens.FindAnyNs('xLgr'), tcStr);
      Numero := ObterConteudo(AuxNode.Childrens.FindAnyNs('nro'), tcStr);
      Complemento := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCpl'), tcStr);
      Bairro := ObterConteudo(AuxNode.Childrens.FindAnyNs('xBairro'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoExteriorEvento(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endExt');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Evento.Endereco do
    begin
      CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('cEndPost'), tcStr);
      xMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCidade'), tcStr);
      UF := ObterConteudo(AuxNode.Childrens.FindAnyNs('xEstProvReg'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoExteriorFornecedr(
  const ANode: TACBrXmlNode; Item: Integer);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endExt');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores.DocDeducao.Items[Item].fornec.Endereco do
    begin
      CodigoPais := SiglaISO2ToCodIBGEPais(ObterConteudo(AuxNode.Childrens.FindAnyNs('cPais'), tcStr));
      CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('cEndPost'), tcStr);
      xMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCidade'), tcStr);
      UF := ObterConteudo(AuxNode.Childrens.FindAnyNs('xEstProvReg'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoExteriorIntermediario(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endExt');

  if AuxNode <> nil then
  begin
    with NFSe.Intermediario.Endereco do
    begin
      CodigoPais := SiglaISO2ToCodIBGEPais(ObterConteudo(AuxNode.Childrens.FindAnyNs('cPais'), tcStr));
      CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('cEndPost'), tcStr);
      xMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCidade'), tcStr);
      UF := ObterConteudo(AuxNode.Childrens.FindAnyNs('xEstProvReg'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoExteriorObra(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endExt');

  if AuxNode <> nil then
  begin
    with NFSe.Prestador.Endereco do
    begin
      CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('cEndPost'), tcStr);
      xMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCidade'), tcStr);
      UF := ObterConteudo(AuxNode.Childrens.FindAnyNs('xEstProvReg'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoExteriorPrestador(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endExt');

  if AuxNode <> nil then
  begin
    with NFSe.Prestador.Endereco do
    begin
      if CodigoPais = 0 then
        CodigoPais := SiglaISO2ToCodIBGEPais(ObterConteudo(AuxNode.Childrens.FindAnyNs('cPais'), tcStr));

      if CEP = '' then
        CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('cEndPost'), tcStr);

      if xMunicipio = '' then
        xMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCidade'), tcStr);

      if UF = '' then
        UF := ObterConteudo(AuxNode.Childrens.FindAnyNs('xEstProvReg'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoExteriorTomador(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endExt');

  if AuxNode <> nil then
  begin
    with NFSe.Tomador.Endereco do
    begin
      CodigoPais := SiglaISO2ToCodIBGEPais(ObterConteudo(AuxNode.Childrens.FindAnyNs('cPais'), tcStr));
      CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('cEndPost'), tcStr);
      xMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCidade'), tcStr);
      UF := ObterConteudo(AuxNode.Childrens.FindAnyNs('xEstProvReg'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoFornecedor(const ANode: TACBrXmlNode;
  Item: Integer);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('end');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores.DocDeducao.Items[item].fornec.Endereco do
    begin
      LerXMLEnderecoNacionalFornecedor(AuxNode, Item);
      LerXMLEnderecoExteriorFornecedr(AuxNode, Item);

      Endereco := ObterConteudo(AuxNode.Childrens.FindAnyNs('xLgr'), tcStr);
      Numero := ObterConteudo(AuxNode.Childrens.FindAnyNs('nro'), tcStr);
      Complemento := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCpl'), tcStr);
      Bairro := ObterConteudo(AuxNode.Childrens.FindAnyNs('xBairro'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoItermediario(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('end');

  if AuxNode <> nil then
  begin
    with NFSe.Intermediario.Endereco do
    begin
      LerXMLEnderecoNacionalIntermediario(AuxNode);
      LerXMLEnderecoExteriorIntermediario(AuxNode);

      Endereco := ObterConteudo(AuxNode.Childrens.FindAnyNs('xLgr'), tcStr);
      Numero := ObterConteudo(AuxNode.Childrens.FindAnyNs('nro'), tcStr);
      Complemento := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCpl'), tcStr);
      Bairro := ObterConteudo(AuxNode.Childrens.FindAnyNs('xBairro'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoNacionalFornecedor(
  const ANode: TACBrXmlNode; Item: Integer);
var
  AuxNode: TACBrXmlNode;
  xUF: string;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endNac');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores.DocDeducao.Items[item].fornec.Endereco do
    begin
      CodigoMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('cMun'), tcStr);
      CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('CEP'), tcStr);
      xMunicipio := ObterNomeMunicipioUF(StrToIntDef(CodigoMunicipio, 0), xUF);

      if UF = '' then
        UF := xUF;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoNacionalIntermediario(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  xUF: string;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endNac');

  if AuxNode <> nil then
  begin
    with NFSe.Intermediario.Endereco do
    begin
      CodigoMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('cMun'), tcStr);
      CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('CEP'), tcStr);
      xMunicipio := ObterNomeMunicipioUF(StrToIntDef(CodigoMunicipio, 0), xUF);

      if UF = '' then
        UF := xUF;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoNacionalPrestador(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  xUF: string;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endNac');

  if AuxNode <> nil then
  begin
    with NFSe.Prestador.Endereco do
    begin
      if CodigoMunicipio = '' then
        CodigoMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('cMun'), tcStr);

      if CEP = '' then
        CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('CEP'), tcStr);

      xMunicipio := ObterNomeMunicipioUF(StrToIntDef(CodigoMunicipio, 0), xUF);

      if UF = '' then
        UF := xUF;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoNacionalTomador(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  xUF: string;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endNac');

  if AuxNode <> nil then
  begin
    with NFSe.Tomador.Endereco do
    begin
      CodigoMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('cMun'), tcStr);
      CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('CEP'), tcStr);
      xMunicipio := ObterNomeMunicipioUF(StrToIntDef(CodigoMunicipio, 0), xUF);

      if UF = '' then
        UF := xUF;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoObra(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('end');

  if AuxNode <> nil then
  begin
    with NFSe.ConstrucaoCivil.Endereco do
    begin
      CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('CEP'), tcStr);

      LerXMLEnderecoExteriorObra(AuxNode);

      Endereco := ObterConteudo(AuxNode.Childrens.FindAnyNs('xLgr'), tcStr);
      Numero := ObterConteudo(AuxNode.Childrens.FindAnyNs('nro'), tcStr);
      Complemento := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCpl'), tcStr);
      Bairro := ObterConteudo(AuxNode.Childrens.FindAnyNs('xBairro'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoPrestador(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('end');

  if AuxNode <> nil then
  begin
    with NFSe.Prestador.Endereco do
    begin
      LerXMLEnderecoNacionalPrestador(AuxNode);
      LerXMLEnderecoExteriorPrestador(AuxNode);

      if Endereco = '' then
        Endereco := ObterConteudo(AuxNode.Childrens.FindAnyNs('xLgr'), tcStr);

      if Numero = '' then
        Numero := ObterConteudo(AuxNode.Childrens.FindAnyNs('nro'), tcStr);

      if Complemento = '' then
        Complemento := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCpl'), tcStr);

      if Bairro = '' then
        Bairro := ObterConteudo(AuxNode.Childrens.FindAnyNs('xBairro'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoTomador(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('end');

  if AuxNode <> nil then
  begin
    with NFSe.Tomador.Endereco do
    begin
      LerXMLEnderecoNacionalTomador(AuxNode);
      LerXMLEnderecoExteriorTomador(AuxNode);

      Endereco := ObterConteudo(AuxNode.Childrens.FindAnyNs('xLgr'), tcStr);
      Numero := ObterConteudo(AuxNode.Childrens.FindAnyNs('nro'), tcStr);
      Complemento := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCpl'), tcStr);
      Bairro := ObterConteudo(AuxNode.Childrens.FindAnyNs('xBairro'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLExigibilidadeSuspensa(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('exigSusp');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores.tribMun do
    begin
      tpSusp := StrTotpSusp(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('tpSusp'), tcStr));
      nProcesso := ObterConteudo(AuxNode.Childrens.FindAnyNs('nProcesso'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLExploracaoRodoviaria(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('explRod');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.explRod do
    begin
      categVeic := StrTocategVeic(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('categVeic'), tcStr));
      nEixos := ObterConteudo(AuxNode.Childrens.FindAnyNs('nEixos'), tcInt);
      rodagem := ObterConteudo(AuxNode.Childrens.FindAnyNs('rodagem'), tcStr);
      sentido := ObterConteudo(AuxNode.Childrens.FindAnyNs('sentido'), tcStr);
      placa := ObterConteudo(AuxNode.Childrens.FindAnyNs('placa'), tcStr);
      codAcessoPed := ObterConteudo(AuxNode.Childrens.FindAnyNs('codAcessoPed'), tcStr);
      codContrato := ObterConteudo(AuxNode.Childrens.FindAnyNs('codContrato'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLFornecedor(const ANode: TACBrXmlNode;
  Item: Integer);
var
  Ok: Boolean;
begin
  if ANode <> nil then
  begin
    with NFSe.Servico.Valores.DocDeducao.Items[item].fornec do
    begin
      Identificacao.CpfCnpj := ObterCNPJCPF(ANode);

      if Identificacao.CpfCnpj = '' then
        Identificacao.Nif := ObterConteudo(ANode.Childrens.FindAnyNs('NIF'), tcStr);

      if Identificacao.Nif = '' then
        Identificacao.cNaoNIF := StrToNaoNIF(Ok, ObterConteudo(ANode.Childrens.FindAnyNs('cNaoNIF'), tcStr));

      Identificacao.CAEPF := ObterConteudo(ANode.Childrens.FindAnyNs('CAEPF'), tcStr);
      Identificacao.InscricaoMunicipal := ObterConteudo(ANode.Childrens.FindAnyNs('IM'), tcStr);

      RazaoSocial := ObterConteudo(ANode.Childrens.FindAnyNs('xNome'), tcStr);

      LerXMLEnderecoFornecedor(ANode, Item);

      Contato.Telefone := ObterConteudo(ANode.Childrens.FindAnyNs('fone'), tcStr);
      Contato.Email := ObterConteudo(ANode.Childrens.FindAnyNs('email'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLFornecAjusteBC(const ANode: TACBrXmlNode;
  fornec: TInfoPessoa);
var
  Ok: Boolean;
begin
  if ANode <> nil then
  begin
    with fornec do
    begin
      Identificacao.CpfCnpj := ObterCNPJCPF(ANode);

      if Identificacao.CpfCnpj = '' then
        Identificacao.Nif := ObterConteudo(ANode.Childrens.FindAnyNs('NIF'), tcStr);

      if Identificacao.Nif = '' then
        Identificacao.cNaoNIF := StrToNaoNIF(Ok, ObterConteudo(ANode.Childrens.FindAnyNs('cNaoNIF'), tcStr));

      Identificacao.CAEPF := ObterConteudo(ANode.Childrens.FindAnyNs('CAEPF'), tcStr);
      Identificacao.InscricaoMunicipal := ObterConteudo(ANode.Childrens.FindAnyNs('IM'), tcStr);

      RazaoSocial := ObterConteudo(ANode.Childrens.FindAnyNs('xNome'), tcStr);

      LerXMLEnderecoFornecAjusteBC(ANode, Endereco);

      Contato.Telefone := ObterConteudo(ANode.Childrens.FindAnyNs('fone'), tcStr);
      Contato.Email := ObterConteudo(ANode.Childrens.FindAnyNs('email'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoFornecAjusteBC(
  const ANode: TACBrXmlNode; Endereco: TEndereco);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('end');

  if AuxNode <> nil then
  begin
    LerXMLEnderecoNacionalFornecAjusteBC(AuxNode, Endereco);
    LerXMLEnderecoExteriorFornecAjusteBC(AuxNode, Endereco);

    Endereco.Endereco := ObterConteudo(AuxNode.Childrens.FindAnyNs('xLgr'), tcStr);
    Endereco.Numero := ObterConteudo(AuxNode.Childrens.FindAnyNs('nro'), tcStr);
    Endereco.Complemento := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCpl'), tcStr);
    Endereco.Bairro := ObterConteudo(AuxNode.Childrens.FindAnyNs('xBairro'), tcStr);
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoNacionalFornecAjusteBC(
  const ANode: TACBrXmlNode; Endereco: TEndereco);
var
  AuxNode: TACBrXmlNode;
  xUF: string;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endNac');

  if AuxNode <> nil then
  begin
    Endereco.CodigoMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('cMun'), tcStr);
    Endereco.CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('CEP'), tcStr);
    Endereco.xMunicipio := ObterNomeMunicipioUF(StrToIntDef(Endereco.CodigoMunicipio, 0), xUF);

    if Endereco.UF = '' then
      Endereco.UF := xUF;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLEnderecoExteriorFornecAjusteBC(
  const ANode: TACBrXmlNode; Endereco: TEndereco);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('endExt');

  if AuxNode <> nil then
  begin
    Endereco.CodigoPais := SiglaISO2ToCodIBGEPais(ObterConteudo(AuxNode.Childrens.FindAnyNs('cPais'), tcStr));
    Endereco.CEP := ObterConteudo(AuxNode.Childrens.FindAnyNs('cEndPost'), tcStr);
    Endereco.xMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('xCidade'), tcStr);
    Endereco.UF := ObterConteudo(AuxNode.Childrens.FindAnyNs('xEstProvReg'), tcStr);
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLinfDPS(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
  Lvalor: string;
begin
  AuxNode := ANode.Childrens.FindAnyNs('infDPS');

  if AuxNode <> nil then
  begin
    NFSe.infID.ID := RemoverLiteralChave(ObterConteudoTag(AuxNode.Attributes.Items['Id']));

    if NFSe.infID.ID = '' then
      NFSe.infID.ID := RemoverLiteralChave(ObterConteudoTag(AuxNode.Attributes.Items['id']));

    NFSe.DataEmissaoRPS := ObterConteudo(AuxNode.Childrens.FindAnyNs('dhEmi'), tcDatHor);
    NFSe.verAplic := ObterConteudo(AuxNode.Childrens.FindAnyNs('verAplic'), tcStr);
    NFSe.IdentificacaoRps.Serie := ObterConteudo(AuxNode.Childrens.FindAnyNs('serie'), tcStr);
    NFSe.IdentificacaoRps.Numero := ObterConteudo(AuxNode.Childrens.FindAnyNs('nDPS'), tcStr);
    NFSe.Competencia := ObterConteudo(AuxNode.Childrens.FindAnyNs('dCompet'), tcDat);
    NFSe.tpEmit := StrTotpEmit(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('tpEmit'), tcStr));
    NFSe.cMotivoEmisTI := StrTocMotivoEmisTI(ObterConteudo(AuxNode.Childrens.FindAnyNs('cMotivoEmisTI'), tcStr));
    NFSe.cLocEmi := ObterConteudo(AuxNode.Childrens.FindAnyNs('cLocEmi'), tcStr);

    lvalor := ObterConteudo(AuxNode.Childrens.FindAnyNs('finNFSe'), tcStr);

    if Lvalor = '' then
      NFSe.IBSCBS.finNFSe := fnfsRegular
    else
      NFSe.IBSCBS.finNFSe := StrTofinNFSe(Lvalor);

    NFSe.chNFSeRej := ObterConteudo(AuxNode.Childrens.FindAnyNs('chNFSeRej'), tcStr);

    NFSe.Producao := FpAOwner.StrToSimNao(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('tpAmb'), tcStr));

    LerXMLSubstituicao(AuxNode);
    LerXMLPrestador(AuxNode);
    LerXMLTomador(AuxNode);

    lvalor := ObterConteudo(AuxNode.Childrens.FindAnyNs('indDest'), tcStr);
    if lvalor <> '' then
      NFSe.IBSCBS.indDest := StrToindDest(lvalor);

    LerXMLDestinatario(AuxNode.Childrens.FindAnyNs('dest'), NFSe.IBSCBS.dest);

    LerXMLIntermediario(AuxNode);
    LerXMLServico(AuxNode);
    LerXMLValores(AuxNode);

    // Reforma Tributária
    LerXMLIBSCBSDPS(AuxNode.Childrens.FindAnyNs('IBSCBS'), NFSe.IBSCBS);
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLImovel(const ANode: TACBrXmlNode;
  Imovel: TDadosimovel);
var
  AuxNode: TACBrXmlNode;
  ANodes, ANodesAjuste: TACBrXmlNodeArray;
  i, j: Integer;
  Unidade: TgUnidImobCollectionItem;
  Ajuste: TgAjusteBCLocImoveisCollectionItem;
begin
  if not Assigned(ANode) then Exit;

  // NT 009: o leiaute e identificado pelo conteudo do grupo
  if (ANode.Childrens.FindAnyNs('cMun') = nil) and
     (ANode.Childrens.FindAnyNs('gLocacao') = nil) and
     (ANode.Childrens.FindAnyNs('gUnidImob') = nil) then
  begin
    inherited LerXMLImovel(ANode, Imovel);
    Exit;
  end;

  Imovel.cMun := ObterConteudo(ANode.Childrens.FindAnyNs('cMun'), tcInt);

  AuxNode := ANode.Childrens.FindAnyNs('gLocacao');

  if Assigned(AuxNode) then
  begin
    Imovel.gLocacao.pCopropriedade := ObterConteudo(AuxNode.Childrens.FindAnyNs('pCopropriedade'), tcDe2);
    Imovel.gLocacao.vTotOper := ObterConteudo(AuxNode.Childrens.FindAnyNs('vTotOper'), tcDe2);
    Imovel.gLocacao.vDescIncondTot := ObterConteudo(AuxNode.Childrens.FindAnyNs('vDescIncondTot'), tcDe2);
    Imovel.gLocacao.vDescCondTot := ObterConteudo(AuxNode.Childrens.FindAnyNs('vDescCondTot'), tcDe2);
    Imovel.gLocacao.dVencOrig := ObterConteudo(AuxNode.Childrens.FindAnyNs('dVencOrig'), tcDat);
  end;

  ANodes := ANode.Childrens.FindAllAnyNs('gUnidImob');

  for i := 0 to Length(ANodes) - 1 do
  begin
    Unidade := Imovel.gUnidImob.New;

    Unidade.inscImobFisc := ObterConteudo(ANodes[i].Childrens.FindAnyNs('inscImobFisc'), tcStr);
    Unidade.cCIB := ObterConteudo(ANodes[i].Childrens.FindAnyNs('cCIB'), tcStr);

    LerXMLEnderecoNacionalImovel(ANodes[i].Childrens.FindAnyNs('end'), Unidade.ender);

    ANodesAjuste := ANodes[i].Childrens.FindAllAnyNs('gAjusteBCLocImoveis');

    for j := 0 to Length(ANodesAjuste) - 1 do
    begin
      Ajuste := Unidade.gAjusteBCLocImoveis.New;

      Ajuste.tpAjusteBCLocImoveis := StrTotpAjusteBCLocImoveis(
        ObterConteudo(ANodesAjuste[j].Childrens.FindAnyNs('tpAjusteBCLocImoveis'), tcStr));
      Ajuste.xTpAjusteBCLocImoveis := ObterConteudo(ANodesAjuste[j].Childrens.FindAnyNs('xTpAjusteBCLocImoveis'), tcStr);
      Ajuste.vAjusteBCLocImoveis := ObterConteudo(ANodesAjuste[j].Childrens.FindAnyNs('vAjusteBCLocImoveis'), tcDe2);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLIBSCBSDPS(const ANode: TACBrXmlNode;
  IBSCBS: TIBSCBSDPS);
var
  ANodes: TACBrXmlNodeArray;
  i: Integer;
  Item: TbensMoveisCollectionItem;
begin
  inherited LerXMLIBSCBSDPS(ANode, IBSCBS);

  if not Assigned(ANode) then Exit;

  // NT 009
  ANodes := ANode.Childrens.FindAllAnyNs('bensMoveis');

  for i := 0 to Length(ANodes) - 1 do
  begin
    Item := IBSCBS.bensMoveis.New;

    Item.cNCMBemMovel := ObterConteudo(ANodes[i].Childrens.FindAnyNs('cNCMBemMovel'), tcStr);
    Item.xNCMBemMovel := ObterConteudo(ANodes[i].Childrens.FindAnyNs('xNCMBemMovel'), tcStr);
    Item.qtdNCMBemMovel := ObterConteudo(ANodes[i].Childrens.FindAnyNs('qtdNCMBemMovel'), tcInt);
  end;

  LerXMLcondominios(ANode.Childrens.FindAnyNs('condominios'), IBSCBS.condominios);
end;

procedure TNFSeR_PadraoNacional.LerXMLemitRepres(const ANode: TACBrXmlNode);
begin
  if not Assigned(ANode) then Exit;

  NFSe.infNFSe.emitRepres.indRepres := ObterConteudo(ANode.Childrens.FindAnyNs('indRepresentacao'), tcStr);

  if NFSe.infNFSe.emitRepres.indRepres = '' then
    NFSe.infNFSe.emitRepres.indRepres := ObterConteudo(ANode.Childrens.FindAnyNs('indRepres'), tcStr);

  NFSe.infNFSe.emitRepres.CNPJ := ObterConteudo(ANode.Childrens.FindAnyNs('CNPJ'), tcStr);
  NFSe.infNFSe.emitRepres.CPF := ObterConteudo(ANode.Childrens.FindAnyNs('CPF'), tcStr);
end;

procedure TNFSeR_PadraoNacional.LerXMLcondominios(const ANode: TACBrXmlNode;
  condominios: Tcondominios);
var
  ANodes, ANodesDet: TACBrXmlNodeArray;
  i, j: Integer;
  Cobranca: TgCobrancaCollectionItem;
  Detalhe: TgDetCobrancaCollectionItem;
  Desconto: TgDescontoCollectionItem;
begin
  if not Assigned(ANode) then Exit;

  condominios.dVencOrig := ObterConteudo(ANode.Childrens.FindAnyNs('dVencOrig'), tcDat);

  ANodes := ANode.Childrens.FindAllAnyNs('gCobranca');

  for i := 0 to Length(ANodes) - 1 do
  begin
    Cobranca := condominios.gCobranca.New;

    Cobranca.tpCobranca := ObterConteudo(ANodes[i].Childrens.FindAnyNs('tpCobranca'), tcStr);
    Cobranca.xTpCobranca := ObterConteudo(ANodes[i].Childrens.FindAnyNs('xTpCobranca'), tcStr);
    Cobranca.vCobranca := ObterConteudo(ANodes[i].Childrens.FindAnyNs('vCobranca'), tcDe2);

    ANodesDet := ANodes[i].Childrens.FindAllAnyNs('gDetCobranca');

    for j := 0 to Length(ANodesDet) - 1 do
    begin
      Detalhe := Cobranca.gDetCobranca.New;

      Detalhe.tpDetCobranca := ObterConteudo(ANodesDet[j].Childrens.FindAnyNs('tpDetCobranca'), tcStr);
      Detalhe.xTpDetCobranca := ObterConteudo(ANodesDet[j].Childrens.FindAnyNs('xTpDetCobranca'), tcStr);
      Detalhe.vDetCobranca := ObterConteudo(ANodesDet[j].Childrens.FindAnyNs('vDetCobranca'), tcDe2);
    end;
  end;

  ANodes := ANode.Childrens.FindAllAnyNs('gDesconto');

  for i := 0 to Length(ANodes) - 1 do
  begin
    Desconto := condominios.gDesconto.New;

    Desconto.tpDesconto := ObterConteudo(ANodes[i].Childrens.FindAnyNs('tpDesconto'), tcStr);
    Desconto.vDesconto := ObterConteudo(ANodes[i].Childrens.FindAnyNs('vDesconto'), tcDe2);
    Desconto.xTpDesconto := ObterConteudo(ANodes[i].Childrens.FindAnyNs('xTpDesconto'), tcStr);
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLTributos(const ANode: TACBrXmlNode; trib: Ttrib);
begin
  inherited LerXMLTributos(ANode, trib);

  if not Assigned(ANode) then Exit;

  if Assigned(ANode.Childrens.FindAnyNs('CST')) then
  begin
    trib.gIBSCBS.CST := StrToCSTIBSCBS(ObterConteudo(ANode.Childrens.FindAnyNs('CST'), tcStr));
    trib.gIBSCBS.cClassTrib := ObterConteudo(ANode.Childrens.FindAnyNs('cClassTrib'), tcStr);
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLinfNFSe(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok, Evt: Boolean;
  lUF: String;
begin
  AuxNode := ANode.Childrens.FindAnyNs('Nfse');

  if not (Assigned(AuxNode)) then
    AuxNode := ANode.Childrens.FindAnyNs('NFSe');

  if not (Assigned(AuxNode)) then
  begin
    AuxNode := ANode.Childrens.FindAnyNs('CompNfse');

    if AuxNode <> nil then
      AuxNode := AuxNode.Childrens.FindAnyNs('NFSe');

    Evt := (Pos('<e101101>', ANode.OuterXml) > 0);
  end
  else
  begin
    if AuxNode <> nil then
      AuxNode := ANode.Childrens.FindAnyNs('NFSe');
  end;

  if AuxNode <> nil  then
    AuxNode := AuxNode.Childrens.FindAnyNs('infNFSe')
  else
    AuxNode := ANode.Childrens.FindAnyNs('infNFSe');

  if AuxNode <> nil then
  begin
    {
    A formação do identificador de 53 posições da NFS é:

    "NFS" +
    Cód.Mun. (7) +
    Amb.Ger. (1) +
    Tipo de Inscrição Federal (1) +
    Inscrição Federal (14 - CPF completar com 000 à esquerda) +
    nNFSe (13) +
    AnoMes Emis. da DPS (4) +
    Cód.Num. (9) +
    DV (1)

    Código numérico de 9 Posições numérico, aleatório,
    gerado automaticamente pelo sistema gerador da NFS-e.
    }

    if Evt then
      NFSe.SituacaoNfse := snCancelado;

    NFSe.infNFSe.ID := RemoverLiteralChave(ObterConteudoTag(AuxNode.Attributes.Items['Id']));

    if NFSe.infNFSe.ID = '' then
      NFSe.infNFSe.ID := RemoverLiteralChave(ObterConteudoTag(AuxNode.Attributes.Items['id']));

    NFSe.infNFSe.xLocEmi := ObterConteudo(AuxNode.Childrens.FindAnyNs('xLocEmi'), tcStr);
    NFSe.infNFSe.xLocPrestacao := ObterConteudo(AuxNode.Childrens.FindAnyNs('xLocPrestacao'), tcStr);
    NFSe.infNFSe.nNFSe := ObterConteudo(AuxNode.Childrens.FindAnyNs('nNFSe'), tcStr);
    NFSe.infNFSe.cLocIncid := ObterConteudo(AuxNode.Childrens.FindAnyNs('cLocIncid'), tcInt);
    NFSe.infNFSe.xLocIncid := ObterConteudo(AuxNode.Childrens.FindAnyNs('xLocIncid'), tcStr);
    NFSe.infNFSe.xTribNac := ObterConteudo(AuxNode.Childrens.FindAnyNs('xTribNac'), tcStr);
    NFSe.infNFSe.xTribMun := ObterConteudo(AuxNode.Childrens.FindAnyNs('xTribMun'), tcStr);
    NFSe.infNFSe.xNBS := ObterConteudo(AuxNode.Childrens.FindAnyNs('xNBS'), tcStr);
    NFSe.infNFSe.verAplic := ObterConteudo(AuxNode.Childrens.FindAnyNs('verAplic'), tcStr);
    NFSe.infNFSe.ambGer := StrToambGer(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('ambGer'), tcStr));
    NFSe.infNFSe.verCalcIBSCBS := ObterConteudo(AuxNode.Childrens.FindAnyNs('verCalcIBSCBS'), tcStr);
    LerXMLemitRepres(AuxNode.Childrens.FindAnyNs('emitRepres'));
    NFSe.infNFSe.tpEmis := StrTotpEmis(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('tpEmis'), tcStr));
    NFSe.infNFSe.procEmi := StrToprocEmis(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('procEmi'), tcStr));
    NFSe.infNFSe.cStat := ObterConteudo(AuxNode.Childrens.FindAnyNs('cStat'), tcInt);
    NFSe.infNFSe.dhProc := ObterConteudo(AuxNode.Childrens.FindAnyNs('dhProc'), tcDatHor);
    NFSe.infNFSe.nDFSe := ObterConteudo(AuxNode.Childrens.FindAnyNs('nDFSe'), tcStr);

    NFSe.Servico.MunicipioIncidencia := NFSe.infNFSe.cLocIncid;
    NFSe.Servico.xMunicipioIncidencia := NFSe.infNFSe.xLocIncid;
    NFSe.DataEmissao := NFSe.infNFSe.dhProc;

    if NFSe.infNFSe.UFLocIncid = EmptyStr then
    begin
      ObterNomeMunicipioUF(NFSe.infNFSe.cLocIncid, lUF);
      NFSe.infNFSe.UFLocIncid := lUF;
    end;

    LerXMLEmitente(AuxNode);
    LerXMLValoresNFSe(AuxNode);
    LerXMLDPS(AuxNode);

    // PadraoNacional - NT 009: o ADN nao devolve vCalcAjusteBCISSQN no ajuste por valor
    if (NFSe.infNFSe.valores.vCalcDR = 0) and (NFSe.Servico.Valores.vAjusteBCISSQN > 0) then
    begin
      NFSe.infNFSe.valores.vCalcDR := NFSe.Servico.Valores.vAjusteBCISSQN;
      NFSe.Servico.Valores.ValorDeducoes := NFSe.Servico.Valores.vAjusteBCISSQN;
    end;

    NFSe.Numero := NFSe.infNFSe.nNFSe;
    NFSe.CodigoVerificacao := NFSe.infNFSe.ID;

    if NFSe.Servico.Valores.BaseCalculo = 0 then
      NFSe.Servico.Valores.BaseCalculo := NFSe.infNFSe.valores.BaseCalculo;
//        BaseCalculo := ValorServicos - ValorDeducoes - DescontoIncondicionado;

    if NFSe.Servico.Valores.RetencoesFederais = 0 then
    begin
      case NFSe.Servico.Valores.tribFed.tpRetPisCofins of
        trpiscofinscsllNaoRetido:  // tpRetPisCofins = 0
          NFSe.Servico.Valores.RetencoesFederais := NFSe.Servico.Valores.ValorInss +
            NFSe.Servico.Valores.ValorIr;

        trpiscofinscsllRetido:  // tpRetPisCofins = 3
          NFSe.Servico.Valores.RetencoesFederais := NFSe.Servico.Valores.ValorInss +
            NFSe.Servico.Valores.ValorIr + NFSe.Servico.Valores.ValorPis +
            NFSe.Servico.Valores.ValorCofins + NFSe.Servico.Valores.ValorCsll;

        trpiscofinsRetidocsllNaoRetido:   // tpRetPisCofins = 4
          NFSe.Servico.Valores.RetencoesFederais := NFSe.Servico.Valores.ValorInss +
            NFSe.Servico.Valores.ValorIr + NFSe.Servico.Valores.ValorPis +
            NFSe.Servico.Valores.ValorCofins;

        trPisRetidoCofinsCsllNaoRetido:  // tpRetPisCofins = 5
          NFSe.Servico.Valores.RetencoesFederais := NFSe.Servico.Valores.ValorInss +
            NFSe.Servico.Valores.ValorIr + NFSe.Servico.Valores.ValorPis;

        trCofinsRetidoPisCsllNaoRetido:  // tpRetPisCofins = 6
          NFSe.Servico.Valores.RetencoesFederais := NFSe.Servico.Valores.ValorInss +
            NFSe.Servico.Valores.ValorIr + NFSe.Servico.Valores.ValorCofins;

        trCofinsCsllRetidoPisNaoRetido:  // tpRetPisCofins = 7
          NFSe.Servico.Valores.RetencoesFederais := NFSe.Servico.Valores.ValorInss +
            NFSe.Servico.Valores.ValorIr + NFSe.Servico.Valores.ValorCofins +
            NFSe.Servico.Valores.ValorCsll;

        trCsllRetidoPisCofinsNaoRetido:  // tpRetPisCofins = 8
          NFSe.Servico.Valores.RetencoesFederais := NFSe.Servico.Valores.ValorInss +
            NFSe.Servico.Valores.ValorIr + NFSe.Servico.Valores.ValorCsll;

        trPisCsllRetidoCofinsNaoRetido:  // tpRetPisCofins = 9
          NFSe.Servico.Valores.RetencoesFederais := NFSe.Servico.Valores.ValorInss +
            NFSe.Servico.Valores.ValorIr + NFSe.Servico.Valores.ValorPis +
            NFSe.Servico.Valores.ValorCsll;
      else
        NFSe.Servico.Valores.RetencoesFederais := NFSe.Servico.Valores.ValorInss +
          NFSe.Servico.Valores.ValorIr + NFSe.Servico.Valores.ValorPis +
          NFSe.Servico.Valores.ValorCofins + NFSe.Servico.Valores.ValorCsll;
      end;
    end;

    if NFSe.Servico.Valores.ValorLiquidoNfse = 0 then
      NFSe.Servico.Valores.ValorLiquidoNfse := NFSe.Servico.Valores.ValorServicos -
        NFSe.Servico.Valores.RetencoesFederais - NFSe.Servico.Valores.OutrasRetencoes -
        NFSe.Servico.Valores.ValorIssRetido - NFSe.Servico.Valores.DescontoIncondicionado -
        NFSe.Servico.Valores.DescontoCondicionado;

    if NFSe.Servico.Valores.ValorTotalNotaFiscal = 0 then
      NFSe.Servico.Valores.ValorTotalNotaFiscal := NFSe.Servico.Valores.ValorServicos -
        NFSe.Servico.Valores.DescontoCondicionado - NFSe.Servico.Valores.DescontoIncondicionado;

    NFSe.Servico.Valores.RetencoesFederais := NFSe.Servico.Valores.RetencoesFederais -
                                              NFSe.Servico.Valores.ValorIssRetido;

    // Reforma Tributária
    LerXMLIBSCBSNFSe(AuxNode.Childrens.FindAnyNs('IBSCBS'), NFSe.infNFSe.IBSCBS);
    if NFSe.InfNFSe.IBSCBS.cLocalidadeIncid = 0 then
    begin
      NFSe.InfNFSe.IBSCBS.cLocalidadeIncid := NFSe.InfNFSe.cLocIncid;
      NFSe.InfNFSe.IBSCBS.xLocalidadeIncid := NFSe.infNFSe.xLocIncid;
      NFSe.InfNFSe.IBSCBS.UFLocalidadeIncid := NFSe.infNFSe.UFLocIncid;
    end;

    if NFSe.infNFSe.xLocEmi = NFSe.Emitente.Endereco.xMunicipio then
      NFSe.infNFSe.UFLocEmi := NFSe.Emitente.Endereco.UF;

    if NFSe.infNFSe.xLocEmi = NFSe.Prestador.Endereco.xMunicipio then
      NFSe.infNFSe.UFLocEmi := NFSe.Prestador.Endereco.UF;

    if NFSe.infNFSe.xLocEmi = NFSe.Tomador.Endereco.xMunicipio then
      NFSe.infNFSe.UFLocEmi := NFSe.Tomador.Endereco.UF;

    if NFSe.infNFSe.xLocEmi = NFSe.Intermediario.Endereco.xMunicipio then
      NFSe.infNFSe.UFLocEmi := NFSe.Intermediario.Endereco.UF;

    if NFSe.infNFSe.UFLocEmi = EmptyStr then
    begin
      ObterNomeMunicipioUF(StrToIntDef(NFSe.cLocEmi, 0), lUF);
      NFSe.infNFSe.UFLocEmi := lUF;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLInformacoesComplementares(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('infoCompl');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.infoCompl do
    begin
      idDocTec := ObterConteudo(AuxNode.Childrens.FindAnyNs('idDocTec'), tcStr);
      docRef := ObterConteudo(AuxNode.Childrens.FindAnyNs('docRef'), tcStr);
      xPed := ObterConteudo(AuxNode.Childrens.FindAnyNs('xPed'), tcStr);
      LerXMLInformacoesComplementaresgItemPed(AuxNode.Childrens.FindAnyNs('gItemPed'));
      xInfComp := ObterConteudo(AuxNode.Childrens.FindAnyNs('xInfComp'), tcStr);
      xInfComp := StringReplace(xInfComp, FpQuebradeLinha,
                                                    sLineBreak, [rfReplaceAll]);

      NFSe.OutrasInformacoes := NFSe.OutrasInformacoes + sLineBreak + xInfComp;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLInformacoesComplementaresgItemPed(const ANode: TACBrXMLNode);
var
  AuxNodeArray: TACBrXMLNodeArray;
  i: Integer;
begin
  if not Assigned(ANode) then
    exit;

  AuxNodeArray := ANode.Childrens.FindAllAnyNs('xItemPed');
  for i := 0 to Length(AuxNodeArray)-1 do
  begin
    NFSe.Servico.infoCompl.gItemPed.New.xItemPed := ObterConteudoTag(AuxNodeArray[i], tcStr);
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLIntermediario(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('interm');

  if AuxNode <> nil then
  begin
    with NFSe.Intermediario do
    begin
      Identificacao.CpfCnpj := ObterCNPJCPF(AuxNode);

      if Identificacao.CpfCnpj = '' then
        Identificacao.Nif := ObterConteudo(AuxNode.Childrens.FindAnyNs('NIF'), tcStr);

      if Identificacao.Nif = '' then
        Identificacao.cNaoNIF := StrToNaoNIF(Ok, ObterConteudo(ANode.Childrens.FindAnyNs('cNaoNIF'), tcStr));

      Identificacao.CAEPF := ObterConteudo(AuxNode.Childrens.FindAnyNs('CAEPF'), tcStr);
      Identificacao.InscricaoMunicipal := ObterConteudo(AuxNode.Childrens.FindAnyNs('IM'), tcStr);

      RazaoSocial := ObterConteudo(AuxNode.Childrens.FindAnyNs('xNome'), tcStr);

      LerXMLEnderecoItermediario(AuxNode);

      Contato.Telefone := ObterConteudo(AuxNode.Childrens.FindAnyNs('fone'), tcStr);
      Contato.Email := ObterConteudo(AuxNode.Childrens.FindAnyNs('email'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLLocacaoSubLocacao(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('lsadppu');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Locacao do
    begin
      categ := StrTocateg(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('categ'), tcStr));
      objeto := StrToobjeto(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('objeto'), tcStr));
      extensao := ObterConteudo(AuxNode.Childrens.FindAnyNs('extensao'), tcStr);
      nPostes := ObterConteudo(AuxNode.Childrens.FindAnyNs('nPostes'), tcInt);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLLocalPrestacao(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  xUF: string;
begin
  AuxNode := ANode.Childrens.FindAnyNs('locPrest');

  if AuxNode <> nil then
  begin
    with NFSe.Servico do
    begin
      CodigoMunicipio := ObterConteudo(AuxNode.Childrens.FindAnyNs('cLocPrestacao'), tcStr);
      CodigoPais := SiglaISO2ToCodIBGEPais(ObterConteudo(AuxNode.Childrens.FindAnyNs('cPaisPrestacao'), tcStr));

      MunicipioPrestacaoServico := ObterNomeMunicipioUF(StrToIntDef(CodigoMunicipio, 0), xUF);
      MunicipioPrestacaoServico := MunicipioPrestacaoServico + '/' + xUF;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLNFNFS(const ANode: TACBrXmlNode;
  Item: Integer);
begin
  if ANode <> nil then
  begin
    with NFSe.Servico.Valores.DocDeducao.Items[item].NFNFS do
    begin
      nNFS := ObterConteudo(ANode.Childrens.FindAnyNs('nNFS'), tcStr);
      modNFS := ObterConteudo(ANode.Childrens.FindAnyNs('modNFS'), tcStr);
      serieNFS := ObterConteudo(ANode.Childrens.FindAnyNs('serieNFS'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLNFSeMunicipio(
  const ANode: TACBrXmlNode; Item: Integer);
begin
  if ANode <> nil then
  begin
    with NFSe.Servico.Valores.DocDeducao.Items[item].NFSeMun do
    begin
      cMunNFSeMun := ObterConteudo(ANode.Childrens.FindAnyNs('cMunNFSeMun'), tcStr);
      nNFSeMun := ObterConteudo(ANode.Childrens.FindAnyNs('nNFSeMun'), tcStr);
      cVerifNFSeMun := ObterConteudo(ANode.Childrens.FindAnyNs('cVerifNFSeMun'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLObra(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('obra');

  if AuxNode <> nil then
  begin
    with NFSe.ConstrucaoCivil do
    begin
      CodigoObra := ObterConteudo(AuxNode.Childrens.FindAnyNs('cObra'), tcStr);
      inscImobFisc := ObterConteudo(AuxNode.Childrens.FindAnyNs('inscImobFisc'), tcStr);

      LerXMLEnderecoObra(AuxNode);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLPercentualTotalTributos(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('pTotTrib');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores.totTrib do
    begin
      pTotTribFed := ObterConteudo(AuxNode.Childrens.FindAnyNs('pTotTribFed'), tcDe2);
      pTotTribEst := ObterConteudo(AuxNode.Childrens.FindAnyNs('pTotTribEst'), tcDe2);
      pTotTribMun := ObterConteudo(AuxNode.Childrens.FindAnyNs('pTotTribMun'), tcDe2);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLPrestador(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('prest');

  if AuxNode <> nil then
  begin
    with NFSe.Prestador do
    begin
      if IdentificacaoPrestador.CpfCnpj = '' then
        IdentificacaoPrestador.CpfCnpj := ObterCNPJCPF(AuxNode);

      if IdentificacaoPrestador.CpfCnpj = '' then
        IdentificacaoPrestador.Nif := ObterConteudo(AuxNode.Childrens.FindAnyNs('NIF'), tcStr);

      if IdentificacaoPrestador.Nif = '' then
        IdentificacaoPrestador.cNaoNIF := StrToNaoNIF(Ok, ObterConteudo(ANode.Childrens.FindAnyNs('cNaoNIF'), tcStr));

      IdentificacaoPrestador.CAEPF := ObterConteudo(AuxNode.Childrens.FindAnyNs('CAEPF'), tcStr);

      if IdentificacaoPrestador.InscricaoMunicipal = '' then
        IdentificacaoPrestador.InscricaoMunicipal := ObterConteudo(AuxNode.Childrens.FindAnyNs('IM'), tcStr);

      if RazaoSocial = '' then
        RazaoSocial := ObterConteudo(AuxNode.Childrens.FindAnyNs('xNome'), tcStr);

      LerXMLEnderecoPrestador(AuxNode);

      if Contato.Telefone = '' then
        Contato.Telefone := ObterConteudo(AuxNode.Childrens.FindAnyNs('fone'), tcStr);

      if Contato.Email = '' then
      Contato.Email := ObterConteudo(AuxNode.Childrens.FindAnyNs('email'), tcStr);

      LerXMLRegimeTributacaoPrestador(AuxNode);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLRegimeTributacaoPrestador(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('regTrib');

  if AuxNode <> nil then
  begin
    NFSe.OptanteSN := StrToOptanteSN(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('opSimpNac'), tcStr));
    NFSe.RegimeApuracaoSN := StrToRegimeApuracaoSN(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('regApTribSN'), tcStr));
    NFSe.RegimeEspecialTributacao := FpAOwner.StrToRegimeEspecialTributacao(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('regEspTrib'), tcStr));
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLServico(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('serv');

  if AuxNode <> nil then
  begin
    LerXMLLocalPrestacao(AuxNode);
    LerXMLCodigoServico(AuxNode);
    LerXMLComercioExterior(AuxNode);
    LerXMLLocacaoSubLocacao(AuxNode);
    LerXMLObra(AuxNode);
    LerXMLAtividadeEvento(AuxNode);
    LerXMLExploracaoRodoviaria(AuxNode);
    LerXMLInformacoesComplementares(AuxNode);
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLServicoPrestado(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('vServPrest');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores do
    begin
      ValorRecebido := ObterConteudo(AuxNode.Childrens.FindAnyNs('vReceb'), tcDe2);
      ValorServicos := ObterConteudo(AuxNode.Childrens.FindAnyNs('vServ'), tcDe2);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLSubstituicao(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('subst');

  if AuxNode <> nil then
  begin
      {
      A formação da chSubstda de 50 posições da NFS é:

      Cód.Mun. (7) +
      Amb.Ger. (1) +
      Tipo de Inscrição Federal (1) +
      Inscrição Federal (14 - CPF completar com 000 à esquerda) +
      nNFSe (13) +
      AnoMes Emis. da DPS (4) +
      Cód.Num. (9) +
      DV (1)

      Código numérico de 9 Posições numérico, aleatório,
      gerado automaticamente pelo sistema gerador da NFS-e.
      }
    NFSe.subst.chSubstda := ObterConteudo(AuxNode.Childrens.FindAnyNs('chSubstda'), tcStr);
    NFSe.subst.cMotivo := StrTocMotivo(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('cMotivo'), tcStr));
    NFSe.subst.xMotivo := ObterConteudo(AuxNode.Childrens.FindAnyNs('xMotivo'), tcStr);

    NFSe.NfseSubstituida := Copy(NFSe.subst.chSubstda, 24, 13);
    NFSe.OutrasInformacoes := NFSe.OutrasInformacoes + sLineBreak +
      'Chave da NFSe Substituida: ' + NFSe.subst.chSubstda;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLTomador(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('toma');

  if AuxNode <> nil then
  begin
    with NFSe.Tomador do
    begin
      IdentificacaoTomador.CpfCnpj := ObterCNPJCPF(AuxNode);

      if IdentificacaoTomador.CpfCnpj = '' then
        IdentificacaoTomador.Nif := ObterConteudo(AuxNode.Childrens.FindAnyNs('NIF'), tcStr);

      if IdentificacaoTomador.Nif = '' then
        IdentificacaoTomador.cNaoNIF := StrToNaoNIF(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('cNaoNIF'), tcStr));

      IdentificacaoTomador.CAEPF := ObterConteudo(AuxNode.Childrens.FindAnyNs('CAEPF'), tcStr);
      IdentificacaoTomador.InscricaoMunicipal := ObterConteudo(AuxNode.Childrens.FindAnyNs('IM'), tcStr);

      RazaoSocial := ObterConteudo(AuxNode.Childrens.FindAnyNs('xNome'), tcStr);

      LerXMLEnderecoTomador(AuxNode);

      Contato.Telefone := ObterConteudo(AuxNode.Childrens.FindAnyNs('fone'), tcStr);
      Contato.Email := ObterConteudo(AuxNode.Childrens.FindAnyNs('email'), tcStr);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLTotalTributos(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
  lindTotTrib: String;
begin
  AuxNode := ANode.Childrens.FindAnyNs('totTrib');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores.totTrib do
    begin
      LerXMLValorTotalTributos(AuxNode);
      LerXMLPercentualTotalTributos(AuxNode);

      lindTotTrib := ObterConteudo(AuxNode.Childrens.FindAnyNs('indTotTrib'), tcStr);
      if lIndTotTrib = EmptyStr then
        lIndTotTrib := '1'; //indSim para não gerar a tag indTotTrib depois

      indTotTrib := StrToindTotTrib(Ok, lIndTotTrib);
      pTotTribSN := ObterConteudo(AuxNode.Childrens.FindAnyNs('pTotTribSN'), tcDe2);
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLTributacao(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('trib');

  if AuxNode <> nil then
  begin
    LerXMLTributacaoMunicipal(AuxNode);
    LerXMLTributacaoFederal(AuxNode);
    LerXMLTotalTributos(AuxNode);
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLTributacaoMunicipal(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('tribMun');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores.tribMun do
    begin
      tribISSQN := StrTotribISSQN(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('tribISSQN'), tcStr));
      cPaisResult := SiglaISO2ToCodIBGEPais(ObterConteudo(AuxNode.Childrens.FindAnyNs('cPaisResult'), tcStr));

      LerXMLBeneficioMunicipal(AuxNode);
      LerXMLExigibilidadeSuspensa(AuxNode);

      tpImunidade := StrTotpImunidade(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('tpImunidade'), tcStr));
      tpRetISSQN := StrTotpRetISSQN(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('tpRetISSQN'), tcStr));
      pAliq := ObterConteudo(AuxNode.Childrens.FindAnyNs('pAliq'), tcDe2);

      if tpRetISSQN = trNaoRetido then
      begin
        NFSe.Servico.Valores.IssRetido := stNormal;
        NFSe.Servico.Valores.ValorIssRetido := 0;
      end
      else
      begin
        NFSe.Servico.Valores.IssRetido := stRetencao;
        NFSe.Servico.Valores.ValorIssRetido := NFSe.infNFSe.valores.ValorIss;
      end;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLTributacaoFederal(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('tribFed');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores.tribFed do
    begin
      LerXMLTributacaoOutrosPisCofins(AuxNode);

      vRetCP := ObterConteudo(AuxNode.Childrens.FindAnyNs('vRetCP'), tcDe2);
      vRetIRRF := ObterConteudo(AuxNode.Childrens.FindAnyNs('vRetIRRF'), tcDe2);
      vRetCSLL := ObterConteudo(AuxNode.Childrens.FindAnyNs('vRetCSLL'), tcDe2);

      NFSe.Servico.Valores.ValorIr := vRetIRRF;
      NFSe.Servico.Valores.ValorCsll := vRetCSLL;
      NFSe.Servico.Valores.ValorInss := vRetCP;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLTributacaoOutrosPisCofins(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
  Ok: Boolean;
begin
  AuxNode := ANode.Childrens.FindAnyNs('piscofins');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores.tribFed do
    begin
      CST := StrToCST(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('CST'), tcStr));
      vBCPisCofins := ObterConteudo(AuxNode.Childrens.FindAnyNs('vBCPisCofins'), tcDe2);
      pAliqPis := ObterConteudo(AuxNode.Childrens.FindAnyNs('pAliqPis'), tcDe2);
      pAliqCofins := ObterConteudo(AuxNode.Childrens.FindAnyNs('pAliqCofins'), tcDe2);
      vPis := ObterConteudo(AuxNode.Childrens.FindAnyNs('vPis'), tcDe2);
      vCofins := ObterConteudo(AuxNode.Childrens.FindAnyNs('vCofins'), tcDe2);
      tpRetPisCofins := StrTotpRetPisCofins(Ok, ObterConteudo(AuxNode.Childrens.FindAnyNs('tpRetPisCofins'), tcStr));

      NFSe.Servico.Valores.ValorPis := vPis;
      NFSe.Servico.Valores.ValorCofins := vCofins;
    end;
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLValores(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('valores');

  if AuxNode <> nil then
  begin
    LerXMLServicoPrestado(AuxNode);
    LerXMLDescontos(AuxNode);

    // O grupo e identificado pelo conteudo do XML (vDedRed ou vAjusteBC)
    LerXMLDeducoes(AuxNode);
    LerXMLAjusteBC(AuxNode);

    LerXMLTributacao(AuxNode);
  end;
end;

procedure TNFSeR_PadraoNacional.LerXMLValoresNFSe(const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('valores');

  if AuxNode <> nil then
  begin
    with NFSe.infNFSe.valores do
    begin
      vCalcDR := ObterConteudo(AuxNode.Childrens.FindAnyNs('vCalcDR'), tcDe2);

      // PadraoNacional - NT 009
      if vCalcDR = 0 then
        vCalcDR := ObterConteudo(AuxNode.Childrens.FindAnyNs('vCalcAjusteBCISSQN'), tcDe2);

      tpBM := ObterConteudo(AuxNode.Childrens.FindAnyNs('tpBM'), tcStr);
      vCalcBM := ObterConteudo(AuxNode.Childrens.FindAnyNs('vCalcBM'), tcDe2);
      BaseCalculo := ObterConteudo(AuxNode.Childrens.FindAnyNs('vBC'), tcDe2);
      Aliquota := ObterConteudo(AuxNode.Childrens.FindAnyNs('pAliqAplic'), tcDe2);
      ValorIss := ObterConteudo(AuxNode.Childrens.FindAnyNs('vISSQN'), tcDe2);
      vTotalRet := ObterConteudo(AuxNode.Childrens.FindAnyNs('vTotalRet'), tcDe2);
      ValorLiquidoNfse := ObterConteudo(AuxNode.Childrens.FindAnyNs('vLiq'), tcDe2);
    end;

    NFSe.OutrasInformacoes := ObterConteudo(AuxNode.Childrens.FindAnyNs('xOutInf'), tcStr);
    NFSe.OutrasInformacoes := StringReplace(NFSe.OutrasInformacoes, FpQuebradeLinha,
                                                    sLineBreak, [rfReplaceAll]);
    NFSe.Servico.Valores.BaseCalculo := NFSe.infNFSe.valores.BaseCalculo;
    NFSe.Servico.Valores.Aliquota := NFSe.infNFSe.valores.Aliquota;
    NFSe.Servico.Valores.ValorIss := NFSe.infNFSe.valores.ValorIss;
    NFSe.Servico.Valores.ValorIssRetido := NFSe.infNFSe.valores.ValorIss;
    NFSe.Servico.Valores.RetencoesFederais := NFSe.infNFSe.valores.vTotalRet;
    NFSe.Servico.Valores.ValorLiquidoNfse := NFSe.infNFSe.valores.ValorLiquidoNfse;
  end;

  if NFSe.OutrasInformacoes = '' then
    NFSe.OutrasInformacoes := ObterConteudo(ANode.Childrens.FindAnyNs('xOutInf'), tcStr);
end;

procedure TNFSeR_PadraoNacional.LerXMLValorTotalTributos(
  const ANode: TACBrXmlNode);
var
  AuxNode: TACBrXmlNode;
begin
  AuxNode := ANode.Childrens.FindAnyNs('vTotTrib');

  if AuxNode <> nil then
  begin
    with NFSe.Servico.Valores.totTrib do
    begin
      vTotTribFed := ObterConteudo(AuxNode.Childrens.FindAnyNs('vTotTribFed'), tcDe2);
      vTotTribEst := ObterConteudo(AuxNode.Childrens.FindAnyNs('vTotTribEst'), tcDe2);
      vTotTribMun := ObterConteudo(AuxNode.Childrens.FindAnyNs('vTotTribMun'), tcDe2);
    end;
  end;
end;

function TNFSeR_PadraoNacional.LerXml: Boolean;
var
  XmlNode: TACBrXmlNode;
  Ok: Boolean;
begin
  FpQuebradeLinha := FpAOwner.ConfigGeral.QuebradeLinha;

  if EstaVazio(Arquivo) then
    raise Exception.Create('Arquivo xml não carregado.');

  LerParamsTabIni(True);

  if FpAOwner.ConfigGeral.Ambiente = taProducao then
    FpVersaoNT := StrToVersaoNTPadraoNacional(Ok, FpAOwner.ConfigWebServices.Producao.VersaoNT)
  else
    FpVersaoNT := StrToVersaoNTPadraoNacional(Ok, FpAOwner.ConfigWebServices.Homologacao.VersaoNT);

  Arquivo := NormatizarXml(Arquivo);

  Arquivo := RemoverCaracteresDesnecessarios(Arquivo);
  Arquivo := RemoverPrefixosDesnecessarios(Arquivo);

  if FDocument = nil then
    FDocument := TACBrXmlDocument.Create();

  Document.Clear();
  Document.LoadFromXml(Arquivo);

  // Não remover o espaço em branco, caso contrario vai encontrar tags que tem
  // NFSe em sua grafia.
  if (Pos('NFSe ', Arquivo) > 0) then
    tpXML := txmlNFSe
  else
    tpXML := txmlRPS;

  XmlNode := Document.Root;

  if XmlNode = nil then
    raise Exception.Create('Arquivo xml vazio.');

  NFSe.tpXML := tpXml;

  if tpXML = txmlNFSe then
    Result := LerXmlNfse(XmlNode)
  else
    Result := LerXmlRps(XmlNode);

  VerificarSeConteudoEhLista(NFSe.Servico.Discriminacao);

  FreeAndNil(FDocument);
end;

function TNFSeR_PadraoNacional.LerXmlNfse(const ANode: TACBrXmlNode): Boolean;
begin
  Result := True;

  if not Assigned(ANode) then Exit;

  LerXMLinfNFSe(ANode);

  LerCampoLink;
end;

function TNFSeR_PadraoNacional.LerXmlRps(const ANode: TACBrXmlNode): Boolean;
begin
  Result := True;

  if not Assigned(ANode) then Exit;

  LerXMLinfDPS(ANode);
end;

end.
