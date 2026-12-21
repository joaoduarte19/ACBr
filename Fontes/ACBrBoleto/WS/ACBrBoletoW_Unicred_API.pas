{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interacao com equipa- }
{ mentos de Automacao Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo:  Victor H Gonzales - Pandaaa                    }
{                                                                              }
{  Voce pode obter a ultima versao desse arquivo na pagina do  Projeto ACBr    }
{ Componentes localizado em      http://www.sourceforge.net/projects/acbr      }
{                                                                              }
{  Esta biblioteca e software livre; voce pode redistribui-la e/ou modifica-la }
{ sob os termos da Licenca Publica Geral Menor do GNU conforme publicada pela  }
{ Free Software Foundation; tanto a versao 2.1 da Licenca, ou (a seu criterio) }
{ qualquer versao posterior.                                                   }
{                                                                              }
{  Esta biblioteca e distribuida na expectativa de que seja util, porem, SEM   }
{ NENHUMA GARANTIA; nem mesmo a garantia implicita de COMERCIABILIDADE OU      }
{ ADEQUACAO A UMA FINALIDADE ESPECIFICA. Consulte a Licenca Publica Geral Menor}
{ do GNU para mais detalhes. (Arquivo LICENCA.TXT ou LICENSE.TXT)              }
{                                                                              }
{  Voce deve ter recebido uma copia da Licenca Publica Geral Menor do GNU junto}
{ com esta biblioteca; se nao, escreva para a Free Software Foundation, Inc.,  }
{ no endereco 59 Temple Street, Suite 330, Boston, MA 02111-1307 USA.          }
{ Voce tambem pode obter uma copia da licenca em:                              }
{ http://www.opensource.org/licenses/lgpl-license.php                          }
{                                                                              }
{ Daniel Simoes de Almeida - daniel@projetoacbr.com.br - www.projetoacbr.com.br}
{       Rua Coronel Aureliano de Camargo, 963 - Tatui - SP - 18270-170         }
{******************************************************************************}

{$I ACBr.inc}

// Unicred - Cobranca Online (Titulos de Cobranca) v2 - API REST
//
// Configuracao esperada no componente:
//   Cedente.CedenteWS.ClientID     -> nomeUsuario (autenticacao)
//   Cedente.CedenteWS.ClientSecret -> senha (autenticacao)
//   Cedente.CedenteWS.KeyUser      -> apiKey (header em todas as chamadas)
//   Cedente.Agencia                -> header "cooperativa"
//   Cedente.CodigoCedente          -> idBeneficiario (UUID enviado pela Unicred)
//   Cedente.Modalidade             -> beneficiarioVariacaoCarteira (numerico, obrigatorio)
//
// Referencia: manuais Unicred 09/2025 (Emissao, Consulta e PDF de Titulos - API V2).
// O idBeneficiario e as credenciais vem na planilha de homologacao/producao;
// a apiKey e o access token da aplicacao no Portal API.
//
// O registro do titulo e assincrono (CIP): a inclusao devolve apenas o
// id_titulo, gravado em Titulo.NossoNumeroCorrespondente. Linha digitavel,
// codigo de barras, nosso numero e QR Code PIX vem na consulta (tpConsultaDetalhe),
// que retorna HTTP 202 enquanto o titulo esta em processamento.
// As instrucoes (tpAltera/tpBaixa) devolvem 201 com codigoInstrucao; o
// resultado final vem por webhook ou CNAB de retorno.
//
// Justificativa da baixa (POST .../baixa):
//   OcorrenciaOriginal.Tipo = toRemessaBaixaporPagtoDiretoCedente
//                       -> RECEBIDO, com valorRecebido = Titulo.ValorPago
//   Operacao tpCancelar -> NAO_RECEBIDO
//   Operacao tpBaixa    -> NAO_INFORMADO

unit ACBrBoletoW_Unicred_API;

interface

uses
  Classes,
  SysUtils,
  ACBrBoletoWS,
  ACBrBoletoWS.Rest,
  ACBrBoletoConversao,
  ACBrBoleto,
  ACBrJSON;

type

  { TBoletoW_Unicred_API }

  TBoletoW_Unicred_API = class(TBoletoWSREST)
  private
    function DataUnicred(const AValue: TDateTime): String;
    function IdBeneficiario: String;
    function IdTitulo: String;
    function PathInstrucaoAlteracao: String;

    procedure ValidarVencimento(const AVencimento: TDateTime; const AValidarDataAtual: Boolean);
    procedure ValidarProtestoNegativacao;

    procedure GerarPagador(AJson: TACBrJSONObject);
    procedure GerarJuros(AJson: TACBrJSONObject);
    procedure GerarMulta(AJson: TACBrJSONObject);
    procedure GerarDesconto(AJson: TACBrJSONObject);
    procedure GerarProtesto(AJson: TACBrJSONObject);
    procedure GerarNegativacao(AJson: TACBrJSONObject);
    procedure GerarMensagens(AJson: TACBrJSONObject);

    procedure RequisicaoInclui;
    procedure RequisicaoAltera;
    procedure RequisicaoBaixa;
  protected
    procedure DefinirURL; override;
    procedure DefinirContentType; override;
    procedure GerarHeader; override;
    procedure GerarDados; override;
    procedure DefinirAuthorization; override;
    function GerarTokenAutenticacao: String; override;
    procedure DefinirParamOAuth; override;
  public
    constructor Create(ABoletoWS: TBoletoWS); override;
  end;

const
  C_UNICRED_URL_PROD       = 'https://api.e-unicred.com.br/cobranca/v2';
  C_UNICRED_URL_HOM        = 'https://api.e-unicred.com.br/homolog/cobranca/v2';
  C_UNICRED_URL_OAUTH_PROD = 'https://api.e-unicred.com.br/oauth2/v2/grant-token';
  C_UNICRED_URL_OAUTH_HOM  = 'https://api.e-unicred.com.br/homolog/oauth2/v2/grant-token';

  C_UNICRED_CONTENT_TYPE   = 'application/json';
  C_UNICRED_ACCEPT         = 'application/json';

  C_UNICRED_JUSTIFICATIVA  = 'SOLICITACAO DO BENEFICIARIO';

implementation

uses
  ACBrUtil.Base,
  ACBrUtil.Strings,
  ACBrUtil.DateTime,
  DateUtils,
  ACBrBoletoWS.Rest.OAuth;

{ TBoletoW_Unicred_API }

constructor TBoletoW_Unicred_API.Create(ABoletoWS: TBoletoWS);
begin
  inherited Create(ABoletoWS);

  FPAccept := C_UNICRED_ACCEPT;

  if Assigned(OAuth) then
  begin
    OAuth.URL.URLProducao    := C_UNICRED_URL_OAUTH_PROD;
    OAuth.URL.URLHomologacao := C_UNICRED_URL_OAUTH_HOM;
    OAuth.Payload            := True;
  end;
end;

function TBoletoW_Unicred_API.DataUnicred(const AValue: TDateTime): String;
begin
  Result := FormatDateBr(AValue, 'YYYY-MM-DD');
end;

function TBoletoW_Unicred_API.IdBeneficiario: String;
begin
  Result := Trim(Boleto.Cedente.CodigoCedente);
  if Result = '' then
    raise EACBrBoletoWSException.Create(ClassName +
      ': Informe o idBeneficiario (UUID fornecido pela Unicred) em Cedente.CodigoCedente');
end;

function TBoletoW_Unicred_API.IdTitulo: String;
begin
  Result := '';
  if Assigned(ATitulo) then
    Result := Trim(ATitulo.NossoNumeroCorrespondente);

  if Result = '' then
    raise EACBrBoletoWSException.Create(ClassName +
      ': Informe o id do titulo (id_titulo devolvido na inclusao) em Titulo.NossoNumeroCorrespondente');
end;

function TBoletoW_Unicred_API.PathInstrucaoAlteracao: String;
begin
  case ATitulo.OcorrenciaOriginal.Tipo of
    toRemessaAlterarVencimento:
      Result := '/alteracao-vencimento';

    toRemessaConcederAbatimento,
    toRemessaAlterarValorAbatimento:
      Result := '/concessao-abatimento';

    toRemessaCancelarAbatimento:
      Result := '/cancelamento-concessao-abatimento';

    toRemessaProtestar,
    toRemessaNaoProtestar,
    toRemessaCancelarInstrucaoProtesto:
      Result := '/protesto-automatico';

    toRemessaPedidoNegativacao,
    toRemessaNegativacaoSemProtesto,
    toRemessaExcluirNegativacaoBaixar,
    toRemessaExcluirNegativacaoSerasaBaixar:
      Result := '/negativacao-automatica';
  else
    raise EACBrBoletoWSException.Create(ClassName +
      ': Instrucao de alteracao nao suportada pela API Unicred. Use em OcorrenciaOriginal.Tipo: ' +
      'toRemessaAlterarVencimento, toRemessaConcederAbatimento, toRemessaCancelarAbatimento, ' +
      'toRemessaProtestar, toRemessaNaoProtestar, toRemessaPedidoNegativacao ou ' +
      'toRemessaExcluirNegativacaoBaixar');
  end;
end;

procedure TBoletoW_Unicred_API.ValidarVencimento(const AVencimento: TDateTime;
  const AValidarDataAtual: Boolean);
var
  LDataBase: TDateTime;
begin
  if AVencimento <= 0 then
    raise EACBrBoletoWSException.Create(ClassName + ': Informe Titulo.Vencimento');

  // Erro 16 da Unicred (vencimento menor que hoje) na alteracao de vencimento
  if AValidarDataAtual and (Trunc(AVencimento) < Trunc(Date)) then
    raise EACBrBoletoWSException.Create(ClassName +
      ': Vencimento nao pode ser anterior a data atual');

  // Limite da Unicred: ate 10 anos a partir da emissao
  LDataBase := ATitulo.DataDocumento;
  if LDataBase <= 0 then
    LDataBase := Date;
  if Trunc(AVencimento) > Trunc(IncYear(LDataBase, 10)) then
    raise EACBrBoletoWSException.Create(ClassName +
      ': Vencimento nao pode ultrapassar 10 anos da data de emissao');
end;

procedure TBoletoW_Unicred_API.ValidarProtestoNegativacao;
begin
  if (ATitulo.DiasDeProtesto > 0) and (ATitulo.DiasDeNegativacao > 0) then
    raise EACBrBoletoWSException.Create(ClassName +
      ': A Unicred nao permite protesto e negativacao no mesmo titulo (erro N16). ' +
      'Informe apenas Titulo.DiasDeProtesto ou Titulo.DiasDeNegativacao');

  if (ATitulo.DiasDeProtesto < 0) or (ATitulo.DiasDeProtesto > 99) then
    raise EACBrBoletoWSException.Create(ClassName +
      ': Titulo.DiasDeProtesto deve estar entre 1 e 99');

  if (ATitulo.DiasDeNegativacao <> 0) and
     ((ATitulo.DiasDeNegativacao < 3) or (ATitulo.DiasDeNegativacao > 360)) then
    raise EACBrBoletoWSException.Create(ClassName +
      ': Titulo.DiasDeNegativacao deve estar entre 3 e 360');
end;

procedure TBoletoW_Unicred_API.DefinirURL;
var
  LPath: String;
begin
  FPURL.URLProducao    := C_UNICRED_URL_PROD;
  FPURL.URLHomologacao := C_UNICRED_URL_HOM;

  LPath := '/beneficiarios/' + IdBeneficiario + '/titulos';

  case Boleto.Configuracoes.WebService.Operacao of
    tpInclui:
      ;
    tpConsultaDetalhe:
      LPath := LPath + '/' + IdTitulo;
    tpBaixa,
    tpCancelar:
      LPath := LPath + '/' + IdTitulo + '/baixa';
    tpAltera:
      LPath := LPath + '/' + IdTitulo + PathInstrucaoAlteracao;
  else
    raise EACBrBoletoWSException.Create(ClassName + Format(S_OPERACAO_NAO_IMPLEMENTADO,
      [TipoOperacaoToStr(Boleto.Configuracoes.WebService.Operacao)]));
  end;

  FPURL.SetPathURI(LPath);
end;

procedure TBoletoW_Unicred_API.DefinirContentType;
begin
  FPContentType := C_UNICRED_CONTENT_TYPE;
end;

procedure TBoletoW_Unicred_API.GerarHeader;
begin
  if Trim(Boleto.Cedente.CedenteWS.KeyUser) = '' then
    raise EACBrBoletoWSException.Create(ClassName +
      ': Informe a apiKey fornecida pela Unicred em Cedente.CedenteWS.KeyUser');

  ClearHeaderParams;
  DefinirContentType;
  AddHeaderParam('apiKey', Trim(Boleto.Cedente.CedenteWS.KeyUser));
  AddHeaderParam('cooperativa', OnlyNumber(Boleto.Cedente.Agencia));
end;

procedure TBoletoW_Unicred_API.GerarDados;
begin
  FPDadosMsg := '';

  case Boleto.Configuracoes.WebService.Operacao of
    tpInclui:
      begin
        FMetodoHTTP := htPOST;
        RequisicaoInclui;
      end;
    tpAltera:
      begin
        FMetodoHTTP := htPOST;
        RequisicaoAltera;
      end;
    tpBaixa,
    tpCancelar:
      begin
        FMetodoHTTP := htPOST;
        RequisicaoBaixa;
      end;
    tpConsultaDetalhe:
      FMetodoHTTP := htGET; // sem payload
  else
    raise EACBrBoletoWSException.Create(ClassName + Format(S_OPERACAO_NAO_IMPLEMENTADO,
      [TipoOperacaoToStr(Boleto.Configuracoes.WebService.Operacao)]));
  end;
end;

procedure TBoletoW_Unicred_API.DefinirAuthorization;
begin
  FPAuthorization := C_AUTHORIZATION + ': Bearer ' + GerarTokenAutenticacao;
end;

function TBoletoW_Unicred_API.GerarTokenAutenticacao: String;
begin
  // Autenticacao Unicred: POST JSON {nomeUsuario, senha} com header apiKey,
  // resposta {accessToken, tokenExpirationTime}
  OAuth.ClearHeaderParams;
  OAuth.ContentType       := C_UNICRED_CONTENT_TYPE;
  OAuth.Payload           := True;
  OAuth.AuthorizationType := atNoAuth;
  OAuth.TokenFieldName    := 'accessToken';
  OAuth.ExpireFieldName   := 'tokenExpirationTime';
  OAuth.AddHeaderParam('apiKey', Trim(Boleto.Cedente.CedenteWS.KeyUser));

  Result := inherited GerarTokenAutenticacao;
end;

procedure TBoletoW_Unicred_API.DefinirParamOAuth;
var
  LJson: TACBrJSONObject;
begin
  DefinirCertificado;

  LJson := TACBrJSONObject.Create;
  try
    LJson.AddPair('nomeUsuario', Boleto.Cedente.CedenteWS.ClientID);
    LJson.AddPair('senha', Boleto.Cedente.CedenteWS.ClientSecret);
    FParamsOAuth := LJson.ToJSON;
  finally
    LJson.Free;
  end;
end;

procedure TBoletoW_Unicred_API.RequisicaoInclui;
var
  LJson: TACBrJSONObject;
  LSeuNumero: String;
begin
  if not Assigned(ATitulo) then
    Exit;

  // Manual de emissao: "Data de vencimento deve ser maior ou igual a data atual"
  ValidarVencimento(ATitulo.Vencimento, True);
  ValidarProtestoNegativacao;

  if StrToIntDef(OnlyNumber(Boleto.Cedente.Modalidade), 0) <= 0 then
    raise EACBrBoletoWSException.Create(ClassName +
      ': Informe a variacao de carteira do beneficiario (beneficiarioVariacaoCarteira) em Cedente.Modalidade');

  LJson := TACBrJSONObject.Create;
  try
    LJson.AddPair('beneficiarioVariacaoCarteira', StrToIntDef(OnlyNumber(Boleto.Cedente.Modalidade), 0));

    LSeuNumero := Trim(ATitulo.SeuNumero);
    if LSeuNumero = '' then
      LSeuNumero := Trim(ATitulo.NumeroDocumento);
    LJson.AddPair('seuNumero', Copy(LSeuNumero, 1, 15));

    LJson.AddPair('valor', ATitulo.ValorDocumento);
    LJson.AddPair('vencimento', DataUnicred(ATitulo.Vencimento));
    LJson.AddPair('indicacaoTituloDescontavel', False);
    LJson.AddPair('indicacaoTituloCaucionavel', False);
    LJson.AddPair('enviaBoletoEmail', Boleto.Cedente.CedenteWS.IndicadorEmail);

    // Nosso numero gerado pelo cliente: 10 digitos + DV modulo 11.
    // A Unicred orienta nao enviar em homologacao.
    if (Boleto.Configuracoes.WebService.Ambiente = tawsProducao) and
       (StrToInt64Def(OnlyNumber(ATitulo.NossoNumero), 0) > 0) then
      LJson.AddPair('nossoNumero', OnlyNumber(Boleto.Banco.MontarCampoNossoNumero(ATitulo)));

    GerarProtesto(LJson);
    GerarNegativacao(LJson);
    GerarDesconto(LJson);
    GerarJuros(LJson);
    GerarMulta(LJson);
    GerarMensagens(LJson);
    GerarPagador(LJson);

    FPDadosMsg := LJson.ToJSON;
  finally
    LJson.Free;
  end;
end;

procedure TBoletoW_Unicred_API.RequisicaoAltera;
var
  LJson: TACBrJSONObject;
begin
  if not Assigned(ATitulo) then
    Exit;

  LJson := TACBrJSONObject.Create;
  try
    case ATitulo.OcorrenciaOriginal.Tipo of
      toRemessaAlterarVencimento:
        begin
          ValidarVencimento(ATitulo.Vencimento, True);
          LJson.AddPair('novaDataVencimento', DataUnicred(ATitulo.Vencimento));
        end;

      toRemessaConcederAbatimento,
      toRemessaAlterarValorAbatimento:
        begin
          if ATitulo.ValorAbatimento <= 0 then
            raise EACBrBoletoWSException.Create(ClassName +
              ': Informe Titulo.ValorAbatimento maior que zero');
          if (ATitulo.ValorDocumento > 0) and (ATitulo.ValorAbatimento > ATitulo.ValorDocumento) then
            raise EACBrBoletoWSException.Create(ClassName +
              ': Titulo.ValorAbatimento nao pode ser maior que o valor do titulo');
          LJson.AddPair('valorAbatimento', ATitulo.ValorAbatimento);
          LJson.AddPair('justificativa', C_UNICRED_JUSTIFICATIVA);
        end;

      toRemessaCancelarAbatimento:
        LJson.AddPair('justificativa', C_UNICRED_JUSTIFICATIVA);

      toRemessaProtestar:
        begin
          if (ATitulo.DiasDeProtesto <= 0) or (ATitulo.DiasDeProtesto > 99) then
            raise EACBrBoletoWSException.Create(ClassName +
              ': Titulo.DiasDeProtesto deve estar entre 1 e 99');
          LJson.AddPair('enviaProtestoAposVencimento', True);
          LJson.AddPair('quantidadeDiasProtesto', ATitulo.DiasDeProtesto);
          LJson.AddPair('protestoDiasUteis', ATitulo.TipoDiasProtesto = diUteis);
        end;

      toRemessaNaoProtestar,
      toRemessaCancelarInstrucaoProtesto:
        begin
          LJson.AddPair('enviaProtestoAposVencimento', False);
          LJson.AddPair('quantidadeDiasProtesto', 0, True);
          LJson.AddPair('protestoDiasUteis', False);
        end;

      toRemessaPedidoNegativacao,
      toRemessaNegativacaoSemProtesto:
        begin
          // Negativacao automatica: de 2 (dias uteis) ou 3 (dias corridos) ate 365
          if ATitulo.TipoDiasNegativacao = diUteis then
          begin
            if (ATitulo.DiasDeNegativacao < 2) or (ATitulo.DiasDeNegativacao > 365) then
              raise EACBrBoletoWSException.Create(ClassName +
                ': Titulo.DiasDeNegativacao deve estar entre 2 e 365 (dias uteis)');
          end
          else
            if (ATitulo.DiasDeNegativacao < 3) or (ATitulo.DiasDeNegativacao > 365) then
              raise EACBrBoletoWSException.Create(ClassName +
                ': Titulo.DiasDeNegativacao deve estar entre 3 e 365 (dias corridos)');
          LJson.AddPair('enviaNegativacaoAposVencimento', True);
          LJson.AddPair('quantidadeDiasNegativacao', ATitulo.DiasDeNegativacao);
          LJson.AddPair('negativacaoDiasUteis', ATitulo.TipoDiasNegativacao = diUteis);
        end;

      toRemessaExcluirNegativacaoBaixar,
      toRemessaExcluirNegativacaoSerasaBaixar:
        begin
          LJson.AddPair('enviaNegativacaoAposVencimento', False);
          LJson.AddPair('quantidadeDiasNegativacao', 0, True);
          LJson.AddPair('negativacaoDiasUteis', False);
        end;
    end;

    FPDadosMsg := LJson.ToJSON;
  finally
    LJson.Free;
  end;
end;

procedure TBoletoW_Unicred_API.RequisicaoBaixa;
var
  LJson: TACBrJSONObject;
begin
  if not Assigned(ATitulo) then
    Exit;

  LJson := TACBrJSONObject.Create;
  try
    LJson.AddPair('tipo', 'SOLICITACAO_CEDENTE');

    if ATitulo.OcorrenciaOriginal.Tipo = toRemessaBaixaporPagtoDiretoCedente then
    begin
      // valorRecebido e obrigatorio quando justificativa = RECEBIDO
      if ATitulo.ValorPago <= 0 then
        raise EACBrBoletoWSException.Create(ClassName +
          ': Para baixa por pagamento direto ao beneficiario informe Titulo.ValorPago (valorRecebido)');
      LJson.AddPair('justificativa', 'RECEBIDO');
      LJson.AddPair('valorRecebido', ATitulo.ValorPago);
    end
    else if Boleto.Configuracoes.WebService.Operacao = tpCancelar then
      LJson.AddPair('justificativa', 'NAO_RECEBIDO')
    else
      LJson.AddPair('justificativa', 'NAO_INFORMADO');

    FPDadosMsg := LJson.ToJSON;
  finally
    LJson.Free;
  end;
end;

procedure TBoletoW_Unicred_API.GerarProtesto(AJson: TACBrJSONObject);
var
  LProtesto: TACBrJSONObject;
begin
  // Manual de emissao: o default e NAO_PROTESTAR, entao o grupo so e enviado
  // quando ha protesto. Dominio do dicionario: DIAS_CORRIDOS / DIAS_UTEIS com
  // acento (o exemplo JSON do manual usa sem acento: confirmar em homologacao).
  if ATitulo.DiasDeProtesto <= 0 then
    Exit;

  LProtesto := TACBrJSONObject.Create;
  if ATitulo.TipoDiasProtesto = diUteis then
    LProtesto.AddPair('codigoParaProtesto', ACBrStr('DIAS_' + #218 + 'TEIS'))
  else
    LProtesto.AddPair('codigoParaProtesto', 'DIAS_CORRIDOS');
  LProtesto.AddPair('diasParaProtesto', ATitulo.DiasDeProtesto);

  AJson.AddPair('protesto', LProtesto);
end;

procedure TBoletoW_Unicred_API.GerarNegativacao(AJson: TACBrJSONObject);
var
  LNegativacao: TACBrJSONObject;
begin
  // Manual de emissao: dominio DIAS_CORRIDOS / DIAS_UTEIS / NAO_NEGATIVAR
  // (default NAO_NEGATIVAR, entao o grupo so e enviado quando ha negativacao)
  if ATitulo.DiasDeNegativacao <= 0 then
    Exit;

  LNegativacao := TACBrJSONObject.Create;
  if ATitulo.TipoDiasNegativacao = diUteis then
    LNegativacao.AddPair('codigoParaNegativacao', ACBrStr('DIAS_' + #218 + 'TEIS'))
  else
    LNegativacao.AddPair('codigoParaNegativacao', 'DIAS_CORRIDOS');
  LNegativacao.AddPair('diasParaNegativar', ATitulo.DiasDeNegativacao);

  AJson.AddPair('negativacao', LNegativacao);
end;

procedure TBoletoW_Unicred_API.GerarDesconto(AJson: TACBrJSONObject);
var
  LDesconto: TACBrJSONObject;
begin
  // A API aceita um unico desconto, em valor fixo ate a data limite
  if (ATitulo.ValorDesconto2 > 0) or (ATitulo.ValorDesconto3 > 0) then
    raise EACBrBoletoWSException.Create(ClassName +
      ': A API Unicred aceita apenas um desconto. Nao informe Titulo.ValorDesconto2/ValorDesconto3');

  if ATitulo.ValorDesconto > 0 then
  begin
    if ATitulo.TipoDesconto <> tdValorFixoAteDataInformada then
      raise EACBrBoletoWSException.Create(ClassName +
        ': A API Unicred aceita apenas desconto em valor fixo ate a data informada. ' +
        'Use Titulo.TipoDesconto = tdValorFixoAteDataInformada');

    if ATitulo.DataDesconto <= 0 then
      raise EACBrBoletoWSException.Create(ClassName +
        ': Informe Titulo.DataDesconto (data limite do desconto)');

    if ATitulo.DataDesconto > ATitulo.Vencimento then
      raise EACBrBoletoWSException.Create(ClassName +
        ': Titulo.DataDesconto nao pode ser posterior ao vencimento');

    if (ATitulo.ValorDocumento > 0) and (ATitulo.ValorDesconto >= ATitulo.ValorDocumento) then
      raise EACBrBoletoWSException.Create(ClassName +
        ': Titulo.ValorDesconto deve ser menor que o valor do titulo');
  end;

  LDesconto := TACBrJSONObject.Create;
  if ATitulo.ValorDesconto > 0 then
  begin
    LDesconto.AddPair('indicador', 1);
    LDesconto.AddPair('dataLimite', DataUnicred(ATitulo.DataDesconto));
    LDesconto.AddPair('valor', ATitulo.ValorDesconto);
  end
  else
    LDesconto.AddPair('indicador', 0, True);

  AJson.AddPair('desconto', LDesconto);
end;

procedure TBoletoW_Unicred_API.GerarJuros(AJson: TACBrJSONObject);
var
  LJuros: TACBrJSONObject;
  LCodigo: String;
  LDataInicio: TDateTime;
begin
  if (ATitulo.ValorMoraJuros <= 0) or (ATitulo.CodigoMoraJuros = cjIsento) then
    LCodigo := '5'
  else
    case ATitulo.CodigoMoraJuros of
      cjValorDia:   LCodigo := '1';
      cjTaxaDiaria: LCodigo := '2';
      cjTaxaMensal: LCodigo := '3';
    else
      raise EACBrBoletoWSException.Create(ClassName +
        ': Tipo de juros nao suportado pela API Unicred. Use cjValorDia, cjTaxaDiaria, cjTaxaMensal ou cjIsento');
    end;

  LJuros := TACBrJSONObject.Create;
  LJuros.AddPair('codigo', LCodigo);
  if LCodigo <> '5' then
  begin
    LDataInicio := ATitulo.DataMoraJuros;
    if LDataInicio <= 0 then
      LDataInicio := ATitulo.Vencimento + 1;
    LJuros.AddPair('dataInicio', DataUnicred(LDataInicio));
    LJuros.AddPair('valor', ATitulo.ValorMoraJuros);
  end;

  AJson.AddPair('juros', LJuros);
end;

procedure TBoletoW_Unicred_API.GerarMulta(AJson: TACBrJSONObject);
var
  LMulta: TACBrJSONObject;
  LDataInicio: TDateTime;
begin
  LMulta := TACBrJSONObject.Create;

  if ATitulo.PercentualMulta > 0 then
  begin
    if ATitulo.MultaValorFixo then
      LMulta.AddPair('codigo', '1')
    else
      LMulta.AddPair('codigo', '2');

    LDataInicio := ATitulo.DataMulta;
    if LDataInicio <= 0 then
      LDataInicio := ATitulo.Vencimento + 1;
    LMulta.AddPair('dataInicio', DataUnicred(LDataInicio));
    LMulta.AddPair('valor', ATitulo.PercentualMulta);
  end
  else
    LMulta.AddPair('codigo', '3');

  AJson.AddPair('multa', LMulta);
end;

procedure TBoletoW_Unicred_API.GerarMensagens(AJson: TACBrJSONObject);
var
  LMensagens: TACBrJSONArray;
  I: Integer;
begin
  if ATitulo.Mensagem.Count = 0 then
    Exit;

  LMensagens := TACBrJSONArray.Create;
  for I := 0 to ATitulo.Mensagem.Count - 1 do
  begin
    if I > 5 then
      Break;
    LMensagens.AddElement(Copy(ATitulo.Mensagem[I], 1, 80));
  end;

  AJson.AddPair('mensagensFichaCompensacao', LMensagens);
end;

procedure TBoletoW_Unicred_API.GerarPagador(AJson: TACBrJSONObject);
var
  LPagador, LEndereco: TACBrJSONObject;
  LNome: String;
begin
  LNome := TiraAcentos(Trim(ATitulo.Sacado.NomeSacado));

  LPagador := TACBrJSONObject.Create;
  LPagador.AddPair('nomeRazaoSocial', Copy(LNome, 1, 40));

  if ATitulo.Sacado.Pessoa = pJuridica then
  begin
    LPagador.AddPair('tipoPessoa', 'J');
    LPagador.AddPair('tipoDocumento', 'CNPJ');
    // obrigatorio para PJ (tamanho 256); o ACBr nao possui campo proprio
    LPagador.AddPair('nomeFantasia', Copy(LNome, 1, 256));
  end
  else
  begin
    LPagador.AddPair('tipoPessoa', 'F');
    LPagador.AddPair('tipoDocumento', 'CPF');
  end;

  LPagador.AddPair('numeroDocumento', OnlyNumber(ATitulo.Sacado.CNPJCPF));
  LPagador.AddPair('email', Copy(Trim(ATitulo.Sacado.Email), 1, 60), False);

  // tipoLogradouro e opcional e o dominio ("tipos permitidos") nao e publicado;
  // o exemplo do manual envia o logradouro completo ("Rua IV"), entao o tipo
  // nao e separado nem enviado.
  LEndereco := TACBrJSONObject.Create;
  LEndereco.AddPair('logradouro', Copy(TiraAcentos(Trim(ATitulo.Sacado.Logradouro)), 1, 60));
  LEndereco.AddPair('numero', Copy(Trim(ATitulo.Sacado.Numero), 1, 5), False);
  LEndereco.AddPair('complemento', Copy(TiraAcentos(Trim(ATitulo.Sacado.Complemento)), 1, 30), False);
  LEndereco.AddPair('bairro', Copy(TiraAcentos(Trim(ATitulo.Sacado.Bairro)), 1, 40), False);
  LEndereco.AddPair('cidade', Copy(TiraAcentos(Trim(ATitulo.Sacado.Cidade)), 1, 50));
  LEndereco.AddPair('uf', UpperCase(Trim(ATitulo.Sacado.UF)));
  LEndereco.AddPair('cep', Copy(OnlyNumber(ATitulo.Sacado.CEP), 1, 8));

  LPagador.AddPair('endereco', LEndereco);
  AJson.AddPair('pagador', LPagador);
end;

end.
