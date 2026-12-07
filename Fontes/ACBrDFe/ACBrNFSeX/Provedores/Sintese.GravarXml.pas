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

unit Sintese.GravarXml;

interface

uses
  SysUtils, Classes, StrUtils,
  ACBrXmlBase, ACBrXmlDocument, ACBrNFSeXClass,
  ACBrNFSeXGravarXml_ABRASFv2;

type
  { TNFSeW_Sintese204 }

  TNFSeW_Sintese204 = class(TNFSeW_ABRASFv2)
  protected
    procedure Configuracao; override;
    function GerarInfDeclaracaoPrestacaoServico: TACBrXmlNode; override;
    function GerarXMLIBSCBS(IBSCBS: TIBSCBSDPS): TACBrXmlNode; override;
    function GerarValoresIBSCBS: TACBrXmlNode;
    function GerarIBSEstadual: TACBrXmlNode;
    function GerarIBSMunicipal: TACBrXmlNode;
    function GerarCBS: TACBrXmlNode;
    function GerarXMLImovel(Imovel: TDadosimovel): TACBrXmlNode; override;

  end;

implementation

uses
  ACBrDFe.Conversao,
  ACBrNFSeXConversao, ACBrNFSeXConsts;

//==============================================================================
// Essa unit tem por finalidade exclusiva gerar o XML do RPS do provedor:
//     Sintese
//==============================================================================

{ TNFSeW_Sintese204 }

procedure TNFSeW_Sintese204.Configuracao;
begin
  inherited Configuracao;

  FormatoAliq := tcDe2;

  TagTomador := 'TomadorServico';

  NrOcorrCodigoPaisTomador := -1;
  NrOcorrDiscriminacao_1 := -1;
  NrOcorrCodigoMunic_1 := -1;
  NrOcorrCodigoServicoNacional := -1;

  NrOcorrDiscriminacao_2 := 1;
  NrOcorrCodigoMunic_2 := 1;

  FormatoItemListaServico := filsSemFormatacao;

  if FpAOwner.ConfigGeral.Params.TemParametro('NaoFormatarItemServico') then
    FormatoItemListaServico := filsNaoSeAplica;
end;

function TNFSeW_Sintese204.GerarInfDeclaracaoPrestacaoServico: TACBrXmlNode;
var
  aNameSpace: string;
  nodeArray: TACBrXmlNodeArray;
  i: Integer;
begin
  aNameSpace := DefinirNameSpaceDeclaracao;

  Result := CreateElement('InfDeclaracaoPrestacaoServico');

  if aNameSpace <> '' then
    Result.SetNamespace(aNameSpace);

  DefinirIDDeclaracao;

  if (FpAOwner.ConfigGeral.Identificador <> '') and GerarIDDeclaracao then
    Result.SetAttribute(FpAOwner.ConfigGeral.Identificador, NFSe.infID.ID);

  Result.AppendChild(AddNode(tcStr, '#4', 'Id', 1, 15, NrOcorrID,
                                                            NFSe.infID.ID, ''));

  if (NFSe.IdentificacaoRps.Numero <> '') and GerarTagRps then
    Result.AppendChild(GerarRps);

  Result.AppendChild(GerarListaServicos);

  Result.AppendChild(AddNode(FormatoCompetencia, '#4', 'Competencia', 10, 10, NrOcorrCompetencia,
                                                  NFSe.Competencia, DSC_DHEMI));

  Result.AppendChild(GerarServico);

  nodeArray := GerarServicos;
  if nodeArray <> nil then
  begin
    for i := 0 to Length(nodeArray) - 1 do
    begin
      Result.AppendChild(nodeArray[i]);
    end;
  end;

  if (NFSe.IBSCBS.valores.trib.gIBSCBS.CST <> cstNenhum) or
     (NFSe.IBSCBS.valores.trib.gIBSCBS.cClassTrib <> '') or
     (NFSe.IBSCBS.cIndOp <> '') then
    Result.AppendChild(GerarXMLIBSCBS(NFSe.IBSCBS));

  Result.AppendChild(GerarPrestador);
  Result.AppendChild(GerarTomador);
  Result.AppendChild(GerarIntermediarioServico);
  Result.AppendChild(GerarConstrucaoCivil);

  if GerarAtividadeEventoAposConstrucaoCivil then
    Result.AppendChild(GeraAtividadeEvento);

  Result.AppendChild(AddNode(tcStr, '#6', 'RegimeEspecialTributacao', 1, 2, NrOcorrRegimeEspecialTributacao,
   FpAOwner.RegimeEspecialTributacaoToStr(NFSe.RegimeEspecialTributacao), DSC_REGISSQN));

  Result.AppendChild(AddNode(tcStr, '#7', 'NaturezaOperacao', 1, 3, NrOcorrNaturezaOperacao,
                   NaturezaOperacaoToStr(NFSe.NaturezaOperacao), DSC_INDNATOP));

  Result.AppendChild(AddNode(tcStr, '#7', 'OptanteSimplesNacional', 1, 1, NrOcorrOptanteSimplesNacional,
               FpAOwner.SimNaoToStr(NFSe.OptanteSimplesNacional), DSC_INDOPSN));

  Result.AppendChild(AddNode(tcStr, '#8', 'IncentivoFiscal', 1, 1, NrOcorrIncentCultural,
              FpAOwner.SimNaoToStr(NFSe.IncentivadorCultural), DSC_INDINCCULT));

  if GerarAtividadeEventoAposIncentivoFiscal then
    Result.AppendChild(GeraAtividadeEvento);

  Result.AppendChild(AddNode(tcStr, '#9', 'PercentualCargaTributaria', 1, 5, NrOcorrPercCargaTrib,
                                           NFSe.PercentualCargaTributaria, ''));

  Result.AppendChild(AddNode(tcStr, '#9', 'ValorCargaTributaria', 1, 15, NrOcorrValorCargaTrib,
                                                NFSe.ValorCargaTributaria, ''));

  Result.AppendChild(AddNode(tcStr, '#9', 'PercentualCargaTributariaMunicipal', 1, 5, NrOcorrPercCargaTribMun,
                                  NFSe.PercentualCargaTributariaMunicipal, ''));

  Result.AppendChild(AddNode(tcStr, '#9', 'ValorCargaTributariaMunicipal', 1, 15, NrOcorrValorCargaTribMun,
                                       NFSe.ValorCargaTributariaMunicipal, ''));

  Result.AppendChild(AddNode(tcStr, '#9', 'PercentualCargaTributariaEstadual', 1, 5, NrOcorrPercCargaTribEst,
                                   NFSe.PercentualCargaTributariaEstadual, ''));

  Result.AppendChild(AddNode(tcStr, '#9', 'ValorCargaTributariaEstadual', 1, 15, NrOcorrValorCargaTribEst,
                                        NFSe.ValorCargaTributariaEstadual, ''));

  Result.AppendChild(AddNode(tcStr, '#9', 'OutrasInformacoes', 0, 255, NrOcorrOutrasInformacoes,
    StringReplace(NFSe.OutrasInformacoes, Opcoes.QuebraLinha,
           FpAOwner.ConfigGeral.QuebradeLinha, [rfReplaceAll]), DSC_OUTRASINF));

  Result.AppendChild(AddNode(tcStr, '#9', 'InformacoesComplementares', 0, 2000, NrOcorrInformacoesComplemetares,
    StringReplace(NFSe.InformacoesComplementares, Opcoes.QuebraLinha,
                      FpAOwner.ConfigGeral.QuebradeLinha, [rfReplaceAll]), ''));

  Result.AppendChild(AddNode(tcInt, '#9', 'TipoNota', 1, 3, NrOcorrTipoNota,
                                                            NFSe.TipoNota, ''));

  Result.AppendChild(AddNode(tcStr, '#9', 'SiglaUF', 2, 2, NrOcorrSiglaUF,
                                                             NFSe.SiglaUF, ''));

  if NFSe.Prestador.Endereco.CodigoMunicipio <> '' then
    Result.AppendChild(AddNode(tcStr, '#9', 'IdCidade', 7, 7, NrOcorrIdCidade,
                             NFSe.Prestador.Endereco.CodigoMunicipio, DSC_CMUN))
  else
    Result.AppendChild(AddNode(tcStr, '#9', 'IdCidade', 7, 7, NrOcorrIdCidade,
                                       NFSe.Servico.CodigoMunicipio, DSC_CMUN));

  Result.AppendChild(AddNode(tcInt, '#9', 'EspecieDocumento', 1, 3, NrOcorrEspDoc,
                                                    NFSe.EspecieDocumento, ''));

  Result.AppendChild(AddNode(tcInt, '#9', 'SerieTalonario', 1, 3, NrOcorrSerieTal,
                                                      NFSe.SerieTalonario, ''));

  Result.AppendChild(AddNode(tcInt, '#9', 'FormaPagamento', 1, 3, NrOcorrFormaPag,
                                                      NFSe.FormaPagamento, ''));

  Result.AppendChild(AddNode(tcInt, '#9', 'NumeroParcelas', 1, 3, NrOcorrNumParcelas,
                                                      NFSe.NumeroParcelas, ''));

  Result.AppendChild(AddNode(tcStr, '#9', 'Producao', 1, 1, NrOcorrProducao,
                               FpAOwner.SimNaoToStr(NFSe.Producao), DSC_TPAMB));

  Result.AppendChild(AddNode(tcDat, '#9', 'DataPagamento', 10, 10, NrOcorrDataPagamento,
                                                       NFSe.DataPagamento, ''));

  Result.AppendChild(GerarValoresServico);

  Result.AppendChild(GerarQuartos);
end;

function TNFSeW_Sintese204.GerarXMLIBSCBS(IBSCBS: TIBSCBSDPS): TACBrXmlNode;
var
  Referencias: TACBrXmlNode;
  I: Integer;
begin
  Result := CreateElement('IbsCbs');
  Result.AppendChild(GerarValoresIBSCBS);
  Result.AppendChild(AddNode(tcStr, '#1', 'CodigoIndicadorOperacao', 6, 6, 1,
    IBSCBS.cIndOp, ''));
  Result.AppendChild(AddNode(tcStr, '#2', 'TipoOperacao', 1, 1, 0,
    tpOperGovNFSeToStr(IBSCBS.tpOper), ''));
  if IBSCBS.gRefNFSe.Count > 0 then
  begin
    Referencias := CreateElement('NotasReferenciadas');
    for I := 0 to IBSCBS.gRefNFSe.Count - 1 do
      Referencias.AppendChild(AddNode(tcStr, '#3', 'ChaveNfse', 50, 50, 1,
        IBSCBS.gRefNFSe[I].refNFSe, ''));
    Result.AppendChild(Referencias);
  end;
  Result.AppendChild(AddNode(tcStr, '#4', 'CodigoGrupoCst', 3, 3, 1,
    CSTIBSCBSToStr(IBSCBS.valores.trib.gIBSCBS.CST), ''));
  Result.AppendChild(AddNode(tcStr, '#5', 'DescricaoGrupoCst', 1, 100, 1,
    IBSCBS.valores.trib.gIBSCBS.DescricaoCST, ''));
  Result.AppendChild(AddNode(tcStr, '#6', 'ItemCst', 6, 6, 1,
    IBSCBS.valores.trib.gIBSCBS.cClassTrib, ''));
  if (IBSCBS.imovel.cCIB <> '') or (IBSCBS.imovel.ender.CEP <> '') or
     (IBSCBS.imovel.ender.endExt.cEndPost <> '') then
    Result.AppendChild(GerarXMLImovel(IBSCBS.imovel));
end;

function TNFSeW_Sintese204.GerarValoresIBSCBS: TACBrXmlNode;
begin
  Result := CreateElement('ValoresIbsCbs');
  Result.AppendChild(AddNode(tcDe2, '#1', 'ValorBaseIbsCbs', 1, 15, 1,
    NFSe.infNFSe.IBSCBS.valores.vBC, ''));
  Result.AppendChild(GerarIBSEstadual);
  Result.AppendChild(GerarIBSMunicipal);
  Result.AppendChild(GerarCBS);
end;

function TNFSeW_Sintese204.GerarIBSEstadual: TACBrXmlNode;
begin
  Result := CreateElement('IbsEstadual');
  Result.AppendChild(AddNode(tcDe2, '#1', 'AliquotaIbsEstadual', 1, 7, 1,
    NFSe.infNFSe.IBSCBS.valores.uf.pIBSUF, ''));
  Result.AppendChild(AddNode(tcDe2, '#1', 'ReducaoAliquotaIbsEstadual', 1, 7, 0,
    NFSe.infNFSe.IBSCBS.valores.uf.pRedAliqUF, ''));
  Result.AppendChild(AddNode(tcDe2, '#1', 'AliquotaEfetivaIbsEstadual', 1, 7, 1,
    NFSe.infNFSe.IBSCBS.valores.uf.pAliqEfetUF, ''));
  Result.AppendChild(AddNode(tcDe2, '#1', 'ValorIbsEstadual', 1, 15, 1,
    NFSe.infNFSe.IBSCBS.totCIBS.gIBS.gIBSUFTot.vIBSUF, ''));
end;

function TNFSeW_Sintese204.GerarIBSMunicipal: TACBrXmlNode;
begin
  Result := CreateElement('IbsMunicipal');
  Result.AppendChild(AddNode(tcDe2, '#1', 'AliquotaIbsMunicipal', 1, 7, 1,
    NFSe.infNFSe.IBSCBS.valores.mun.pIBSMun, ''));
  Result.AppendChild(AddNode(tcDe2, '#1', 'ReducaoAliquotaIbsMunicipal', 1, 7, 0,
    NFSe.infNFSe.IBSCBS.valores.mun.pRedAliqMun, ''));
  Result.AppendChild(AddNode(tcDe2, '#1', 'AliquotaEfetivaIbsMunicipal', 1, 7, 1,
    NFSe.infNFSe.IBSCBS.valores.mun.pAliqEfetMun, ''));
  Result.AppendChild(AddNode(tcDe2, '#1', 'ValorIbsMunicipal', 1, 15, 1,
    NFSe.infNFSe.IBSCBS.totCIBS.gIBS.gIBSMunTot.vIBSMun, ''));
end;

function TNFSeW_Sintese204.GerarCBS: TACBrXmlNode;
begin
  Result := CreateElement('Cbs');
  Result.AppendChild(AddNode(tcDe2, '#1', 'AliquotaCbs', 1, 7, 1,
    NFSe.infNFSe.IBSCBS.valores.fed.pCBS, ''));
  Result.AppendChild(AddNode(tcDe2, '#1', 'ReducaoAliquotaCbs', 1, 7, 0,
    NFSe.infNFSe.IBSCBS.valores.fed.pRedAliqCBS, ''));
  Result.AppendChild(AddNode(tcDe2, '#1', 'AliquotaEfetivaCbs', 1, 7, 1,
    NFSe.infNFSe.IBSCBS.valores.fed.pAliqEfetCBS, ''));
  Result.AppendChild(AddNode(tcDe2, '#1', 'ValorCbs', 1, 15, 1,
    NFSe.infNFSe.IBSCBS.totCIBS.gCBS.vCBS, ''));
end;

function TNFSeW_Sintese204.GerarXMLImovel(Imovel: TDadosimovel): TACBrXmlNode;
var
  Endereco, Exterior: TACBrXmlNode;
begin
  Result := CreateElement('Imovel');
  Result.AppendChild(AddNode(tcStr, '#1', 'InscImobFisc', 1, 30, 0,
    Imovel.inscImobFisc, ''));
  if Imovel.cCIB <> '' then
    Result.AppendChild(AddNode(tcStr, '#2', 'CodigoCIB', 8, 8, 1, Imovel.cCIB, ''))
  else
  begin
    Endereco := CreateElement('End');
    if Imovel.ender.CEP <> '' then
      Endereco.AppendChild(AddNode(tcStr, '#3', 'CEP', 8, 8, 1, Imovel.ender.CEP, ''))
    else
    begin
      Exterior := CreateElement('EndEXT');
      Exterior.AppendChild(AddNode(tcStr, '#4', 'CodigoEndPost', 1, 11, 1,
        Imovel.ender.endExt.cEndPost, ''));
      Exterior.AppendChild(AddNode(tcStr, '#5', 'XCidade', 1, 60, 1,
        Imovel.ender.endExt.xCidade, ''));
      Exterior.AppendChild(AddNode(tcStr, '#6', 'XEstProvReg', 1, 60, 1,
        Imovel.ender.endExt.xEstProvReg, ''));
      Endereco.AppendChild(Exterior);
    end;
    Endereco.AppendChild(AddNode(tcStr, '#7', 'XLgr', 1, 255, 1, Imovel.ender.xLgr, ''));
    Endereco.AppendChild(AddNode(tcStr, '#8', 'Nro', 1, 60, 1, Imovel.ender.nro, ''));
    Endereco.AppendChild(AddNode(tcStr, '#9', 'XCpl', 1, 156, 0, Imovel.ender.xCpl, ''));
    Endereco.AppendChild(AddNode(tcStr, '#10', 'XBairro', 1, 60, 1, Imovel.ender.xBairro, ''));
    Result.AppendChild(Endereco);
  end;
end;

end.
