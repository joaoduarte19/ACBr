{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: João Duarte                                     }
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

unit Keep.LerJson;

interface

uses
  SysUtils, Classes, StrUtils,
  ACBrUtil.Base, ACBrUtil.Strings,
  ACBrXmlBase, ACBrNFSeXClass,
  ACBrNFSeXConversao, ACBrNFSeXLerXml, ACBrJSON;

type
  { Provedor com layout proprio }
  { TNFSeR_Keep }

  TNFSeR_Keep = class(TNFSeRClass)
  protected
    procedure LerTomador(aJson: TACBrJSONObject);
    procedure LerDPS(aJson: TACBrJSONObject);
    procedure LerValores(aJson: TACBrJSONObject);
    procedure LerDeducoes(aJson: TACBrJSONObject);
    procedure LerNFSe(aJson: TACBrJSONObject);
  public
    function LerXml: Boolean; override;
  end;

implementation

uses
  ACBrUtil.DateTime,
  ACBrUtil.XMLHTML;

//==============================================================================
// Essa unit tem por finalidade exclusiva ler o Json do provedor:
//     Keep
//
// Json do RPS: {"tomador": {...}, "dps": {...}}
// Json da NFSe: o Json do RPS acrescido do objeto "nfse" retornado pela API
//               {"tomador": {...}, "dps": {...}, "nfse": {...}}
// Tambem e aceito apenas o retorno da API: {"codigo": 200, "nfse": {...}}
//==============================================================================

{ TNFSeR_Keep }

function TNFSeR_Keep.LerXml: Boolean;
var
  jsRet: TACBrJSONObject;
begin
  if EstaVazio(Arquivo) then
    raise Exception.Create('Arquivo Json não carregado.');

  Result := False;
  jsRet := TACBrJSONObject.Parse(RemoverDeclaracaoXml(Arquivo));

  try
    if Assigned(jsRet.AsJSONObject['nfse']) then
      tpXML := txmlNFSe
    else
      tpXML := txmlRPS;

    if Assigned(jsRet.AsJSONObject['tomador']) then
    begin
      LerTomador(jsRet.AsJSONObject['tomador']);
      Result := True;
    end;

    if Assigned(jsRet.AsJSONObject['dps']) then
    begin
      LerDPS(jsRet.AsJSONObject['dps']);
      Result := True;
    end;

    if tpXML = txmlNFSe then
    begin
      LerNFSe(jsRet.AsJSONObject['nfse']);
      Result := True;
    end;
  finally
    jsRet.Free;
  end;

  VerificarSeConteudoEhLista(NFSe.Servico.Discriminacao);
end;

procedure TNFSeR_Keep.LerTomador(aJson: TACBrJSONObject);
var
  Ok: Boolean;
  xUF: string;
begin
  with NFSe.Tomador do
  begin
    RazaoSocial := aJson.AsString['razao_social'];
    NomeFantasia := aJson.AsString['fantasia'];

    IdentificacaoTomador.CpfCnpj := aJson.AsString['cpf_cnpj'];
    IdentificacaoTomador.Nif := aJson.AsString['nif'];

    if aJson.ValueExists('nao_nif') then
      IdentificacaoTomador.cNaoNIF := StrToNaoNIF(Ok, aJson.AsString['nao_nif']);

    IdentificacaoTomador.InscricaoEstadual := aJson.AsString['ie'];
    IdentificacaoTomador.InscricaoMunicipal := aJson.AsString['im'];
    IdentificacaoTomador.CAEPF := aJson.AsString['caepf'];

    Contato.Email := aJson.AsString['email'];
    Contato.Telefone := aJson.AsString['contato'];

    Endereco.CEP := aJson.AsString['cep'];
    Endereco.Endereco := aJson.AsString['endereco'];
    Endereco.Numero := aJson.AsString['numero'];
    Endereco.Bairro := aJson.AsString['bairro'];
    Endereco.Complemento := aJson.AsString['complemento'];
    Endereco.xPais := aJson.AsString['pais'];

    if aJson.AsString['cidade'] <> '' then
    begin
      Endereco.CodigoMunicipio := aJson.AsString['cidade'];
      Endereco.xMunicipio := ObterNomeMunicipioUF(
                             StrToIntDef(Endereco.CodigoMunicipio, 0), xUF);
      Endereco.UF := xUF;
    end
    else
    begin
      Endereco.xMunicipio := aJson.AsString['exterior_cidade'];
      Endereco.UF := aJson.AsString['exterior_provincia'];
    end;
  end;
end;

procedure TNFSeR_Keep.LerDPS(aJson: TACBrJSONObject);
var
  Ok: Boolean;
  xCompetencia: string;
begin
  with NFSe do
  begin
    xCompetencia := aJson.AsString['competencia'];

    if Length(xCompetencia) >= 7 then
      Competencia := EncodeDate(StrToIntDef(Copy(xCompetencia, 1, 4), 1900),
                                StrToIntDef(Copy(xCompetencia, 6, 2), 1), 1);

    if aJson.ValueExists('dps_emitente') then
      tpEmit := StrTotpEmit(Ok, aJson.AsString['dps_emitente']);

    Intermediario.Identificacao.CpfCnpj := aJson.AsString['documento_intermediario'];

    Servico.ItemListaServico := aJson.AsString['item_servico_nacional'];
    Servico.xItemListaServico := ItemListaServicoDescricao(Servico.ItemListaServico);
    Servico.CodigoTributacaoMunicipio := aJson.AsString['item_servico_municipal'];
    Servico.CodigoNBS := aJson.AsString['nbs'];

    Servico.CodigoMunicipio := aJson.AsString['cidade'];
    Servico.MunicipioIncidencia := StrToIntDef(aJson.AsString['cidade_incidencia'], 0);

    IdentificacaoRps.Numero := aJson.AsString['rps_numero'];
    IdentificacaoRps.Serie := aJson.AsString['rps_serie'];
    DataEmissaoRps := StringToDateTimeDef(aJson.AsString['rps_emissao'], 0,
                                          'yyyy-mm-dd hh:nn:ss');

    Servico.Discriminacao := aJson.AsString['descricao_servicos'];
    Servico.infoCompl.idDocTec := aJson.AsString['documento_tecnico'];
    Servico.infoCompl.xInfComp := aJson.AsString['informacoes_complementares'];
    OutrasInformacoes := Servico.infoCompl.xInfComp;

    ConstrucaoCivil.CodigoObra := aJson.AsString['obra_codigo'];
    ConstrucaoCivil.Cib := StrToIntDef(aJson.AsString['obra_cib'], 0);

    Servico.Evento.xNome := aJson.AsString['evento_nome'];
    Servico.Evento.dtIni := aJson.AsISODate['evento_data_inicio'];
    Servico.Evento.dtFim := aJson.AsISODate['evento_data_fim'];
    Servico.Evento.idAtvEvt := aJson.AsString['evento_id'];
  end;

  LerValores(aJson);
  LerDeducoes(aJson);
end;

procedure TNFSeR_Keep.LerValores(aJson: TACBrJSONObject);
var
  Ok: Boolean;
begin
  with NFSe.Servico.Valores do
  begin
    if aJson.ValueExists('trib_issqn') then
      tribMun.tribISSQN := StrTotribISSQN(Ok, aJson.AsString['trib_issqn']);

    if aJson.ValueExists('exig_susp_tipo') then
      tribMun.tpSusp := StrTotpSusp(Ok, aJson.AsString['exig_susp_tipo']);

    tribMun.nProcesso := aJson.AsString['exig_susp_numero_processo'];

    if aJson.ValueExists('tipo_imunidade') then
      tribMun.tpImunidade := StrTotpImunidade(Ok, aJson.AsString['tipo_imunidade']);

    tribMun.pAliq := aJson.AsFloat['trib_aliquota'];

    if aJson.ValueExists('tipo_retencao') then
      tribMun.tpRetISSQN := StrTotpRetISSQN(Ok, aJson.AsString['tipo_retencao']);

    if tribMun.tpRetISSQN = trNaoRetido then
      IssRetido := stNormal
    else
      IssRetido := stRetencao;

    if aJson.ValueExists('bm_tipo') then
      tribMun.tpBM := StrTotpBM(Ok, aJson.AsString['bm_tipo']);

    tribMun.vRedBCBM := aJson.AsFloat['bm_valor'];
    tribMun.pRedBCBM := aJson.AsFloat['bm_percentual'];
    tribMun.nBM := aJson.AsString['bm_numero'];

    ValorServicos := aJson.AsFloat['valor_servico'];
    ValorDeducoes := aJson.AsFloat['valor_deducoes'];
    BaseCalculo := aJson.AsFloat['base_calculo'];
    ValorIss := aJson.AsFloat['valor_iss'];
    Aliquota := aJson.AsFloat['aliquota'];
    ValorInss := aJson.AsFloat['valor_inss'];
    ValorIr := aJson.AsFloat['valor_irrf'];
    ValorCsll := aJson.AsFloat['valor_csll'];
    ValorCofins := aJson.AsFloat['valor_cofins'];
    ValorPis := aJson.AsFloat['valor_pis'];
    OutrasRetencoes := aJson.AsFloat['outras_retencoes'];
    DescontoCondicionado := aJson.AsFloat['desconto_condicionado'];
    DescontoIncondicionado := aJson.AsFloat['desconto_incondicionado'];

    if IssRetido = stRetencao then
      ValorIssRetido := ValorIss
    else
      ValorIssRetido := 0;

    RetencoesFederais := ValorPis + ValorCofins + ValorInss + ValorIr + ValorCsll;

    ValorLiquidoNfse := ValorServicos - (RetencoesFederais + OutrasRetencoes +
      ValorIssRetido + DescontoCondicionado + DescontoIncondicionado);

    ValorTotalNotaFiscal := ValorServicos - DescontoCondicionado -
                            DescontoIncondicionado;
  end;
end;

procedure TNFSeR_Keep.LerDeducoes(aJson: TACBrJSONObject);
var
  jsArray: TACBrJSONArray;
  jsDeducao: TACBrJSONObject;
  i: Integer;
  Ok: Boolean;
begin
  jsArray := aJson.AsJSONArray['deducoes'];

  if not Assigned(jsArray) then Exit;

  for i := 0 to jsArray.Count - 1 do
  begin
    jsDeducao := jsArray.ItemAsJSONObject[i];

    with NFSe.Servico.Valores.DocDeducao.New do
    begin
      fornec.Identificacao.CpfCnpj := jsDeducao.AsString['documento_fornecedor'];
      tpDedRed := FpAOwner.StrTotpDedRed(Ok, jsDeducao.AsString['tipo_documento']);
      chNFSe := jsDeducao.AsString['nota_chave'];
      vDeducaoReducao := jsDeducao.AsFloat['valor_deducao'];
      vDedutivelRedutivel := jsDeducao.AsFloat['valor_dedutivel'];
      dtEmiDoc := jsDeducao.AsISODate['data_emissao_doc'];
    end;
  end;
end;

procedure TNFSeR_Keep.LerNFSe(aJson: TACBrJSONObject);
var
  xCompetencia: string;
begin
  with NFSe do
  begin
    Numero := aJson.AsString['numero'];
    ChaveAcesso := aJson.AsString['chave'];
    CodigoVerificacao := aJson.AsString['codigo_verificacao'];
    DataEmissao := StringToDateTimeDef(aJson.AsString['emissao'], 0,
                                       'yyyy-mm-dd hh:nn:ss');

    xCompetencia := aJson.AsString['competencia'];

    if Length(xCompetencia) >= 7 then
      Competencia := EncodeDate(StrToIntDef(Copy(xCompetencia, 1, 4), 1900),
                                StrToIntDef(Copy(xCompetencia, 6, 2), 1), 1);

    // status: 1 = Emitida, 2 = Cancelada
    Situacao := StrToIntDef(aJson.AsString['status'], 0);

    if Situacao = 2 then
      SituacaoNfse := snCancelado
    else
      SituacaoNfse := snNormal;
  end;
end;

end.
