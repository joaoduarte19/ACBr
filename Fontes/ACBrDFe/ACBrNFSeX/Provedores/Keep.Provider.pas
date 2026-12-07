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

unit Keep.Provider;

interface

uses
  SysUtils, Classes, Variants, StrUtils,
  ACBrBase,
  ACBrXmlBase,
  ACBrNFSeXClass,
  ACBrNFSeXConversao,
  ACBrNFSeXGravarXml,
  ACBrNFSeXLerXml,
  ACBrNFSeXProviderProprio,
  ACBrJSON,
  ACBrNFSeXWebserviceBase,
  ACBrNFSeXWebservicesResponse;

type

  TACBrNFSeXWebserviceKeep = class(TACBrNFSeXWebserviceRest)
  private
    FpMetodo: TMetodo;
    FTomador: string;
    FURLTomador: string;

    function GetEntidade: string;
    function TomadorAceito(const ARetorno: string): Boolean;
  protected
    procedure SetHeaders(aHeaderReq: THTTPHeader); override;

  public
    function GerarToken(const ACabecalho, AMSG: String): string; override;
    function GerarNFSe(const ACabecalho, AMSG: String): string; override;
    function Cancelar(const ACabecalho, AMSG: String): string; override;

    function TratarXmlRetornado(const aXML: string): string; override;

    property Tomador: string read FTomador write FTomador;
    property URLTomador: string read FURLTomador write FURLTomador;
  end;

  TACBrNFSeProviderKeep = class (TACBrNFSeProviderProprio)
  private
    FpPath: string;
    FpMethod: string;
    FpTomador: string;

    function PrepararJsonEnvio(const AJson: string): string;
    procedure VerificarToken(Response: TNFSeWebserviceResponse);
  protected
    procedure Configuracao; override;

    function CriarGeradorXml(const ANFSe: TNFSe): TNFSeWClass; override;
    function CriarLeitorXml(const ANFSe: TNFSe): TNFSeRClass; override;
    function CriarServiceClient(const AMetodo: TMetodo): TACBrNFSeXWebservice; override;

    procedure PrepararGerarToken(Response: TNFSeGerarTokenResponse); override;
    procedure TratarRetornoGerarToken(Response: TNFSeGerarTokenResponse); override;

    function PrepararRpsParaLote(const aXml: string): string; override;

    procedure PrepararEmitir(Response: TNFSeEmiteResponse); override;
    procedure GerarMsgDadosEmitir(Response: TNFSeEmiteResponse;
      Params: TNFSeParamsResponse); override;
    procedure TratarRetornoEmitir(Response: TNFSeEmiteResponse); override;

    procedure PrepararCancelaNFSe(Response: TNFSeCancelaNFSeResponse); override;
    procedure TratarRetornoCancelaNFSe(Response: TNFSeCancelaNFSeResponse); override;

    procedure ProcessarMensagemDeErros(LJson: TACBrJSONObject;
                                       Response: TNFSeWebserviceResponse);
  end;

implementation

uses
  DateUtils,
  ACBrDFe.Conversao,
  ACBrDFeUtil,
  ACBrUtil.Base,
  ACBrUtil.Strings,
  ACBrUtil.DateTime,
  ACBrUtil.FilesIO,
  ACBrUtil.XMLHTML,
  ACBrDFeException,
  ACBrNFSeX, ACBrNFSeXConfiguracoes, ACBrNFSeXNotasFiscais, ACBrNFSeXConsts,
  Keep.GravarJson, Keep.LerJson;

{ TACBrNFSeProviderKeep }

procedure TACBrNFSeProviderKeep.Configuracao;
begin
  inherited Configuracao;

  with ConfigGeral do
  begin
    UseCertificateHTTP := False;
    ModoEnvio := meUnitario;
    ConsultaNFSe := False;
    FormatoArqEnvio := tfaJson;
    FormatoArqRetorno := tfaJson;
    FormatoArqEnvioSoap := tfaJson;
    FormatoArqRetornoSoap := tfaJson;
    FormatoArqRecibo := tfaJson;
    FormatoArqNota := tfaJson;

    {
      A autenticação é feita por um token Bearer gerado a partir do CNPJ do
      emitente (Emitente.CNPJ), do e-mail (Emitente.WSUser) e da senha
      (Emitente.WSSenha) do usuário. O token tem validade de 12 horas e é
      gerado automaticamente quando necessário.
    }
    Autenticacao.RequerCertificado := False;
    Autenticacao.RequerLogin := True;

    ServicosDisponibilizados.EnviarUnitario := True;
    ServicosDisponibilizados.CancelarNfse := True;
    ServicosDisponibilizados.GerarToken := True;
  end;

  SetXmlNameSpace('');

  ConfigSchemas.Validar := False;
end;

function TACBrNFSeProviderKeep.CriarGeradorXml(
  const ANFSe: TNFSe): TNFSeWClass;
begin
  Result := TNFSeW_Keep.Create(Self);
  Result.NFSe := ANFSe;
end;

function TACBrNFSeProviderKeep.CriarLeitorXml(
  const ANFSe: TNFSe): TNFSeRClass;
begin
  Result := TNFSeR_Keep.Create(Self);
  Result.NFSe := ANFSe;
end;

function TACBrNFSeProviderKeep.CriarServiceClient(
  const AMetodo: TMetodo): TACBrNFSeXWebservice;
var
  URL: string;
begin
  URL := GetWebServiceURL(AMetodo);

  if URL <> '' then
  begin
    // URL base: https://e-contrib.com.br/nfs-e/api/v1/{sandbox|production}
    if RightStr(URL, 1) = '/' then
      URL := Copy(URL, 1, Length(URL) - 1);

    Result := TACBrNFSeXWebserviceKeep.Create(FAOwner, AMetodo, URL + FpPath,
                                              FpMethod);

    if AMetodo = tmGerar then
    begin
      TACBrNFSeXWebserviceKeep(Result).Tomador := FpTomador;
      TACBrNFSeXWebserviceKeep(Result).URLTomador := URL + '/tomadores';
    end;
  end
  else
  begin
    if ConfigGeral.Ambiente = taProducao then
      raise EACBrDFeException.Create(ERR_SEM_URL_PRO)
    else
      raise EACBrDFeException.Create(ERR_SEM_URL_HOM);
  end;
end;

function TACBrNFSeProviderKeep.PrepararJsonEnvio(const AJson: string): string;
begin
  // O conteúdo enviado deve estar codificado em UTF-8
  Result := ChangeLineBreak(AJson, '');
  Result := String(NativeStringToUTF8(Result));
end;

procedure TACBrNFSeProviderKeep.VerificarToken(
  Response: TNFSeWebserviceResponse);
var
  AErro: TNFSeEventoCollectionItem;
  i: Integer;
begin
  {
    Se o token ainda não foi gerado ou já expirou, um novo token é gerado.
    Caso o token tenha sido informado manualmente (DataExpiracao = 0) ele será
    utilizado como esta.
  }
  if (GerarTokenResponse.Token <> '') and
     ((GerarTokenResponse.DataExpiracao = 0) or
      (GerarTokenResponse.DataExpiracao > Now)) then
    Exit;

  TACBrNFSeX(FAOwner).GerarToken;

  if GerarTokenResponse.Token <> '' then
    Exit;

  for i := 0 to GerarTokenResponse.Erros.Count - 1 do
  begin
    AErro := Response.Erros.New;
    AErro.Codigo := GerarTokenResponse.Erros[i].Codigo;
    AErro.Descricao := GerarTokenResponse.Erros[i].Descricao;
    AErro.Correcao := GerarTokenResponse.Erros[i].Correcao;
  end;

  if Response.Erros.Count = 0 then
  begin
    AErro := Response.Erros.New;
    AErro.Codigo := Cod213;
    AErro.Descricao := ACBrStr(Desc213);
  end;
end;

procedure TACBrNFSeProviderKeep.ProcessarMensagemDeErros(
  LJson: TACBrJSONObject; Response: TNFSeWebserviceResponse);
var
  AErro: TNFSeEventoCollectionItem;
  jErros: TACBrJSONObject;
  jErrosArray: TACBrJSONArray;
  Codigo, i: Integer;
  xDescricao, xCorrecao: string;
begin
  {
    Todas as respostas trazem o campo "codigo" que nem sempre coincide com o
    HTTP status:
      200 - Sucesso
      204 - Tomador já cadastrado (não é erro)
      201 - Token ausente ou inválido
      202 - Token expirado
      203 - Erro de validação ou de regra de negócio
      205 - Serviço bloqueado administrativamente
      401 - Credenciais inválidas na geração do token
      500 - Erro interno
    Quando o limite de requisições é excedido (HTTP 429) a resposta traz apenas
    o campo "message".
  }
  if not LJson.ValueExists('codigo') and not LJson.ValueExists('message') then
    Exit;

  Codigo := StrToIntDef(LJson.AsString['codigo'], 0);

  if (Codigo = 200) or (Codigo = 204) then
    Exit;

  xDescricao := LJson.AsString['descricao'];

  if xDescricao = '' then
    xDescricao := LJson.AsString['mensagem'];

  if xDescricao = '' then
    xDescricao := LJson.AsString['message'];

  xCorrecao := '';
  jErros := nil;
  jErrosArray := nil;

  if LJson.ValueExists('erros') then
  begin
    jErros := LJson.AsJSONObject['erros'];

    if not Assigned(jErros) then
      jErrosArray := LJson.AsJSONArray['erros'];
  end
  else
  if LJson.ValueExists('errors') then
  begin
    jErros := LJson.AsJSONObject['errors'];

    if not Assigned(jErros) then
      jErrosArray := LJson.AsJSONArray['errors'];
  end;

  if Assigned(jErros) then
    xCorrecao := jErros.ToJSON
  else
  if Assigned(jErrosArray) then
  begin
    for i := 0 to jErrosArray.Count - 1 do
      xCorrecao := xCorrecao + jErrosArray.Items[i] + sLineBreak;
  end;

  case Codigo of
    201, 202:
      begin
        // Força a geração de um novo token na próxima requisição
        GerarTokenResponse.Token := '';

        if xCorrecao = '' then
          xCorrecao := 'Gere um novo token (método GerarToken) e tente novamente.';
      end;
  end;

  AErro := Response.Erros.New;

  if Codigo > 0 then
    AErro.Codigo := IntToStr(Codigo)
  else
    AErro.Codigo := Cod999;

  AErro.Descricao := ACBrStr(xDescricao);
  AErro.Correcao := ACBrStr(Trim(xCorrecao));
end;

procedure TACBrNFSeProviderKeep.PrepararGerarToken(
  Response: TNFSeGerarTokenResponse);
var
  AErro: TNFSeEventoCollectionItem;
  Emitente: TEmitenteConfNFSe;
  jo: TACBrJSONObject;
begin
  Emitente := TACBrNFSeX(FAOwner).Configuracoes.Geral.Emitente;

  if EstaVazio(Emitente.CNPJ) then
  begin
    AErro := Response.Erros.New;
    AErro.Codigo := Cod130;
    AErro.Descricao := ACBrStr(Desc130);
    Exit;
  end;

  if EstaVazio(Emitente.WSUser) then
  begin
    AErro := Response.Erros.New;
    AErro.Codigo := Cod119;
    AErro.Descricao := ACBrStr(Desc119);
    Exit;
  end;

  if EstaVazio(Emitente.WSSenha) then
  begin
    AErro := Response.Erros.New;
    AErro.Codigo := Cod120;
    AErro.Descricao := ACBrStr(Desc120);
    Exit;
  end;

  jo := TACBrJSONObject.Create;
  try
    jo.AddPair('cpf_cnpj', RemoverLiteralChave(Emitente.CNPJ))
      .AddPair('email', Emitente.WSUser)
      .AddPair('password', Emitente.WSSenha);

    Response.ArquivoEnvio := PrepararJsonEnvio(jo.ToJSON);
  finally
    jo.Free;
  end;

  FpPath := '/auth/token';
  FpMethod := 'POST';
end;

procedure TACBrNFSeProviderKeep.TratarRetornoGerarToken(
  Response: TNFSeGerarTokenResponse);
var
  AErro: TNFSeEventoCollectionItem;
  jDocument: TACBrJSONObject;
  ExpiraEm: Integer;
begin
  if Response.ArquivoRetorno = '' then
  begin
    AErro := Response.Erros.New;
    AErro.Codigo := Cod201;
    AErro.Descricao := ACBrStr(Desc201);
    Exit
  end;

  if not StringIsJSON(Response.ArquivoRetorno) then
  begin
    AErro := Response.Erros.New;
    AErro.Codigo := Cod212;
    AErro.Descricao := ACBrStr(Desc212);
    AErro.Correcao := ACBrStr(Response.ArquivoRetorno);
    Exit
  end;

  jDocument := TACBrJSONObject.Parse(Response.ArquivoRetorno);

  try
    try
      ProcessarMensagemDeErros(jDocument, Response);

      if Response.Erros.Count = 0 then
      begin
        Response.Token := jDocument.AsString['token'];

        if Response.Token = '' then
        begin
          AErro := Response.Erros.New;
          AErro.Codigo := Cod213;
          AErro.Descricao := ACBrStr(Desc213);
        end
        else
        begin
          ExpiraEm := StrToIntDef(jDocument.AsString['expires_in'], 0);

          if ExpiraEm <= 0 then
            ExpiraEm := 43200;

          // Margem de 5 minutos para evitar o uso de um token prestes a expirar
          Response.DataExpiracao := IncSecond(Now, ExpiraEm - 300);
        end;
      end;
    except
      on E: Exception do
      begin
        AErro := Response.Erros.New;
        AErro.Codigo := Cod999;
        AErro.Descricao := ACBrStr(Desc999 + E.Message);
      end;
    end;
  finally
    FreeAndNil(jDocument);
  end;

  Response.Sucesso := (Response.Erros.Count = 0);
end;

function TACBrNFSeProviderKeep.PrepararRpsParaLote(const aXml: string): string;
begin
  Result := aXml;
end;

procedure TACBrNFSeProviderKeep.PrepararEmitir(Response: TNFSeEmiteResponse);
begin
  VerificarToken(Response);

  if Response.Erros.Count > 0 then Exit;

  inherited PrepararEmitir(Response);
end;

procedure TACBrNFSeProviderKeep.GerarMsgDadosEmitir(Response: TNFSeEmiteResponse;
  Params: TNFSeParamsResponse);
var
  jRps, jTomador, jDps: TACBrJSONObject;
begin
  {
    O Json do RPS gerado pela unit Keep.GravarJson possui dois objetos:
    "tomador" que é enviado para o endpoint /tomadores e "dps" que é enviado
    para o endpoint /nfse.
  }
  FpTomador := '';
  Response.ArquivoEnvio := Params.Xml;

  jRps := TACBrJSONObject.Parse(UTF8ToNativeString(AnsiString(Params.Xml)));
  try
    jTomador := jRps.AsJSONObject['tomador'];
    jDps := jRps.AsJSONObject['dps'];

    if Assigned(jTomador) then
      FpTomador := PrepararJsonEnvio(jTomador.ToJSON);

    if Assigned(jDps) then
      Response.ArquivoEnvio := PrepararJsonEnvio(jDps.ToJSON);
  finally
    jRps.Free;
  end;

  FpPath := '/nfse';
  FpMethod := 'POST';
end;

procedure TACBrNFSeProviderKeep.TratarRetornoEmitir(
  Response: TNFSeEmiteResponse);
var
  jDocument, jNfse, jNota: TACBrJSONObject;
  AErro: TNFSeEventoCollectionItem;
  ANota: TNotaFiscal;
  xNfse: string;
begin
  if Response.ArquivoRetorno = '' then
  begin
    AErro := Response.Erros.New;
    AErro.Codigo := Cod201;
    AErro.Descricao := ACBrStr(Desc201);
    Exit
  end;

  if not StringIsJSON(Response.ArquivoRetorno) then
  begin
    AErro := Response.Erros.New;
    AErro.Codigo := Cod212;
    AErro.Descricao := ACBrStr(Desc212);
    AErro.Correcao := ACBrStr(Response.ArquivoRetorno);
    Exit
  end;

  jDocument := TACBrJSONObject.Parse(Response.ArquivoRetorno);

  try
    try
      ProcessarMensagemDeErros(jDocument, Response);
      Response.Sucesso := (Response.Erros.Count = 0);

      if Response.Sucesso then
      begin
        jNfse := jDocument.AsJSONObject['nfse'];

        if not Assigned(jNfse) then
        begin
          AErro := Response.Erros.New;
          AErro.Codigo := Cod203;
          AErro.Descricao := ACBrStr(Desc203);
          Exit;
        end;

        with Response do
        begin
          NumeroNota := jNfse.AsString['numero'];
          CodigoVerificacao := jNfse.AsString['codigo_verificacao'];
          idNota := jNfse.AsString['chave'];
          ChaveNotaNacional := idNota;
          Protocolo := jNfse.AsString['dps_chave'];
          Data := StringToDateTimeDef(jNfse.AsString['emissao'], 0,
                                      'yyyy-mm-dd hh:nn:ss');
          Situacao := jNfse.AsString['status'];

          if Situacao = '2' then
            DescSituacao := 'Cancelada'
          else
            DescSituacao := 'Emitida';
        end;

        // No envio unitário temos apenas um RPS na lista
        ANota := nil;

        if TACBrNFSeX(FAOwner).NotasFiscais.Count > 0 then
          ANota := TACBrNFSeX(FAOwner).NotasFiscais.Items[0];

        {
          O Json da NFSe é composto pelo Json do RPS acrescido do objeto "nfse"
          retornado pela API.
        }
        xNfse := '';

        if Assigned(ANota) and (ANota.XmlRps <> '') then
        begin
          jNota := TACBrJSONObject.Parse(UTF8ToNativeString(AnsiString(RemoverDeclaracaoXML(ANota.XmlRps))));
          try
            jNota.AddPair('nfse', TACBrJSONObject.Parse(jNfse.ToJSON));
            xNfse := jNota.ToJSON;
          finally
            jNota.Free;
          end;
        end;

        if xNfse = '' then
          xNfse := Response.ArquivoRetorno;

        ANota := CarregarXmlNfse(ANota, xNfse);
        SalvarXmlNfse(ANota);
      end;
    except
      on E: Exception do
      begin
        Response.Sucesso := False;
        AErro := Response.Erros.New;
        AErro.Codigo := Cod999;
        AErro.Descricao := ACBrStr(Desc999 + E.Message);
      end;
    end;
  finally
    FreeAndNil(jDocument);
  end;
end;

procedure TACBrNFSeProviderKeep.PrepararCancelaNFSe(
  Response: TNFSeCancelaNFSeResponse);
var
  AErro: TNFSeEventoCollectionItem;
  jo: TACBrJSONObject;
begin
  with Response.InfCancelamento do
  begin
    if EstaVazio(ChaveNFSe) then
    begin
      AErro := Response.Erros.New;
      AErro.Codigo := Cod118;
      AErro.Descricao := ACBrStr(Desc118);
      Exit;
    end;

    // Códigos aceitos: 1 - Erro na emissão, 2 - Serviço não prestado, 9 - Outros
    if EstaVazio(CodCancelamento) then
    begin
      AErro := Response.Erros.New;
      AErro.Codigo := Cod109;
      AErro.Descricao := ACBrStr(Desc109);
      Exit;
    end;

    if EstaVazio(MotCancelamento) then
    begin
      AErro := Response.Erros.New;
      AErro.Codigo := Cod110;
      AErro.Descricao := ACBrStr(Desc110);
      Exit;
    end;
  end;

  VerificarToken(Response);

  if Response.Erros.Count > 0 then Exit;

  jo := TACBrJSONObject.Create;
  try
    with Response.InfCancelamento do
      jo.AddPair('motivo_cancelamento', StrToIntDef(CodCancelamento, 9))
        .AddPair('descricao_motivo_cancelamento', Copy(MotCancelamento, 1, 255));

    Response.ArquivoEnvio := PrepararJsonEnvio(jo.ToJSON);
  finally
    jo.Free;
  end;

  FpPath := '/nfse/' + Response.InfCancelamento.ChaveNFSe + '/cancelar';
  FpMethod := 'POST';
end;

procedure TACBrNFSeProviderKeep.TratarRetornoCancelaNFSe(
  Response: TNFSeCancelaNFSeResponse);
var
  jDocument, jNfse: TACBrJSONObject;
  AErro: TNFSeEventoCollectionItem;
  ANota: TNotaFiscal;
begin
  if Response.ArquivoRetorno = '' then
  begin
    AErro := Response.Erros.New;
    AErro.Codigo := Cod201;
    AErro.Descricao := ACBrStr(Desc201);
    Exit
  end;

  if not StringIsJSON(Response.ArquivoRetorno) then
  begin
    AErro := Response.Erros.New;
    AErro.Codigo := Cod212;
    AErro.Descricao := ACBrStr(Desc212);
    AErro.Correcao := ACBrStr(Response.ArquivoRetorno);
    Exit
  end;

  jDocument := TACBrJSONObject.Parse(Response.ArquivoRetorno);

  try
    try
      ProcessarMensagemDeErros(jDocument, Response);
      Response.Sucesso := (Response.Erros.Count = 0);

      if Response.Sucesso then
      begin
        Response.DataCanc := Now;
        Response.SucessoCanc := True;
        Response.RetCancelamento.DataHora := Response.DataCanc;
        Response.RetCancelamento.Situacao := 'Cancelada';
        Response.RetCancelamento.Sucesso := ACBrStr(jDocument.AsString['mensagem']);

        jNfse := jDocument.AsJSONObject['nfse'];

        if Assigned(jNfse) then
        begin
          Response.NumeroNota := jNfse.AsString['numero'];
          Response.Situacao := jNfse.AsString['status'];

          ANota := TACBrNFSeX(FAOwner).NotasFiscais.FindByNFSe(Response.NumeroNota);

          if Assigned(ANota) then
          begin
            ANota.NFSe.Situacao := 2;
            ANota.NFSe.SituacaoNfse := ACBrNFSeXConversao.snCancelado;
            ANota.NFSe.MotivoCancelamento := Response.InfCancelamento.MotCancelamento;
          end;
        end;
      end;
    except
      on E: Exception do
      begin
        Response.Sucesso := False;
        AErro := Response.Erros.New;
        AErro.Codigo := Cod999;
        AErro.Descricao := ACBrStr(Desc999 + E.Message);
      end;
    end;
  finally
    FreeAndNil(jDocument);
  end;
end;

{ TACBrNFSeXWebserviceKeep }

function TACBrNFSeXWebserviceKeep.GetEntidade: string;
begin
  {
    A entidade é o slug que identifica o município na API e deve ser informada
    no arquivo ACBrNFSeXServicos.ini através do parametro AliasCidade.
    Ex: Params=AliasCidade:slugdomunicipio
    Caso não esteja configurado é utilizado o valor de Emitente.WSChaveAcesso.
  }
  Result := TACBrNFSeX(FPDFeOwner).Provider.ConfigGeral.Params.ValorParametro('AliasCidade');

  if Result = '' then
    Result := TConfiguracoesNFSe(FPConfiguracoes).Geral.Emitente.WSChaveAcesso;
end;

procedure TACBrNFSeXWebserviceKeep.SetHeaders(aHeaderReq: THTTPHeader);
begin
  aHeaderReq.AddHeader('entidade', GetEntidade);
  aHeaderReq.AddHeader('Accept', 'application/json');

  if FpMetodo <> tmGerarToken then
    aHeaderReq.AddHeader('Authorization', 'Bearer ' +
                         TACBrNFSeX(FPDFeOwner).WebService.GerarToken.Token);
end;

function TACBrNFSeXWebserviceKeep.TomadorAceito(const ARetorno: string): Boolean;
var
  jDocument: TACBrJSONObject;
  Codigo: Integer;
begin
  // codigo 200 = tomador cadastrado e 204 = tomador já existente
  Result := False;

  if not StringIsJSON(ARetorno) then Exit;

  jDocument := TACBrJSONObject.Parse(ARetorno);
  try
    Codigo := StrToIntDef(jDocument.AsString['codigo'], 0);
    Result := (Codigo = 200) or (Codigo = 204);
  finally
    jDocument.Free;
  end;
end;

function TACBrNFSeXWebserviceKeep.GerarToken(const ACabecalho, AMSG: String): string;
begin
  FpMetodo := tmGerarToken;
  FPMsgOrig := AMSG;

  Result := Executar('', AMSG, [], []);
end;

function TACBrNFSeXWebserviceKeep.GerarNFSe(const ACabecalho, AMSG: String): string;
var
  xURL, xArqEnv, xArqResp: string;
begin
  FpMetodo := tmGerar;

  {
    A API exige que o tomador esteja cadastrado antes da emissão da NFS-e.
    O cadastro é idempotente: se o tomador já existir a API retorna o
    cadastro existente com o codigo 204.
  }
  if FTomador <> '' then
  begin
    xURL := FPURL;
    xArqEnv := FPArqEnv;
    xArqResp := FPArqResp;

    FPURL := FURLTomador;
    FPArqEnv := 'env-tom';
    FPArqResp := 'rec-tom';
    try
      FPMsgOrig := FTomador;
      Result := Executar('', FTomador, [], []);
    finally
      FPURL := xURL;
      FPArqEnv := xArqEnv;
      FPArqResp := xArqResp;
    end;

    // Retorna a resposta do cadastro do tomador para que o erro seja tratado
    if not TomadorAceito(Result) then
      Exit;
  end;

  FPMsgOrig := AMSG;

  Result := Executar('', AMSG, [], []);
end;

function TACBrNFSeXWebserviceKeep.Cancelar(const ACabecalho, AMSG: String): string;
begin
  FpMetodo := tmCancelarNFSe;
  FPMsgOrig := AMSG;

  Result := Executar('', AMSG, [], []);
end;

function TACBrNFSeXWebserviceKeep.TratarXmlRetornado(
  const aXML: string): string;
begin
  Result := inherited TratarXmlRetornado(aXML);

  Result := UTF8Decode(Result);
  Result := RemoverDeclaracaoXML(Result);
end;

end.
