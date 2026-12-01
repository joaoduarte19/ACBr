{*******************************************************************************}
{ Projeto: ACBrMonitor                                                          }
{  Executavel multiplataforma que faz uso do conjunto de componentes ACBr para  }
{ criar uma interface de comunicação com equipamentos de automacao comercial.   }
{                                                                               }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida                }
{                                                                               }
{ Colaboradores nesse arquivo: Renato Rubinho                                   }
{                                                                               }
{  Você pode obter a última versão desse arquivo na pagina do  Projeto ACBr     }
{ Componentes localizado em      http://www.sourceforge.net/projects/acbr       }
{                                                                               }
{  Esta biblioteca é software livre; você pode redistribuí-la e/ou modificá-la  }
{ sob os termos da Licença Pública Geral Menor do GNU conforme publicada pela   }
{ Free Software Foundation; tanto a versão 2.1 da Licença, ou (a seu critério)  }
{ qualquer versão posterior.                                                    }
{                                                                               }
{  Esta biblioteca é distribuída na expectativa de que seja útil, porém, SEM    }
{ NENHUMA GARANTIA; nem mesmo a garantia implícita de COMERCIABILIDADE OU       }
{ ADEQUAÇÃO A UMA FINALIDADE ESPECÍFICA. Consulte a Licença Pública Geral Menor }
{ do GNU para mais detalhes. (Arquivo LICENÇA.TXT ou LICENSE.TXT)               }
{                                                                               }
{  Você deve ter recebido uma cópia da Licença Pública Geral Menor do GNU junto }
{ com esta biblioteca; se não, escreva para a Free Software Foundation, Inc.,   }
{ no endereço 59 Temple Street, Suite 330, Boston, MA 02111-1307 USA.           }
{ Você também pode obter uma copia da licença em:                               }
{ http://www.opensource.org/licenses/gpl-license.php                            }
{                                                                               }
{ Daniel Simões de Almeida - daniel@projetoacbr.com.br - www.projetoacbr.com.br }
{        Rua Cel.Aureliano de Camargo, 963 - Tatuí - SP - 18270-170             }
{                                                                               }
{*******************************************************************************}
{$I ACBr.inc}

unit DoACBrNFeABIUnit;

interface

uses
  Classes, SysUtils, ACBrUtil.Base, ACBrUtil.Strings, ACBrUtil.FilesIO, ACBrUtil.Math,
  ACBrLibNFeABIRespostas, ACBrNFeABI, ACBrLibResposta, ACBrMonitorConfig,
  ACBrMonitorConsts, ACBrDFeUtil, UtilUnit, DoACBrDFeUnit,
  CmdUnit, ACBrXmlBase, ACBrNFeABI.EventoClass, ACBrDFe.Conversao;

type

{ TACBrObjetoNFeABI }

TACBrObjetoNFeABI = class(TACBrObjetoDFe)
private
  fACBrNFeABI: TACBrNFeABI;
public
  constructor Create(AConfig: TMonitorConfig; ACBrNFeABI: TACBrNFeABI); reintroduce;
  procedure Executar(ACmd: TACBrCmd); override;

  function GerarNFeABIIni(XML: string): string;
  procedure RespostaNotasFiscais(pImprimir: Boolean);

  procedure RespostaEnvio;
  procedure RespostaStatus;
  procedure RespostaConsulta;
  procedure RespostaEvento;

  property ACBrNFeABI: TACBrNFeABI read fACBrNFeABI;
end;

{ TACBrCarregarNFeABI }

TACBrCarregarNFeABI = class(TACBrCarregarDFe)
protected
  procedure CarregarDFePath( const AValue: String ); override;
  procedure CarregarDFeXML( const AValue: String ); override;
  function ValidarDFe( const AValue: String ): Boolean; override;
public
  constructor Create(AACBrDFe: TACBrNFeABI; AXMLorFile: String; ARetornaFalha: Boolean = True ); reintroduce;
end;

{ TACBrCarregarNFeABIEvento }

TACBrCarregarNFeABIEvento = class(TACBrCarregarDFe)
protected
  procedure CarregarDFePath( const AValue: String ); override;
  procedure CarregarDFeXML( const AValue: String ); override;
  function ValidarDFe( const AValue: String ): Boolean; override;
public
  constructor Create(AACBrDFe: TACBrNFeABI; AXMLorFile: String ); reintroduce;
end;

{ TMetodoCancelarNFeABI }
TMetodoCancelarNFeABI = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoImprimirDANFeABI }
TMetodoImprimirDANFeABI = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoImprimirDANFeABIPDF }
TMetodoImprimirDANFeABIPDF = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoCriarNFeABI }
TMetodoCriarNFeABI = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoEnviarNFeABI }
TMetodoEnviarNFeABI = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoCriarEnviarNFeABI }
TMetodoCriarEnviarNFeABI = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoImprimirEvento }
TMetodoImprimirEvento = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoImprimirEventoPDF }
TMetodoImprimirEventoPDF = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoStatusServico}
TMetodoStatusServico = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoValidarNFeABI}
TMetodoValidarNFeABI = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoAssinarNFeABI}
TMetodoAssinarNFeABI = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoConsultarNFeABI}
TMetodoConsultarNFeABI = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoEnviarEmail}
TMetodoEnviarEmail = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoSetAmbiente}
TMetodoSetAmbiente = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoSetVersaoDF}
TMetodoSetVersaoDF = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoLerNFeABI}
TMetodoLerNFeABI = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoFileExists}
TMetodoFileExists = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoCertificadoDataVencimento}
TMetodoCertificadoDataVencimento = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoVersao}
TMetodoVersao = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoGeraChave}
TMetodoGeraChave = class(TACBrMetodo)
private
  FCodUF: integer;
  FCodNumerico: integer;
  FModelo: integer;
  FSerie: integer;
  FnNFeABI: integer;
  FTpEmissao: integer;
  FEmissao: TDateTime;
  FCNPJ: string;
public
  procedure Executar; override;
end;

{ TMetodoCNPJCertificado}
TMetodoCNPJCertificado = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoGetPathNFeABI}
TMetodoGetPathNFeABI = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoGetPathCan}
TMetodoGetPathCan = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoGetPathEvento}
TMetodoGetPathEvento = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoEnviarEvento}
TMetodoEnviarEvento = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoXMLEnviarEvento}
TMetodoXMLEnviarEvento = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoEnviaremailEvento}
TMetodoEnviaremailEvento = class(TACBrMetodo)
public
  procedure Executar; override;
end;

{ TMetodoValidarRegrasNegocios}
TMetodoValidarRegrasNegocios = class(TACBrMetodo)
public
  procedure Executar; override;
end;

implementation

uses
  IniFiles, DateUtils, Forms, strutils,
  ACBrDFeConfiguracoes, ACBrLibConfig,
  ACBrNFeABI.Conversao, DoACBrUnit;

{ TACBrObjetoNFeABI }

constructor TACBrObjetoNFeABI.Create(AConfig: TMonitorConfig; ACBrNFeABI: TACBrNFeABI);
begin
  inherited Create(AConfig);

  fACBrNFeABI := ACBrNFeABI;

  ListaDeMetodos.Add(CMetodostatusservico);
  ListaDeMetodos.Add(CMetodoValidarNFeABI);
  ListaDeMetodos.Add(CMetodoAssinarNFeABI);
  ListaDeMetodos.Add(CMetodoConsultarNFeABI);
  ListaDeMetodos.Add(CMetodoCancelarNFeABI);
  ListaDeMetodos.Add(CMetodoImprimirDANFeABI);
  ListaDeMetodos.Add(CMetodoImprimirDANFeABIPDF);
  ListaDeMetodos.Add(CMetodoImprimirEvento);
  ListaDeMetodos.Add(CMetodoImprimirEventoPDF);
  ListaDeMetodos.Add(CMetodoEnviarNFeABI);
  ListaDeMetodos.Add(CMetodoCriarNFeABI);
  ListaDeMetodos.Add(CMetodoCriarEnviarNFeABI);
  ListaDeMetodos.Add(CMetodoEnviarEmail);
  ListaDeMetodos.Add(CMetodoSetAmbiente);
  ListaDeMetodos.Add(CMetodoSetVersaoDF);
  ListaDeMetodos.Add(CMetodoLerNFeABI);
  ListaDeMetodos.Add(CMetodoFileexist);
  ListaDeMetodos.Add(CMetodoCertificadodatavencimento);
  ListaDeMetodos.Add(CMetodoGerarchave);
  ListaDeMetodos.Add(CMetodoVersao);
  ListaDeMetodos.Add(CMetodoCNPJCertificado);
  ListaDeMetodos.Add(CMetodoGetPathNFeABI);
  ListaDeMetodos.Add(CMetodoGetPathEvento);
  ListaDeMetodos.Add(CMetodoGerarININFeABI);
  ListaDeMetodos.Add(CMetodoEnviarEvento);
  ListaDeMetodos.Add(CMetodoXMLEnviarEvento);
  ListaDeMetodos.Add(CMetodoEnviarEmailEvento);
  ListaDeMetodos.Add(CMetodoValidarRegrasNegocios);
  ListaDeMetodos.Add(CMetodoDataVencimentoCertificado);
  ListaDeMetodos.Add(CMetodoGetPathCan);

  // DoACBr
  ListaDeMetodos.Add(CMetodoSavetofile);
  ListaDeMetodos.Add(CMetodoLoadfromfile);
  ListaDeMetodos.Add(CMetodoLerini);
  ListaDeMetodos.Add(CMetodoSetcertificado);
  ListaDeMetodos.Add(CMetodoRestaurar);
  ListaDeMetodos.Add(CMetodoOcultar);
  ListaDeMetodos.Add(CMetodoEncerrarmonitor);
  ListaDeMetodos.Add(CMetodoAtivo);
  ListaDeMetodos.Add(CMetodoDatahora);
  ListaDeMetodos.Add(CMetodoData);
  ListaDeMetodos.Add(CMetodoHora);
  ListaDeMetodos.Add(CMetodoExit);
  ListaDeMetodos.Add(CMetodoBye);
  ListaDeMetodos.Add(CMetodoFim);
  ListaDeMetodos.Add(CMetodoSair);
end;

procedure TACBrObjetoNFeABI.Executar(ACmd: TACBrCmd);
var
  AMetodoClass: TACBrMetodoClass;
  CmdNum: Integer;
  Ametodo: TACBrMetodo;
  AACBrUnit: TACBrObjetoACBr;
begin
  inherited Executar(ACmd);

  CmdNum := ListaDeMetodos.IndexOf(LowerCase(ACmd.Metodo));
  AMetodoClass := Nil;

  case CmdNum of
    0  : AMetodoClass := TMetodoStatusServico;
    1  : AMetodoClass := TMetodoValidarNFeABI;
    2  : AMetodoClass := TMetodoAssinarNFeABI;
    3  : AMetodoClass := TMetodoConsultarNFeABI;
    4  : AMetodoClass := TMetodoCancelarNFeABI;
    5  : AMetodoClass := TMetodoImprimirDANFeABI;
    6  : AMetodoClass := TMetodoImprimirDANFeABIPDF;
    7  : AMetodoClass := TMetodoImprimirEvento;
    8  : AMetodoClass := TMetodoImprimirEventoPDF;
    9  : AMetodoClass := TMetodoEnviarNFeABI;
    10 : AMetodoClass := TMetodoCriarNFeABI;
    11 : AMetodoClass := TMetodoCriarEnviarNFeABI;
    12 : AMetodoClass := TMetodoEnviarEmail;
    13 : AMetodoClass := TMetodoSetAmbiente;
    14 : AMetodoClass := TMetodoSetVersaoDF;
    15 : AMetodoClass := TMetodoLerNFeABI;
    16 : AMetodoClass := TMetodoFileExists;
    17 : AMetodoClass := TMetodoCertificadoDataVencimento;
    18 : AMetodoClass := TMetodoGeraChave;
    19 : AMetodoClass := TMetodoVersao;
    20 : AMetodoClass := TMetodoCNPJCertificado;
    21 : AMetodoClass := TMetodoGetPathNFeABI;
    22 : AMetodoClass := TMetodoGetPathEvento;
    23 : AMetodoClass := TMetodoLerNFeABI; // GerarIniNFeABI
    24 : AMetodoClass := TMetodoEnviarEvento;
    25 : AMetodoClass := TMetodoXMLEnviarEvento;
    26 : AMetodoClass := TMetodoEnviaremailEvento;
    27 : AMetodoClass := TMetodoValidarRegrasNegocios;
    28 : AMetodoClass := TMetodoCertificadoDataVencimento; // DataVencimentoCertificado
    29 : AMetodoClass := TMetodoGetPathCan;
  else
    begin
      AACBrUnit := TACBrObjetoACBr.Create(Nil); //Instancia DoACBrUnit para validar métodos padrão para todos os objetos
      try
        AACBrUnit.Executar(ACmd);
      finally
        AACBrUnit.Free;
      end;
    end;
  end;

  if Assigned(AMetodoClass) then
  begin
    Ametodo := AMetodoClass.Create(ACmd, Self);
    try
      Ametodo.Executar;
    finally
      Ametodo.Free;
    end;
  end;
end;

procedure TACBrObjetoNFeABI.RespostaEnvio;
var
  Resp: TEnvioResposta;
begin
  Resp := TEnvioResposta.Create(TpResp, codUTF8);
  try
    Resp.Processar(fACBrNFeABI);

    fpCmd.Resposta := fpCmd.Resposta + sLineBreak + fACBrNFeABI.WebServices.Enviar.Msg + sLineBreak;
    fpCmd.Resposta := fpCmd.Resposta + Resp.Gerar;
  finally
    Resp.Free;
  end;
end;

procedure TACBrObjetoNFeABI.RespostaNotasFiscais(pImprimir: Boolean);
var
  I: Integer;
begin
  // O DANFeABI (FPDF) gera apenas PDF
  if not pImprimir then
    Exit;

  with fACBrNFeABI do
  begin
    for I := 0 to NotasFiscais.Count - 1 do
    begin
      if NotasFiscais.Items[I].Confirmado then
      begin
        DoConfiguraDANFeABI(True, '');
        NotasFiscais.Items[I].ImprimirPDF;

        fpCmd.Resposta := fpCmd.Resposta + sLineBreak +
          'PDF=' + NotasFiscais.Items[I].NomeArqPDF;
      end;

      Break;
    end;
  end;
end;

procedure TACBrObjetoNFeABI.RespostaStatus;
var
  Resp: TStatusServicoResposta;
begin
  Resp := TStatusServicoResposta.Create(TpResp, codUTF8);
  try
    Resp.Processar(fACBrNFeABI);

    fpCmd.Resposta := fACBrNFeABI.WebServices.StatusServico.Msg;
    fpCmd.Resposta := fpCmd.Resposta + Resp.Gerar;
  finally
    Resp.Free;
  end;
end;

procedure TACBrObjetoNFeABI.RespostaConsulta;
var
  Resp: TConsultaNFeABIResposta;
begin
  Resp := TConsultaNFeABIResposta.Create(TpResp, codUTF8);
  try
    Resp.Processar(fACBrNFeABI);

    fpCmd.Resposta := fACBrNFeABI.WebServices.Consulta.Msg + sLineBreak;
    fpCmd.Resposta := fpCmd.Resposta + Resp.Gerar;
  finally
    Resp.Free;
  end;
end;

procedure TACBrObjetoNFeABI.RespostaEvento;
var
  Resp: TEventoResposta;
begin
  Resp := TEventoResposta.Create(TpResp, codUTF8);
  try
    Resp.Processar(fACBrNFeABI);

    fpCmd.Resposta := fpCmd.Resposta + Resp.Gerar;
  finally
    Resp.Free;
  end;
end;

function TACBrObjetoNFeABI.GerarNFeABIIni(XML: string): string;
begin
  fACBrNFeABI.NotasFiscais.Clear;

  if FilesExists(XML) then
    fACBrNFeABI.NotasFiscais.LoadFromFile(XML)
  else
    fACBrNFeABI.NotasFiscais.LoadFromString(ConvertStrRecived(XML));

  Result := fACBrNFeABI.NotasFiscais.GerarIni;
end;

{ TACBrCarregarNFeABI }

procedure TACBrCarregarNFeABI.CarregarDFePath( const AValue: String);
begin
  if not ( TACBrNFeABI(FpACBrDFe).NotasFiscais.LoadFromFile( AValue ) ) then
    raise Exception.Create(ACBrStr( Format(SErroNFeABIAbrir, [AValue]) ) );
end;

procedure TACBrCarregarNFeABI.CarregarDFeXML(const AValue: String);
begin
  if not ( TACBrNFeABI(FpACBrDFe).NotasFiscais.LoadFromString( AValue ) ) then
    raise Exception.Create(ACBrStr(SErroNFeABICarregar) );
end;

function TACBrCarregarNFeABI.ValidarDFe( const AValue: String ): Boolean;
begin
  Result := False;
  if ( TACBrNFeABI(FpACBrDFe).NotasFiscais.Count > 0 ) then
    Result:= True;

  if EstaVazio( FPathDFe )then
    FPathDFe := PathWithDelim(TACBrNFeABI(FpACBrDFe).Configuracoes.Arquivos.PathSalvar)
                + AValue;

  if EstaVazio( FPathDFeExtensao )then
    FPathDFeExtensao := PathWithDelim(TACBrNFeABI(FpACBrDFe).Configuracoes.Arquivos.PathSalvar)
                        + AValue + CExtensaoXmlNFeABI ;
end;

constructor TACBrCarregarNFeABI.Create(AACBrDFe: TACBrNFeABI; AXMLorFile: String; ARetornaFalha: Boolean);
begin
  inherited Create(AACBrDFe, AXMLorFile, ARetornaFalha);
end;

{ TACBrCarregarNFeABIEvento }

procedure TACBrCarregarNFeABIEvento.CarregarDFePath( const AValue: String);
begin
  if not ( TACBrNFeABI(FpACBrDFe).EventoNFeABI.LerXML( AValue ) ) then
    raise Exception.Create(ACBrStr( Format(SErroNFeABIAbrir, [AValue]) ) );
end;

procedure TACBrCarregarNFeABIEvento.CarregarDFeXML(const AValue: String);
begin
  if not ( TACBrNFeABI(FpACBrDFe).EventoNFeABI.LerXMLFromString( AValue ) ) then
    raise Exception.Create(ACBrStr(SErroNFeABICarregar) );
end;

function TACBrCarregarNFeABIEvento.ValidarDFe( const AValue: String ): Boolean;
begin
  Result := False;
  if ( TACBrNFeABI(FpACBrDFe).EventoNFeABI.Evento.Count > 0 ) then
    Result:= True;

  if EstaVazio( FPathDFe )then
    FPathDFe := PathWithDelim(TACBrNFeABI(FpACBrDFe).Configuracoes.Arquivos.PathSalvar)
                + AValue;

  if EstaVazio( FPathDFeExtensao )then
    FPathDFeExtensao := PathWithDelim(TACBrNFeABI(FpACBrDFe).Configuracoes.Arquivos.PathSalvar)
                        + AValue + CExtensaoXmlNFeABIEve ;
end;

constructor TACBrCarregarNFeABIEvento.Create(AACBrDFe: TACBrNFeABI; AXMLorFile: String);
begin
  inherited Create(AACBrDFe, AXMLorFile);
end;

{ TMetodoVersao }

procedure TMetodoVersao.Executar;
begin
  fpCmd.Resposta := VersaoACBr;
end;

{ TMetodoGeraChave }

{ Params: 0 - Codigo da UF
          1 - Codigo Numerico
          2 - Modelo
          3 - Serie
          4 - Numero NFeABI
          5 - Tipo de Emissao
          6 - Data Emissao
          7 - CNPJ
}
procedure TMetodoGeraChave.Executar;
begin
  FCodUF := StrToInt(fpCmd.Params(0));
  FCodNumerico := StrToInt(fpCmd.Params(1));
  FModelo := StrToInt(fpCmd.Params(2));
  FSerie := StrToInt(fpCmd.Params(3));
  FnNFeABI := StrToInt(fpCmd.Params(4));
  FTpEmissao := StrToInt(fpCmd.Params(5));
  FEmissao := StrToDateTime(fpCmd.Params(6));
  FCNPJ := fpCmd.Params(7);

  fpCmd.Resposta := GerarChaveAcesso(FCodUF,
    FEmissao, FCNPJ, FSerie,
    FnNFeABI, FTpEmissao,
    FCodNumerico, FModelo);
end;

{ TMetodoCertificadoDataVencimento }

procedure TMetodoCertificadoDataVencimento.Executar;
begin
  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    fpCmd.Resposta := DateToStr(ACBrNFeABI.SSL.CertDataVenc);
  end;
end;

{ TMetodoFileExists }

{ Params: 0 - Arq - String com path do Arquivo
}
procedure TMetodoFileExists.Executar;
var
  Arq: String;
begin
  Arq := fpCmd.Params(0);

  if not FileExists(Arq) then
    raise Exception.Create('Arquivo ' + Arq + ' não encontrado');
end;

{ TMetodoLerNFeABI }

{ Params: 0 - XML - String com path XML
}
procedure TMetodoLerNFeABI.Executar;
var
  AXML: String;
begin
  AXML := fpCmd.Params(0);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    try
      fpCmd.Resposta := GerarNFeABIIni(AXML);
    except
      on E: Exception do
        raise Exception.Create('Erro ao gerar INI da NFeABI.' + sLineBreak + E.Message);
    end;
  end;
end;

{ TMetodoSetVersaoDF }

{ Params: 0 - String com a versão da NFeABI. Valor: 1.00
}
procedure TMetodoSetVersaoDF.Executar;
var
  AVersao: String;
begin
  AVersao := fpCmd.Params(0);

  if VersaoNFeABIToStr(StrToVersaoNFeABI(AVersao)) <> AVersao then
    raise Exception.Create('Versao Inválida: ' + AVersao);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    with MonitorConfig.DFE.WebService do
      VersaoNFeABI := AVersao;

    MonitorConfig.SalvarArquivo;
  end;
end;

{ TMetodoSetAmbiente }

{ Params: 0 - NumAmbiente : Integer 1- Producao / 2- Homologacao
}
procedure TMetodoSetAmbiente.Executar;
var
  NumAmbiente: Integer;
begin
  NumAmbiente := StrToIntDef(fpCmd.Params(0), 2);

  if (NumAmbiente < 1) or (NumAmbiente > 2) then
    raise Exception.Create('Ambiente Inválido: ' + IntToStr(NumAmbiente));

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    with MonitorConfig.DFE.WebService do
      Ambiente := NumAmbiente -1;

    MonitorConfig.SalvarArquivo;
  end;
end;

{ TMetodoEnviarEmail }

{ Params: 0 - Email: String com email Destinatário
          1 - XML: String com path do XML
          2 - Enviar PDF: 1 para anexar o PDF
          3 - Assunto: String com Assunto do e-mail
          4 - Copia: String com e-mails copia (Separados ;)
          5 - Anexo: String com Path de Anexos (Separados ;)
          6 - Replay: String com endereços replay (Separados ;)
}
procedure TMetodoEnviarEmail.Executar;
var
  sAssunto, ADestinatario, APathXML, AAssunto, AEmailCopias, AAnexos, AReplay: string;
  slMensagemEmail, slCC, slAnexos, slReplay: TStringList;
  CargaDFe: TACBrCarregarNFeABI;
  AEnviaPDF: Boolean;
begin
  ADestinatario := fpCmd.Params(0);
  APathXML := fpCmd.Params(1);
  AEnviaPDF := StrToBoolDef(fpCmd.Params(2), False);
  AAssunto := fpCmd.Params(3);
  AEmailCopias := fpCmd.Params(4);
  AAnexos := fpCmd.Params(5);
  AReplay := fpCmd.Params(6);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.NotasFiscais.Clear;

    slMensagemEmail := TStringList.Create;
    slCC := TStringList.Create;
    slAnexos := TStringList.Create;
    slReplay := TStringList.Create;
    try
      CargaDFe := TACBrCarregarNFeABI.Create(ACBrNFeABI, APathXML);
      try
        DoConfiguraDANFeABI(AEnviaPDF, '');

        with MonitorConfig.DFE.Email do
        begin
          slMensagemEmail.Text := StringToBinaryString(MensagemNFeABI);
          sAssunto := AssuntoNFeABI;
        end;

        slCC.DelimitedText := sLineBreak;
        slCC.Text := StringReplace(AEmailCopias, ';', sLineBreak, [rfReplaceAll]);

        slAnexos.DelimitedText := sLineBreak;
        slAnexos.Text := StringReplace(AAnexos, ';', sLineBreak, [rfReplaceAll]);

        slReplay.DelimitedText := sLineBreak;
        slReplay.Text := StringReplace(AReplay, ';', sLineBreak, [rfReplaceAll]);

        try
          ACBrNFeABI.NotasFiscais.Items[0].EnviarEmail(ADestinatario,
            IfThen( NaoEstaVazio(AAssunto), AAssunto, sAssunto),
            slMensagemEmail,
            AEnviaPDF,  // Enviar PDF junto
            slCC,       // Lista com emails que serão enviado cópias - TStrings
            slAnexos,   // Lista de slAnexos - TStrings
            slReplay);  // Lista de slReplay - TStrings

          fpCmd.Resposta := 'Email enviado com sucesso';
        except
          on E: Exception do
            raise Exception.Create('Erro ao enviar email' + sLineBreak + E.Message);
        end;
      finally
        CargaDFe.Free;
      end;
    finally
      slCC.Free;
      slAnexos.Free;
      slMensagemEmail.Free;
      slReplay.Free;
    end;
  end;
end;

{ TMetodoConsultarNFeABI }

{ Params: 0 - XML - Uma String com um Path completo XML ou chave NFeABI
          1 - AExtrairEventos (1 para extrair)
}
procedure TMetodoConsultarNFeABI.Executar;
var
  CargaDFe: TACBrCarregarNFeABI;
  AXML: String;
  AExtrairEventos: Boolean;
begin
  AXML := fpCmd.Params(0);
  AExtrairEventos := StrToBoolDef(fpCmd.Params(1), False);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.NotasFiscais.Clear;
    // False: se nao for arquivo/XML valido, assume que foi informada a chave
    CargaDFe := TACBrCarregarNFeABI.Create(ACBrNFeABI, AXML, False);
    try
      ACBrNFeABI.WebServices.Consulta.ExtrairEventos := AExtrairEventos;

      if (ACBrNFeABI.NotasFiscais.Count = 0) then
      begin
        if ValidarChave(AXML) then
          ACBrNFeABI.WebServices.Consulta.NFeABIChave := AXML
        else
          raise Exception.Create(
            'Parâmetro inválido. Chave da NFeABI inválida ou arquivo não encontrado.');
      end
      else
        ACBrNFeABI.WebServices.Consulta.NFeABIChave :=
          ACBrNFeABI.NotasFiscais.Items[ACBrNFeABI.NotasFiscais.Count - 1].NumID;

      ACBrNFeABI.WebServices.Consulta.Executar;
      RespostaConsulta;

      if (ACBrNFeABI.NotasFiscais.Count > 0) then
      begin
        if NaoEstaVazio(ACBrNFeABI.NotasFiscais.Items[0].NomeArq) then
          fpCmd.Resposta := fpCmd.Resposta + sLineBreak + 'Arquivo=' +
                            ACBrNFeABI.NotasFiscais.Items[0].NomeArq;
      end
      else if ACBrNFeABI.Configuracoes.Geral.Salvar then
        fpCmd.Resposta := fpCmd.Resposta + sLineBreak + 'Arquivo=' +
          PathWithDelim(ACBrNFeABI.Configuracoes.Arquivos.PathSalvar) +
          ACBrNFeABI.WebServices.Consulta.NFeABIChave + '-sit.xml';
    finally
      CargaDFe.Free;
    end;
  end;
end;

{ TMetodoAssinarNFeABI }

{ Params: 0 - XML - Uma String com um Path completo XML NFeABI
}
procedure TMetodoAssinarNFeABI.Executar;
var
  CargaDFe: TACBrCarregarNFeABI;
  Salva: boolean;
  AXML: String;
begin
  AXML := fpCmd.Params(0);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.NotasFiscais.Clear;
    CargaDFe := TACBrCarregarNFeABI.Create(ACBrNFeABI, AXML);
    try
      Salva := ACBrNFeABI.Configuracoes.Arquivos.Salvar;

      if not Salva then
      begin
        ForceDirectories(PathWithDelim(ExtractFilePath(Application.ExeName)) + 'Logs');
        ACBrNFeABI.Configuracoes.Arquivos.PathSalvar :=
          PathWithDelim(ExtractFilePath(Application.ExeName)) + 'Logs';
      end;

      ACBrNFeABI.Configuracoes.Arquivos.Salvar := True;
      ACBrNFeABI.NotasFiscais.Assinar;
      ACBrNFeABI.Configuracoes.Arquivos.Salvar := Salva;

      if NaoEstaVazio(ACBrNFeABI.NotasFiscais.Items[0].NomeArq) then
        fpCmd.Resposta := ACBrNFeABI.NotasFiscais.Items[0].NomeArq
      else
        fpCmd.Resposta := PathWithDelim(ACBrNFeABI.Configuracoes.Arquivos.PathSalvar)
          + ACBrNFeABI.NotasFiscais.Items[0].NumID + CExtensaoXmlNFeABI;
    finally
      CargaDFe.Free;
    end;
  end;
end;

{ TMetodoValidarNFeABI }

{ Params: 0 - XML - Uma String com um Path completo XML NFeABI
}
procedure TMetodoValidarNFeABI.Executar;
var
  CargaDFe: TACBrCarregarNFeABI;
  AXML: String;
begin
  AXML := fpCmd.Params(0);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.NotasFiscais.Clear;
    CargaDFe := TACBrCarregarNFeABI.Create(ACBrNFeABI, AXML);
    try
      ACBrNFeABI.NotasFiscais.Validar;
    finally
      CargaDFe.Free;
    end;
  end;
end;

{ TMetodoStatusServico }

procedure TMetodoStatusServico.Executar;
begin
  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    if ACBrNFeABI.WebServices.StatusServico.Executar then
      RespostaStatus;
  end;
end;

{ TMetodoImprimirEventoPDF }

{ Params: 0 - XMLEvento - Uma String com um Path completo XMLEvento NFeABI
          1 - XML       - Uma String com um Path completo XML NFeABI
}
procedure TMetodoImprimirEventoPDF.Executar;
var
  CargaDFe: TACBrCarregarNFeABI;
  CargaDFeEvento: TACBrCarregarNFeABIEvento;
  AXMLEvento, AXML: string;
begin
  AXMLEvento := fpCmd.Params(0);
  AXML := fpCmd.Params(1);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.EventoNFeABI.Evento.Clear;
    CargaDFeEvento := TACBrCarregarNFeABIEvento.Create(ACBrNFeABI, AXMLEvento);
    ACBrNFeABI.NotasFiscais.Clear;
    CargaDFe := TACBrCarregarNFeABI.Create(ACBrNFeABI, AXML);
    try
      try
        DoConfiguraDANFeABI(True, '');
        ACBrNFeABI.ImprimirEventoPDF;

        fpCmd.Resposta := 'Arquivo criado em: ' + ACBrNFeABI.DANFEABI.ArquivoPDF;
      except
        on E: Exception do
          raise Exception.Create('Erro ao criar o arquivo PDF. '+ sLineBreak + E.Message);
      end;
    finally
      CargaDFeEvento.Free;
      CargaDFe.Free;
    end;
  end;
end;

{ TMetodoImprimirEvento }

{ O DANFeABI FPDF gera apenas PDF, portanto o evento é gravado em PDF.
  Params: 0 - XMLEvento - Uma String com um Path completo XMLEvento NFeABI
          1 - XMLNFeABI - Uma String com um Path completo XML NFeABI
}
procedure TMetodoImprimirEvento.Executar;
var
  CargaDFe: TACBrCarregarNFeABI;
  CargaDFeEvento: TACBrCarregarNFeABIEvento;
  AXMLEvento, AXML: String;
begin
  AXMLEvento := fpCmd.Params(0);
  AXML := fpCmd.Params(1);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.EventoNFeABI.Evento.Clear;
    CargaDFeEvento := TACBrCarregarNFeABIEvento.Create(ACBrNFeABI, AXMLEvento);
    ACBrNFeABI.NotasFiscais.Clear;
    CargaDFe := TACBrCarregarNFeABI.Create(ACBrNFeABI, AXML);
    try
      DoConfiguraDANFeABI(True, '');
      ACBrNFeABI.ImprimirEventoPDF;

      fpCmd.Resposta := 'Arquivo criado em: ' + ACBrNFeABI.DANFEABI.ArquivoPDF;
    finally
      CargaDFeEvento.Free;
      CargaDFe.Free;
    end;
  end;
end;

{ TMetodoImprimirDANFeABIPDF }

{ Params: 0 - XML - Uma String com um Path completo XML NFeABI
          1 - Protocolo: String com Número de Protocolo
          2 - Cancelado: 1 para NFeABI Cancelada
}
procedure TMetodoImprimirDANFeABIPDF.Executar;
var
  AChave, AProtocolo: string;
  CargaDFe: TACBrCarregarNFeABI;
  ACancelado: Boolean;
begin
  AChave := fpCmd.Params(0);
  AProtocolo := fpCmd.Params(1);
  ACancelado := StrToBoolDef(fpCmd.Params(2), False);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.NotasFiscais.Clear;
    CargaDFe := TACBrCarregarNFeABI.Create(ACBrNFeABI, AChave);
    try
      DoConfiguraDANFeABI(True, '');

      if NaoEstaVazio(AProtocolo) then
        ACBrNFeABI.DANFEABI.Protocolo := AProtocolo;

      ACBrNFeABI.DANFEABI.Cancelada := ACancelado;

      try
        ACBrNFeABI.NotasFiscais.ImprimirPDF;
        fpCmd.Resposta := 'Arquivo criado em: ' + ACBrNFeABI.DANFEABI.ArquivoPDF;
      except
        on E: Exception do
          raise Exception.Create('Erro ao criar o arquivo PDF. '+ sLineBreak + E.Message);
      end;
    finally
      CargaDFe.Free;
    end;
  end;
end;

{ TMetodoImprimirDANFeABI }

{ O DANFeABI FPDF gera apenas PDF, portanto a impressão é gravada em PDF.
  Params: 0 - XMLFile - Uma String com um Path completo para um arquivo XML NFeABI
                         ou Uma String com conteúdo XML NFeABI
          1 - Impressora: String com Nome da Impressora (sem efeito no PDF)
          2 - Copias: Integer Número de Copias (sem efeito no PDF)
          3 - Protocolo: String com Número de Protocolo
          4 - Cancelado: 1 para NFeABI Cancelada
}
procedure TMetodoImprimirDANFeABI.Executar;
var
  CargaDFe: TACBrCarregarNFeABI;
  AChave, AProtocolo: String;
  ACancelado: Boolean;
begin
  AChave := fpCmd.Params(0);
  AProtocolo := fpCmd.Params(3);
  ACancelado := StrToBoolDef(fpCmd.Params(4), False);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.NotasFiscais.Clear;
    CargaDFe := TACBrCarregarNFeABI.Create(ACBrNFeABI, AChave);
    try
      DoConfiguraDANFeABI(True, '');

      if NaoEstaVazio(AProtocolo) then
        ACBrNFeABI.DANFEABI.Protocolo := AProtocolo;

      ACBrNFeABI.DANFEABI.Cancelada := ACancelado;

      ACBrNFeABI.NotasFiscais.ImprimirPDF;
      fpCmd.Resposta := 'Arquivo criado em: ' + ACBrNFeABI.DANFEABI.ArquivoPDF;
    finally
      CargaDFe.Free;
    end;
  end;
end;

{ TMetodoCriarEnviarNFeABI }

{ Params: 0 - IniFile - Uma String com um Path completo arquivo .ini NFeABI
                         ou Uma String com conteúdo txt da NFeABI
          1 - NumeroLote: Integer com número do lote a ser adicionado
          2 - Imprime : 1 para gerar o PDF do DANFeABI
}
procedure TMetodoCriarEnviarNFeABI.Executar;
var
  Salva, AImprime: boolean;
  Alertas: ansistring;
  ArqNFeABI: string;
  Resp, AIni: string;
  ALote: Integer;
begin
  AIni := fpCmd.Params(0);
  ALote := StrToIntDef(fpCmd.Params(1), 0);
  AImprime := StrToBoolDef(fpCmd.Params(2), False);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.NotasFiscais.Clear;
    ACBrNFeABI.NotasFiscais.LoadFromIni(AIni);

    Salva := ACBrNFeABI.Configuracoes.Arquivos.Salvar;
    if not Salva then
    begin
      ForceDirectories(PathWithDelim(ExtractFilePath(Application.ExeName)) + 'Logs');
      ACBrNFeABI.Configuracoes.Arquivos.PathSalvar :=
        PathWithDelim(ExtractFilePath(Application.ExeName)) + 'Logs';
    end;

    ACBrNFeABI.NotasFiscais.GerarNFeABI;
    Alertas := ACBrNFeABI.NotasFiscais.Items[0].Alertas;

    ACBrNFeABI.NotasFiscais.Assinar;
    ACBrNFeABI.NotasFiscais.Validar;

    ArqNFeABI := PathWithDelim(ACBrNFeABI.Configuracoes.Arquivos.PathSalvar) +
      ACBrNFeABI.NotasFiscais.Items[0].NumID + CExtensaoXmlNFeABI;
    ACBrNFeABI.NotasFiscais.GravarXML(ArqNFeABI);

    if not FileExists(ArqNFeABI) then
      raise Exception.Create('Não foi possível criar o arquivo ' + ArqNFeABI);

    Resp := ArqNFeABI;
    if (Alertas <> '') then
      Resp := Resp + sLineBreak + 'Alertas:' + Alertas;

    fpCmd.Resposta := Resp;

    if (ALote = 0) then
      ACBrNFeABI.WebServices.Enviar.Lote := '1'
    else
      ACBrNFeABI.WebServices.Enviar.Lote := IntToStr(ALote);

    ACBrNFeABI.WebServices.Enviar.Executar;
    RespostaEnvio;
    RespostaNotasFiscais(AImprime);
  end;
end;

{ TMetodoEnviarNFeABI }

{ Params: 0 - PathorXML - Uma String com um Path completo arquivo XML NFeABI
                         ou Uma String com conteúdo XML da NFeABI
          1 - Lote: Integer com número do lote. Default = 1
          2 - Assina: 1 para assinar XML
          3 - Imprime: 1 Para gerar o PDF do DANFeABI. Default 0
}
procedure TMetodoEnviarNFeABI.Executar;
var
  CargaDFe: TACBrCarregarNFeABI;
  APathorXML: String;
  ALote: Integer;
  AAssina, AImprime: Boolean;
begin
  APathorXML := fpCmd.Params(0);
  ALote := StrToIntDef(fpCmd.Params(1), 0);
  AAssina := StrToBoolDef(fpCmd.Params(2), False);
  AImprime := StrToBoolDef(fpCmd.Params(3), False);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.NotasFiscais.Clear;
    CargaDFe := TACBrCarregarNFeABI.Create(ACBrNFeABI, APathorXML);
    try
      ACBrNFeABI.NotasFiscais.GerarNFeABI;

      if (AAssina) then
        ACBrNFeABI.NotasFiscais.Assinar;

      ACBrNFeABI.NotasFiscais.Validar;

      if (ALote = 0) then
        ACBrNFeABI.WebServices.Enviar.Lote := '1'
      else
        ACBrNFeABI.WebServices.Enviar.Lote := IntToStr(ALote);

      ACBrNFeABI.WebServices.Enviar.Executar;
      RespostaEnvio;
      RespostaNotasFiscais(AImprime);
    finally
      CargaDFe.Free;
    end;
  end;
end;

{ TMetodoCriarNFeABI }

{ Params: 0 - IniFile - Uma String com um Path completo arquivo .ini NFeABI
                         ou Uma String com conteúdo txt da NFeABI
          1 - RetornaXML: 1 para Retornar XML Gerado na Resposta
          2 - Assina: 1 para assinar NFeABI
}
procedure TMetodoCriarNFeABI.Executar;
var
  Salva, ARetornaXML: boolean;
  Alertas: ansistring;
  ArqNFeABI: string;
  AAssina: Boolean;
  SL: TStringList;
  Resp, AIni: string;
begin
  AIni := fpCmd.Params(0);
  ARetornaXML := StrToBoolDef(fpCmd.Params(1), False);
  AAssina := StrToBoolDef(fpCmd.Params(2), False);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.NotasFiscais.Clear;
    ACBrNFeABI.NotasFiscais.LoadFromIni(AIni);

    Salva := ACBrNFeABI.Configuracoes.Arquivos.Salvar;
    if not Salva then
    begin
      ForceDirectories(PathWithDelim(ExtractFilePath(Application.ExeName)) + 'Logs');
      ACBrNFeABI.Configuracoes.Arquivos.PathSalvar :=
        PathWithDelim(ExtractFilePath(Application.ExeName)) + 'Logs';
    end;

    ACBrNFeABI.NotasFiscais.GerarNFeABI;
    Alertas := ACBrNFeABI.NotasFiscais.Items[0].Alertas;

    if AAssina then
    begin
      ACBrNFeABI.NotasFiscais.Assinar;
      ACBrNFeABI.NotasFiscais.Validar;
    end;

    ArqNFeABI := PathWithDelim(ACBrNFeABI.Configuracoes.Arquivos.PathSalvar) +
      ACBrNFeABI.NotasFiscais.Items[0].NumID + CExtensaoXmlNFeABI;
    ACBrNFeABI.NotasFiscais.GravarXML(ArqNFeABI);

    if not FileExists(ArqNFeABI) then
      raise Exception.Create('Não foi possível criar o arquivo ' + ArqNFeABI);

    Resp := ArqNFeABI;
    if (Alertas <> '') then
      Resp := Resp + sLineBreak + 'Alertas:' + Alertas;

    if ARetornaXML then
    begin
      SL := TStringList.Create;
      try
        SL.LoadFromFile(ArqNFeABI);
        Resp := Resp + sLineBreak + SL.Text;
      finally
        SL.Free;
      end;
    end;

    fpCmd.Resposta := Resp;
  end;
end;

{ TMetodoCancelarNFeABI }

{ Params: 0 - Chave - Uma String com a Chave XML NFeABI
          1 - Justificativa: String (Mínimo de 15 Carcteres)
          2 - CNPJ/CPF: String com CNPJ/CPF do emitente
          3 - Lote: Integer com Numero do Lote. Default = 1
}
procedure TMetodoCancelarNFeABI.Executar;
var
  AChave, AJustificativa, ACNPJCPF: String;
  ALote: Integer;
begin
  AChave := fpCmd.Params(0);
  AJustificativa := fpCmd.Params(1);
  ACNPJCPF := fpCmd.Params(2);
  ALote := StrToIntDef(fpCmd.Params(3), 1);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    if not ValidarChave(AChave) then
      raise Exception.Create('Chave ' + AChave + ' inválida.')
    else
      ACBrNFeABI.WebServices.Consulta.NFeABIChave := AChave;

    ACBrNFeABI.WebServices.Consulta.Executar;

    ACBrNFeABI.EventoNFeABI.Evento.Clear;
    with ACBrNFeABI.EventoNFeABI.Evento.New do
    begin
      InfEvento.CNPJCPF := ACNPJCPF;
      if Trim(InfEvento.CNPJCPF) = '' then
        InfEvento.CNPJCPF := Copy(RemoverLiteralChave(ACBrNFeABI.WebServices.Consulta.NFeABIChave), 7, 14)
      else
      begin
        if not ValidarCNPJouCPF(ACNPJCPF) then
          raise Exception.Create('CNPJ/CPF ' + ACNPJCPF + ' inválido.');
      end;

      InfEvento.nSeqEvento := 1;
      InfEvento.tpAmb := TACBrTipoAmbiente(ACBrNFeABI.Configuracoes.WebServices.Ambiente);
      InfEvento.cOrgao := StrToIntDef(
        Copy(RemoverLiteralChave(ACBrNFeABI.WebServices.Consulta.NFeABIChave), 1, 2), 0);
      InfEvento.dhEvento := Now;
      InfEvento.tpEvento := teCancelamento;
      InfEvento.chNFeABI := ACBrNFeABI.WebServices.Consulta.NFeABIChave;
      InfEvento.detEvento.nProt := ACBrNFeABI.WebServices.Consulta.Protocolo;
      InfEvento.detEvento.xJust := AJustificativa;
    end;

    ACBrNFeABI.EnviarEvento(ALote);
    RespostaEvento;
  end;
end;

{ TMetodoCNPJCertificado }

procedure TMetodoCNPJCertificado.Executar;
begin
  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    fpCmd.Resposta := ACBrNFeABI.SSL.CertCNPJ;
  end;
end;

{ TMetodoGetPathNFeABI }

procedure TMetodoGetPathNFeABI.Executar;
begin
  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    fpCmd.Resposta := ACBrNFeABI.Configuracoes.Arquivos.GetPathNFeABI();
  end;
end;

{ TMetodoGetPathCan }

procedure TMetodoGetPathCan.Executar;
begin
  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    fpCmd.Resposta := ACBrNFeABI.Configuracoes.Arquivos.GetPathEvento(teCancelamento);
  end;
end;

{ TMetodoGetPathEvento }

{ Params: 0 - Código do evento (110111, 112310, 211310 ou 112320)
}
procedure TMetodoGetPathEvento.Executar;
var
  OK: Boolean;
begin
  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    fpCmd.Resposta := ACBrNFeABI.Configuracoes.Arquivos.GetPathEvento(
      StrToTpEventoNFeABI(OK, fpCmd.Params(0)));
  end;
end;

{ TMetodoEnviarEvento }

{ Params: 0 - IniFile - Uma String com um Path completo arquivo .ini Evento
                         ou Uma String com conteúdo txt do Evento
}
procedure TMetodoEnviarEvento.Executar;
var
  AArq: String;
begin
  AArq := fpCmd.Params(0);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.EventoNFeABI.Evento.Clear;

    ACBrNFeABI.EventoNFeABI.LerFromIni( AArq );

    ACBrNFeABI.EnviarEvento(ACBrNFeABI.EventoNFeABI.idLote);

    RespostaEvento;
  end;
end;

{ TMetodoXMLEnviarEvento }

{ Params: 0 - XML - Uma String com um Path completo arquivo XML Evento
                    ou Uma String com conteúdo XML do Evento
}
procedure TMetodoXMLEnviarEvento.Executar;
var
  AArq: String;
  CargaDFeEvento: TACBrCarregarNFeABIEvento;
begin
  AArq := fpCmd.Params(0);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.EventoNFeABI.Evento.Clear;
    CargaDFeEvento := TACBrCarregarNFeABIEvento.Create(ACBrNFeABI, AArq);

    try
      ACBrNFeABI.EnviarEvento(ACBrNFeABI.EventoNFeABI.idLote);
    finally
      CargaDFeEvento.Free;
    end;

    RespostaEvento;
  end;
end;

{ TMetodoEnviaremailEvento }

{ Params: 0 - Email: String com email Destinatário
          1 - XMLEvento: String com path do XML Evento
          2 - XMLNFeABI: String com path do XML NFeABI
          3 - Boolean 1 : Envia PDF
          4 - Assunto: String com Assunto do e-mail
          5 - Copia: String com e-mails copia (Separados ;)
          6 - Anexo: String com Path de Anexos (Separados ;)
          7 - Replay: String com endereços replay (Separados ;)
}
procedure TMetodoEnviaremailEvento.Executar;
var
  sAssunto, ADestinatario, APathXMLEvento, APathXML, AAssunto, AEmailCopias,
  AAnexos, ArqPDF, ArqEvento, AReplay: string;
  slMensagemEmail, slCC, slAnexos, slReplay: TStringList;
  CargaDFeEvento: TACBrCarregarNFeABIEvento;
  CargaDFe: TACBrCarregarNFeABI;
  AEnviaPDF: Boolean;
  TipoEvento: TACBrTipoEvento;
begin
  ADestinatario := fpCmd.Params(0);
  APathXMLEvento := fpCmd.Params(1);
  APathXML := fpCmd.Params(2);
  AEnviaPDF := StrToBoolDef(fpCmd.Params(3), False);
  AAssunto := fpCmd.Params(4);
  AEmailCopias := fpCmd.Params(5);
  AAnexos := fpCmd.Params(6);
  AReplay := fpCmd.Params(7);
  ArqEvento := '';
  ArqPDF := '';

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.EventoNFeABI.Evento.Clear;
    ACBrNFeABI.NotasFiscais.Clear;

    slMensagemEmail := TStringList.Create;
    slCC := TStringList.Create;
    slAnexos := TStringList.Create;
    slReplay := TStringList.Create;
    try
      CargaDFeEvento := TACBrCarregarNFeABIEvento.Create(ACBrNFeABI, APathXMLEvento);
      CargaDFe := TACBrCarregarNFeABI.Create(ACBrNFeABI, APathXML);
      try
        DoConfiguraDANFeABI(True, '');
        if AEnviaPDF then
        begin
          try
            ACBrNFeABI.ImprimirEventoPDF;
            ArqPDF := ACBrNFeABI.DANFEABI.ArquivoPDF;
          except
            on E: Exception do
              raise Exception.Create('Erro ao criar o arquivo PDF.'+ sLineBreak + E.Message);
          end;
        end;

        with MonitorConfig.DFE.Email do
        begin
          slMensagemEmail.Text := StringToBinaryString(MensagemNFeABI);
          sAssunto := AssuntoNFeABI;
        end;

        slCC.DelimitedText := sLineBreak;
        slCC.Text := StringReplace(AEmailCopias, ';', sLineBreak, [rfReplaceAll]);

        slAnexos.DelimitedText := sLineBreak;
        slAnexos.Text := StringReplace(AAnexos, ';', sLineBreak, [rfReplaceAll]);

        slReplay.DelimitedText := sLineBreak;
        slReplay.Text := StringReplace(AReplay, ';', sLineBreak, [rfReplaceAll]);

        // Se carregou evento usando XML como parâmetro, salva XML para poder anexar
        if StringIsXML( APathXMLEvento ) then
        begin
          TipoEvento := ACBrNFeABI.EventoNFeABI.Evento[0].InfEvento.tpEvento;
          ArqEvento  := ACBrNFeABI.EventoNFeABI.ObterNomeArquivo(TipoEvento);
          ArqEvento  := PathWithDelim(ACBrNFeABI.Configuracoes.Arquivos.GetPathEvento(TipoEvento)) + ArqEvento;
          WriteToTxt(ArqEvento, ACBrNFeABI.EventoNFeABI.Evento[0].RetInfEvento.XML, False, False);
          slAnexos.Add(ArqEvento)
        end
        else
          slAnexos.Add(APathXMLEvento);

        if AEnviaPDF then
          slAnexos.Add(ArqPDF);

        try
          ACBrNFeABI.EnviarEmail(ADestinatario,
            IfThen(NaoEstaVazio(AAssunto), AAssunto, sAssunto),
            slMensagemEmail,
            slCC,      // Lista com emails que serão enviado cópias - TStrings
            slAnexos,  // Lista de slAnexos - TStrings
            nil,
            '',
            slReplay); // Lista de slReplay - TStrings

          fpCmd.Resposta := 'Email enviado com sucesso';
        except
          on E: Exception do
            raise Exception.Create('Erro ao enviar email' + sLineBreak + E.Message);
        end;
      finally
        CargaDFe.Free;
        CargaDFeEvento.Free;
      end;
    finally
      slCC.Free;
      slAnexos.Free;
      slMensagemEmail.Free;
      slReplay.Free;
    end;
  end;
end;

{ TMetodoValidarRegrasNegocios }

{ Params: 0 - XML - String com path XML
}
procedure TMetodoValidarRegrasNegocios.Executar;
var
  CargaDFe: TACBrCarregarNFeABI;
  AXML, ErrosRegraNegocio: string;
begin
  AXML := fpCmd.Params(0);

  with TACBrObjetoNFeABI(fpObjetoDono) do
  begin
    ACBrNFeABI.NotasFiscais.Clear;
    CargaDFe := TACBrCarregarNFeABI.Create(ACBrNFeABI, AXML);
    try
      ACBrNFeABI.NotasFiscais.ValidarRegrasdeNegocios(ErrosRegraNegocio);

      if NaoEstaVazio(ErrosRegraNegocio) then
        raise Exception.Create(ErrosRegraNegocio);
    finally
      CargaDFe.Free;
    end;
  end;
end;

end.
