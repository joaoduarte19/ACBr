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

unit Keep.GravarJson;

interface

uses
  SysUtils,
  Classes,
  StrUtils,
  ACBrJSON,
  ACBrNFSeXClass,
  ACBrNFSeXGravarXml,
  ACBrNFSeXConversao;

type
  { TNFSeW_Keep }

  TNFSeW_Keep = class(TNFSeWClass)
  private
    function EhTomadorExterior: Boolean;
    function ObterDocumento(const ACpfCnpj, ANif: string): string;
  protected
    procedure Configuracao; override;

    function GerarTomador: TACBrJSONObject;
    function GerarDPS: TACBrJSONObject;
    function GerarDeducoes: TACBrJSONArray;

    procedure GerarIdentificacaoServico(AJson: TACBrJSONObject);
    procedure GerarLocalizacao(AJson: TACBrJSONObject);
    procedure GerarTributacaoValores(AJson: TACBrJSONObject);
    procedure GerarBeneficioMunicipalRps(AJson: TACBrJSONObject);
    procedure GerarDadosAdicionais(AJson: TACBrJSONObject);
    procedure GerarObraEventoEndereco(AJson: TACBrJSONObject);
    procedure GerarEnderecoServico(AJson: TACBrJSONObject; AEndereco: TEndereco);
    procedure GerarInformacoesAdicionais(AJson: TACBrJSONObject);
  public
    function GerarXml: Boolean; override;
  end;

implementation

uses
  ACBrUtil.Strings,
  ACBrDFeUtil,
  ACBrConsts;

//==============================================================================
// Essa unit tem por finalidade exclusiva gerar o Json do RPS do provedor:
//     Keep
//
// O Json gerado possui dois objetos:
//   "tomador": corpo enviado para o endpoint POST /tomadores
//   "dps"    : corpo enviado para o endpoint POST /nfse
// A API exige que o tomador esteja cadastrado antes da emissao da NFS-e, por
// isso o provedor envia primeiro o tomador e depois a DPS.
//==============================================================================

{ TNFSeW_Keep }

procedure TNFSeW_Keep.Configuracao;
begin
  inherited Configuracao;

end;

function TNFSeW_Keep.GerarXml: Boolean;
var
  AJson: TACBrJSONObject;
begin
  Configuracao;

  Opcoes.QuebraLinha := FpAOwner.ConfigGeral.QuebradeLinha;

  ListaDeAlertas.Clear;

  FDocument.Clear();

  FConteudoTxt.Clear;

  {$IFDEF FPC}
  FConteudoTxt.LineBreak := CRLF;
  {$ELSE}
    {$IFDEF DELPHI2006_UP}
    FConteudoTxt.LineBreak := CRLF;
    {$ENDIF}
  {$ENDIF}

  AJson := TACBrJSONObject.Create;
  try
    AJson.AddPair('tomador', GerarTomador)
         .AddPair('dps', GerarDPS);

    FConteudoTxt.Text := AJson.ToJSON;
  finally
    AJson.Free;
  end;

  Result := True;
end;

function TNFSeW_Keep.EhTomadorExterior: Boolean;
begin
  Result := (NFSe.Tomador.Endereco.CodigoPais > 0) and
            (NFSe.Tomador.Endereco.CodigoPais <> 1058);
end;

function TNFSeW_Keep.ObterDocumento(const ACpfCnpj, ANif: string): string;
begin
  if ANif <> '' then
    Result := Trim(ANif)
  else
    Result := RemoverLiteralChave(ACpfCnpj);
end;

function TNFSeW_Keep.GerarTomador: TACBrJSONObject;
var
  xContato: string;
begin
  Result := TACBrJSONObject.Create;

  with NFSe.Tomador do
  begin
    Result.AddPair('razao_social', RazaoSocial)
          .AddPair('fantasia', NomeFantasia, False);

    if IdentificacaoTomador.Nif <> '' then
      Result.AddPair('nif', IdentificacaoTomador.Nif)
    else
    if IdentificacaoTomador.CpfCnpj <> '' then
      Result.AddPair('cpf_cnpj', RemoverLiteralChave(IdentificacaoTomador.CpfCnpj))
    else
      Result.AddPair('nao_nif',
                     StrToIntDef(NaoNIFToStr(IdentificacaoTomador.cNaoNIF), 0));

    xContato := OnlyNumber(Contato.DDD + Contato.Telefone);

    Result.AddPair('email', Contato.Email, False)
          .AddPair('contato', Copy(xContato, 1, 20), False)
          .AddPair('cep', OnlyNumber(Endereco.CEP), False)
          .AddPair('endereco', Endereco.Endereco, False)
          .AddPair('numero', Endereco.Numero, False)
          .AddPair('bairro', Endereco.Bairro, False)
          .AddPair('complemento', Endereco.Complemento, False)
          .AddPair('ie', IdentificacaoTomador.InscricaoEstadual, False)
          .AddPair('im', IdentificacaoTomador.InscricaoMunicipal, False)
          .AddPair('caepf', OnlyNumber(IdentificacaoTomador.CAEPF), False);

    if EhTomadorExterior then
    begin
      Result.AddPair('pais', Endereco.xPais, False)
            .AddPair('exterior_cidade', Endereco.xMunicipio, False)
            .AddPair('exterior_provincia', Endereco.UF, False);
    end
    else
    begin
      // A API espera o codigo IBGE do municipio e nao o nome da cidade
      Result.AddPair('pais', 'Brasil')
            .AddPair('cidade', StrToIntDef(Endereco.CodigoMunicipio, 0), False);
    end;
  end;
end;

function TNFSeW_Keep.GerarDPS: TACBrJSONObject;
begin
  Result := TACBrJSONObject.Create;

  GerarIdentificacaoServico(Result);
  GerarLocalizacao(Result);
  GerarTributacaoValores(Result);
  GerarBeneficioMunicipalRps(Result);
  GerarDadosAdicionais(Result);
  GerarObraEventoEndereco(Result);
  GerarInformacoesAdicionais(Result);

  if NFSe.Servico.Valores.DocDeducao.Count > 0 then
    Result.AddPair('deducoes', GerarDeducoes);
end;

procedure TNFSeW_Keep.GerarIdentificacaoServico(AJson: TACBrJSONObject);
var
  Competencia: TDateTime;
begin
  Competencia := NFSe.Competencia;

  if Competencia = 0 then
    Competencia := NFSe.DataEmissao;

  AJson.AddPair('documento_tomador',
                ObterDocumento(NFSe.Tomador.IdentificacaoTomador.CpfCnpj,
                               NFSe.Tomador.IdentificacaoTomador.Nif))
       .AddPair('competencia', FormatDateTime('yyyy-mm', Competencia))
       .AddPair('dps_emitente', StrToIntDef(tpEmitToStr(NFSe.tpEmit), 1))
       .AddPair('documento_intermediario',
                ObterDocumento(NFSe.Intermediario.Identificacao.CpfCnpj,
                               NFSe.Intermediario.Identificacao.Nif), False)
       .AddPair('item_servico_nacional',
                OnlyNumber(NFSe.Servico.ItemListaServico))
       .AddPair('item_servico_municipal',
                OnlyNumber(NFSe.Servico.CodigoTributacaoMunicipio), False)
       .AddPair('nbs', NFSe.Servico.CodigoNBS, False);
end;

procedure TNFSeW_Keep.GerarLocalizacao(AJson: TACBrJSONObject);
var
  cCidade, cIncidencia: Integer;
begin
  // Os campos uf, uf_gerador e uf_incidencia nao sao utilizados pela API
  cCidade := StrToIntDef(NFSe.Servico.CodigoMunicipio, 0);

  if cCidade = 0 then
    cCidade := StrToIntDef(NFSe.Prestador.Endereco.CodigoMunicipio, 0);

  cIncidencia := NFSe.Servico.MunicipioIncidencia;

  if cIncidencia = 0 then
    cIncidencia := cCidade;

  AJson.AddPair('cidade', cCidade)
       .AddPair('cidade_gerador', cCidade)
       .AddPair('cidade_incidencia', cIncidencia);
end;

procedure TNFSeW_Keep.GerarTributacaoValores(AJson: TACBrJSONObject);
begin
  with NFSe.Servico.Valores do
  begin
    AJson.AddPair('trib_issqn',
                  StrToIntDef(tribISSQNToStr(tribMun.tribISSQN), 1));

    if tribMun.nProcesso <> '' then
      AJson.AddPair('exig_susp_tipo', StrToIntDef(tpSuspToStr(tribMun.tpSusp), 0), False)
           .AddPair('exig_susp_numero_processo', tribMun.nProcesso);

    if tribMun.tribISSQN = tiImunidade then
      AJson.AddPair('tipo_imunidade',
                    StrToIntDef(tpImunidadeToStr(tribMun.tpImunidade), 0));

    AJson.AddPair('trib_aliquota', tribMun.pAliq, False)
         .AddPair('tipo_retencao',
                  StrToIntDef(tpRetISSQNToStr(tribMun.tpRetISSQN), 1))
         .AddPair('valor_servico', ValorServicos)
         .AddPair('valor_deducoes', ValorDeducoes, False)
         .AddPair('base_calculo', BaseCalculo)
         .AddPair('valor_iss', ValorIss)
         .AddPair('aliquota', Aliquota)
         .AddPair('valor_inss', ValorInss, False)
         .AddPair('valor_irrf', ValorIr, False)
         .AddPair('valor_csll', ValorCsll, False)
         .AddPair('valor_cofins', ValorCofins, False)
         .AddPair('valor_pis', ValorPis, False)
         .AddPair('outras_retencoes', OutrasRetencoes, False)
         .AddPair('desconto_condicionado', DescontoCondicionado, False)
         .AddPair('desconto_incondicionado', DescontoIncondicionado, False);
  end;
end;

procedure TNFSeW_Keep.GerarBeneficioMunicipalRps(AJson: TACBrJSONObject);
var
  DataRps: TDateTime;
begin
  with NFSe.Servico.Valores.tribMun do
  begin
    if tpBM <> tbNenhum then
      AJson.AddPair('bm_tipo', StrToIntDef(tpBMToStr(tpBM), 0))
           .AddPair('bm_valor', vRedBCBM, False)
           .AddPair('bm_percentual', pRedBCBM, False)
           .AddPair('bm_numero', nBM, False);
  end;

  DataRps := NFSe.DataEmissaoRps;

  if DataRps = 0 then
    DataRps := NFSe.DataEmissao;

  AJson.AddPair('rps_tipo',
                StrToIntDef(FpAOwner.TipoRPSToStr(NFSe.IdentificacaoRps.Tipo), 1))
       .AddPair('rps_numero', NFSe.IdentificacaoRps.Numero)
       .AddPair('rps_serie', NFSe.IdentificacaoRps.Serie, False)
       .AddPair('rps_emissao', FormatDateTime('yyyy-mm-dd hh:nn:ss', DataRps));
end;

procedure TNFSeW_Keep.GerarDadosAdicionais(AJson: TACBrJSONObject);
begin
  with NFSe.Servico.comExt do
  begin
    if tpMoeda > 0 then
      AJson.AddPair('modo_prestacao', StrToIntDef(mdPrestacaoToStr(mdPrestacao), 0))
           .AddPair('vinculo_prestacao', StrToIntDef(vincPrestToStr(vincPrest), 0))
           .AddPair('tipo_moeda', FormatFloat('000', tpMoeda))
           .AddPair('valor_serv_moeda', vServMoeda)
           .AddPair('mec_afcomexp', mecAFComexPToStr(mecAFComexP))
           .AddPair('mec_afcomext', mecAFComexTToStr(mecAFComexT))
           .AddPair('mov_temp_bens', StrToIntDef(MovTempBensToStr(movTempBens), 0))
           .AddPair('mdic', mdic);
  end;

  with NFSe.Servico.Locacao do
  begin
    if extensao <> '' then
      AJson.AddPair('isadppu_categoria', StrToIntDef(categToStr(categ), 0))
           .AddPair('isadppu_objeto', StrToIntDef(objetoToStr(objeto), 0));
  end;
end;

procedure TNFSeW_Keep.GerarObraEventoEndereco(AJson: TACBrJSONObject);
begin
  with NFSe.ConstrucaoCivil do
  begin
    AJson.AddPair('obra_codigo', CodigoObra, False);

    if Cib <> '' then
      AJson.AddPair('obra_cib', Cib);
  end;

  with NFSe.Servico.Evento do
  begin
    if xNome <> '' then
    begin
      AJson.AddPair('evento_nome', xNome)
           .AddPairISODate('evento_data_inicio', dtIni, False)
           .AddPairISODate('evento_data_fim', dtFim, False)
           .AddPair('evento_id', idAtvEvt, False);
    end;
  end;

  // Endereco da prestacao: do evento (quando nao informado o seu ID) ou da obra
  // (quando nao informado o codigo ou o CIB)
  if (NFSe.Servico.Evento.xNome <> '') and (NFSe.Servico.Evento.idAtvEvt = '') then
    GerarEnderecoServico(AJson, NFSe.Servico.Evento.Endereco)
  else
  if (NFSe.ConstrucaoCivil.CodigoObra = '') and (NFSe.ConstrucaoCivil.Cib <> '') and
     (NFSe.ConstrucaoCivil.Endereco.Endereco <> '') then
    GerarEnderecoServico(AJson, NFSe.ConstrucaoCivil.Endereco);
end;

procedure TNFSeW_Keep.GerarEnderecoServico(AJson: TACBrJSONObject;
  AEndereco: TEndereco);
begin
  if (AEndereco.CodigoPais = 0) or (AEndereco.CodigoPais = 1058) then
    AJson.AddPair('servico_cep', OnlyNumber(AEndereco.CEP), False)
  else
    AJson.AddPair('servico_cep_exterior', AEndereco.CEP, False)
         .AddPair('servico_cidade_exterior', AEndereco.xMunicipio, False)
         .AddPair('servico_provincia_exterior', AEndereco.UF, False);

  AJson.AddPair('servico_logradouro', AEndereco.Endereco, False)
       .AddPair('servico_numero', AEndereco.Numero, False)
       .AddPair('servico_complemento', AEndereco.Complemento, False)
       .AddPair('servico_bairro', AEndereco.Bairro, False);
end;

procedure TNFSeW_Keep.GerarInformacoesAdicionais(AJson: TACBrJSONObject);
var
  xInfComp: string;
begin
  xInfComp := NFSe.Servico.infoCompl.xInfComp;

  if xInfComp = '' then
    xInfComp := NFSe.OutrasInformacoes;

  AJson.AddPair('descricao_servicos', NFSe.Servico.Discriminacao)
       .AddPair('documento_tecnico', NFSe.Servico.infoCompl.idDocTec, False)
       .AddPair('informacoes_complementares', xInfComp, False);
end;

function TNFSeW_Keep.GerarDeducoes: TACBrJSONArray;
var
  i: Integer;
  jDeducao: TACBrJSONObject;
  xChave: string;
begin
  Result := TACBrJSONArray.Create;

  for i := 0 to NFSe.Servico.Valores.DocDeducao.Count - 1 do
  begin
    with NFSe.Servico.Valores.DocDeducao.Items[i] do
    begin
      xChave := chNFSe;

      if xChave = '' then
        xChave := chNFe;

      jDeducao := TACBrJSONObject.Create;

      jDeducao.AddPair('documento_fornecedor',
                       ObterDocumento(fornec.Identificacao.CpfCnpj,
                                      fornec.Identificacao.Nif), False)
              .AddPair('tipo_documento', StrToIntDef(FpAOwner.tpDedRedToStr(tpDedRed), 0))
              .AddPair('nota_chave', xChave, False)
              .AddPair('valor_deducao', vDeducaoReducao)
              .AddPair('valor_dedutivel', vDedutivelRedutivel)
              .AddPairISODate('data_emissao_doc', dtEmiDoc, False);

      Result.AddElementJSON(jDeducao);
    end;
  end;
end;

end.
