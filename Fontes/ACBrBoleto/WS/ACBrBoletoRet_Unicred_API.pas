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

unit ACBrBoletoRet_Unicred_API;

interface

uses
  SysUtils,
  ACBrBoleto,
  ACBrBoletoWS.Rest,
  ACBrBoletoRetorno,
  ACBrJSON;

type

  { TRetornoEnvio_Unicred_API }

  TRetornoEnvio_Unicred_API = class(TRetornoEnvioREST)
  private
    function DataUnicredToDateTime(const AValue: String): TDateTime;
    function SituacaoToCodigo(const ASituacao: String): String;
    procedure AdicionarRejeicao(const ARetornoWS: TACBrBoletoRetornoWS;
      const ACodigo, AMensagem, AOcorrencia: String);
    procedure LerErros(const ARetornoWS: TACBrBoletoRetornoWS; AJson: TACBrJSONObject);
    function ExtrairIdTitulo(const ARetorno: String): String;
    procedure LerInclusao(const ARetornoWS: TACBrBoletoRetornoWS; const AIdTitulo: String);
    procedure LerConsulta(const ARetornoWS: TACBrBoletoRetornoWS; AJson: TACBrJSONObject);
    procedure LerInstrucao(const ARetornoWS: TACBrBoletoRetornoWS; AJson: TACBrJSONObject);
  public
    constructor Create(ABoletoWS: TACBrBoleto); override;
    function LerRetorno(const ARetornoWS: TACBrBoletoRetornoWS): Boolean; override;
    function LerListaRetorno: Boolean; override;
    function RetornoEnvio(const AIndex: Integer): Boolean; override;
  end;

implementation

uses
  ACBrBoletoConversao,
  ACBrUtil.Base,
  ACBrUtil.Strings,
  ACBrUtil.DateTime,
  ACBrUtil.FilesIO,
  ACBrUtil.Compatibilidade;

{ TRetornoEnvio_Unicred_API }

constructor TRetornoEnvio_Unicred_API.Create(ABoletoWS: TACBrBoleto);
begin
  inherited Create(ABoletoWS);
end;

function TRetornoEnvio_Unicred_API.DataUnicredToDateTime(const AValue: String): TDateTime;
var
  LData: String;
begin
  Result := 0;
  LData  := Copy(Trim(AValue), 1, 10); // YYYY-MM-DD (ignora hora, se vier)
  if Length(LData) = 10 then
    Result := StringToDateTime(LData, 'YYYY-MM-DD');
end;

function TRetornoEnvio_Unicred_API.SituacaoToCodigo(const ASituacao: String): String;
var
  LSituacao: String;
begin
  // Codigos no padrao de ocorrencia CNAB, como os demais bancos API do ACBr
  LSituacao := UpperCase(Trim(ASituacao));
  if LSituacao = 'ABERTO' then
    Result := '02'
  else if LSituacao = 'REJEITADO' then
    Result := '03'
  else if LSituacao = 'LIQUIDADO' then
    Result := '06'
  else if (LSituacao = 'BAIXADO') or (LSituacao = 'CANCELADO') then
    Result := '09'
  else
    Result := '99'; // EM_PROCESSAMENTO e outros
end;

procedure TRetornoEnvio_Unicred_API.AdicionarRejeicao(const ARetornoWS: TACBrBoletoRetornoWS;
  const ACodigo, AMensagem, AOcorrencia: String);
var
  LRejeicao: TACBrBoletoRejeicao;
begin
  LRejeicao            := ARetornoWS.CriarRejeicaoLista;
  LRejeicao.Codigo     := ACodigo;
  LRejeicao.Mensagem   := AMensagem;
  LRejeicao.Ocorrencia := AOcorrencia;

  if ARetornoWS.MsgRetorno <> '' then
    ARetornoWS.MsgRetorno := ARetornoWS.MsgRetorno + '; ';
  ARetornoWS.MsgRetorno := ARetornoWS.MsgRetorno + AMensagem;
end;

procedure TRetornoEnvio_Unicred_API.LerErros(const ARetornoWS: TACBrBoletoRetornoWS;
  AJson: TACBrJSONObject);
var
  LArray: TACBrJSONArray;
  LItem: TACBrJSONObject;
  LCodigo, LMensagem, LCampo: String;
  I: Integer;
begin
  // 422: {"body":[{"Fields":"...","message":"..."}]} (emissao, documentado)
  //   ou {"message":"...","body":[{"field":"...","message":"..."}]} (visto no grant-token)
  if AJson.IsJSONArray('body') then
  begin
    LArray := AJson.AsJSONArray['body'];
    for I := 0 to Pred(LArray.Count) do
    begin
      LItem := LArray.ItemAsJSONObject[I];
      LCampo := LItem.AsString['Fields'];
      if LCampo = '' then
        LCampo := LItem.AsString['field'];
      LMensagem := LItem.AsString['message'];
      if LCampo <> '' then
        LMensagem := LCampo + ': ' + LMensagem;
      AdicionarRejeicao(ARetornoWS, IntToStr(HTTPResultCode), LMensagem, LCampo);
    end;
  end;

  // Erro das instrucoes/consulta: {httpStatus, message, errorCode, details[]}
  if (ARetornoWS.ListaRejeicao.Count = 0) and
     (AJson.ValueExists('message') or AJson.ValueExists('errorCode')) then
  begin
    LCodigo := AJson.AsString['errorCode'];
    if LCodigo = '' then
      LCodigo := IntToStr(HTTPResultCode);

    LMensagem := AJson.AsString['message'];
    if AJson.IsJSONArray('details') then
    begin
      LArray := AJson.AsJSONArray['details'];
      for I := 0 to Pred(LArray.Count) do
        LMensagem := LMensagem + ' | ' + LArray.Items[I];
    end;

    AdicionarRejeicao(ARetornoWS, LCodigo, LMensagem, AJson.AsString['url']);
  end;

  // Erros de gateway / autenticacao em outros formatos
  if (ARetornoWS.ListaRejeicao.Count = 0) then
  begin
    LMensagem := AJson.AsString['error_description'];
    if LMensagem = '' then
      LMensagem := AJson.AsString['error'];
    if LMensagem = '' then
      LMensagem := AJson.ToJSON;
    AdicionarRejeicao(ARetornoWS, IntToStr(HTTPResultCode), LMensagem, '');
  end;
end;

function TRetornoEnvio_Unicred_API.ExtrairIdTitulo(const ARetorno: String): String;
var
  LTexto: String;
  LPos, I: Integer;
begin
  // Formatos documentados para a resposta da inclusao (manual 09/2025):
  //   texto puro:  0000008d56aa461796227f0e30c7f5f2  ou  id_titulo:0000008d...
  //   "JSON":      {..., "id_titulo":0000008d..., ...}  (valor sem aspas: JSON invalido)
  Result := '';
  LTexto := Trim(ARetorno);

  LPos := Pos('id_titulo', LowerCase(LTexto));
  if LPos > 0 then
  begin
    LTexto := Copy(LTexto, LPos + Length('id_titulo'), MaxInt);
    // pula aspas, dois pontos e espacos ate o inicio do valor
    I := 1;
    while (I <= Length(LTexto)) and CharInSet(LTexto[I], ['"', '''', ':', ' ', #9, '=']) do
      Inc(I);
    while (I <= Length(LTexto)) and CharInSet(LTexto[I], ['0'..'9', 'a'..'z', 'A'..'Z', '-']) do
    begin
      Result := Result + LTexto[I];
      Inc(I);
    end;
    Exit;
  end;

  // Corpo com apenas o identificador (com ou sem aspas)
  if (LTexto <> '') and (LTexto[1] = '"') and (LTexto[Length(LTexto)] = '"') then
    LTexto := Copy(LTexto, 2, Length(LTexto) - 2);
  for I := 1 to Length(LTexto) do
    if not CharInSet(LTexto[I], ['0'..'9', 'a'..'z', 'A'..'Z', '-']) then
      Exit;
  Result := LTexto;
end;

procedure TRetornoEnvio_Unicred_API.LerInclusao(const ARetornoWS: TACBrBoletoRetornoWS;
  const AIdTitulo: String);
var
  LIdTitulo: String;
begin
  LIdTitulo := AIdTitulo;

  ARetornoWS.DadosRet.IDBoleto.IDBoleto                   := LIdTitulo;
  ARetornoWS.DadosRet.TituloRet.NossoNumeroCorrespondente := LIdTitulo;
  ARetornoWS.DadosRet.TituloRet.EstadoTituloCobranca      := 'EM_PROCESSAMENTO';
  ARetornoWS.DadosRet.TituloRet.CodigoEstadoTituloCobranca := SituacaoToCodigo('EM_PROCESSAMENTO');

  if Assigned(ACBrTitulo) then
  begin
    ARetornoWS.DadosRet.TituloRet.SeuNumero      := ACBrTitulo.SeuNumero;
    ARetornoWS.DadosRet.TituloRet.Vencimento     := ACBrTitulo.Vencimento;
    ARetornoWS.DadosRet.TituloRet.ValorDocumento := ACBrTitulo.ValorDocumento;

    // Facilita a consulta/instrucoes em seguida usando a mesma lista de titulos
    if (LIdTitulo <> '') and (Trim(ACBrTitulo.NossoNumeroCorrespondente) = '') then
      ACBrTitulo.NossoNumeroCorrespondente := LIdTitulo;
  end;
end;

procedure TRetornoEnvio_Unicred_API.LerConsulta(const ARetornoWS: TACBrBoletoRetornoWS;
  AJson: TACBrJSONObject);
var
  LPagamento: TACBrJSONObject;
  LPagamentos: TACBrJSONArray;
  LStatus, LMotivo: String;
  I: Integer;
begin
  ARetornoWS.DadosRet.IDBoleto.CodBarras  := AJson.AsString['codBarras'];
  ARetornoWS.DadosRet.IDBoleto.LinhaDig   := AJson.AsString['linhaDigitavel'];
  ARetornoWS.DadosRet.IDBoleto.NossoNum   := AJson.AsString['nossoNumero'];

  ARetornoWS.DadosRet.TituloRet.CodBarras      := ARetornoWS.DadosRet.IDBoleto.CodBarras;
  ARetornoWS.DadosRet.TituloRet.LinhaDig       := ARetornoWS.DadosRet.IDBoleto.LinhaDig;
  ARetornoWS.DadosRet.TituloRet.NossoNumero    := ARetornoWS.DadosRet.IDBoleto.NossoNum;
  ARetornoWS.DadosRet.TituloRet.Vencimento     := DataUnicredToDateTime(AJson.AsString['dataDeVencimento']);
  ARetornoWS.DadosRet.TituloRet.ValorDocumento := AJson.AsFloat['valor'];
  ARetornoWS.DadosRet.TituloRet.EMV            := AJson.AsString['qrCodePix'];

  LStatus := AJson.AsString['status'];
  LMotivo := AJson.AsString['motivo'];
  ARetornoWS.DadosRet.TituloRet.EstadoTituloCobranca       := LStatus;
  ARetornoWS.DadosRet.TituloRet.CodigoEstadoTituloCobranca := SituacaoToCodigo(LStatus);
  if LMotivo <> '' then
    ARetornoWS.MsgRetorno := 'Motivo: ' + LMotivo;

  // pagamentos: objeto {data, valor} (documentado) ou lista de objetos
  if AJson.IsJSONObject('pagamentos') then
  begin
    LPagamento := AJson.AsJSONObject['pagamentos'];
    ARetornoWS.DadosRet.TituloRet.DataCredito := DataUnicredToDateTime(LPagamento.AsString['data']);
    ARetornoWS.DadosRet.TituloRet.ValorPago   := LPagamento.AsFloat['valor'];
  end
  else if AJson.IsJSONArray('pagamentos') then
  begin
    LPagamentos := AJson.AsJSONArray['pagamentos'];
    for I := 0 to Pred(LPagamentos.Count) do
    begin
      LPagamento := LPagamentos.ItemAsJSONObject[I];
      ARetornoWS.DadosRet.TituloRet.DataCredito := DataUnicredToDateTime(LPagamento.AsString['data']);
      ARetornoWS.DadosRet.TituloRet.ValorPago   := ARetornoWS.DadosRet.TituloRet.ValorPago +
                                                   LPagamento.AsFloat['valor'];
    end;
  end;
end;

procedure TRetornoEnvio_Unicred_API.LerInstrucao(const ARetornoWS: TACBrBoletoRetornoWS;
  AJson: TACBrJSONObject);
begin
  ARetornoWS.DadosRet.ControleNegocial.CodRetorno := IntToStr(HTTPResultCode);
  ARetornoWS.DadosRet.ControleNegocial.Retorno    := AJson.AsString['codigoInstrucao'];
end;

function TRetornoEnvio_Unicred_API.LerRetorno(const ARetornoWS: TACBrBoletoRetornoWS): Boolean;
var
  LJson: TACBrJSONObject;
  LOperacao: TOperacao;
  LRetorno, LIdTitulo: String;
begin
  Result := True;

  LOperacao                  := ACBrBoleto.Configuracoes.WebService.Operacao;
  ARetornoWS.HTTPResultCode  := HTTPResultCode;
  ARetornoWS.JSONEnvio       := EnvWs;
  ARetornoWS.Header.Operacao := LOperacao;

  if Assigned(ACBrTitulo) then
  begin
    ARetornoWS.DadosRet.IDBoleto.IDBoleto                   := ACBrTitulo.NossoNumeroCorrespondente;
    ARetornoWS.DadosRet.TituloRet.NossoNumeroCorrespondente := ACBrTitulo.NossoNumeroCorrespondente;
  end;

  // Consulta de titulo ainda em registro na CIP
  if (LOperacao = tpConsultaDetalhe) and (HTTPResultCode = 202) then
  begin
    ARetornoWS.DadosRet.TituloRet.EstadoTituloCobranca       := 'EM_PROCESSAMENTO';
    ARetornoWS.DadosRet.TituloRet.CodigoEstadoTituloCobranca := SituacaoToCodigo('EM_PROCESSAMENTO');
    ARetornoWS.MsgRetorno := 'Titulo em processamento (registro CIP). Consulte novamente mais tarde.';
  end;

  LRetorno := Trim(RetWS);
  if LRetorno = '' then
  begin
    if HTTPResultCode >= 400 then
      AdicionarRejeicao(ARetornoWS, IntToStr(HTTPResultCode),
        'HTTP ' + IntToStr(HTTPResultCode) + ' sem corpo de resposta', '');
    Exit;
  end;

  // Alguns erros de validacao podem vir como lista na raiz
  if LRetorno[1] = '[' then
    LRetorno := '{"body":' + LRetorno + '}';

  if not StringIsJSON(LRetorno) then
  begin
    if HTTPResultCode >= 400 then
      AdicionarRejeicao(ARetornoWS, IntToStr(HTTPResultCode), LRetorno, '')
    else if LOperacao = tpInclui then
    begin
      // Inclusao: a Unicred pode devolver o id_titulo como texto puro
      ARetornoWS.JSON := LRetorno;
      LIdTitulo := ExtrairIdTitulo(LRetorno);
      if LIdTitulo <> '' then
        LerInclusao(ARetornoWS, LIdTitulo)
      else
        AdicionarRejeicao(ARetornoWS, IntToStr(HTTPResultCode),
          'Nao foi possivel identificar o id_titulo no retorno da inclusao: ' + LRetorno, '');
    end;
    Exit;
  end;

  try
    LJson := TACBrJSONObject.Parse(LRetorno);
    try
      ARetornoWS.JSON := LJson.ToJSON;

      if HTTPResultCode >= 400 then
        LerErros(ARetornoWS, LJson);

      if ARetornoWS.ListaRejeicao.Count = 0 then
      begin
        case LOperacao of
          tpInclui:
            begin
              LIdTitulo := LJson.AsString['id_titulo'];
              if LIdTitulo = '' then
                LIdTitulo := LJson.AsString['idTitulo'];
              if LIdTitulo = '' then
                LIdTitulo := LJson.AsString['id'];
              if LIdTitulo = '' then
                LIdTitulo := ExtrairIdTitulo(LRetorno);
              LerInclusao(ARetornoWS, LIdTitulo);
            end;
          tpConsultaDetalhe:
            if HTTPResultCode <> 202 then
              LerConsulta(ARetornoWS, LJson);
          tpAltera,
          tpBaixa,
          tpCancelar:
            LerInstrucao(ARetornoWS, LJson);
        end;
      end;
    finally
      LJson.Free;
    end;
  except
    on E: Exception do
    begin
      Result := False;
      AdicionarRejeicao(ARetornoWS, IntToStr(HTTPResultCode),
        'Falha ao ler retorno Unicred: ' + E.Message, '');
    end;
  end;
end;

function TRetornoEnvio_Unicred_API.LerListaRetorno: Boolean;
var
  LListaRetorno: TACBrBoletoRetornoWS;
begin
  // A API Unicred nao possui consulta em lista; usado apenas para registrar
  // o retorno quando a chamada e feita sem titulos na lista.
  LListaRetorno := ACBrBoleto.CriarRetornoWebNaLista;
  Result := LerRetorno(LListaRetorno);
end;

function TRetornoEnvio_Unicred_API.RetornoEnvio(const AIndex: Integer): Boolean;
begin
  Result := inherited RetornoEnvio(AIndex);
end;

end.
