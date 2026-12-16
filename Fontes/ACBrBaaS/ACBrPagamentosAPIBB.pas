{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2024 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo:                                                 }
{ - José Junior                                                                }
{ - Antônio Júnior                                                             }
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

// Documentação APIs BB:
// - https://apoio.developers.bb.com.br/apis/23
// - https://apoio.developers.bb.com.br/apis/53

{$I ACBr.inc}

unit ACBrPagamentosAPIBB;

interface

uses
  Classes,
  SysUtils,
  ACBrBase,
  ACBrAPIBase,
  ACBrPagamentosAPI,
  ACBrSchemasPagamentosAPI,
  ACBrSchemasPagamentosAPIBB,
  ACBrSchemasTransferenciasAPIBB;

const
  cPagamentoBBParamDevAppKey = 'gw-dev-app-key';
  cPagamentoSolicitacaoBBURLSandbox = 'https://api.hm.bb.com.br/pagamentos-lote/v1';
  cPagamentoSolicitacaoBBURLProducao = 'https://api-ip.bb.com.br/pagamentos-lote/v1';
  cPagamentoConsultaBBURLSandbox = 'https://api.hm.bb.com.br/pagamentos-lote/v1';
  cPagamentoConsultaBBURLProducao = 'https://api-ip.bb.com.br/pagamentos-lote/v1';
  cPagamentoConsultaIDBBURLSandbox = 'https://api.hm.bb.com.br/pagamentos-lote/v1';
  cPagamentoConsultaIDBBURLProducao = 'https://api-ip.bb.com.br/pagamentos-lote/v1';
  cPagamentoSolicitacaoQrCodeBBURLSandbox = 'https://api.extranet.hm.bb.com.br/pagbb/v1';
  cPagamentoSolicitacaoQrCodeBBURLProducao = 'https://api.extranet.bb.com.br/pagbb/v1';
  cPagamentoBBURLAuthSandbox = 'https://oauth.hm.bb.com.br/oauth/token';
  cPagamentoBBURLAuthProducao = 'https://oauth.bb.com.br/oauth/token';
  cPagamentoBBPathLotesTransferencias = 'lotes-transferencias';
  cPagamentoBBPathLotesPix = 'lotes-transferencias-pix';
  cPagamentoBBPathLotesDARF = 'lotes-darf-normal-preto';
  cPagamentoBBPathLotesDARFGET = 'lotes-darf-preto-normal';
  cPagamentoBBPathLotesBoletos = 'lotes-boletos';
  cPagamentoBBPathLotesGRU = 'lotes-gru';
  cPagamentoBBPathLotesGPS = 'lotes-gps';
  cPagamentoBBPathLotesGuias = 'lotes-guias-codigo-barras';
  cPagamentoBBPathPagamentosGRU = 'pagamentos-gru';
  cPagamentoBBPathsolicitacao = 'solicitacao';
  cPagamentoBBPathGuias = 'guias-codigo-barras';
  cPagamentoBBPathGRU = 'gru';
  cPagamentoBBPathGPS = 'gps';
  cPagamentoBBPathDARFPreto = 'darf-preto';
  cPagamentoBBPathBoletos = 'boletos';
  cPagamentoBBPathTransferencias = 'transferencias';
  cPagamentoBBPathLiberarPagamentos = 'liberar-pagamentos';
  cPagamentoBBPathLancamentosPeriodo = 'lancamentos-periodo';
  cPagamentoBBPathCancelarPagtos = 'cancelar-pagamentos';
  cPagamentoBBPathPix = 'pix';
  cPagamentoBBPathLotesQrCodePix = 'lotes';
  cPagamentoBBPathQrCodePix = 'lancamentos';
  cPagamentoBBPathQrCodePixLiberacoes = 'liberacoes';
  cPagamentoBBPathQrCodePixCancelamentos = 'cancelamentos';

type

  TACBrPagamentosAPIBB = class;

  { TACBrPagamentosAPIBBPagamentos }

  TACBrPagamentosAPIBBPagamentos = class(TACBrPagamentosAPIClass)
  private
    function BB: TACBrPagamentosAPIBB;
    function RespostaHTTP: String;
    procedure GravarBodyHTTP(const aBody: String);
    procedure GravarResponseHTTP;
  public
    function TransferenciaSolicitarLote: Boolean; override;
    function TransferenciaConsultarLote(const aId: String): Boolean; override;
    function TransferenciaConsultar(const aId: String): Boolean; override;

    function TransferenciaPixSolicitarLote: Boolean; override;
    function TransferenciaPixConsultarLote(const aId: String): Boolean; override;
    function TransferenciaPixConsultar(const aId: String): Boolean; override;

    function QrCodePixSolicitarLote: Boolean; override;
    function QrCodePixConsultarLote(const aId: String): Boolean; override;
    function QrCodePixConsultar(const aLote, aId: String): Boolean; override;
    function QrCodePixLiberarLote(const aId, aContrato: String): Boolean; override;
    function QrCodePixCancelar(const aLote, aId, aContrato: String): Boolean; override;

    function BoletoSolicitarLotePagamentos: Boolean; override;
    function BoletoConsultarLotePagamentos(const aId: String): Boolean; override;
    function BoletoConsultarPagamentoEspecifico(const aId: String): Boolean; override;

    function GuiaCodigoBarrasSolicitarLotePagamentos: Boolean; override;
    function GuiaCodigoBarrasConsultarLotePagamentos(const aId: String): Boolean; override;
    function GuiaCodigoBarrasConsultarPagamentoEspecifico(const aId: String): Boolean; override;

    function GRUSolicitarPagamentos: Boolean; override;
    function GRUConsultarLotePagamentos(const aId: String): Boolean; override;
    function GRUConsultarPagamentoEspecifico(const aId: String): Boolean; override;

    function DARFSolicitarPagamentos: Boolean; override;
    function DARFConsultarLotePagamentos(const aId: String): Boolean; override;
    function DARFConsultarPagamentoEspecifico(const aId: String): Boolean; override;

    function GPSSolicitarPagamentos: Boolean; override;
    function GPSConsultarLotePagamentos(const aId: String): Boolean; override;
    function GPSConsultarPagamentoEspecifico(const aId: String): Boolean; override;

    function LiberarPagamentos: Boolean; override;
    function LancamentosPeriodoConsultar: Boolean; override;

    function PagamentosCancelar: Boolean; override;
  end;

  { TACBrPagamentosAPIBB }
  {$IFDEF RTL230_UP}
  [ComponentPlatformsAttribute(piacbrAllPlatforms)]
  {$ENDIF RTL230_UP}
  TACBrPagamentosAPIBB = class(TACBrPagamentosAPIBancoClass)
  private
    fDeveloperApplicationKey: String;
    fScopes: TACBrPagamentosBBScopes;

    function ScopeToString(aScope: TACBrPagamentosBBScope): String;
    function ScopesToString(aScopes: TACBrPagamentosBBScopes): String;
  protected
    function CalcularURL: String; override;
    function CalcularURLQrCode: String;
    function GetPagamentos: TACBrPagamentosAPIClass; override;

    procedure Autenticar; override;
  public
    property developerApplicationKey: String read fDeveloperApplicationKey write fDeveloperApplicationKey;
  published
    property Scopes: TACBrPagamentosBBScopes read fScopes write fScopes;
  end;

implementation

uses
  synautil, synacode, StrUtils,
  ACBrSocket,
  ACBrUtil.DateTime,
  ACBrUtil.Strings,
  ACBrUtil.Base,
  ACBrJSON;

{ TACBrPagamentosAPIBBPagamentos }

function TACBrPagamentosAPIBBPagamentos.BB: TACBrPagamentosAPIBB;
begin
  Result := TACBrPagamentosAPIBB(fpBanco);
end;

function TACBrPagamentosAPIBBPagamentos.RespostaHTTP: String;
begin
  Result := UTF8ToNativeString(BB.HTTPResponse);
  if EstaVazio(Result) and (BB.HTTPResponse <> '') then
    Result := String(BB.HTTPResponse);
end;

procedure TACBrPagamentosAPIBBPagamentos.GravarBodyHTTP(const aBody: String);
begin
  WriteStrToStream(BB.HTTPSend.Document, NativeStringToUTF8(aBody));
end;

function TACBrPagamentosAPIBBPagamentos.TransferenciaSolicitarLote: Boolean;
var
  Body: String;
  LURL: String;
begin
  RegistrarLog('TransferenciaSolicitarLote');

  BB.Scopes := [pscTransferenciasRequisicao];

  Body := Trim(LoteTransferenciasSolicitado.AsJSON);
  if EstaVazio(Body) then
    raise EACBrPagamentosAPIException.CreateFmt(ACBrStr(sErroObjetoNaoPrenchido), ['LoteTransferenciasSolicitado']);

  BB.PrepararHTTP;
  GravarBodyHTTP(Body);
  BB.HTTPSend.MimeType := CContentTypeApplicationJSon;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;
  BB.URLPathParams.Add(cPagamentoBBPathLotesTransferencias);

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Req.Body: ' + sLineBreak + Body, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPOST, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode in [HTTP_OK,HTTP_CREATED]);
  case BB.HTTPResultCode of
    HTTP_OK,
    HTTP_CREATED: LoteTransferenciasCriado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.TransferenciaConsultarLote(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('TransferenciaConsultarLote(' + aId + ')');

  BB.Scopes := [pscLotesInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(aId);
  BB.URLPathParams.Add(cPagamentoBBPathsolicitacao);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: LoteTransferenciasConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.TransferenciaConsultar(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('TransferenciaConsultar(' + aId + ')');

  BB.Scopes := [pscPagamentosInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathTransferencias);
  BB.URLPathParams.Add(aId);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: TransferenciaConsultada.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.TransferenciaPixSolicitarLote: Boolean;
var
  Body: String;
  LURL: String;
begin
  RegistrarLog('TransferenciaPixSolicitarLote');

  BB.Scopes := [pscTransferenciasPixRequisicao];

  Body := Trim(LoteTransferenciaPixSolicitado.AsJSON);
  if EstaVazio(Body) then
    raise EACBrPagamentosAPIException.CreateFmt(ACBrStr(sErroObjetoNaoPrenchido), ['LoteTransferenciaPixSolicitado']);

  BB.PrepararHTTP;
  GravarBodyHTTP(Body);
  BB.HTTPSend.MimeType := CContentTypeApplicationJSon;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;
  BB.URLPathParams.Add(cPagamentoBBPathLotesPix);

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Req.Body: ' + sLineBreak + Body, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPOST, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode in [HTTP_OK,HTTP_CREATED]);
  case BB.HTTPResultCode of
    HTTP_OK,
    HTTP_CREATED: LoteTransferenciaPixCriado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.TransferenciaPixConsultarLote(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('TransferenciaPixConsultarLote(' + aId + ')');

  BB.Scopes := [pscTransferenciasPixInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathLotesPix);
  BB.URLPathParams.Add(aId);
  BB.URLPathParams.Add(cPagamentoBBPathsolicitacao);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: LoteTransferenciaPixConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.TransferenciaPixConsultar(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('TransferenciaPixConsultar(' + aId + ')');

  BB.Scopes := [pscPixInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathPix);
  BB.URLPathParams.Add(aId);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: TransferenciaPixConsultada.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.QrCodePixSolicitarLote: Boolean;
var
  Body: String;
  LURL: String;
begin
  RegistrarLog('QrCodePixSolicitarLote');

  BB.Scopes := [pscQrCodePixRequisicao];

  Body := Trim(LoteQrCodePixSolicitado.AsJSON);
  if EstaVazio(Body) then
    raise EACBrPagamentosAPIException.CreateFmt(ACBrStr(sErroObjetoNaoPrenchido), ['LoteQrCodePixSolicitado']);

  BB.PrepararHTTP;
  GravarBodyHTTP(Body);
  BB.HTTPSend.MimeType := CContentTypeApplicationJSon;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;
  BB.URLPathParams.Add(cPagamentoBBPathLotesQrCodePix);
  BB.URLPathParams.Add(cPagamentoBBPathPix);

  LURL := BB.CalcularURLQrCode;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Req.Body: ' + sLineBreak + Body, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPOST, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode in [HTTP_OK,HTTP_CREATED]);
  case BB.HTTPResultCode of
    HTTP_OK,
    HTTP_CREATED: LoteQrCodePixCriado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.QrCodePixConsultarLote(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('QrCodePixConsultarLote(' + aId + ')');

  BB.Scopes := [pscQrCodePixInfo,pscLotesQrCodePixInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathLotesQrCodePix);
  BB.URLPathParams.Add(aId);
  BB.URLPathParams.Add(cPagamentoBBPathPix);
  BB.URLPathParams.Add(cPagamentoBBPathQrCodePix);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURLQrCode;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: LoteQrCodePixConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.QrCodePixConsultar(const aLote, aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('QrCodePixConsultar(' + aId + ')');

  BB.Scopes := [pscQrCodePixInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathLotesQrCodePix);
  BB.URLPathParams.Add(aLote);
  BB.URLPathParams.Add(cPagamentoBBPathPix);
  BB.URLPathParams.Add(cPagamentoBBPathQrCodePix);
  BB.URLPathParams.Add(aId);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURLQrCode;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: QrCodePixConsultada.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.QrCodePixLiberarLote(const aId, aContrato: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('QrCodePixLiberarLote');

  BB.Scopes := [pscLoteQrCodePixRequisicao];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathLotesQrCodePix);
  BB.URLPathParams.Add(aId);
  BB.URLPathParams.Add(cPagamentoBBPathQrCodePixLiberacoes);
  BB.URLQueryParams.Values['contrato'] := aContrato;
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURLQrCode;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPUT, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode in [HTTP_OK,HTTP_CREATED]);
  case BB.HTTPResultCode of
    HTTP_OK,
    HTTP_CREATED: LoteQrCodePixCriado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.QrCodePixCancelar(const aLote, aId, aContrato: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('QrCodePixCancelar');

  BB.Scopes := [pscQrCodePixRequisicao, pscLoteQrCodePixRequisicao];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathLotesQrCodePix);
  BB.URLPathParams.Add(aLote);
  BB.URLPathParams.Add(cPagamentoBBPathQrCodePixCancelamentos);
  BB.URLPathParams.Add(cPagamentoBBPathQrCodePix);
  BB.URLPathParams.Add(aId);
  BB.URLQueryParams.Values['contrato'] := aContrato;
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURLQrCode;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPUT, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: QrCodePixCancelarResposta.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.BoletoSolicitarLotePagamentos: Boolean;
var
  Body: String;
  LURL: String;
begin
  RegistrarLog('BoletoSolicitarLotePagamentos');

  BB.Scopes := [pscBoletosRequisicao];

  Body := Trim(LoteBoletosSolicitado.AsJSON);
  if EstaVazio(Body) then
    raise EACBrPagamentosAPIException.CreateFmt(ACBrStr(sErroObjetoNaoPrenchido), ['LoteBoletosSolicitado']);

  BB.PrepararHTTP;
  GravarBodyHTTP(Body);
  BB.HTTPSend.MimeType := CContentTypeApplicationJSon;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;
  BB.URLPathParams.Add(cPagamentoBBPathLotesBoletos);

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Req.Body: ' + sLineBreak + Body, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPOST, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode in [HTTP_OK,HTTP_CREATED]);

  case BB.HTTPResultCode of
    HTTP_OK,
    HTTP_CREATED: LoteBoletosCriado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.BoletoConsultarPagamentoEspecifico(
  const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('BoletoConsultarPagamentoEspecifico(' + aId + ')');

  BB.Scopes := [pscPagamentosInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathBoletos);
  BB.URLPathParams.Add(aId);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);

  case BB.HTTPResultCode of
    HTTP_OK: PagamentoBoletoConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.GuiaCodigoBarrasSolicitarLotePagamentos: Boolean;
var
  Body: String;
  LURL: String;
begin
  RegistrarLog('GuiaCodigoBarrasSolicitarLotePagamentos');

  BB.Scopes := [pscGuiasCodigoBarrasRequisicao];

  Body := Trim(LoteGuiasCodigoBarrasSolicitado.AsJSON);
  if EstaVazio(Body) then
    raise EACBrPagamentosAPIException.CreateFmt(ACBrStr(sErroObjetoNaoPrenchido), ['LoteGuiasCodigoBarrasSolicitado']);

  BB.PrepararHTTP;
  GravarBodyHTTP(Body);
  BB.HTTPSend.MimeType := CContentTypeApplicationJSon;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;
  BB.URLPathParams.Add(cPagamentoBBPathLotesGuias);

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Req.Body: ' + sLineBreak + Body, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPOST, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode in [HTTP_OK,HTTP_CREATED]);
  case BB.HTTPResultCode of
    HTTP_OK,
    HTTP_CREATED: LoteGuiasCodigoBarrasCriado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.GuiaCodigoBarrasConsultarLotePagamentos(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('GuiaCodigoBarrasConsultarLotePagamentos(' + aId + ')');

  BB.Scopes := [pscGuiasCodigoBarrasInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathLotesGuias);
  BB.URLPathParams.Add(aId);
  BB.URLPathParams.Add(cPagamentoBBPathsolicitacao);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;
                                                       
  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: LoteGuiasCodigoBarrasConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.GuiaCodigoBarrasConsultarPagamentoEspecifico(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('GuiaCodigoBarrasConsultarPagamentoEspecifico(' + aId + ')');

  BB.Scopes := [pscGuiasCodigoBarrasInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathGuias);
  BB.URLPathParams.Add(aId);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: PagamentoGuiaCodigoBarrasConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.GRUSolicitarPagamentos: Boolean;
var
  Body: String;
  LURL: String;
begin
  RegistrarLog('GRUSolicitarPagamentos');

  BB.Scopes := [pscLotesRequisicao];

  Body := Trim(LoteGRUSolicitado.AsJSON);
  if EstaVazio(Body) then
    raise EACBrPagamentosAPIException.CreateFmt(ACBrStr(sErroObjetoNaoPrenchido), ['LoteGRUSolicitado']);

  BB.PrepararHTTP;
  GravarBodyHTTP(Body);
  BB.HTTPSend.MimeType := CContentTypeApplicationJSon;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;
  BB.URLPathParams.Add(cPagamentoBBPathPagamentosGRU);

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Req.Body: ' + sLineBreak + Body, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPOST, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode in [HTTP_OK,HTTP_CREATED]);
  case BB.HTTPResultCode of
    HTTP_OK,
    HTTP_CREATED: LoteGRUCriado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.GRUConsultarLotePagamentos(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('GRUConsultarLotePagamentos(' + aId + ')');

  BB.Scopes := [pscGuiasSemCodigoBarrasInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathLotesGRU);
  BB.URLPathParams.Add(aId);
  BB.URLPathParams.Add(cPagamentoBBPathsolicitacao);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: LoteGRUConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.GRUConsultarPagamentoEspecifico(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('GRUConsultarPagamentoEspecifico(' + aId + ')');

  BB.Scopes := [pscPagamentosInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathGRU);
  BB.URLPathParams.Add(aId);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: PagamentoGRUConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.DARFSolicitarPagamentos: Boolean;
var
  Body: String;
  LURL: String;
begin
  RegistrarLog('DARFSolicitarPagamentos');

  BB.Scopes := [pscGuiasSemCodigoBarrasRequisicao];

  Body := Trim(LoteDARFSolicitado.AsJSON);
  if EstaVazio(Body) then
    raise EACBrPagamentosAPIException.CreateFmt(ACBrStr(sErroObjetoNaoPrenchido), ['LoteDARFSolicitado']);

  BB.PrepararHTTP;
  GravarBodyHTTP(Body);
  BB.HTTPSend.MimeType := CContentTypeApplicationJSon;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;
  BB.URLPathParams.Add(cPagamentoBBPathLotesDARF);

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Req.Body: ' + sLineBreak + Body, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPOST, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode in [HTTP_OK,HTTP_CREATED]);
  case BB.HTTPResultCode of
    HTTP_OK,
    HTTP_CREATED: LoteDARFCriado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.DARFConsultarLotePagamentos(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('DARFConsultarLotePagamentos(' + aId + ')');

  BB.Scopes := [pscGuiasSemCodigoBarrasInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathLotesDARFGET);
  BB.URLPathParams.Add(aId);
  BB.URLPathParams.Add(cPagamentoBBPathsolicitacao);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: LoteDARFConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.DARFConsultarPagamentoEspecifico(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('DARFConsultarPagamentoEspecifico(' + aId + ')');

  BB.Scopes := [pscPagamentosInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathDARFPreto);
  BB.URLPathParams.Add(aId);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: PagamentoDARFConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.GPSSolicitarPagamentos: Boolean;
var
  Body: String;
  LURL: String;
begin
  RegistrarLog('GPSSolicitarPagamentos');

  BB.Scopes := [pscGuiasSemCodigoBarrasRequisicao];

  Body := Trim(LoteGPSSolicitado.AsJSON);
  if EstaVazio(Body) then
    raise EACBrPagamentosAPIException.CreateFmt(ACBrStr(sErroObjetoNaoPrenchido), ['LoteGPSSSolicitado']);

  BB.PrepararHTTP;
  GravarBodyHTTP(Body);
  BB.HTTPSend.MimeType := CContentTypeApplicationJSon;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;
  BB.URLPathParams.Add(cPagamentoBBPathLotesGPS);

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Req.Body: ' + sLineBreak + Body, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPOST, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode in [HTTP_OK,HTTP_CREATED]);
  case BB.HTTPResultCode of
    HTTP_OK,
    HTTP_CREATED: LoteGPSCriado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.GPSConsultarLotePagamentos(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('GPSConsultarLotePagamentos(' + aId + ')');

  BB.Scopes := [pscGuiasSemCodigoBarrasInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathLotesGPS);
  BB.URLPathParams.Add(aId);
  BB.URLPathParams.Add(cPagamentoBBPathsolicitacao);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: LoteGPSConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.GPSConsultarPagamentoEspecifico(const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('GPSConsultarPagamentoEspecifico(' + aId + ')');

  BB.Scopes := [pscPagamentosInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathGPS);
  BB.URLPathParams.Add(aId);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: PagamentoGPSConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.LiberarPagamentos: Boolean;
var
  Body: String;
  LURL: String;
begin
  RegistrarLog('LiberarPagamentos');

  BB.Scopes := [pscLotesRequisicao];

  Body := Trim(LiberarPagamentosSolicitado.AsJSON);
  if EstaVazio(Body) then
    raise EACBrPagamentosAPIException.CreateFmt(ACBrStr(sErroObjetoNaoPrenchido), ['LiberarPagamentosSolicitado']);

  BB.PrepararHTTP;
  GravarBodyHTTP(Body);
  BB.HTTPSend.MimeType := CContentTypeApplicationJSon;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;
  BB.URLPathParams.Add(cPagamentoBBPathLiberarPagamentos);

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Req.Body: ' + sLineBreak + Body, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPOST, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: LiberarPagamentosResposta.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.LancamentosPeriodoConsultar: Boolean;
var
  LURL: String;
begin
  RegistrarLog('LancamentosPeriodoConsultar');

  if EstaZerado(LancamentosPeriodoParametros.dataInicialdeEnviodaRequisicao) then
    raise EACBrPagamentosAPIException.CreateFmt(ACBrStr(sErroObjetoNaoPrenchido), ['LancamentosPeriodoParametros.dataInicialdeEnviodaRequisicao']);

  BB.Scopes := [pscLancamentosInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathLancamentosPeriodo);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  if (LancamentosPeriodoParametros.codigoClienteConveniado <> 0) then
    BB.URLQueryParams.Values['codigoClienteConveniado'] := IntToStr(LancamentosPeriodoParametros.codigoClienteConveniado);

  if (LancamentosPeriodoParametros.numeroAgenciaDebito <> 0) then
    BB.URLQueryParams.Values['numeroAgenciaDebito'] := IntToStr(LancamentosPeriodoParametros.numeroAgenciaDebito);

  if (LancamentosPeriodoParametros.numeroContaCorrenteDebito <> 0) then
    BB.URLQueryParams.Values['numeroContaCorrenteDebito'] := IntToStr(LancamentosPeriodoParametros.numeroContaCorrenteDebito);

  if NaoEstaVazio(LancamentosPeriodoParametros.digitoVerificadorContaCorrenteDebito) then
    BB.URLQueryParams.Values['digitoVerificadorContaCorrenteDebito'] := LancamentosPeriodoParametros.digitoVerificadorContaCorrenteDebito;

  BB.URLQueryParams.Values['dataInicialdeEnviodaRequisicao'] := IntToStr(DateToJSONInt(LancamentosPeriodoParametros.dataInicialdeEnviodaRequisicao));

  if (LancamentosPeriodoParametros.dataFinaldeEnviodaRequisicao <> 0) then
    BB.URLQueryParams.Values['dataFinaldeEnviodaRequisicao'] := IntToStr(DateToJSONInt(LancamentosPeriodoParametros.dataFinaldeEnviodaRequisicao));

  if (LancamentosPeriodoParametros.codigodoEstadodoPagamento <> 0) then
    BB.URLQueryParams.Values['codigodoEstadodoPagamento'] := IntToStr(LancamentosPeriodoParametros.codigodoEstadodoPagamento);

  if (LancamentosPeriodoParametros.codigoProduto <> 0) then
    BB.URLQueryParams.Values['codigoProduto'] := IntToStr(LancamentosPeriodoParametros.codigoProduto);

  if (LancamentosPeriodoParametros.numeroDaPosicaoDePesquisa > 0) then
    BB.URLQueryParams.Values['numeroDaPosicaoDePesquisa'] := IntToStr(LancamentosPeriodoParametros.numeroDaPosicaoDePesquisa);

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: LancamentosPeriodoConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.PagamentosCancelar: Boolean;
var
  Body: String;
  LURL: String;
begin
  RegistrarLog('PagamentosCancelar');

  BB.Scopes := [pscCancelarRequisicao];

  Body := Trim(PagamentosCancelarSolicitado.AsJSON);
  if EstaVazio(Body) then
    raise EACBrPagamentosAPIException.CreateFmt(ACBrStr(sErroObjetoNaoPrenchido), ['PagamentosCancelarSolicitado']);

  BB.PrepararHTTP;
  GravarBodyHTTP(Body);
  BB.HTTPSend.MimeType := CContentTypeApplicationJSon;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;
  BB.URLPathParams.Add(cPagamentoBBPathCancelarPagtos);

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Req.Body: ' + sLineBreak + Body, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodPOST, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);
  case BB.HTTPResultCode of
    HTTP_OK: PagamentosCancelarResposta.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

function TACBrPagamentosAPIBBPagamentos.BoletoConsultarLotePagamentos(
  const aId: String): Boolean;
var
  LURL: String;
begin
  RegistrarLog('BoletoConsultarLotePagamentos(' + aId + ')');

  BB.Scopes := [pscBoletosInfo];

  BB.PrepararHTTP;
  BB.HTTPSend.Headers.Insert(0, ChttpHeaderAuthorization + cHTTPAuthorizationBearer +' '+ Token);
  BB.URLPathParams.Add(cPagamentoBBPathLotesBoletos);
  BB.URLPathParams.Add(aId);
  BB.URLPathParams.Add(cPagamentoBBPathsolicitacao);
  BB.URLQueryParams.Values['gw-dev-app-key'] := BB.developerApplicationKey;

  LURL := BB.CalcularURL;
  RegistrarLog('  Req.URL: ' + LURL, 3);
  RegistrarLog('  Req.Params: ' + BB.URLPathParams.CommaText, 3);
  RegistrarLog('  Query.Params: ' + BB.URLQueryParams.CommaText, 3);

  try
    BB.HTTPMethod(cHTTPMethodGET, LURL);
  except
    on e: Exception do
    if not (e is EACBrHTTPError) then
      raise e;
  end;

  RegistrarLog('  Response: ' + IntToStr(BB.HTTPResultCode) + sLineBreak + BB.HTTPResponse, 3);
  Result := (BB.HTTPResultCode = HTTP_OK);

  case BB.HTTPResultCode of
    HTTP_OK: LoteBoletosConsultado.AsJSON := RespostaHTTP;
  else
    GravarResponseHTTP;
  end;
end;

procedure TACBrPagamentosAPIBBPagamentos.GravarResponseHTTP;
var
  LResposta: String;
  LErro: TACBrPagamentosAPIErro;
begin
  LResposta := Trim(RespostaHTTP);

  if (BB.HTTPResultCode = HTTP_UNAUTHORIZED) then
  begin
    RespostaErros.OAuthError.AsJSON := LResposta;
    Exit;
  end;

  if (Pos(Copy(LResposta, 1, 1), '[{') > 0) then
  begin
    RespostaErros.AsJSON := LResposta;
    if (RespostaErros.Count = 0) and (BB.HTTPResultCode >= 400) then
      RespostaErros.OAuthError.AsJSON := LResposta;
  end
  else
  begin
    RespostaErros.Clear;
    LErro := RespostaErros.New;
    LErro.codigo := IntToStr(BB.HTTPResultCode);
    LErro.mensagem := LResposta;
  end;
end;

{ TACBrPagamentosAPIBB }

function TACBrPagamentosAPIBB.ScopeToString(aScope: TACBrPagamentosBBScope): String;
begin
  Result := EmptyStr;
  case aScope of
    pscLotesRequisicao: Result := 'pagamentos-lote.lotes-requisicao';
    pscTransferenciasInfo: Result := 'pagamentos-lote.transferencias-info';
    pscTransferenciasRequisicao: Result := 'pagamentos-lote.transferencias-requisicao';
    pscCancelarRequisicao: Result := 'pagamentos-lote.cancelar-requisicao';
    pscDevolvidosInfo: Result := 'pagamentos-lote.devolvidos-info';
    pscLotesInfo: Result := 'pagamentos-lote.lotes-info';
    pscGuiasSemCodigoBarrasInfo: Result := 'pagamentos-lote.pagamentos-guias-sem-codigo-barras-info';
    pscPagamentosInfo: Result := 'pagamentos-lote.pagamentos-info';
    pscGuiasSemCodigoBarrasRequisicao: Result := 'pagamentos-lote.pagamentos-guias-sem-codigo-barras-requisicao';
    pscCodigoBarrasInfo: Result := 'pagamentos-lote.pagamentos-codigo-barras-info';
    pscBoletosRequisicao: Result := 'pagamentos-lote.boletos-requisicao';
    pscGuiasCodigoBarrasInfo: Result := 'pagamentos-lote.guias-codigo-barras-info';
    pscGuiasCodigoBarrasRequisicao: Result := 'pagamentos-lote.guias-codigo-barras-requisicao';
    pscTransferenciasPixInfo: Result := 'pagamentos-lote.transferencias-pix-info';
    pscTransferenciasPixRequisicao: Result := 'pagamentos-lote.transferencias-pix-requisicao';
    pscLoteQrCodePixRequisicao: Result := 'pagbb.requisicao';
    pscQrCodePixRequisicao: Result := 'pagbb.pix-requisicao';
    pscLotesQrCodePixInfo: Result := 'pagbb.info';
    pscQrCodePixInfo: Result := 'pagbb.pix-info';
    pscPixInfo: Result := 'pagamentos-lote.pix-info';
    pscBoletosInfo: Result := 'pagamentos-lote.boletos-info';
    pscLancamentosInfo: Result := 'pagamentos-lote.lancamentos-info';
  end;
end;

function TACBrPagamentosAPIBB.ScopesToString(aScopes: TACBrPagamentosBBScopes): String;
var
  i: TACBrPagamentosBBScope;
begin
  Result := EmptyStr;
  for i := Low(TACBrPagamentosBBScope) to High(TACBrPagamentosBBScope) do
    if i in aScopes then
      Result := Result + IfThen(NaoEstaVazio(Result), ' ') + ScopeToString(i);
end;

function TACBrPagamentosAPIBB.CalcularURL: String;
begin
  Result := EmptyStr;
  if (not Assigned(fpPagamentosAPI)) then
    Exit;

  if (fpPagamentosAPI.Ambiente = eamProducao) then
    Result := cPagamentoSolicitacaoBBURLProducao
  else if (fpPagamentosAPI.Ambiente = eamHomologacao) then
    Result := cPagamentoSolicitacaoBBURLSandbox;
end;

function TACBrPagamentosAPIBB.CalcularURLQrCode: String;
begin
  Result := EmptyStr;
  if (not Assigned(fpPagamentosAPI)) then
    Exit;

  if (fpPagamentosAPI.Ambiente = eamProducao) then
    Result := cPagamentoSolicitacaoQrCodeBBURLProducao
  else if (fpPagamentosAPI.Ambiente = eamHomologacao) then
    Result := cPagamentoSolicitacaoQrCodeBBURLSandbox;
end;

function TACBrPagamentosAPIBB.GetPagamentos: TACBrPagamentosAPIClass;
begin
  if (not Assigned(fpPagamentos)) then
    fpPagamentos := TACBrPagamentosAPIBBPagamentos.Create(Self);
  Result := fpPagamentos;
end;

procedure TACBrPagamentosAPIBB.Autenticar;
var
  wURL, Body, BasicAutentication: String;
  js: TACBrJSONObject;
  qp: TACBrHTTPQueryParams;
  LScopes: string;
begin
  LimparHTTP;

  if (fpPagamentosAPI.Ambiente = eamProducao) then
    wURL := cPagamentoBBURLAuthProducao
  else
    wURL := cPagamentoBBURLAuthSandbox;
  RegistrarLog('  Auth.URL: ' + wURL, 3);

  qp := TACBrHTTPQueryParams.Create;
  try
    qp.Values['grant_type'] := 'client_credentials';
    LScopes := ScopesToString(Scopes);
    qp.Values['scope'] := LScopes;
    Body := qp.AsURL;
    WriteStrToStream(HTTPSend.Document, Body);
    HttpSend.MimeType := cContentTypeApplicationWwwFormUrlEncoded;
    RegistrarLog('  Auth.Params: ' + qp.CommaText, 3);
  finally
    qp.Free;
  end;

  BasicAutentication := 'Basic ' + EncodeBase64(ClientID + ':' + ClientSecret);
  HTTPSend.Headers.Add(cHTTPHeaderAuthorization + BasicAutentication);
  HTTPMethod(ChttpMethodPOST, wURL);

  if (HTTPResultCode = HTTP_OK) then
  begin
    js := TACBrJSONObject.Parse(HTTPResponse);
    try
      fpToken := js.AsString['access_token'];
    finally
      js.Free;
    end;
  end;
end;

end.
