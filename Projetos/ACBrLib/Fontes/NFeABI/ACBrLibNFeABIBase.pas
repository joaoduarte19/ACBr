{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Renato Rubinho                                  }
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

unit ACBrLibNFeABIBase;

interface

uses
  Classes, SysUtils, Forms, ACBrUtil.FilesIO, synautil,
  ACBrLibComum, ACBrLibNFeABIDataModule, ACBrDFeException;

type
  { TACBrLibNFeABI }
  TACBrLibNFeABI = class(TACBrLib)
  private
    FNFeABIDM: TLibNFeABIDM;

    function SetRetornoNFeABICarregadas(const NumNFeABI: Integer): Integer;
    function SetRetornoEventoCarregados(const NumEventos: Integer): Integer;
  protected
    procedure CriarConfiguracao(ArqConfig: string = ''; ChaveCrypt: ansistring = ''); override;
    procedure Executar; Override;
  public
    constructor Create(ArqConfig: string = ''; ChaveCrypt: ansistring = ''); override;
    destructor Destroy; override;

    property NFeABIDM: TLibNFeABIDM read FNFeABIDM;

    function CarregarXML(const eArquivoOuXML: PAnsiChar): Integer;
    function CarregarINI(const eArquivoOuINI: PAnsiChar): Integer;
    function ObterXml(AIndex: Integer; const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function GravarXml(AIndex: Integer; const eNomeArquivo, ePathArquivo: PAnsiChar): Integer;
    function ObterIni(AIndex: Integer; const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function GravarIni(AIndex: Integer; const eNomeArquivo, ePathArquivo: PAnsiChar): Integer;
    function CarregarEventoXML(const eArquivoOuXML: PAnsiChar): Integer;
    function CarregarEventoINI(const eArquivoOuINI: PAnsiChar): Integer;
    function LimparLista: Integer;
    function LimparListaEventos: Integer;
    function Assinar: Integer;
    function Validar: Integer;
    function ValidarRegrasdeNegocios(const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function VerificarAssinatura(const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function ObterCertificados(const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function GetPath(ATipo: Integer; const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function GetPathEvento(ACodEvento: PAnsiChar; const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function StatusServico(const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function Enviar(ALote: Integer; AImprimir, AZipado: Boolean; const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function Consultar(const eChaveOuNFeABI: PAnsiChar; AExtrairEventos: Boolean; const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function Cancelar(const eChave, eJustificativa, eCNPJCPF: PAnsiChar; ALote: Integer; const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function EnviarEvento(idLote: Integer; const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function EnviarEmail(const ePara, eXmlNFeABI: PAnsiChar; const AEnviaPDF: Boolean; const eAssunto, eCC, eAnexos, eMensagem: PAnsiChar): Integer;
    function EnviarEmailEvento(const ePara, eXmlEvento, eXmlNFeABI: PAnsiChar; const AEnviaPDF: Boolean; const eAssunto, eCC, eAnexos, eMensagem: PAnsiChar): Integer;
    function Imprimir(const cImpressora: PAnsiChar; nNumCopias: Integer; bMostrarPreview: PAnsiChar): Integer;
    function ImprimirPDF: Integer;
    function SalvarPDF(const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
    function ImprimirEvento(const eArquivoXmlNFeABI, eArquivoXmlEvento: PAnsiChar): Integer;
    function ImprimirEventoPDF(const eArquivoXmlNFeABI, eArquivoXmlEvento: PAnsiChar): Integer;
    function SalvarEventoPDF(const eArquivoXmlNFeABI, eArquivoXmlEvento, sResposta: PAnsiChar; var esTamanho: Integer): Integer;
  end;

implementation

uses
  ACBrNFeABI, ACBrUtil.Base, ACBrUtil.Strings, ACBrDFeUtil, ACBrXmlBase,
  ACBrDfe.Conversao, ACBrNFeABI.Conversao,
  ACBrLibConsts, ACBrLibConfig, ACBrLibResposta,
  ACBrLibNFeABIConsts, ACBrLibNFeABIConfig,
  ACBrLibNFeABIRespostas, ACBrLibCertUtils;

{ TACBrLibNFeABI }

function TACBrLibNFeABI.SetRetornoNFeABICarregadas(const NumNFeABI: Integer): Integer;
begin
  Result := SetRetorno(0, Format(SInfNFeABICarregadas, [NumNFeABI]));
end;

function TACBrLibNFeABI.SetRetornoEventoCarregados(const NumEventos: Integer): Integer;
begin
  Result := SetRetorno(0, Format(SInfEventosCarregados, [NumEventos]));
end;

procedure TACBrLibNFeABI.CriarConfiguracao(ArqConfig: string; ChaveCrypt: ansistring);
begin
  fpConfig := TLibNFeABIConfig.Create(Self, ArqConfig, ChaveCrypt);
end;

procedure TACBrLibNFeABI.Executar;
begin
  inherited Executar;
  FNFeABIDM.AplicarConfiguracoes;
end;

constructor TACBrLibNFeABI.Create(ArqConfig: string; ChaveCrypt: ansistring);
begin
  inherited Create(ArqConfig, ChaveCrypt);

  FNFeABIDM := TLibNFeABIDM.Create(nil);
  FNFeABIDM.Lib := Self;
end;

destructor TACBrLibNFeABI.Destroy;
begin
  FNFeABIDM.Free;
  inherited Destroy;
end;

function TACBrLibNFeABI.CarregarXML(const eArquivoOuXML: PAnsiChar): Integer;
var
  EhArquivo: Boolean;
  ArquivoOuXml: String;
begin
  try
    ArquivoOuXml := ConverterStringEntrada(eArquivoOuXML);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_CarregarXML(' + ArquivoOuXml + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_CarregarXML', logNormal);

    EhArquivo := StringEhArquivo(ArquivoOuXml);
    if EhArquivo then
      VerificarArquivoExiste(ArquivoOuXml);

    NFeABIDM.Travar;
    try
      if EhArquivo then
        NFeABIDM.ACBrNFeABI1.NotasFiscais.LoadFromFile(ArquivoOuXml)
      else
        NFeABIDM.ACBrNFeABI1.NotasFiscais.LoadFromString(ArquivoOuXml);

      Result := SetRetornoNFeABICarregadas(NFeABIDM.ACBrNFeABI1.NotasFiscais.Count);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.CarregarINI(const eArquivoOuINI: PAnsiChar): Integer;
var
  ArquivoOuINI: String;
begin
  try
    ArquivoOuINI := ConverterStringEntrada(eArquivoOuINI);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_CarregarINI(' + ArquivoOuINI + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_CarregarINI', logNormal);

    if StringEhArquivo(ArquivoOuINI) then
      VerificarArquivoExiste(ArquivoOuINI);

    NFeABIDM.Travar;
    try
      NFeABIDM.ACBrNFeABI1.NotasFiscais.LoadFromIni(ArquivoOuINI);
      Result := SetRetornoNFeABICarregadas(NFeABIDM.ACBrNFeABI1.NotasFiscais.Count);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.ObterXml(AIndex: Integer; const sResposta: PAnsiChar;
  var esTamanho: Integer): Integer;
var
  Resposta: AnsiString;
begin
  try
    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_ObterXml(' + IntToStr(AIndex) + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_ObterXml', logNormal);

    NFeABIDM.Travar;
    try
      if (NFeABIDM.ACBrNFeABI1.NotasFiscais.Count < 1) or (AIndex < 0) or
        (AIndex >= NFeABIDM.ACBrNFeABI1.NotasFiscais.Count) then
        raise EACBrLibException.Create(ErrIndex, Format(SErrIndex, [AIndex]));

      if EstaVazio(NFeABIDM.ACBrNFeABI1.NotasFiscais.Items[AIndex].XMLOriginal) then
        NFeABIDM.ACBrNFeABI1.NotasFiscais.Items[AIndex].GerarXML;

      Resposta := NFeABIDM.ACBrNFeABI1.NotasFiscais.Items[AIndex].XMLOriginal;
      MoverStringParaPChar(Resposta, sResposta, esTamanho);
      Result := SetRetorno(ErrOK, Resposta);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.GravarXml(AIndex: Integer; const eNomeArquivo,
  ePathArquivo: PAnsiChar): Integer;
var
  ANomeArquivo, APathArquivo: String;
begin
  try
    ANomeArquivo := ConverterStringEntrada(eNomeArquivo);
    APathArquivo := ConverterStringEntrada(ePathArquivo);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_GravarXml(' + IntToStr(AIndex) + ',' + ANomeArquivo + ',' + APathArquivo + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_GravarXml', logNormal);

    NFeABIDM.Travar;
    try
      if (NFeABIDM.ACBrNFeABI1.NotasFiscais.Count < 1) or (AIndex < 0) or
        (AIndex >= NFeABIDM.ACBrNFeABI1.NotasFiscais.Count) then
        raise EACBrLibException.Create(ErrIndex, Format(SErrIndex, [AIndex]));

      if NFeABIDM.ACBrNFeABI1.NotasFiscais.Items[AIndex].GravarXML(ANomeArquivo, APathArquivo) then
        Result := SetRetorno(ErrOK)
      else
        Result := SetRetorno(ErrGerarXml);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.ObterIni(AIndex: Integer; const sResposta: PAnsiChar;
  var esTamanho: Integer): Integer;
var
  Resposta: AnsiString;
begin
  try
    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_ObterIni(' + IntToStr(AIndex) + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_ObterIni', logNormal);

    NFeABIDM.Travar;
    try
      if (NFeABIDM.ACBrNFeABI1.NotasFiscais.Count < 1) or (AIndex < 0) or (AIndex >= NFeABIDM.ACBrNFeABI1.NotasFiscais.Count) then
        raise EACBrLibException.Create(ErrIndex, Format(SErrIndex, [AIndex]));

      if EstaVazio(NFeABIDM.ACBrNFeABI1.NotasFiscais.Items[AIndex].XMLOriginal) then
        NFeABIDM.ACBrNFeABI1.NotasFiscais.Items[AIndex].GerarXML;

      Resposta := NFeABIDM.ACBrNFeABI1.NotasFiscais.Items[AIndex].GerarNFeABIIni;
      Resposta := ConverterStringSaida( Resposta );
      MoverStringParaPChar(Resposta, sResposta, esTamanho);
      Result := SetRetorno(ErrOK, Resposta);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.GravarIni(AIndex: Integer; const eNomeArquivo,
  ePathArquivo: PAnsiChar): Integer;
var
  ANFeABIIni, ANomeArquivo, APathArquivo: String;
begin
  try
    ANomeArquivo := ConverterStringEntrada(eNomeArquivo);
    APathArquivo := ConverterStringEntrada(ePathArquivo);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_GravarIni(' + IntToStr(AIndex) + ',' + ANomeArquivo + ',' + APathArquivo + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_GravarIni', logNormal);

    NFeABIDM.Travar;
    try
      if (NFeABIDM.ACBrNFeABI1.NotasFiscais.Count < 1) or (AIndex < 0) or (AIndex >= NFeABIDM.ACBrNFeABI1.NotasFiscais.Count) then
        raise EACBrLibException.Create(ErrIndex, Format(SErrIndex, [AIndex]));

      ANomeArquivo := ExtractFileName(ANomeArquivo);

      if EstaVazio(ANomeArquivo) then
        raise EACBrLibException.Create(ErrExecutandoMetodo, 'Nome de arquivo não informado');

      if EstaVazio(APathArquivo) then
        APathArquivo := ExtractFilePath(ANomeArquivo);
      if EstaVazio(APathArquivo) then
        APathArquivo := NFeABIDM.ACBrNFeABI1.Configuracoes.Arquivos.PathSalvar;

      APathArquivo := PathWithDelim(APathArquivo);

      if EstaVazio(NFeABIDM.ACBrNFeABI1.NotasFiscais.Items[AIndex].XMLOriginal) then
        NFeABIDM.ACBrNFeABI1.NotasFiscais.Items[AIndex].GerarXML;

      ANFeABIIni := NFeABIDM.ACBrNFeABI1.NotasFiscais.Items[AIndex].GerarNFeABIIni;
      if not DirectoryExists(APathArquivo) then
        ForceDirectories(APathArquivo);

      WriteToTXT(APathArquivo + ANomeArquivo, ANFeABIIni, False, False);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.CarregarEventoXML(const eArquivoOuXML: PAnsiChar): Integer;
var
  EhArquivo: Boolean;
  ArquivoOuXml: String;
begin
  try
    ArquivoOuXml := ConverterStringEntrada(eArquivoOuXML);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_CarregarEventoXML(' + ArquivoOuXml + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_CarregarEventoXML', logNormal);

    EhArquivo := StringEhArquivo(ArquivoOuXml);
    if EhArquivo then
      VerificarArquivoExiste(ArquivoOuXml);

    NFeABIDM.Travar;
    try
      if EhArquivo then
        NFeABIDM.ACBrNFeABI1.EventoNFeABI.LerXML(ArquivoOuXml)
      else
        NFeABIDM.ACBrNFeABI1.EventoNFeABI.LerXMLFromString(ArquivoOuXml);

      Result := SetRetornoEventoCarregados(NFeABIDM.ACBrNFeABI1.EventoNFeABI.Evento.Count);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.CarregarEventoINI(const eArquivoOuINI: PAnsiChar): Integer;
var
  ArquivoOuINI: String;
begin
  try
    ArquivoOuINI := ConverterStringEntrada(eArquivoOuINI);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_CarregarEventoINI(' + ArquivoOuINI + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_CarregarEventoINI', logNormal);

    if StringEhArquivo(ArquivoOuINI) then
      VerificarArquivoExiste(ArquivoOuINI);

    NFeABIDM.Travar;
    try
      NFeABIDM.ACBrNFeABI1.EventoNFeABI.LerFromIni(ArquivoOuINI);
      Result := SetRetornoEventoCarregados(NFeABIDM.ACBrNFeABI1.EventoNFeABI.Evento.Count);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.LimparLista: Integer;
begin
  try
    GravarLog('NFeABI_LimparLista', logNormal);

    NFeABIDM.Travar;
    try
      NFeABIDM.ACBrNFeABI1.NotasFiscais.Clear;
      Result := SetRetornoNFeABICarregadas(NFeABIDM.ACBrNFeABI1.NotasFiscais.Count);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.LimparListaEventos: Integer;
begin
  try
    GravarLog('NFeABI_LimparListaEventos', logNormal);

    NFeABIDM.Travar;
    try
      NFeABIDM.ACBrNFeABI1.EventoNFeABI.Evento.Clear;
      Result := SetRetornoEventoCarregados(NFeABIDM.ACBrNFeABI1.EventoNFeABI.Evento.Count);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.Assinar: Integer;
begin
  try
    GravarLog('NFeABI_Assinar', logNormal);

    NFeABIDM.Travar;
    try
      try
        NFeABIDM.ACBrNFeABI1.NotasFiscais.Assinar;
      except
        on E: EACBrNFeABIException do
          Result := SetRetorno(ErrAssinarNFeABI, ConverterStringSaida(E.Message));
      end;

      Result := SetRetornoNFeABICarregadas(NFeABIDM.ACBrNFeABI1.NotasFiscais.Count);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.Validar: Integer;
begin
  try
    GravarLog('NFeABI_Validar', logNormal);

    NFeABIDM.Travar;
    try
      try
        NFeABIDM.ACBrNFeABI1.NotasFiscais.Validar;
        Result := SetRetornoNFeABICarregadas(NFeABIDM.ACBrNFeABI1.NotasFiscais.Count);
      except
        on E: EACBrNFeABIException do
          Result := SetRetorno(ErrValidacaoNFeABI, ConverterStringSaida(E.Message));
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.ValidarRegrasdeNegocios(const sResposta: PAnsiChar;
  var esTamanho: Integer): Integer;
var
  Erros: AnsiString;
begin
  try
    GravarLog('NFeABI_ValidarRegrasdeNegocios', logNormal);

    NFeABIDM.Travar;
    try
      Erros := '';
      NFeABIDM.ACBrNFeABI1.NotasFiscais.ValidarRegrasdeNegocios(Erros);
      Erros := ConverterStringSaida(Erros);
      MoverStringParaPChar(Erros, sResposta, esTamanho);
      Result := SetRetorno(ErrOK, Erros);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.VerificarAssinatura(const sResposta: PAnsiChar;
  var esTamanho: Integer): Integer;
var
  Erros: AnsiString;
begin
  try
    GravarLog('NFeABI_VerificarAssinatura', logNormal);

    NFeABIDM.Travar;
    try
      Erros := '';
      NFeABIDM.ACBrNFeABI1.NotasFiscais.VerificarAssinatura(Erros);
      Erros := ConverterStringSaida(Erros);
      MoverStringParaPChar(Erros, sResposta, esTamanho);
      Result := SetRetorno(ErrOK, Erros);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.ObterCertificados(const sResposta: PAnsiChar;
  var esTamanho: Integer): Integer;
var
  Resposta: AnsiString;
begin
  try
    GravarLog('NFeABI_ObterCertificados', logNormal);

    NFeABIDM.Travar;
    try
      Resposta := '';
      Resposta := ObterCerticados(NFeABIDM.ACBrNFeABI1.SSL);
      Resposta := ConverterStringSaida(Resposta);
      MoverStringParaPChar(Resposta, sResposta, esTamanho);
      Result := SetRetorno(ErrOK, Resposta);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.GetPath(ATipo: Integer; const sResposta: PAnsiChar;
  var esTamanho: Integer): Integer;
var
  Resposta: AnsiString;
begin
  try
    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_GetPath(' + IntToStr(ATipo) + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_GetPath', logNormal);

    NFeABIDM.Travar;
    try
      with NFeABIDM do
      begin
        Resposta := EmptyStr;
        case ATipo of
          0: Resposta := ACBrNFeABI1.Configuracoes.Arquivos.GetPathNFeABI();
          1: Resposta := ACBrNFeABI1.Configuracoes.Arquivos.GetPathEvento(teCancelamento);
        end;

        Resposta := ConverterStringSaida(Resposta);
        MoverStringParaPChar(Resposta, sResposta, esTamanho);
        Result := SetRetorno(ErrOK, Resposta);
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.GetPathEvento(ACodEvento: PAnsiChar;
  const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
var
  CodEvento: String;
  Resposta: AnsiString;
  ok: Boolean;
begin
  try
    CodEvento := ConverterStringEntrada(ACodEvento);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_GetPathEvento(' + CodEvento + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_GetPathEvento', logNormal);

    NFeABIDM.Travar;
    try
      with NFeABIDM do
      begin
        Resposta := EmptyStr;
        Resposta := ACBrNFeABI1.Configuracoes.Arquivos.GetPathEvento(StrToTpEventoNFeABI(ok, CodEvento));
        Resposta := ConverterStringSaida(Resposta);
        MoverStringParaPChar(Resposta, sResposta, esTamanho);
        Result := SetRetorno(ErrOK, Resposta);
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.StatusServico(const sResposta: PAnsiChar;
  var esTamanho: Integer): Integer;
var
  Resp: TStatusServicoResposta;
  Resposta: AnsiString;
begin
  try
    GravarLog('NFeABI_StatusServico', logNormal);

    NFeABIDM.Travar;
    try
      Resp := TStatusServicoResposta.Create(Config.TipoResposta, Config.CodResposta);
      try
        with NFeABIDM.ACBrNFeABI1 do
        begin
          WebServices.StatusServico.Executar;

          Resp.Processar(NFeABIDM.ACBrNFeABI1);
          Resposta := Resp.Gerar;
          MoverStringParaPChar(Resposta, sResposta, esTamanho);
          Result := SetRetorno(ErrOK, Resposta);
        end;
      finally
        Resp.Free;
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: EACBrDFeExceptionTimeOut do
      Result := SetRetorno(ErrTimeOut, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.Enviar(ALote: Integer; AImprimir, AZipado: Boolean;
  const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
var
  Resposta: AnsiString;
  RespEnvio: TEnvioResposta;
  ImpResp: TLibImpressaoResposta;
  i, ImpCount: Integer;
begin
  try
    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_Enviar(' + IntToStr(ALote) +
                 BoolToStr(AImprimir, ', Imprimir', '') +
                 BoolToStr(AZipado, ', Zipado', '') + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_Enviar', logNormal);

    NFeABIDM.Travar;
    try
      with NFeABIDM.ACBrNFeABI1 do
      begin
        if NotasFiscais.Count <= 0 then
          raise EACBrLibException.Create(ErrEnvio, 'ERRO: Nenhuma NFeABI adicionada ao Lote');

        if NotasFiscais.Count > 1 then
           raise EACBrLibException.Create(ErrEnvio, 'ERRO: Conjunto de NFeABI transmitidas (máximo de 1 NFeABI)' +
                                                    ' excedido. Quantidade atual: ' + IntToStr(NotasFiscais.Count));

        GravarLog('NFeABI_Enviar, Limpando Resp', logParanoico);
        Resposta := '';
        WebServices.Enviar.Clear;

        GravarLog('NFeABI_Enviar, Assinando', logCompleto);
        NotasFiscais.Assinar;

        try
          GravarLog('NFeABI_Enviar, Validando', logCompleto);
          NotasFiscais.Validar;
        except
          on E: EACBrNFeABIException do
          begin
            Result := SetRetorno(ErrValidacaoNFeABI, ConverterStringSaida(E.Message));
            Exit;
          end;
        end;

        if (ALote = 0) then
          WebServices.Enviar.Lote := '1'
        else
          WebServices.Enviar.Lote := IntToStr(ALote);

        GravarLog('NFeABI_Enviar, Enviando', logCompleto);
        WebServices.Enviar.Zipado := AZipado;
        WebServices.Enviar.Executar;

        RespEnvio := TEnvioResposta.Create(Config.TipoResposta, Config.CodResposta);
        try
          GravarLog('NFeABI_Enviar, Proces.Resp Enviar', logParanoico);
          RespEnvio.Processar(NFeABIDM.ACBrNFeABI1);
          Resposta := RespEnvio.Gerar;
        finally
          RespEnvio.Free;
        end;

        if AImprimir then
        begin
          try
            NFeABIDM.ConfigurarImpressao('', True);

            ImpCount := 0;
            for i := 0 to NotasFiscais.Count - 1 do
            begin
              if NotasFiscais.Items[i].Confirmado then
                begin
                  GravarLog('NFeABI_Enviar, Imprimindo NFeABI['+IntToStr(i+1)+'], '+NotasFiscais.Items[i].NFeABI.infNFeABI.ID, logNormal);
                  NotasFiscais.Items[i].ImprimirPDF;
                  Inc(ImpCount);
                end;
            end;

            if ImpCount > 0 then
              begin
                ImpResp := TLibImpressaoResposta.Create(ImpCount, Config.TipoResposta, Config.CodResposta);
                try
                  GravarLog('NFeABI_Enviar, Proces.Resp Impressao', logParanoico);
                  Resposta := Resposta + sLineBreak + ImpResp.Gerar;
                finally
                  ImpResp.Free;
                end;
              end;
          finally
            NFeABIDM.FinalizarImpressao;
          end;
        end;

        MoverStringParaPChar(Resposta, sResposta, esTamanho);
        Result := SetRetorno(ErrOK, Resposta);
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: EACBrDFeExceptionTimeOut do
      Result := SetRetorno(ErrTimeOut, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.Consultar(const eChaveOuNFeABI: PAnsiChar;
  AExtrairEventos: Boolean; const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
var
  EhArquivo: Boolean;
  ChaveOuNFeABI: String;
  Resp: TConsultaNFeABIResposta;
  Resposta: AnsiString;
begin
  try
    ChaveOuNFeABI := ConverterStringEntrada(eChaveOuNFeABI);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_Consultar(' + ChaveOuNFeABI + ',' + BoolToStr(AExtrairEventos, True) + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_Consultar', logNormal);

    NFeABIDM.Travar;
    try
      EhArquivo := StringEhArquivo(ChaveOuNFeABI);

      if EhArquivo and not ValidarChave(ChaveOuNFeABI) then
      begin
        VerificarArquivoExiste(ChaveOuNFeABI);
        NFeABIDM.ACBrNFeABI1.NotasFiscais.LoadFromFile(ChaveOuNFeABI);
      end;

      if NFeABIDM.ACBrNFeABI1.NotasFiscais.Count = 0 then
      begin
        if ValidarChave(ChaveOuNFeABI) then
          NFeABIDM.ACBrNFeABI1.WebServices.Consulta.NFeABIChave := ChaveOuNFeABI
        else
          raise EACBrLibException.Create(ErrChaveNFeABI, Format(SErrChaveInvalida, [ChaveOuNFeABI]));
      end
      else
        NFeABIDM.ACBrNFeABI1.WebServices.Consulta.NFeABIChave := NFeABIDM.ACBrNFeABI1.NotasFiscais.Items[NFeABIDM.ACBrNFeABI1.NotasFiscais.Count - 1].NumID;

      NFeABIDM.ACBrNFeABI1.WebServices.Consulta.ExtrairEventos := AExtrairEventos;
      Resp := TConsultaNFeABIResposta.Create(Config.TipoResposta, Config.CodResposta);
      try
        with NFeABIDM.ACBrNFeABI1 do
        begin
          WebServices.Consulta.Executar;
          Resp.Processar(NFeABIDM.ACBrNFeABI1);

          Resposta := Resp.Gerar;
          MoverStringParaPChar(Resposta, sResposta, esTamanho);
          Result := SetRetorno(ErrOK, Resposta);
        end;
      finally
        Resp.Free;
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: EACBrDFeExceptionTimeOut do
      Result := SetRetorno(ErrTimeOut, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.Cancelar(const eChave, eJustificativa,
  eCNPJCPF: PAnsiChar; ALote: Integer; const sResposta: PAnsiChar;
  var esTamanho: Integer): Integer;
var
  AChave, AJustificativa, ACNPJCPF: String;
  Resp: TEventoResposta;
  Resposta: AnsiString;
begin
  try
    AChave := ConverterStringEntrada(eChave);
    AJustificativa := ConverterStringEntrada(eJustificativa);
    ACNPJCPF := ConverterStringEntrada(eCNPJCPF);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_Cancelar(' + AChave + ',' + AJustificativa + ',' + ACNPJCPF + ',' + IntToStr(ALote) + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_Cancelar', logNormal);

    NFeABIDM.Travar;
    try
      if not ValidarChave(AChave) then
        raise EACBrLibException.Create(ErrChaveNFeABI, Format(SErrChaveInvalida, [AChave]))
      else
        NFeABIDM.ACBrNFeABI1.WebServices.Consulta.NFeABIChave := AChave;

      if not NFeABIDM.ACBrNFeABI1.WebServices.Consulta.Executar then
        raise EACBrLibException.Create(ErrConsulta, NFeABIDM.ACBrNFeABI1.WebServices.Consulta.Msg);

      NFeABIDM.ACBrNFeABI1.EventoNFeABI.Evento.Clear;
      with NFeABIDM.ACBrNFeABI1.EventoNFeABI.Evento.New do
      begin
        InfEvento.CNPJCPF := ACNPJCPF;
        if Trim(Infevento.CNPJCPF) = '' then
          InfEvento.CNPJCPF := Copy(RemoverLiteralChave(NFeABIDM.ACBrNFeABI1.WebServices.Consulta.NFeABIChave), 7, 14)
        else
        begin
          if not ValidarCNPJouCPF(ACNPJCPF) then
            raise EACBrLibException.Create(ErrCNPJ, Format(SErrCNPJCPFInvalido, [ACNPJCPF]));
        end;

        InfEvento.nSeqEvento := 1;
        InfEvento.tpAmb := TACBrTipoAmbiente(NFeABIDM.ACBrNFeABI1.Configuracoes.WebServices.Ambiente);
        InfEvento.cOrgao := StrToIntDef(Copy(RemoverLiteralChave(NFeABIDM.ACBrNFeABI1.WebServices.Consulta.NFeABIChave), 1, 2), 0);
        InfEvento.dhEvento := Now;
        InfEvento.tpEvento := teCancelamento;
        InfEvento.chNFeABI := NFeABIDM.ACBrNFeABI1.WebServices.Consulta.NFeABIChave;
        InfEvento.detEvento.nProt := NFeABIDM.ACBrNFeABI1.WebServices.Consulta.Protocolo;
        InfEvento.detEvento.xJust := AJustificativa;
      end;

      if (ALote = 0) then
        ALote := 1;

      NFeABIDM.ACBrNFeABI1.WebServices.EnvEvento.idLote := ALote;
      NFeABIDM.ACBrNFeABI1.WebServices.EnvEvento.Executar;

      Resp := TEventoResposta.Create(Config.TipoResposta, Config.CodResposta);
      try
        Resp.Processar(NFeABIDM.ACBrNFeABI1);
        Resposta := Resp.Gerar;
      finally
        Resp.Free;
      end;

      MoverStringParaPChar(Resposta, sResposta, esTamanho);
      Result := SetRetorno(ErrOK, Resposta);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: EACBrDFeExceptionTimeOut do
      Result := SetRetorno(ErrTimeOut, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.EnviarEvento(idLote: Integer;
  const sResposta: PAnsiChar; var esTamanho: Integer): Integer;
var
  i, j: Integer;
  Resp: TEventoResposta;
  Resposta, chNFeABI: String;
begin
  try
    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_EnviarEvento(' + IntToStr(idLote) + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_EnviarEvento', logNormal);

    NFeABIDM.Travar;
    try
      with NFeABIDM.ACBrNFeABI1 do
      begin
        if EventoNFeABI.Evento.Count = 0 then
          raise EACBrLibException.Create(ErrEnvioEvento, 'ERRO: Nenhum Evento adicionado ao Lote');

        if EventoNFeABI.Evento.Count > 1 then
          raise EACBrLibException.Create(ErrEnvioEvento,  'ERRO: Conjunto de Eventos transmitidos (máximo de 1) ' +
                                                          'excedido. Quantidade atual: ' + IntToStr(EventoNFeABI.Evento.Count));

        {Atribuir nSeqEvento, CNPJ, Chave e/ou Protocolo quando não especificar}
        for i := 0 to EventoNFeABI.Evento.Count - 1 do
        begin
          if EventoNFeABI.Evento.Items[i].InfEvento.nSeqEvento = 0 then
            EventoNFeABI.Evento.Items[i].InfEvento.nSeqEvento := 1;

          EventoNFeABI.Evento.Items[i].InfEvento.tpAmb := TACBrTipoAmbiente(Configuracoes.WebServices.Ambiente);

          if NotasFiscais.Count > 0 then
          begin
           chNFeABI := RemoverLiteralChave(EventoNFeABI.Evento.Items[i].InfEvento.chNFeABI);

           // Se tem a chave da NFeABI no Evento, procure por ela nas notas carregadas //
            if NaoEstaVazio(chNFeABI) then
            begin
              for j := 0 to NotasFiscais.Count - 1 do
              begin
                if chNFeABI = NotasFiscais.Items[j].NumID then
                 Break;
              end;

              if j = NotasFiscais.Count then
                raise EACBrLibException.Create(ErrEnvioEvento, 'Não existe NFeABI com a chave [' + chNFeABI + '] carregada');
            end
            else
             j := 0;

            if trim(EventoNFeABI.Evento.Items[i].InfEvento.CNPJCPF) = '' then
              EventoNFeABI.Evento.Items[i].InfEvento.CNPJCPF := NotasFiscais.Items[j].NFeABI.Emit.CNPJCPF;

            if chNFeABI = '' then
              EventoNFeABI.Evento.Items[i].InfEvento.chNFeABI := NotasFiscais.Items[j].NumID;

            if Trim(EventoNFeABI.Evento.Items[i].InfEvento.detEvento.nProt) = '' then
            begin
              if EventoNFeABI.Evento.Items[i].InfEvento.tpEvento = teCancelamento then
              begin
                EventoNFeABI.Evento.Items[i].InfEvento.detEvento.nProt := NotasFiscais.Items[j].NFeABI.procNFeABI.nProt;

                if Trim(EventoNFeABI.Evento.Items[i].infEvento.detEvento.nProt) = '' then
                begin
                  WebServices.Consulta.NFeABIChave := EventoNFeABI.Evento.Items[i].InfEvento.chNFeABI;

                  if not WebServices.Consulta.Executar then
                    raise EACBrLibException.Create(ErrEnvioEvento, WebServices.Consulta.Msg);

                  EventoNFeABI.Evento.Items[i].InfEvento.detEvento.nProt := WebServices.Consulta.Protocolo;
                end;
              end;
            end;
           end;
        end;

        if (idLote = 0) then
           idLote := 1;

        WebServices.EnvEvento.idLote := idLote;
        WebServices.EnvEvento.Executar;
      end;

      Resp := TEventoResposta.Create(Config.TipoResposta, Config.CodResposta);
      try
        Resp.Processar(NFeABIDM.ACBrNFeABI1);
        Resposta := Resp.Gerar;
      finally
        Resp.Free;
      end;

      MoverStringParaPChar(Resposta, sResposta, esTamanho);
      Result := SetRetorno(ErrOK, Resposta);
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: EACBrDFeExceptionTimeOut do
      Result := SetRetorno(ErrTimeOut, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.EnviarEmail(const ePara, eXmlNFeABI: PAnsiChar;
  const AEnviaPDF: Boolean; const eAssunto, eCC, eAnexos, eMensagem: PAnsiChar
  ): Integer;
var
  Resposta, APara, AXmlNFeABI, AAssunto, ACC, AAnexos, AMensagem: String;
  slMensagemEmail, slCC, slAnexos: TStringList;
  EhArquivo, LXmlCarregado: Boolean;
  Resp: TLibNFeABIResposta;
  LNFeABIEnviar : TACBrNFeABI;
begin
  try
    APara := ConverterStringEntrada(ePara);
    AXmlNFeABI := ConverterStringEntrada(eXmlNFeABI);
    AAssunto := ConverterStringEntrada(eAssunto);
    ACC := ConverterStringEntrada(eCC);
    AAnexos := ConverterStringEntrada(eAnexos);
    AMensagem := ConverterStringEntrada(eMensagem);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_EnviarEmail(' + APara + ',' + AXmlNFeABI + ',' + BoolToStr(AEnviaPDF, 'PDF', '') + ',' + AAssunto + ',' + ACC + ',' + AAnexos + ',' + AMensagem + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_EnviarEmail', logNormal);

    NFeABIDM.Travar;
    try
      LNFeABIEnviar := TACBrNFeABI.Create(NFeABIDM.ACBrNFeABI1);
      try
        if (AEnviaPDF) then
          NFeABIDM.ConfigurarImpressao('', True);

        LNFeABIEnviar.MAIL := NFeABIDM.ACBrMail1;
        LNFeABIEnviar.DANFEABI := NFeABIDM.ACBrNFeABI1.DANFEABI;

        EhArquivo := StringEhArquivo(AXmlNFeABI);

        if EhArquivo then
          VerificarArquivoExiste(AXmlNFeABI);

        if EhArquivo then
          LXmlCarregado := LNFeABIEnviar.NotasFiscais.LoadFromFile(AXmlNFeABI)
        else
          LXmlCarregado := LNFeABIEnviar.NotasFiscais.LoadFromString(AXmlNFeABI);

        if not LXmlCarregado then
          raise EACBrLibException.Create(ErrEnvio, 'Erro Caminho ou conteudo do XML inválido, não foi possível fazer a leitura do conteúdo do XML');

        if LNFeABIEnviar.NotasFiscais.Count = 0 then
          raise EACBrLibException.Create(ErrEnvio, Format(SInfNFeABICarregadas, [LNFeABIEnviar.NotasFiscais.Count]))
        else
        begin
          slMensagemEmail := TStringList.Create;
          slCC := TStringList.Create;
          slAnexos := TStringList.Create;

          Resp := TLibNFeABIResposta.Create('EnviaEmail', Config.TipoResposta, Config.CodResposta);
          try
            slMensagemEmail.DelimitedText := sLineBreak;
            slMensagemEmail.Text := StringReplace(AMensagem, ';', sLineBreak, [rfReplaceAll]);

            slCC.DelimitedText := sLineBreak;
            slCC.Text := StringReplace(ACC, ';', sLineBreak, [rfReplaceAll]);

            slAnexos.DelimitedText := sLineBreak;
            slAnexos.Text := StringReplace(AAnexos, ';', sLineBreak, [rfReplaceAll]);

            LNFeABIEnviar.NotasFiscais[0].EnviarEmail(
              APara,
              AAssunto,
              slMensagemEmail,
              AEnviaPDF, // Enviar PDF junto
              slCC,      // Lista com emails que serão enviado cópias - TStrings
              slAnexos); // Lista de slAnexos - TStrings

            Resp.Msg := 'Email enviado com sucesso';
            Resposta := Resp.Gerar;

            Result := SetRetorno(ErrOK, Resposta);
          finally
            Resp.Free;
            slCC.Free;
            slAnexos.Free;
            slMensagemEmail.Free;
            if (AEnviaPDF) then NFeABIDM.FinalizarImpressao;
          end;
        end;
      finally
        LNFeABIEnviar.Free;
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.EnviarEmailEvento(const ePara, eXmlEvento, eXmlNFeABI: PAnsiChar; const AEnviaPDF: Boolean;
  const eAssunto, eCC, eAnexos, eMensagem: PAnsiChar): Integer;
var
  APara, AXmlEvento, AXmlNFeABI, AAssunto, ACC, AAnexos, AMensagem, ArqPDF: string;
  LNomeArq: string;
  LStream: TStream;
  slMensagemEmail, slCC, slAnexos: TStringList;
  EhArquivo: boolean;
  EhArquivoEvento: boolean;
  Resposta: TLibNFeABIResposta;
  LNFeABIEnviar : TACBrNFeABI;
begin
  try
    APara := ConverterStringEntrada(ePara);
    AXmlEvento := ConverterStringEntrada(eXmlEvento);
    AXmlNFeABI := ConverterStringEntrada(eXmlNFeABI);
    AAssunto := ConverterStringEntrada(eAssunto);
    ACC := ConverterStringEntrada(eCC);
    AAnexos := ConverterStringEntrada(eAnexos);
    AMensagem := ConverterStringEntrada(eMensagem);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_EnviarEmailEvento(' + APara + ',' + AXmlEvento + ',' + AXmlNFeABI + ',' +
                 BoolToStr(AEnviaPDF, 'PDF', '') + ',' + AAssunto + ',' + ACC + ',' + AAnexos + ',' + AMensagem +
                 ' )', logCompleto, True)
    else
      GravarLog('NFeABI_EnviarEmailEvento', logNormal);

    NFeABIDM.Travar;
    try
      LNFeABIEnviar := TACBrNFeABI.Create(nil);
      try
        with LNFeABIEnviar do
        begin
          EventoNFeABI.Evento.Clear;
          NotasFiscais.Clear;

          EhArquivoEvento := StringEhArquivo(AXmlEvento);

          if EhArquivoEvento then
            VerificarArquivoExiste(AXmlEvento);

          if EhArquivoEvento then
            EventoNFeABI.LerXML(AXmlEvento)
          else
            EventoNFeABI.LerXMLFromString(AXmlEvento);

          EhArquivo := StringEhArquivo(AXmlNFeABI);

          if EhArquivo then
            VerificarArquivoExiste(AXmlNFeABI);

          if EhArquivo then
            NotasFiscais.LoadFromFile(AXmlNFeABI)
          else
            NotasFiscais.LoadFromString(AXmlNFeABI);

          if NotasFiscais.Count <= 0 then
            raise EACBrLibException.Create(ErrEnvio, Format(SInfNFeABICarregadas, [NotasFiscais.Count]));

          if EventoNFeABI.Evento.Count = 0 then
            raise EACBrLibException.Create(ErrEnvio, Format(SInfEventosCarregados, [EventoNFeABI.Evento.Count]))
          else
          begin
            slMensagemEmail := TStringList.Create;
            slCC := TStringList.Create;
            slAnexos := TStringList.Create;
            Resposta := TLibNFeABIResposta.Create('EnviaEmail', Config.TipoResposta, Config.CodResposta);
            LStream := TMemoryStream.Create;

            try
              LNomeArq := RemoverLiteralChave(EventoNFeABI.Evento[0].Infevento.id) + '-procEventoNFeABI';

              if AEnviaPDF then
              begin
                try
                  NFeABIDM.ConfigurarImpressao('', True, '', LNFeABIEnviar);
                  ImprimirEventoPDF;

                  ArqPDF := DANFEABI.ArquivoPDF;
                except
                  raise EACBrLibException.Create(ErrRetorno, 'Erro ao criar o arquivo PDF');
                end;
              end;

              MAIL := NFeABIDM.ACBrMail1;
              with MAIL do
              begin
                slMensagemEmail.DelimitedText := sLineBreak;
                slMensagemEmail.Text := StringReplace(AMensagem, ';', sLineBreak, [rfReplaceAll]);

                slCC.DelimitedText := sLineBreak;
                slCC.Text := StringReplace(ACC, ';', sLineBreak, [rfReplaceAll]);

                slAnexos.DelimitedText := sLineBreak;
                slAnexos.Text := StringReplace(AAnexos, ';', sLineBreak, [rfReplaceAll]);

                if EhArquivoEvento then
                  slAnexos.Add(AXmlEvento)
                else
                begin
                  LNomeArq := LNomeArq + '.xml';
                  LStream.Size := 0;
                  WriteStrToStream(LStream, AnsiString(AXmlEvento));
                end;

                if AEnviaPDF then
                  slAnexos.Add(ArqPDF);

                try
                  if EhArquivoEvento then
                  begin
                    EnviarEmail(
                       APara,
                       AAssunto,
                       slMensagemEmail,
                       slCC,
                       slAnexos);
                  end
                  else
                  begin
                    EnviarEmail(
                       APara,
                       AAssunto,
                       slMensagemEmail,
                       slCC,
                       slAnexos,
                       LStream,
                       LNomeArq);
                  end;

                  Resposta.Msg := 'Email enviado com sucesso';
                  Result := SetRetorno(ErrOK, Resposta.Gerar);
                except
                  on E: Exception do
                    raise EACBrLibException.Create(ErrRetorno, 'Erro ao enviar email' + sLineBreak + E.Message);
                end;
              end;
            finally
              LStream.Free;
              Resposta.Free;
              slCC.Free;
              slAnexos.Free;
              slMensagemEmail.Free;
              if (AEnviaPDF) then NFeABIDM.FinalizarImpressao;
            end;
          end;
        end;
      finally
        LNFeABIEnviar.Free;
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.Imprimir(const cImpressora: PAnsiChar;
  nNumCopias: Integer; bMostrarPreview: PAnsiChar): Integer;
var
  Resposta: TLibImpressaoResposta;
  Impressora, MostrarPreview: String;
begin
  try
    Impressora := ConverterStringEntrada(cImpressora);
    MostrarPreview := ConverterStringEntrada(bMostrarPreview);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_Imprimir('  + Impressora + ',' + IntToStr(nNumCopias) + ',' + MostrarPreview + ')', logCompleto, True)
    else
      GravarLog('NFeABI_Imprimir', logNormal);

    NFeABIDM.Travar;
    try
      Resposta := TLibImpressaoResposta.Create(NFeABIDM.ACBrNFeABI1.NotasFiscais.Count, Config.TipoResposta, Config.CodResposta);
      try
        NFeABIDM.ConfigurarImpressao(Impressora, True, MostrarPreview);
        if nNumCopias > 0 then
          NFeABIDM.ACBrNFeABI1.DANFEABI.NumCopias := nNumCopias;

        NFeABIDM.ACBrNFeABI1.NotasFiscais.ImprimirPDF;
        Resposta.Msg := NFeABIDM.ACBrNFeABI1.DANFEABI.ArquivoPDF;
        Result := SetRetorno(ErrOK, Resposta.Gerar);
      finally
        NFeABIDM.FinalizarImpressao;
        Resposta.Free;
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.ImprimirPDF: Integer;
var
  Resposta: TLibImpressaoResposta;
begin
  try
    GravarLog('NFeABI_ImprimirPDF', logNormal);

    NFeABIDM.Travar;
    try
      Resposta := TLibImpressaoResposta.Create(NFeABIDM.ACBrNFeABI1.NotasFiscais.Count, Config.TipoResposta, Config.CodResposta);
      try
        NFeABIDM.ConfigurarImpressao('', True);
        try
          NFeABIDM.ACBrNFeABI1.NotasFiscais.ImprimirPDF;
          Resposta.Msg := NFeABIDM.ACBrNFeABI1.DANFEABI.ArquivoPDF;
          Result := SetRetorno(ErrOK, Resposta.Gerar);
        finally
          NFeABIDM.FinalizarImpressao;
        end;
      finally
        Resposta.Free;
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.SalvarPDF(const sResposta: PAnsiChar;
  var esTamanho: Integer): Integer;
var
  AStream: TMemoryStream;
  Resposta: AnsiString;
begin
  try
    GravarLog('NFeABI_SalvarPDF', logNormal);

    NFeABIDM.Travar;
    try
      AStream := TMemoryStream.Create;
      try
        NFeABIDM.ConfigurarImpressao('', True);
        NFeABIDM.ACBrNFeABI1.DANFEABI.ImprimirDANFEABIPDF(AStream);
        Resposta := StreamToBase64(AStream);

        MoverStringParaPChar(Resposta, sResposta, esTamanho);
        Result := SetRetorno(ErrOK, Resposta);
      finally
        NFeABIDM.FinalizarImpressao;
        AStream.Free;
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.ImprimirEvento(const eArquivoXmlNFeABI,
  eArquivoXmlEvento: PAnsiChar): Integer;
var
  EhArquivo: Boolean;
  AArquivoXmlNFeABI: String;
  AArquivoXmlEvento: String;
  Resposta: TLibImpressaoResposta;
begin
  try
    AArquivoXmlNFeABI := ConverterStringEntrada(eArquivoXmlNFeABI);
    AArquivoXmlEvento := ConverterStringEntrada(eArquivoXmlEvento);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_ImprimirEvento(' + AArquivoXmlNFeABI + ',' + AArquivoXmlEvento + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_ImprimirEvento', logNormal);

    NFeABIDM.Travar;
    try
      Resposta := TLibImpressaoResposta.Create(NFeABIDM.ACBrNFeABI1.EventoNFeABI.Evento.Count, Config.TipoResposta, Config.CodResposta);
      try
        EhArquivo := StringEhArquivo(AArquivoXmlNFeABI);

        if EhArquivo then
          VerificarArquivoExiste(AArquivoXmlNFeABI);

        if EhArquivo then
          NFeABIDM.ACBrNFeABI1.NotasFiscais.LoadFromFile(AArquivoXmlNFeABI)
        else
          NFeABIDM.ACBrNFeABI1.NotasFiscais.LoadFromString(AArquivoXmlNFeABI);

        EhArquivo := StringEhArquivo(AArquivoXmlEvento);

        if EhArquivo then
          VerificarArquivoExiste(AArquivoXmlEvento);

        if EhArquivo then
          NFeABIDM.ACBrNFeABI1.EventoNFeABI.LerXML(AArquivoXmlEvento)
        else
          NFeABIDM.ACBrNFeABI1.EventoNFeABI.LerXMLFromString(AArquivoXmlEvento);

        NFeABIDM.ConfigurarImpressao('', True);
        NFeABIDM.ACBrNFeABI1.ImprimirEventoPDF;

        Resposta.Msg := NFeABIDM.ACBrNFeABI1.DANFEABI.ArquivoPDF;
        Result := SetRetorno(ErrOK, Resposta.Gerar);
      finally
        NFeABIDM.FinalizarImpressao;
        Resposta.Free;
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.ImprimirEventoPDF(const eArquivoXmlNFeABI,
  eArquivoXmlEvento: PAnsiChar): Integer;
var
  EhArquivo: Boolean;
  AArquivoXmlNFeABI: String;
  AArquivoXmlEvento: String;
  Resposta: TLibImpressaoResposta;
begin
  try
    AArquivoXmlNFeABI := ConverterStringEntrada(eArquivoXmlNFeABI);
    AArquivoXmlEvento := ConverterStringEntrada(eArquivoXmlEvento);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_ImprimirEventoPDF(' + AArquivoXmlNFeABI + ',' + AArquivoXmlEvento + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_ImprimirEventoPDF', logNormal);

    NFeABIDM.Travar;
    try
      Resposta := TLibImpressaoResposta.Create(NFeABIDM.ACBrNFeABI1.EventoNFeABI.Evento.Count, Config.TipoResposta, Config.CodResposta);
      try
        EhArquivo := StringEhArquivo(AArquivoXmlNFeABI);

        if EhArquivo then
          VerificarArquivoExiste(AArquivoXmlNFeABI);

        if EhArquivo then
          NFeABIDM.ACBrNFeABI1.NotasFiscais.LoadFromFile(AArquivoXmlNFeABI)
        else
          NFeABIDM.ACBrNFeABI1.NotasFiscais.LoadFromString(AArquivoXmlNFeABI);

        EhArquivo := StringEhArquivo(AArquivoXmlEvento);

        if EhArquivo then
          VerificarArquivoExiste(AArquivoXmlEvento);

        if EhArquivo then
          NFeABIDM.ACBrNFeABI1.EventoNFeABI.LerXML(AArquivoXmlEvento)
        else
          NFeABIDM.ACBrNFeABI1.EventoNFeABI.LerXMLFromString(AArquivoXmlEvento);

        NFeABIDM.ConfigurarImpressao('', True);
        NFeABIDM.ACBrNFeABI1.ImprimirEventoPDF;

        Resposta.Msg := NFeABIDM.ACBrNFeABI1.DANFEABI.ArquivoPDF;
        Result := SetRetorno(ErrOK, Resposta.Gerar);
      finally
        NFeABIDM.FinalizarImpressao;
        Resposta.Free;
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

function TACBrLibNFeABI.SalvarEventoPDF(const eArquivoXmlNFeABI,
  eArquivoXmlEvento, sResposta: PAnsiChar; var esTamanho: Integer): Integer;
var
  EhArquivo: Boolean;
  AArquivoXmlNFeABI: String;
  AArquivoXmlEvento: String;
  AStream: TMemoryStream;
  Resposta: AnsiString;
begin
  try
    AArquivoXmlNFeABI := ConverterStringEntrada(eArquivoXmlNFeABI);
    AArquivoXmlEvento := ConverterStringEntrada(eArquivoXmlEvento);

    if Config.Log.Nivel > logNormal then
      GravarLog('NFeABI_SalvarEventoPDF(' + AArquivoXmlNFeABI + ',' + AArquivoXmlEvento + ' )', logCompleto, True)
    else
      GravarLog('NFeABI_SalvarEventoPDF', logNormal);

    NFeABIDM.Travar;
    try
      AStream := TMemoryStream.Create;
      try
        EhArquivo := StringEhArquivo(AArquivoXmlNFeABI);

        if EhArquivo then
          VerificarArquivoExiste(AArquivoXmlNFeABI);

        if EhArquivo then
          NFeABIDM.ACBrNFeABI1.NotasFiscais.LoadFromFile(AArquivoXmlNFeABI)
        else
          NFeABIDM.ACBrNFeABI1.NotasFiscais.LoadFromString(AArquivoXmlNFeABI);

        EhArquivo := StringEhArquivo(AArquivoXmlEvento);

        if EhArquivo then
          VerificarArquivoExiste(AArquivoXmlEvento);

        if EhArquivo then
          NFeABIDM.ACBrNFeABI1.EventoNFeABI.LerXML(AArquivoXmlEvento)
        else
          NFeABIDM.ACBrNFeABI1.EventoNFeABI.LerXMLFromString(AArquivoXmlEvento);

        NFeABIDM.ConfigurarImpressao('', True);

        NFeABIDM.ACBrNFeABI1.DANFEABI.ImprimirEVENTOPDF(AStream);

        Resposta := StreamToBase64(AStream);

        MoverStringParaPChar(Resposta, sResposta, esTamanho);
        Result := SetRetorno(ErrOK, Resposta);
      finally
        NFeABIDM.FinalizarImpressao;
        AStream.Free;
      end;
    finally
      NFeABIDM.Destravar;
    end;
  except
    on E: EACBrLibException do
      Result := SetRetorno(E.Erro, ConverterStringSaida(E.Message));

    on E: Exception do
      Result := SetRetorno(ErrExecutandoMetodo, ConverterStringSaida(E.Message));
  end;
end;

end.

