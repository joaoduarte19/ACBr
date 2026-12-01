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

unit ACBrLibNFeABIRespostas;

interface

uses
  Classes, SysUtils, Contnrs, ACBrDFe.Conversao,
  ACBrNFeABI.EventoClass, ACBrNFeABI.Conversao, ACBrXmlBase, ACBrBase,
  ACBrLibResposta, ACBrLibConfig,
  ACBrLibConsReciDFe, ACBrNFeABI, ACBrNFeABI.RetEnvEvento, ACBrNFeABI.RetConsSit, ACBrDFeUtil,
  ACBrUtil.Base, ACBrUtil.FilesIO, ACBrUtil.Strings;

type

  { TLibNFeABIResposta }
  TLibNFeABIResposta = class(TACBrLibRespostaBase)
  private
    FMsg: String;
  public
    constructor Create(const ASessao: String; const ATipo: TACBrLibRespostaTipo;
    const AFormato: TACBrLibCodificacao); reintroduce;
  published
    property Msg: String read FMsg write FMsg;
  end;

  { TLibNFeABIServiceResposta }
  TLibNFeABIServiceResposta = class abstract(TACBrLibResposta<TACBrNFeABI>)
  private
    FMsg: string;
    Fversao: string;
    FtpAmb: string;
    FverAplic: string;
    FcStat: integer;
    FxMotivo: string;
    FcUF: integer;
    FdhRecbto: TDateTime;
  public
    constructor Create(const ASessao: String; const ATipo: TACBrLibRespostaTipo;
      const AFormato: TACBrLibCodificacao); reintroduce;
    procedure Processar(const ACBrNFeABI: TACBrNFeABI); virtual; abstract; reintroduce;
  published
    property Msg: string read FMsg write FMsg;
    property Versao: string read Fversao write Fversao;
    property tpAmb: string read FtpAmb write FtpAmb;
    property VerAplic: string read FverAplic write FverAplic;
    property CStat: integer read FcStat write FcStat;
    property XMotivo: string read FxMotivo write FxMotivo;
    property CUF: integer read FcUF write FcUF;
    property DhRecbto: TDateTime read FdhRecbto write FdhRecbto;
  end;

  { TStatusServicoResposta }
  TStatusServicoResposta = class(TLibNFeABIServiceResposta)
  private
    FTMed: integer;
    FdhRetorno: TDateTime;
    FxObs: string;
  public
    constructor Create(const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao); reintroduce;
    procedure Processar(const ACBrNFeABI: TACBrNFeABI); override;
  published
    property TMed: integer read FTMed write FTMed;
    property DhRetorno: TDateTime read FdhRetorno write FdhRetorno;
    property XObs: string read FxObs write FxObs;
  end;

  { TConsultaNFeABIAdquirenteResposta }
  TConsultaNFeABIAdquirenteResposta = class(TACBrLibRespostaBase)
  private
    FCNPJCPF: String;
    FxNome: String;
    FpParticip: Double;
  public
    constructor Create(const ASessao: String; const ATipo: TACBrLibRespostaTipo;
      const AFormato: TACBrLibCodificacao); reintroduce;
    procedure Processar(const AItem: TgAdquirenteApropCollectionItem);
  published
    property CNPJCPF: String read FCNPJCPF write FCNPJCPF;
    property xNome: String read FxNome write FxNome;
    property pParticip: Double read FpParticip write FpParticip;
  end;

  { TConsultaNFeABIDetEventoResposta }
  TConsultaNFeABIDetEventoResposta = class(TACBrLibRespostaBase)
  private
    Fversao: String;
    FdescEvento: String;
    FnProt: String;
    FxJust: String;
    FcdEventoPag: String;
    FvParcela: Double;
    FvAcrescimos: Double;
    FvTotalParcela: Double;
    FvOrigParcela: Double;
    FvAcrescParcela: Double;
    FdataPag: TDateTime;
    FCST: String;
    FcClassTrib: String;
    FvOperacIndiv: Double;
    FvRedAjusteIndiv: Double;
    FvRedSocialIndiv: Double;
    FvBC: Double;
    FpIBSUF: Double;
    FpRedAliqIBSUF: Double;
    FpAliqEfetIBSUF: Double;
    FvIBSUF: Double;
    FpIBSMun: Double;
    FpRedAliqIBSMun: Double;
    FpAliqEfetIBSMun: Double;
    FvIBSMun: Double;
    FpCBS: Double;
    FpRedAliqCBS: Double;
    FpAliqEfetCBS: Double;
    FvCBS: Double;
    FtpDesfaz: String;
    FdtDesfaz: TDateTime;
    FxDesfaz: String;
    FItems: TObjectList;
  public
    constructor Create(const AId: Integer; const ATipo: TACBrLibRespostaTipo;
      const AFormato: TACBrLibCodificacao); reintroduce;
    destructor Destroy; override;
    procedure Processar(const AEvento: TDetEvento);
  published
    property Versao: String read Fversao write Fversao;
    property descEvento: String read FdescEvento write FdescEvento;
    property nProt: String read FnProt write FnProt;
    property xJust: String read FxJust write FxJust;
    property cdEventoPag: String read FcdEventoPag write FcdEventoPag;
    property vParcela: Double read FvParcela write FvParcela;
    property vAcrescimos: Double read FvAcrescimos write FvAcrescimos;
    property vTotalParcela: Double read FvTotalParcela write FvTotalParcela;
    property vOrigParcela: Double read FvOrigParcela write FvOrigParcela;
    property vAcrescParcela: Double read FvAcrescParcela write FvAcrescParcela;
    property dataPag: TDateTime read FdataPag write FdataPag;
    property CST: String read FCST write FCST;
    property cClassTrib: String read FcClassTrib write FcClassTrib;
    property vOperacIndiv: Double read FvOperacIndiv write FvOperacIndiv;
    property vRedAjusteIndiv: Double read FvRedAjusteIndiv write FvRedAjusteIndiv;
    property vRedSocialIndiv: Double read FvRedSocialIndiv write FvRedSocialIndiv;
    property vBC: Double read FvBC write FvBC;
    property pIBSUF: Double read FpIBSUF write FpIBSUF;
    property pRedAliqIBSUF: Double read FpRedAliqIBSUF write FpRedAliqIBSUF;
    property pAliqEfetIBSUF: Double read FpAliqEfetIBSUF write FpAliqEfetIBSUF;
    property vIBSUF: Double read FvIBSUF write FvIBSUF;
    property pIBSMun: Double read FpIBSMun write FpIBSMun;
    property pRedAliqIBSMun: Double read FpRedAliqIBSMun write FpRedAliqIBSMun;
    property pAliqEfetIBSMun: Double read FpAliqEfetIBSMun write FpAliqEfetIBSMun;
    property vIBSMun: Double read FvIBSMun write FvIBSMun;
    property pCBS: Double read FpCBS write FpCBS;
    property pRedAliqCBS: Double read FpRedAliqCBS write FpRedAliqCBS;
    property pAliqEfetCBS: Double read FpAliqEfetCBS write FpAliqEfetCBS;
    property vCBS: Double read FvCBS write FvCBS;
    property tpDesfaz: String read FtpDesfaz write FtpDesfaz;
    property dtDesfaz: TDateTime read FdtDesfaz write FdtDesfaz;
    property xDesfaz: String read FxDesfaz write FxDesfaz;
    property Items: TObjectList read FItems;
  end;

  { TEventoItemResposta }
  TEventoItemResposta = class(TACBrLibRespostaBase)
  private
    Farquivo: String;
    FchNFeABI: string;
    FcOrgao: integer;
    FdhRegEvento: TDateTime;
    FtpAmb: String;
    FverAplic: String;
    FId: string;
    FnProt: String;
    FnSeqEvento: Integer;
    FtpEvento: string;
    FxEvento: string;
    FcStat: Integer;
    FxMotivo: String;
    FXML: string;
  public
    constructor Create(const ASessao: String; const ATipo: TACBrLibRespostaTipo;
      const AFormato: TACBrLibCodificacao); reintroduce;
    procedure Processar(const ARetInfEvento: TRetInfEvento);
  published
    property chNFeABI: string read FchNFeABI write FchNFeABI;
    property nProt: String read FnProt write FnProt;
    property arquivo: String read Farquivo write Farquivo;
    property tpAmb: String read FtpAmb write FtpAmb;
    property verAplic: String read FverAplic write FverAplic;
    property Id: string read FId write FId;
    property cOrgao: integer read FcOrgao write FcOrgao;
    property dhRegEvento: TDateTime read FdhRegEvento write FdhRegEvento;
    property tpEvento: string read FtpEvento write FtpEvento;
    property xEvento: string read FxEvento write FxEvento;
    property nSeqEvento: Integer read FnSeqEvento write FnSeqEvento;
    property cStat: Integer read FcStat write FcStat;
    property xMotivo: String read FxMotivo write FxMotivo;
    property XML: string read FXML write FXML;
  end;

  { TConsultaNFeABIProcEventoResposta }
  TConsultaNFeABIProcEventoResposta = class(TACBrLibRespostaBase)
  private
    FId: Integer;
    FcOrgao: String;
    FtpAmb: String;
    FCNPJCPF: String;
    FchNFeABI: String;
    FdhEvento: TDateTime;
    FtpEvento: String;
    FnSeqEvento: Integer;
    Fversao: String;
    FXml: String;
    FDetEvento: TConsultaNFeABIDetEventoResposta;
    FRetEventos: TObjectList;
  public
    constructor Create(const AId: Integer; const ATipo: TACBrLibRespostaTipo;
      const AFormato: TACBrLibCodificacao); reintroduce;
    destructor Destroy; override;
    procedure Processar(const AEvento: TRetEventoNFeABICollectionItem);
  published
    property cOrgao: String read FcOrgao write FcOrgao;
    property tpAmb: String read FtpAmb write FtpAmb;
    property CNPJCPF: String read FCNPJCPF write FCNPJCPF;
    property chNFeABI: String read FchNFeABI write FchNFeABI;
    property dhEvento: TDateTime read FdhEvento write FdhEvento;
    property tpEvento: String read FtpEvento write FtpEvento;
    property nSeqEvento: Integer read FnSeqEvento write FnSeqEvento;
    property Versao: String read Fversao write Fversao;
    property Xml: String read FXml write FXml;
    property DetEvento: TConsultaNFeABIDetEventoResposta read FDetEvento;
    property RetEventos: TObjectList read FRetEventos;
  end;

  { TConsultaNFeABIResposta }
  TConsultaNFeABIResposta = class(TLibNFeABIServiceResposta)
  private
    FChNFeABI: String;
    FNProt: String;
    FDigVal: String;
    FcMsg: Integer;
    FxMsg: String;
    FEventos: TObjectList;
  public
    constructor Create(const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao); reintroduce;
    destructor Destroy; override;
    procedure Processar(const ACBrNFeABI: TACBrNFeABI); override;
  published
    property ChNFeABI: String read FChNFeABI write FChNFeABI;
    property NProt: String read FNProt write FNProt;
    property DigVal: String read FDigVal write FDigVal;
    property cMsg: Integer read FcMsg write FcMsg;
    property xMsg: String read FxMsg write FxMsg;
    property Eventos: TObjectList read FEventos;
  end;

  { TEnvioResposta }
  TEnvioResposta = class(TLibNFeABIServiceResposta)
  private
    FtMed: integer;
    FNProt: String;
    FItemRetorno: TRetornoItemResposta;
  public
    constructor Create(const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao); reintroduce;
    destructor Destroy; override;
    procedure Processar(const ACBrNFeABI: TACBrNFeABI); override;
  published
    property TMed: integer read FtMed write FtMed;
    property NProt: String read FNProt write FNProt;
    property ItemRetorno: TRetornoItemResposta read FItemRetorno;
  end;

  { TEventoResposta }
  TEventoResposta = class(TLibNFeABIServiceResposta)
  private
    FidLote: Integer;
    FXmlEnvio: String;
    FItems: TObjectList;
  public
    constructor Create(const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao); reintroduce;
    destructor Destroy; override;
    procedure Processar(const ACBrNFeABI: TACBrNFeABI); override;
  published
    property idLote: Integer read FidLote write FidLote;
    property XmlEnvio: String read FXmlEnvio write FXmlEnvio;
    property Items: TObjectList read FItems;
  end;

implementation

uses
  ACBrLibNFeABIConsts;

{ TLibNFeABIResposta }

constructor TLibNFeABIResposta.Create(const ASessao: String;
  const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao);
begin
  inherited Create(ASessao, ATipo, AFormato);
end;

{ TLibNFeABIServiceResposta }
constructor TLibNFeABIServiceResposta.Create(const ASessao: String;
  const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao);
begin
  inherited Create(ASessao, ATipo, AFormato);
end;

{ TStatusServicoResposta }
constructor TStatusServicoResposta.Create(const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao);
begin
  inherited Create(CSessaoRespStatus, ATipo, AFormato);
end;

procedure TStatusServicoResposta.Processar(const ACBrNFeABI: TACBrNFeABI);
begin
  with ACBrNFeABI.WebServices do
  begin
    Msg := StatusServico.Msg;
    Versao := StatusServico.versao;
    TpAmb := TipoAmbienteToStr(StatusServico.TpAmb);
    VerAplic := StatusServico.VerAplic;
    CStat := StatusServico.CStat;
    XMotivo := StatusServico.XMotivo;
    CUF := StatusServico.CUF;
    DhRecbto := StatusServico.DhRecbto;
    TMed := StatusServico.TMed;
    DhRetorno := StatusServico.DhRetorno;
    XObs := StatusServico.XObs;
  end;
end;

{ TConsultaNFeABIAdquirenteResposta }

constructor TConsultaNFeABIAdquirenteResposta.Create(const ASessao: String;
  const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao);
begin
  inherited Create(ASessao, ATipo, AFormato);
end;

procedure TConsultaNFeABIAdquirenteResposta.Processar(const AItem: TgAdquirenteApropCollectionItem);
begin
  CNPJCPF := AItem.CNPJCPF;
  xNome := AItem.xNome;
  pParticip := AItem.pParticip;
end;

{ TConsultaNFeABIDetEventoResposta }

constructor TConsultaNFeABIDetEventoResposta.Create(const AId: Integer;
  const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao);
begin
  inherited Create('DetEvento' + Trim(IntToStrZero(AId, 3)), ATipo, AFormato);
  FItems := TObjectList.Create;
end;

destructor TConsultaNFeABIDetEventoResposta.Destroy;
begin
  FItems.Clear;
  FItems.Free;

  inherited Destroy;
end;

procedure TConsultaNFeABIDetEventoResposta.Processar(const AEvento: TDetEvento);
var
  I: Integer;
  LItem: TConsultaNFeABIAdquirenteResposta;
begin
  Versao := AEvento.versao;
  descEvento := AEvento.descEvento;
  nProt := AEvento.nProt;
  xJust := AEvento.xJust;
  cdEventoPag := AEvento.cdEventoPag;
  vParcela := AEvento.vParcela;
  vAcrescimos := AEvento.vAcrescimos;
  vTotalParcela := AEvento.vTotalParcela;
  vOrigParcela := AEvento.vOrigParcela;
  vAcrescParcela := AEvento.vAcrescParcela;
  dataPag := AEvento.dataPag;
  CST := AEvento.CST;
  cClassTrib := AEvento.cClassTrib;
  vOperacIndiv := AEvento.vOperacIndiv;
  vRedAjusteIndiv := AEvento.vRedAjusteIndiv;
  vRedSocialIndiv := AEvento.vRedSocialIndiv;
  vBC := AEvento.vBC;
  pIBSUF := AEvento.pIBSUF;
  pRedAliqIBSUF := AEvento.pRedAliqIBSUF;
  pAliqEfetIBSUF := AEvento.pAliqEfetIBSUF;
  vIBSUF := AEvento.vIBSUF;
  pIBSMun := AEvento.pIBSMun;
  pRedAliqIBSMun := AEvento.pRedAliqIBSMun;
  pAliqEfetIBSMun := AEvento.pAliqEfetIBSMun;
  vIBSMun := AEvento.vIBSMun;
  pCBS := AEvento.pCBS;
  pRedAliqCBS := AEvento.pRedAliqCBS;
  pAliqEfetCBS := AEvento.pAliqEfetCBS;
  vCBS := AEvento.vCBS;
  tpDesfaz := tpDesfazToStr(AEvento.tpDesfaz);
  dtDesfaz := AEvento.dtDesfaz;
  xDesfaz := AEvento.xDesfaz;

  for I := 0 to AEvento.adquirente.Count - 1 do
  begin
    LItem := TConsultaNFeABIAdquirenteResposta.Create('Adquirente' + Trim(IntToStrZero(I + 1, 3)), Tipo, Codificacao);
    LItem.Processar(AEvento.adquirente[I]);
    FItems.Add(LItem);
  end;
end;

{ TEventoItemResposta }

constructor TEventoItemResposta.Create(const ASessao: String;
  const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao);
begin
  inherited Create(ASessao, ATipo, AFormato);
end;

procedure TEventoItemResposta.Processar(const ARetInfEvento: TRetInfEvento);
begin
  Self.Id := ARetInfEvento.Id;
  Self.Arquivo := ARetInfEvento.NomeArquivo;
  Self.tpAmb := TipoAmbienteToStr(ARetInfEvento.TpAmb);
  Self.verAplic := ARetInfEvento.verAplic;
  Self.cOrgao := ARetInfEvento.cOrgao;
  Self.cStat := ARetInfEvento.cStat;
  Self.xMotivo := ARetInfEvento.xMotivo;
  Self.chNFeABI := ARetInfEvento.chNFeABI;
  Self.tpEvento := TpEventoToStr(ARetInfEvento.tpEvento);
  Self.xEvento := ARetInfEvento.xEvento;
  Self.nSeqEvento := ARetInfEvento.nSeqEvento;
  Self.dhRegEvento := ARetInfEvento.dhRegEvento;
  Self.nProt := ARetInfEvento.nProt;
  Self.XML := ARetInfEvento.XML;
end;

{ TConsultaNFeABIProcEventoResposta }

constructor TConsultaNFeABIProcEventoResposta.Create(const AId: Integer;
  const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao);
begin
  inherited Create('ProcEvento' + Trim(IntToStrZero(AId, 3)), ATipo, AFormato);
  FDetEvento := TConsultaNFeABIDetEventoResposta.Create(AId, ATipo, AFormato);
  FRetEventos := TObjectList.Create;
  FId := AId;
end;

destructor TConsultaNFeABIProcEventoResposta.Destroy;
begin
  FDetEvento.Free;
  FRetEventos.Clear;
  FRetEventos.Free;

  inherited Destroy;
end;

procedure TConsultaNFeABIProcEventoResposta.Processar(const AEvento: TRetEventoNFeABICollectionItem);
var
  I: Integer;
  LItem: TEventoItemResposta;
  LRetEvento: TRetEventoNFeABI;
begin
  LRetEvento := AEvento.RetEventoNFeABI;

  cOrgao := IntToStr(LRetEvento.InfEvento.cOrgao);
  tpAmb := TipoAmbienteToStr(LRetEvento.InfEvento.tpAmb);
  CNPJCPF := LRetEvento.InfEvento.CNPJCPF;
  chNFeABI := LRetEvento.InfEvento.chNFeABI;
  dhEvento := LRetEvento.InfEvento.dhEvento;
  tpEvento := TpEventoToStr(LRetEvento.InfEvento.tpEvento);
  nSeqEvento := LRetEvento.InfEvento.nSeqEvento;
  Versao := LRetEvento.versao;
  Xml := LRetEvento.XmlRetorno;

  FDetEvento.Processar(LRetEvento.InfEvento.detEvento);

  for I := 0 to LRetEvento.retInfEvento.Count - 1 do
  begin
    LItem := TEventoItemResposta.Create('RetEvento' + Trim(IntToStrZero(I + 1, 3)), Tipo, Codificacao);
    LItem.Processar(LRetEvento.retInfEvento[I].RetInfEvento);
    FRetEventos.Add(LItem);
  end;
end;

{ TConsultaNFeABIResposta }
constructor TConsultaNFeABIResposta.Create(const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao);
begin
  inherited Create(CSessaoRespConsulta, ATipo, AFormato);

  FEventos := TObjectList.Create;
end;

destructor TConsultaNFeABIResposta.Destroy;
begin
  FEventos.Clear;
  FEventos.Free;

  inherited Destroy;
end;

procedure TConsultaNFeABIResposta.Processar(const ACBrNFeABI: TACBrNFeABI);
var
  I: Integer;
  LProcEvento: TConsultaNFeABIProcEventoResposta;
begin
  with ACBrNFeABI.WebServices do
  begin
    Msg := Consulta.Msg;
    Versao := Consulta.versao;
    tpAmb := TipoAmbienteToStr(Consulta.TpAmb);
    VerAplic := Consulta.verAplic;
    CStat := Consulta.cStat;
    XMotivo := Consulta.XMotivo;
    CUF := Consulta.cUF;
    DhRecbto := Consulta.DhRecbto;
    ChNFeABI := Consulta.NFeABIChave;
    NProt := Consulta.Protocolo;
    DigVal := Consulta.protNFeABI.digVal;
    cMsg := Consulta.protNFeABI.cMsg;
    xMsg := Consulta.protNFeABI.xMsg;

    for I := 0 to Consulta.procEventoNFeABI.Count - 1 do
    begin
      LProcEvento := TConsultaNFeABIProcEventoResposta.Create(I + 1, Tipo, Codificacao);
      LProcEvento.Processar(Consulta.procEventoNFeABI[I]);
      FEventos.Add(LProcEvento);
    end;
  end;
end;

{ TEnvioResposta }

constructor TEnvioResposta.Create(const ATipo: TACBrLibRespostaTipo; const AFormato: TACBrLibCodificacao);
begin
  inherited Create(CSessaoRespEnvio, ATipo, AFormato);
end;

destructor TEnvioResposta.Destroy;
begin
  if Assigned(FItemRetorno) then FreeAndNil(FItemRetorno);

  inherited Destroy;
end;

procedure TEnvioResposta.Processar(const ACBrNFeABI: TACBrNFeABI);
var
  LNumero: String;
begin
  if Assigned(FItemRetorno) then FreeAndNil(FItemRetorno);

  with ACBrNFeABI.WebServices do
  begin
    Versao := Enviar.versao;
    tpAmb := TipoAmbienteToStr(Enviar.TpAmb);
    VerAplic := Enviar.verAplic;
    CStat := Enviar.cStat;
    XMotivo := Enviar.xMotivo;
    CUF := Enviar.cUF;
    DhRecbto := Enviar.dhRecbto;
    TMed := Enviar.TMed;
    NProt := Enviar.Protocolo;
    Msg := Enviar.Msg;
  end;

  if (ACBrNFeABI.NotasFiscais.Count > 0) then
  begin
    LNumero := IntToStr(ExtrairNumeroChaveAcesso(ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.chDFe));

    if Trim(LNumero) = '' then
      Exit;

    if Trim(ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.nProt) = '' then
      Exit;

    FItemRetorno := TRetornoItemResposta.Create('NFeABI' + LNumero, Tipo, Codificacao);
    FItemRetorno.Id := 'ID' + ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.nProt;
    FItemRetorno.tpAmb := TipoAmbienteToStr(ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.tpAmb);
    FItemRetorno.verAplic := ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.verAplic;
    FItemRetorno.chDFe := ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.chDFe;
    FItemRetorno.dhRecbto := ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.dhRecbto;
    FItemRetorno.nProt := ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.nProt;
    FItemRetorno.digVal := ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.digVal;
    FItemRetorno.cStat := ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.cStat;
    FItemRetorno.xMotivo := ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.xMotivo;
    FItemRetorno.XML := ACBrNFeABI.NotasFiscais.Items[0].NFeABI.procNFeABI.XML_prot;
    FItemRetorno.NomeArq := ACBrNFeABI.NotasFiscais.Items[0].NomeArq;
  end;
end;

{ TEventoResposta }

constructor TEventoResposta.Create(const ATipo: TACBrLibRespostaTipo;
  const AFormato: TACBrLibCodificacao);
begin
  inherited Create(CSessaoRespEvento, ATipo, AFormato);
  FItems := TObjectList.Create;
end;

destructor TEventoResposta.Destroy;
begin
  FItems.Clear;
  FItems.Free;

  inherited Destroy;
end;

procedure TEventoResposta.Processar(const ACBrNFeABI: TACBrNFeABI);
var
  I: Integer;
  LItem: TEventoItemResposta;
begin
  with ACBrNFeABI.WebServices.EnvEvento do
  begin
    Self.idLote := idLote;
    Self.CStat := cStat;
    Self.XMotivo := xMotivo;
    Self.TpAmb := TipoAmbienteToStr(TpAmb);
    Self.Versao := EventoRetorno.versao;
    Self.VerAplic := EventoRetorno.verAplic;
    Self.CUF := EventoRetorno.cOrgao;
    Self.XmlEnvio := EventoRetorno.XmlRetorno;

    for I := 0 to EventoRetorno.retInfEvento.Count - 1 do
    begin
      LItem := TEventoItemResposta.Create('Evento' + Trim(IntToStrZero(I + 1, 3)), Tipo, Codificacao);
      LItem.Processar(EventoRetorno.retInfEvento[I].RetInfEvento);
      FItems.Add(LItem);
    end;
  end;
end;

end.
