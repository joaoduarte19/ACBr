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

unit Equiplano.GravarXml;

interface

uses
  SysUtils, Classes, StrUtils,
  ACBrXmlBase,
  ACBrXmlDocument,
  ACBrNFSeXClass,
  ACBrNFSeXGravarXml;

type
  { Provedor com layout próprio }
  { TNFSeW_Equiplano }

  TNFSeW_Equiplano = class(TNFSeWClass)
  protected
    function GerarTomador: TACBrXmlNode;
    function GerarDocumento: TACBrXmlNode;
    function GerarListaServicos: TACBrXmlNode;
    function GerarServico(Indice, Item, SubItem: Integer): TACBrXmlNode;
    function GerarDeducao: TACBrXmlNode;
    function GerarRetencoes: TACBrXmlNode;
    function GerarIBSCBS: TACBrXmlNode;
    function GerarBeneficioMunicipal: TACBrXmlNode;
    function GerarObra: TACBrXmlNode;
    function GerarEnderecoObra: TACBrXmlNode;
    function GerarEvento: TACBrXmlNode;
    function GerarEnderecoEvento: TACBrXmlNode;
    function GerarComercioExterior: TACBrXmlNode;
    function GerarImovel(Imovel: TDadosimovel): TACBrXmlNode;
    function GerarEnderecoNacionalImovel(ender: TenderImovel): TACBrXmlNode;


  public
    function GerarXml: Boolean; override;

  end;

implementation

uses
  ACBrDFe.Conversao,
  ACBrUtil.Strings,
  ACBrNFSeXConversao,
  ACBrNFSeXConsts;

//==============================================================================
// Essa unit tem por finalidade exclusiva gerar o XML do RPS do provedor:
//     Equiplano
//==============================================================================

{ TNFSeW_Equiplano }

function TNFSeW_Equiplano.GerarXml: Boolean;
var
  NFSeNode: TACBrXmlNode;
begin
  Configuracao;

  ListaDeAlertas.Clear;

  FDocument.Clear();

  NFSeNode := CreateElement('rps');
  NFSeNode.SetNamespace(FpAOwner.ConfigMsgDados.XmlRps.xmlns, Self.PrefixoPadrao);

  FDocument.Root := NFSeNode;

  NFSe.InfID.ID := OnlyNumber(NFSe.IdentificacaoRps.Numero) +
                      NFSe.IdentificacaoRps.Serie;

  NFSeNode.AppendChild(AddNode(tcInt, '#1', 'nrRps', 1, 15, 1,
                         OnlyNumber(NFSe.IdentificacaoRps.Numero), DSC_NUMRPS));

  NFSeNode.AppendChild(AddNode(tcStr, '#1', 'nrEmissorRps', 1, 1, 1,
                                    NFSe.IdentificacaoRps.Serie, DSC_SERIERPS));

  NFSeNode.AppendChild(AddNode(tcDatHor, '#1', 'dtEmissaoRps', 19, 19, 1,
                                                  NFSe.DataEmissao, DSC_DHEMI));

  NFSeNode.AppendChild(AddNode(tcStr, '#1', 'stRps', 1, 1, 1, '1', ''));

  // Falta implementar substituicao
  NFSeNode.AppendChild(AddNode(tcStr, '#1', 'tpTributacao', 1, 1, 1,
                             NaturezaOperacaoToStr(NFSe.NaturezaOperacao), ''));

  // Falta implementar tpImunidade
  NFSeNode.AppendChild(AddNode(tcStr, '#1', 'nrCidadeIbgeServico', 0, 7, 0,
                                             NFSe.Servico.CodigoMunicipio, ''));

  NFSeNode.AppendChild(AddNode(tcStr, '#1', 'isIssRetido', 1, 1, 1,
    FpAOwner.SituacaoTributariaToStr(NFSe.Servico.Valores.IssRetido), ''));

  NFSeNode.AppendChild(GerarTomador);
  NFSeNode.AppendChild(GerarListaServicos);

  NFSeNode.AppendChild(AddNode(tcDe2, '#1', 'vlTotalRps', 1, 15, 1,
                                       NFSe.Servico.Valores.ValorServicos, ''));

  NFSeNode.AppendChild(AddNode(tcDe2, '#1', 'vlLiquidoRps', 1, 15, 1,
                                    NFSe.Servico.Valores.ValorLiquidoNfse, ''));

  NFSeNode.AppendChild(GerarRetencoes);

  NFseNode.AppendChild(AddNode(tcStr, '#1', 'dsImpostos', 1, 500, 0,
                                          NFSe.Servico.Valores.dsImpostos, ''));

  NFseNode.AppendChild(AddNode(tcDe2, '#1', 'vlDesconto', 1, 15, 0,
                              NFSe.Servico.Valores.DescontoIncondicionado, ''));

  if Trim(NFSe.IBSCBS.valores.trib.gIBSCBS.cClassTrib) <> '' then
    NFSeNode.AppendChild(GerarIBSCBS);

  Result := True;
end;

function TNFSeW_Equiplano.GerarDocumento: TACBrXmlNode;
var
  sTpDoc: String;
begin
  if (Trim(NFSe.Tomador.IdentificacaoTomador.DocEstrangeiro) <> '') then
    sTpDoc := '3'  // Estrangeiro
  else
  begin
    if (Length(OnlyCPFCNPJAlphaNum(NFSe.Tomador.IdentificacaoTomador.CpfCnpj)) = 14) then
      sTpDoc := '2'  // CNPJ
    else
      sTpDoc := '1'; // CPF
  end;

  Result := CreateElement('documento');

  Result.AppendChild(AddNode(tcStr, '#1', 'nrDocumento', 1, 20, 1,
                    OnlyCPFCNPJAlphaNum(NFSe.Tomador.IdentificacaoTomador.CpfCnpj), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'tpDocumento', 1, 1, 1, sTpDoc, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'dsDocumentoEstrangeiro', 1, 30, 0,
                         NFSe.Tomador.IdentificacaoTomador.DocEstrangeiro, ''));
end;

function TNFSeW_Equiplano.GerarListaServicos: TACBrXmlNode;
var
  iAux, iSerItem, iSerSubItem, i: Integer;
  itemServico: TItemServicoCollectionItem;
  xmlNode: TACBrXmlNode;

  procedure tratarSerItem(AItemServico: string);
  begin
    iAux := StrToIntDef(OnlyNumber(AItemServico), 0); //Ex.: 1402, 901

    if (iAux > 999) then //Ex.: 1402
    begin
      iSerItem    := StrToInt(Copy(IntToStr(iAux), 1, 2)); //14
      iSerSubItem := StrToInt(Copy(IntToStr(iAux), 3, 2)); //2
    end
    else
    begin //Ex.: 901
      iSerItem    := StrToInt(Copy(IntToStr(iAux), 1, 1)); //9
      iSerSubItem := StrToInt(Copy(IntToStr(iAux), 2, 2)); //1
    end;
  end;

begin
  Result := CreateElement('listaServicos');

  if NFSe.Servico.ItemServico.Count > 1 then
  begin
    for i := 0 to NFSe.Servico.ItemServico.Count -1 do
    begin
      itemServico := NFSe.Servico.ItemServico[i];
      if itemServico.CodServ <> '' then
        tratarSerItem(itemServico.CodServ)
      else
        tratarSerItem(NFSe.Servico.ItemListaServico);

      xmlNode := GerarServico(i, iSerItem, iSerSubItem);
      Result.AppendChild(xmlNode);
    end;
  end
  else
  begin
    tratarSerItem(NFSe.Servico.ItemListaServico);

    xmlNode := GerarServico(-1, iSerItem, iSerSubItem);
    Result.AppendChild(xmlNode);
  end;
end;

function TNFSeW_Equiplano.GerarRetencoes: TACBrXmlNode;
begin
  Result := CreateElement('retencoes');

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlCofins', 1, 15, 1,
                                         NFSe.Servico.Valores.ValorCofins, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlCsll', 1, 15, 1,
                                           NFSe.Servico.Valores.ValorCsll, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlInss', 1, 15, 1,
                                           NFSe.Servico.Valores.ValorInss, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlIrrf', 1, 15, 1,
                                             NFSe.Servico.Valores.ValorIr, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlPis', 1, 15, 1,
                                            NFSe.Servico.Valores.ValorPis, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlIss', 1, 15, 1,
                                      NFSe.Servico.Valores.ValorIssRetido, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlAliquotaCofins', 1, 2, 1,
                                      NFSe.Servico.Valores.AliquotaCofins, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlAliquotaCsll', 1, 2, 1,
                                        NFSe.Servico.Valores.AliquotaCsll, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlAliquotaInss', 1, 2, 1,
                                        NFSe.Servico.Valores.AliquotaInss, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlAliquotaIrrf', 1, 2, 1,
                                          NFSe.Servico.Valores.AliquotaIr, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlAliquotaPis', 1, 2, 1,
                                         NFSe.Servico.Valores.AliquotaPis, ''));
end;

function TNFSeW_Equiplano.GerarIBSCBS: TACBrXmlNode;
begin
  Result := CreateElement('ibsCbs');

  Result.AppendChild(AddNode(tcStr, '#1', 'finNFSe', 1, 1, 1,
                                        finNFSeToStr(NFSe.IBSCBS.finNFSe), ''));

    if NFSe.IBSCBS.finNFSe = fnfsDebito then
      Result.AppendChild(AddNode(tcStr, '#1', 'tpNFSeDebito', 02, 02, 0,
                                         tpNFDebitoToStr(NFSe.tpNFDebito), ''));

    if NFSe.IBSCBS.finNFSe = fnfsCredito then
      Result.AppendChild(AddNode(tcStr, '#1', 'tpNFSeCredito', 02, 02, 0,
                                       tpNFCreditoToStr(NFSe.tpNFCredito), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'indFinal', 1, 1, 1,
                                      indFinalToStr(NFSe.IBSCBS.indFinal), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'tpOper', 1, 1, NrOcorrtpOper,
                                   tpOperGovNFSeToStr(NFSe.IBSCBS.tpOper), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'tpEnteGov', 1, 1, 0,
                                    tpEnteGovToStr(NFSe.IBSCBS.tpEnteGov), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'indDest', 1, 1, NrOcorrindDest,
                                        indDestToStr(NFSe.IBSCBS.indDest), ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'cClassTrib', 6, 6, 1,
                              NFSe.IBSCBS.valores.trib.gIBSCBS.cClassTrib, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'indOp', 6, 6, 1,
                                                       NFSe.IBSCBS.cIndOp, ''));

  if ((NFSe.IBSCBS.imovel.cCIB <> '') or (NFSe.IBSCBS.imovel.ender.xLgr <> '')) then
    Result.AppendChild(GerarImovel(NFSe.IBSCBS.imovel));

//    Falta: listaNfseReferenciada
  Result.AppendChild(AddNode(tcDe2, '#1', 'vIBSAjuste', 6, 6, 1,
                              NFSe.IBSCBS.valores.trib.gIBSCBSAjuste.vIBS, ''));

  Result.AppendChild(AddNode(tcDe2, '#1', 'vCBSAjuste', 6, 6, 1,
                              NFSe.IBSCBS.valores.trib.gIBSCBSAjuste.vCBS, ''));

//    Falta: listaPagAntecipado
end;

function TNFSeW_Equiplano.GerarServico(Indice, Item,
  SubItem: Integer): TACBrXmlNode;
begin
  Result := CreateElement('servico');

  if Trim(NFSe.Servico.CodigoServicoNacional) <> '' then
  begin
    Result.AppendChild(AddNode(tcStr, '#', 'nrServico', 1, 12, 0,
                                       NFSe.Servico.CodigoServicoNacional, ''));
  end
  else
  begin
    Result.AppendChild(AddNode(tcInt, '#1', 'nrServicoItem', 1, 2, 1, Item, ''));

    Result.AppendChild(AddNode(tcInt, '#1', 'nrServicoSubItem', 1, 2, 1,
                                                                  SubItem, ''));
  end;

  Result.AppendChild(AddNode(tcStr, '#', 'cdNbs', 1, 9, 1,
                                                   NFSe.Servico.CodigoNBS, ''));
  if Indice >= 0 then
  begin
    Result.AppendChild(AddNode(tcDe2, '#1', 'vlServico', 1, 15, 1,
                     NFSe.Servico.ItemServico.Items[Indice].ValorUnitario, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'vlAliquota', 1, 2, 1,
                          NFSe.Servico.ItemServico.Items[Indice].Aliquota, ''));
  end
  else
  begin
    Result.AppendChild(AddNode(tcDe2, '#1', 'vlServico', 1, 15, 1,
                                       NFSe.Servico.Valores.ValorServicos, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'vlAliquota', 1, 2, 1,
                                            NFSe.Servico.Valores.Aliquota, ''));
  end;

  if (NFSe.Servico.Valores.ValorDeducoes > 0) then
    Result.AppendChild(GerarDeducao);

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlDescontoIncondicionado', 1, 15, 0,
                              NFSe.Servico.Valores.DescontoIncondicionado, ''));

  if Indice >= 0 then
  begin
    Result.AppendChild(AddNode(tcDe2, '#1', 'vlBaseCalculo', 1, 15, 1,
                       NFSe.Servico.ItemServico.Items[Indice].BaseCalculo, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'vlIssServico', 1, 15, 1,
                          NFSe.Servico.ItemServico.Items[Indice].ValorISS, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'dsDiscriminacaoServico', 1, 1024, 1,
                     NFSe.Servico.ItemServico.Items[Indice].Descricao, ''));
  end
  else
  begin
    Result.AppendChild(AddNode(tcDe2, '#1', 'vlBaseCalculo', 1, 15, 1,
                                         NFSe.Servico.Valores.BaseCalculo, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'vlIssServico', 1, 15, 1,
                                            NFSe.Servico.Valores.ValorIss, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'dsDiscriminacaoServico', 1, 1024, 1,
    StringReplace(NFSe.Servico.Discriminacao, Opcoes.QuebraLinha,
                          FpAOwner.ConfigGeral.QuebradeLinha, [rfReplaceAll])));
  end;

  Result.AppendChild(GerarBeneficioMunicipal);
  Result.AppendChild(GerarObra);
  Result.AppendChild(GerarEvento);
  Result.AppendChild(GerarComercioExterior);
end;

function TNFSeW_Equiplano.GerarDeducao: TACBrXmlNode;
begin
  Result := CreateElement('deducao');

  Result.AppendChild(AddNode(tcDe2, '#1', 'vlDeducao', 1, 15, 1,
                                       NFSe.Servico.Valores.ValorDeducoes, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'dsJustificativaDeducao', 1, 255, 1,
                                NFSe.Servico.Valores.JustificativaDeducao, ''));
end;

function TNFSeW_Equiplano.GerarTomador: TACBrXmlNode;
begin
  Result := nil;

  if (NFSe.Tomador.IdentificacaoTomador.CpfCnpj <> '') and
     (NFSe.Tomador.RazaoSocial <> '') then
  begin
    Result := CreateElement('tomador');

    Result.AppendChild(GerarDocumento);

    Result.AppendChild(AddNode(tcStr, '#1', 'nmTomador', 1, 80, 1,
                                                 NFSe.Tomador.RazaoSocial, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'dsEmail', 1, 80, 0,
                                               NFSe.Tomador.Contato.Email, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nrInscricaoEstadual', 1, 20, 0,
                      NFSe.Tomador.IdentificacaoTomador.InscricaoEstadual, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nrInscricaoMunicipal', 1, 20, 0,
                      NFSe.Tomador.IdentificacaoTomador.InscricaoMunicipal, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'dsEndereco', 1, 125, 1,
                                           NFSe.Tomador.Endereco.Endereco, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nrEndereco', 1, 10, 1,
                                             NFSe.Tomador.Endereco.Numero, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'dsComplemento', 1, 40, 0,
                                        NFSe.Tomador.Endereco.Complemento, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nmBairro', 1, 50, 1,
                                             NFSe.Tomador.Endereco.Bairro, ''));

    if NFSe.Tomador.Endereco.CodigoMunicipio <> '' then
    begin
      Result.AppendChild(AddNode(tcStr, '#1', 'nrCidadeIbge', 0, 7, 1,
                                    NFSe.Tomador.Endereco.CodigoMunicipio, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'nmUf', 1, 2, 1,
                                                 NFSe.Tomador.Endereco.UF, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'nrCep', 0, 15, 1,
                                    OnlyNumber(NFSe.Tomador.Endereco.CEP), ''));
    end
    else
    begin
      Result.AppendChild(AddNode(tcStr, '#1', 'cdPais', 2, 2, 1,
                 CodIBGEPaisToSiglaISO2(NFSe.Tomador.Endereco.CodigoPais), ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'cdEndPost', 1, 11, 1,
                                                NFSe.Tomador.Endereco.CEP, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'nmCidadeExt', 1, 60, 1,
                                         NFSe.Tomador.Endereco.xMunicipio, ''));

      Result.AppendChild(AddNode(tcStr, '#1', 'nmEstProvRegExt', 1, 60, 1,
                                                 NFSe.Tomador.Endereco.UF, ''));
    end;

    Result.AppendChild(AddNode(tcStr, '#1', 'nrTelefone', 1, 20, 0,
                                            NFSe.Tomador.Contato.Telefone, ''));
  end;
end;

function TNFSeW_Equiplano.GerarBeneficioMunicipal: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Servico.Valores.tribMun.nBM <> '' then
  begin
    Result := CreateElement('beneficioMunicipal');

    Result.AppendChild(AddNode(tcStr, '#1', 'cdBeneficio', 14, 14, 1,
                                         NFSe.Servico.Valores.tribMun.nBM, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'vlInformado', 1, 15, 1,
                                    NFSe.Servico.Valores.tribMun.vRedBCBM, ''));
  end;
end;

function TNFSeW_Equiplano.GerarObra: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Servico.Valores.tribMun.nBM <> '' then
  begin
  Result := CreateElement('obra');

    Result.AppendChild(AddNode(tcStr, '#1', 'inscImobFisc', 1, 30, 0,
                                        NFSe.ConstrucaoCivil.inscImobFisc, ''));

    if NFSe.ConstrucaoCivil.CodigoObra <> '' then
      Result.AppendChild(AddNode(tcStr, '#1', 'codObra', 1, 30, 1,
                                           NFSe.ConstrucaoCivil.CodigoObra, ''))

    else if NFSe.ConstrucaoCivil.Cib > 0 then
      Result.AppendChild(AddNode(tcStr, '#1', 'cdCib', 1, 8, 1,
                                       Poem_Zeros(NFSe.ConstrucaoCivil.Cib, 8)))
    else
      Result.AppendChild(GerarEnderecoObra);
  end;
end;

function TNFSeW_Equiplano.GerarEnderecoObra: TACBrXmlNode;
begin
  Result := CreateElement('endereco');

  if (NFSe.ConstrucaoCivil.Endereco.CodigoPais = 0) or
     (NFSe.ConstrucaoCivil.Endereco.CodigoPais = 1058) then
    Result.AppendChild(AddNode(tcStr, '#1', 'cep', 8, 8, 1,
                                         NFSe.ConstrucaoCivil.Endereco.CEP, ''))
  else
  begin
    Result.AppendChild(AddNode(tcStr, '#1', 'cdEndPost', 1, 11, 1,
                                        NFSe.ConstrucaoCivil.Endereco.CEP, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nmCidadeExt', 1, 60, 1,
                                 NFSe.ConstrucaoCivil.Endereco.xMunicipio, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nmEstProvRegExt', 1, 60, 1,
                                         NFSe.ConstrucaoCivil.Endereco.UF, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'cdPais', 2, 2, 1,
         CodIBGEPaisToSiglaISO2(NFSe.ConstrucaoCivil.Endereco.CodigoPais), ''));
  end;

  Result.AppendChild(AddNode(tcStr, '#1', 'dsEndereco', 1, 255, 1,
                                   NFSe.ConstrucaoCivil.Endereco.Endereco, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nrEndereco', 1, 60, 1,
                                     NFSe.ConstrucaoCivil.Endereco.Numero, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'dsComplemento', 1, 156, 0,
                                NFSe.ConstrucaoCivil.Endereco.Complemento, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nmBairro', 1, 60, 1,
                                     NFSe.ConstrucaoCivil.Endereco.Bairro, ''));
end;

function TNFSeW_Equiplano.GerarEvento: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Servico.Evento.xNome <> '' then
  begin
    Result := CreateElement('evento');

    Result.AppendChild(AddNode(tcStr, '#1', 'nmEvento', 1, 255, 1,
                                                NFSe.Servico.Evento.xNome, ''));

    Result.AppendChild(AddNode(tcDat, '#1', 'dtInicio', 10, 10, 1,
                                                NFSe.Servico.Evento.dtIni, ''));

    Result.AppendChild(AddNode(tcDat, '#1', 'dtFim', 10, 10, 1,
                                                NFSe.Servico.Evento.dtFim, ''));

    Result.AppendChild(AddNode(tcInt, '#1', 'nrCidadeIbge', 7, 7, 0,
                                                 NFSe.Servico.Evento.cMun, ''));

    if NFSe.Servico.Evento.idAtvEvt <> '' then
      Result.AppendChild(AddNode(tcStr, '#1', 'codAtvEv', 1, 30, 1,
                                              NFSe.Servico.Evento.idAtvEvt, ''))
    else
      Result.AppendChild(GerarEnderecoEvento);
  end;
end;

function TNFSeW_Equiplano.GerarEnderecoEvento: TACBrXmlNode;
begin
  Result := CreateElement('endereco');

  if (NFSe.Servico.Evento.Endereco.UF = '') then
    Result.AppendChild(AddNode(tcStr, '#1', 'cep', 8, 8, 1,
                                          NFSe.Servico.Evento.Endereco.CEP, ''))
  else
  begin
    Result.AppendChild(AddNode(tcStr, '#1', 'cdEndPost', 1, 11, 1,
                                         NFSe.Servico.Evento.Endereco.CEP, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nmCidadeExt', 1, 60, 1,
                                  NFSe.Servico.Evento.Endereco.xMunicipio, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nmEstProvRegExt', 1, 60, 1,
                                          NFSe.Servico.Evento.Endereco.UF, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'cdPais', 2, 2, 1,
          CodIBGEPaisToSiglaISO2(NFSe.Servico.Evento.Endereco.CodigoPais), ''));
  end;

  Result.AppendChild(AddNode(tcStr, '#1', 'dsEndereco', 1, 255, 1,
                                    NFSe.Servico.Evento.Endereco.Endereco, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nrEndereco', 1, 60, 1,
                                      NFSe.Servico.Evento.Endereco.Numero, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'dsComplemento', 1, 156, 0,
                                 NFSe.Servico.Evento.Endereco.Complemento, ''));

  Result.AppendChild(AddNode(tcStr, '#1', 'nmBairro', 1, 60, 1,
                                      NFSe.Servico.Evento.Endereco.Bairro, ''));
end;

function TNFSeW_Equiplano.GerarComercioExterior: TACBrXmlNode;
begin
  Result := nil;

  if NFSe.Servico.comExt.tpMoeda > 0 then
  begin
    Result := CreateElement('comercioExterior');

    Result.AppendChild(AddNode(tcStr, '#1', 'mdPrestacao', 1, 1, 1,
                        mdPrestacaoToStr(NFSe.Servico.comExt.mdPrestacao), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'vincPrest', 1, 1, 1,
                            vincPrestToStr(NFSe.Servico.comExt.vincPrest), ''));

    Result.AppendChild(AddNode(tcInt, '#1', 'tpMoeda', 3, 3, 1,
                                              NFSe.Servico.comExt.tpMoeda, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nFatura', 1, 20, 0,
                                              NFSe.Servico.comExt.nFatura, ''));

    Result.AppendChild(AddNode(tcDe2, '#1', 'vServMoeda', 1, 15, 1,
                                           NFSe.Servico.comExt.vServMoeda, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'mecAFComexP', 2, 2, 1,
                        mecAFComexPToStr(NFSe.Servico.comExt.mecAFComexP), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'mecAFComexT', 2, 2, 1,
                        mecAFComexTToStr(NFSe.Servico.comExt.mecAFComexT), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'movTempBens', 1, 1, 1,
                        movTempBensToStr(NFSe.Servico.comExt.movTempBens), ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nDI', 1, 12, 0,
                                                  NFSe.Servico.comExt.nDI, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nRE', 1, 12, 0,
                                                  NFSe.Servico.comExt.nRE, ''));

    Result.AppendChild(AddNode(tcInt, '#1', 'mdic', 1, 1, 1,
                                                 NFSe.Servico.comExt.mdic, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nContCambio', 1, 20, 0,
                                          NFSe.Servico.comExt.nContCambio, ''));
  end;
end;

function TNFSeW_Equiplano.GerarImovel(Imovel: TDadosimovel): TACBrXmlNode;
begin
  Result := nil;

  if (Imovel.cCIB <> '') or (Imovel.ender.CEP <> '') or
     (Imovel.ender.endExt.cEndPost <> '') then
  begin
    Result := CreateElement('imovel');

    Result.AppendChild(AddNode(tcStr, '#1', 'inscImobFisc', 1, 30, 0,
                                                      Imovel.inscImobFisc, ''));

    if (Imovel.cCIB <> '') then
      Result.AppendChild(AddNode(tcStr, '#1', 'cdCib', 1, 8, 1,
                                                               Imovel.cCIB, ''))
    else
      Result.AppendChild(GerarEnderecoNacionalImovel(Imovel.ender));
  end;
end;

function TNFSeW_Equiplano.GerarEnderecoNacionalImovel(
  ender: TenderImovel): TACBrXmlNode;
begin
  Result := nil;

  if (ender.CEP <> '') or (ender.endExt.cEndPost <> '') then
  begin
    Result := CreateElement('endereco');

    Result.AppendChild(AddNode(tcStr, '#1', 'cep', 8, 8, 1, ender.CEP, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'dsEndereco', 1, 255, 1,
                                                               ender.xLgr, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nrEndereco', 1, 60, 1,
                                                                ender.nro, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'nmBairro', 1, 60, 1,
                                                            ender.xBairro, ''));

    Result.AppendChild(AddNode(tcStr, '#1', 'dsComplemento', 1, 156, 0,
                                                               ender.xCpl, ''));
  end;
end;

end.
