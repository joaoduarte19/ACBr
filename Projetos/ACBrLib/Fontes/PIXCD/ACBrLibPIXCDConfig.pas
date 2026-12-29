{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2024 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Antonio Carlos Junior                           }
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

unit ACBrLibPIXCDConfig;

interface

uses
  Classes, SysUtils, IniFiles, synachar,
  ACBrBase, ACBrLibConfig, ACBrPIXCD, ACBrPIXPSPBancoDoBrasil, ACBrPIXPSPPixPDV, ACBrPIXBase, ACBrLibPIXCDDataModule, ACBrPIXPSPBradesco;

type

  { TPIXCDPSPConfig }
  TPIXCDPSPConfig = class
    private
      FScopes: TACBrPSPScopes;
    protected
      FChaveCrypt: AnsiString;
      FSessaoPSP: String;
      FURLProducao: String;
      FURLSandBox: String;
    public
      constructor Create(AChaveCrypt: AnsiString);

      procedure GravarIni(const AIni: TCustomIniFile); virtual;
      procedure LerIni(const AIni: TCustomIniFile); virtual;

      property Scopes: TACBrPSPScopes read FScopes write FScopes;
      property URLProducao: String read FURLProducao write FURLProducao;
      property URLSandBox: String read FURLSandBox write FURLSandBox;
  end;

  { TPIXCDCrediSISConfig }
  TPIXCDCrediSISConfig = class (TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FAgencia: String;
    FConta: String;

    public
    Constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property Agencia: String read FAgencia write FAgencia;
    property Conta: String read FConta write FConta;
  end;

  { TPIXCDQQPagConfig }
  TPIXCDQQPagConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;

    public
    Constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
  end;

  { TPIXCDAppLessConfig }
  TPIXCDAppLessConfig = class(TPIXCDPSPConfig)
    FClientID: String;
    FClientSecret: String;
    FSecretKeyHMAC: String;

    public
    Constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property SecretKeyHMAC: String read FSecretKeyHMAC write FSecretKeyHMAC;
  end;

  { TPIXCDC6BankConfig }
  TPIXCDC6BankConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FArqChavePrivada: String;
    FArqCertificado: String;

    public
    Constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property ArqChavePrivada: String read FArqChavePrivada write FArqChavePrivada;
    property ArqCertificado: String read FArqCertificado write FArqCertificado;
  end;

  { TPIXCDBanrisulConfig }
  TPIXCDBanrisulConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FArquivoPFX: String;
    FArquivoCertificado: String;
    FSenhaPFX: AnsiString;

    public
    Constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property ArquivoPFX: String read FArquivoPFX write FArquivoPFX;
    property ArquivoCertificado: String read FArquivoCertificado write FArquivoCertificado;
    property SenhaPFX: AnsiString read FSenhaPFX write FSenhaPFX;
  end;

  { TPIXCDGate2AllConfig }
  TPIXCDGate2AllConfig = class(TPIXCDPSPConfig)
    FAuthenticationApi: String;
    FAuthenticationKey: String;

    public
    Constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property AuthenticationApi: String read FAuthenticationApi write FAuthenticationApi;
    property AuthenticationKey: String read FAuthenticationKey write FAuthenticationKey;
  end;

  { TPIXCDMercadoPagoConfig }
  TPIXCDMercadoPagoConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FAccessToken: String;

    public
    Constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property AccessToken: String read FAccessToken write FAccessToken;
  end;

  { TPIXCDCieloConfig }
  TPIXCDCieloConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FArqChavePrivada: String;
    FArqCertificado: String;

    public
    Constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property ArqChavePrivada: String read FArqChavePrivada write FArqChavePrivada;
    property ArqCertificado: String read FArqCertificado write FArqCertificado;
  end;

  { TPIXCDMateraConfig }
  TPIXCDMateraConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FSecretKey: String;
    FClientSecret: String;
    FArqCertificado: String;
    FArqChavePrivada: String;
    FAccountID: String;
    FMediatorFee: Currency;

    public
    Constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property SecretKey: String read FSecretKey write FSecretKey;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property ArqCertificado: String read FArqCertificado write FArqCertificado;
    property ArqChavePrivada: String read FArqChavePrivada write FArqChavePrivada;
    property AccountID: String read FAccountID write FAccountID;
    property MediatorFee: Currency read FMediatorFee write FMediatorFee;
  end;


  { TPIXCDAilosConfig }
  TPIXCDAilosConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FArqChavePrivada: String;
    FArqCertificado: String;
    FArqCertificadoRoot: String;

    public
    Constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property ArqChavePrivada: String read FArqChavePrivada write FArqChavePrivada;
    property ArqCertificado: String read FArqCertificado write FArqCertificado;
    property ArqCertificadoRoot: String read FArqCertificadoRoot write FArqCertificadoRoot;
  end;

  { TPIXCDBancoDoBrasilConfig }
  TPIXCDBancoDoBrasilConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FDeveloperApplicationKey: String;
    FArqChavePrivada: String;
    FArqCertificado: String;
    FArqPFX: String;
    FSenhaPFX: AnsiString;
    FBBAPIVersao: TACBrBBAPIVersao;

    public
    Constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property DeveloperApplicationKey: String read FDeveloperApplicationKey write FDeveloperApplicationKey;
    property ArqChavePrivada: String read FArqChavePrivada write FArqChavePrivada;
    property ArqCertificado: String read FArqCertificado write FArqCertificado;
    property ArqPFX: String read FArqPFX write FArqPFX;
    property SenhaPFX: AnsiString read FSenhaPFX write FSenhaPFX;
    property BBAPIVersao: TACBrBBAPIVersao read FBBAPIVersao write FBBAPIVersao;
  end;

  { TPIXCDGerenciaNetConfig }
  TPIXCDGerenciaNetConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FArqPFX: String;

    public
    constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property ArqPFX: String read FArqPFX write FArqPFX;
  end;

  { TPIXCDInterConfig }
  TPIXCDInterConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FArqChavePrivada: String;
    FArqCertificado: String;

    public
    constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property ArqChavePrivada: String read FArqChavePrivada write FArqChavePrivada;
    property ArqCertificado: String read FArqCertificado write FArqCertificado;
  end;

  { TPIXCDItauConfig }
  TPIXCDItauConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FArqChavePrivada: String;
    FArqCertificado: String;

    public
    constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property ArqChavePrivada: String read FArqChavePrivada write FArqChavePrivada;
    property ArqCertificado: String read FArqCertificado write FArqCertificado;
  end;

  { TPIXCDPagSeguroConfig }
  TPIXCDPagSeguroConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FArqChavePrivada: String;
    FArqCertificado: String;

    public
    constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property ArqChavePrivada: String read FArqChavePrivada write FArqChavePrivada;
    property ArqCertificado: String read FArqCertificado write FArqCertificado;
  end;

  { TPIXCDPixPDVConfig }
  TPIXCDPixPDVConfig = class(TPIXCDPSPConfig)
    FCNPJ: String;
    FToken: String;
    FSecretKey: String;
    FPixPDVAPIVersao: TACBrPIXPDVAPIVersao;

    public
    constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property CNPJ: String read FCNPJ write FCNPJ;
    property Token: String read FToken write FToken;
    property SecretKey: String read FSecretKey write FSecretKey;
    property PixPDVAPIVersao: TACBrPIXPDVAPIVersao read FPixPDVAPIVersao write FPixPDVAPIVersao;
  end;

  { TPIXCDSantanderConfig }
  TPIXCDSantanderConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FConsumerKey: String;
    FConsumerSecret: String;
    FArqCertificadoPFX: String;
    FSenhaCertificadoPFX: AnsiString;

    public
    constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ConsumerKey: String read FConsumerKey write FConsumerKey;
    property ConsumerSecret: String read FConsumerSecret write FConsumerSecret;
    property ArqCertificadoPFX: String read FArqCertificadoPFX write FArqCertificadoPFX;
    property SenhaCertificadoPFX: AnsiString read FSenhaCertificadoPFX write FSenhaCertificadoPFX;
  end;

  { TPIXCDShipayConfig }
  TPIXCDShipayConfig = class(TPIXCDPSPConfig)
    FClientID: String;
    FSecretKey: String;
    FAccessKey: String;

    public
    constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ClientID: String read FClientID write FClientID;
    property SecretKey: String read FSecretKey write FSecretKey;
    property AccessKey: String read FAccessKey write FAccessKey;
  end;

  { TPIXCDSiccobConfig }
  TPIXCDSiccobConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FTokenSandbox: String;
    FArqChavePrivada: String;
    FArqCertificado: String;

    public
    constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property TokenSandbox: String read FTokenSandbox write FTokenSandbox;
    property ArqChavePrivada: String read FArqChavePrivada write FArqChavePrivada;
    property ArqCertificado: String read FArqCertificado write FArqCertificado;
  end;

  { TPIXCDSicrediConfig }
  TPIXCDSicrediConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FArqChavePrivada: String;
    FArqCertificado: String;

    public
    constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property ArqChavePrivada: String read FArqChavePrivada write FArqChavePrivada;
    property ArqCertificado: String read FArqCertificado write FArqCertificado;
  end;

  {TPIXCDBradescoConfig}
  TPIXCDBradescoConfig = class(TPIXCDPSPConfig)
    FChavePIX: String;
    FClientID: String;
    FClientSecret: String;
    FArqPFX: String;
    FSenhaPFX: AnsiString;
    FArqChavePrivada: String;
    FArqCertificado: String;
    FAPIVersao: TACBrBradescoAPIVersao;

    public
    constructor Create(AChaveCrypt: AnsiString);

    procedure LerIni(const AIni: TCustomIniFile); override;
    procedure GravarIni(const AIni: TCustomIniFile); override;

    property ChavePIX: String read FChavePIX write FChavePIX;
    property ClientID: String read FClientID write FClientID;
    property ClientSecret: String read FClientSecret write FClientSecret;
    property ArqPFX: String read FArqPFX write FArqPFX;
    property SenhaPFX: AnsiString read FSenhaPFX write FSenhaPFX;
    property ArqChavePrivada: String read FArqChavePrivada write FArqChavePrivada;
    property ArqCertificado: String read FArqCertificado write FArqCertificado;
    property APIVersao: TACBrBradescoAPIVersao read FAPIVersao write FAPIVersao;
  end;

  { TPIXCDConfig }
  TPIXCDConfig = class
    FAmbiente: TACBrPixCDAmbiente;
    FArqLOG: String;
    FChaveCrypt: AnsiString;
    FDadosAutomacao: TACBrPixDadosAutomacao;
    FNivelLog: Byte;
    FProxy: TACBrHttpProxy;
    FTipoChave: TACBrPIXTipoChave;
    FPSP: TACBrPIXPSP;
    FQuandoGravarLog: TACBrGravarLog;
    FRecebedor: TACBrPixRecebedor;
    FTimeOut: Integer;
    FValidarCopiaECola: Boolean;

    public
    constructor Create(AChaveCrypt: AnsiString);
    destructor Destroy; override;

    procedure LerIni(const AIni: TCustomIniFile);
    procedure GravarIni(const AIni: TCustomIniFile);

    property Ambiente: TACBrPixCDAmbiente read FAmbiente write FAmbiente;
    property ArqLog: String read FArqLOG write FArqLOG;
    property DadosAutomacao: TACBrPixDadosAutomacao read FDadosAutomacao write FDadosAutomacao;
    property NivelLog: Byte read FNivelLog write FNivelLog;
    property Proxy: TACBrHttpProxy read FProxy write FProxy;
    property TipoChave: TACBrPIXTipoChave read FTipoChave write FTipoChave;
    property PSP: TACBrPIXPSP read FPSP write FPSP;
    property QuandoGravarLog: TACBrGravarLog read FQuandoGravarLog write FQuandoGravarLog;
    property Recebedor: TACBrPixRecebedor read FRecebedor write FRecebedor;
    property TimeOut: Integer read FTimeOut write FTimeOut;
    property ValidarCopiaECola: Boolean read FValidarCopiaECola write FValidarCopiaECola;
  end;

  { TLibPIXCDConfig }
  TLibPIXCDConfig = class(TLibConfig)
    private
      FPIXCDConfig: TPIXCDConfig;
      FPIXCDBradescoConfig: TPIXCDBradescoConfig;
      FPIXCDSicrediConfig: TPIXCDSicrediConfig;
      FPIXCDSiccobConfig: TPIXCDSiccobConfig;
      FPIXCDShipayConfig: TPIXCDShipayConfig;
      FPIXCDSantanderConfig: TPIXCDSantanderConfig;
      FPIXCDPixPDVConfig: TPIXCDPixPDVConfig;
      FPIXCDPagSeguroConfig: TPIXCDPagSeguroConfig;
      FPIXCDItauConfig: TPIXCDItauConfig;
      FPIXCDInterConfig: TPIXCDInterConfig;
      FPIXCDGerenciaNetConfig: TPIXCDGerenciaNetConfig;
      FPIXCDBancoDoBrasilConfig: TPIXCDBancoDoBrasilConfig;
      FPIXCDAilosConfig: TPIXCDAilosConfig;
      FPIXCDMateraConfig: TPIXCDMateraConfig;
      FPIXCDCieloConfig: TPIXCDCieloConfig;
      FPIXCDMercadoPagoConfig: TPIXCDMercadoPagoConfig;
      FPIXCDGate2All: TPIXCDGate2AllConfig;
      FPIXCDBanrisul: TPIXCDBanrisulConfig;
      FPIXCDC6Bank: TPIXCDC6BankConfig;
      FPIXCDAppLess: TPIXCDAppLessConfig;
      FPIXCDQQPag: TPIXCDQQPagConfig;
      FPIXCDCrediSIS: TPIXCDCrediSISConfig;

      function ChaveUsaCryp(const AChave: String): Boolean;

    protected

      function AtualizarArquivoConfiguracao: Boolean; override;

      procedure INIParaClasse; override;
      procedure ClasseParaINI; override;
      procedure ClasseParaComponentes; override;

      procedure Travar; override;
      procedure Destravar; override;

    public
      constructor Create(AOwner: TObject; ANomeArquivo: String = ''; AChaveCrypt: AnsiString = ''); override;
      destructor Destroy; override;

      function PrecisaCriptografar(ASessao, AChave: String): Boolean; override;
      function AjustarValor(Tipo: TTipoFuncao; ASessao, AChave, AValor: Ansistring): Ansistring; override;

      property PIXCDConfig:        TPIXCDConfig read FPIXCDConfig;
      property PIXCDBradesco:      TPIXCDBradescoConfig read FPIXCDBradescoConfig;
      property PIXCDSicredi:       TPIXCDSicrediConfig read FPIXCDSicrediConfig;
      property PIXCDSiccob:        TPIXCDSiccobConfig read FPIXCDSiccobConfig;
      property PIXCDShipay:        TPIXCDShipayConfig read FPIXCDShipayConfig;
      property PIXCDSantander:     TPIXCDSantanderConfig read FPIXCDSantanderConfig;
      property PIXCDPixPDV:        TPIXCDPixPDVConfig read FPIXCDPixPDVConfig;
      property PIXCDPagSeguro:     TPIXCDPagSeguroConfig read FPIXCDPagSeguroConfig;
      property PIXCDItau:          TPIXCDItauConfig read FPIXCDItauConfig;
      property PIXCDInter:         TPIXCDInterConfig read FPIXCDInterConfig;
      property PIXCDGerenciaNet:   TPIXCDGerenciaNetConfig read FPIXCDGerenciaNetConfig;
      property PIXCDBancoDoBrasil: TPIXCDBancoDoBrasilConfig read FPIXCDBancoDoBrasilConfig;
      property PIXCDAilos:         TPIXCDAilosConfig read FPIXCDAilosConfig;
      property PIXCDMatera:        TPIXCDMateraConfig read FPIXCDMateraConfig;
      property PIXCDCielo:         TPIXCDCieloConfig read FPIXCDCieloConfig;
      property PIXCDMercadoPago:   TPIXCDMercadoPagoConfig read FPIXCDMercadoPagoConfig;
      property PIXCDGate2All:      TPIXCDGate2AllConfig read FPIXCDGate2All;
      property PIXCDBanrisul:      TPIXCDBanrisulConfig read FPIXCDBanrisul;
      property PIXCDC6Bank:        TPIXCDC6BankConfig read FPIXCDC6Bank;
      property PIXCDAppLess:       TPIXCDAppLessConfig read FPIXCDAppLess;
      property PIXCDQQPag:         TPIXCDQQPagConfig read FPIXCDQQPag;
      property PIXCDCrediSIS:      TPIXCDCrediSISConfig read FPIXCDCrediSIS;
  end;

  function StringToSetOfPSPScopes(const AOriginalString: String): TACBrPSPScopes;
  function SetOfPSPScopesToString(const ASetOfScopes: TACBrPSPScopes): String;
  function StringToCryp(const AValor, AChaveCrypt: AnsiString): AnsiString;
  function CrypToString(const AValor, AChaveCrypt: AnsiString): AnsiString;

implementation

Uses
  ACBrLibComum,
  ACBrLibPIXCDBase, ACBrLibPIXCDConsts, ACBrLibConsts, ACBrUtil.FilesIO, ACBrUtil.Strings, TypInfo;

{ TLibPIXCDConfig }
constructor TLibPIXCDConfig.Create(AOwner: TObject; ANomeArquivo: String; AChaveCrypt: AnsiString);
begin
  inherited Create(AOwner, ANomeArquivo, AChaveCrypt);

  FPIXCDConfig := TPIXCDConfig.Create(ChaveCrypt);
  FPIXCDBradescoConfig := TPIXCDBradescoConfig.Create(ChaveCrypt);
  FPIXCDSicrediConfig := TPIXCDSicrediConfig.Create(ChaveCrypt);
  FPIXCDSiccobConfig := TPIXCDSiccobConfig.Create(ChaveCrypt);
  FPIXCDShipayConfig := TPIXCDShipayConfig.Create(ChaveCrypt);
  FPIXCDSantanderConfig := TPIXCDSantanderConfig.Create(ChaveCrypt);
  FPIXCDPixPDVConfig := TPIXCDPixPDVConfig.Create(ChaveCrypt);
  FPIXCDPagSeguroConfig := TPIXCDPagSeguroConfig.Create(ChaveCrypt);
  FPIXCDItauConfig := TPIXCDItauConfig.Create(ChaveCrypt);
  FPIXCDInterConfig := TPIXCDInterConfig.Create(ChaveCrypt);
  FPIXCDGerenciaNetConfig := TPIXCDGerenciaNetConfig.Create(ChaveCrypt);
  FPIXCDBancoDoBrasilConfig := TPIXCDBancoDoBrasilConfig.Create(ChaveCrypt);
  FPIXCDAilosConfig := TPIXCDAilosConfig.Create(ChaveCrypt);
  FPIXCDMateraConfig := TPIXCDMateraConfig.Create(ChaveCrypt);
  FPIXCDCieloConfig := TPIXCDCieloConfig.Create(ChaveCrypt);
  FPIXCDMercadoPagoConfig := TPIXCDMercadoPagoConfig.Create(ChaveCrypt);
  FPIXCDGate2All := TPIXCDGate2AllConfig.Create(ChaveCrypt);
  FPIXCDBanrisul := TPIXCDBanrisulConfig.Create(ChaveCrypt);
  FPIXCDC6Bank := TPIXCDC6BankConfig.Create(ChaveCrypt);
  FPIXCDAppLess := TPIXCDAppLessConfig.Create(ChaveCrypt);
  FPIXCDQQPag := TPIXCDQQPagConfig.Create(ChaveCrypt);
  FPIXCDCrediSIS := TPIXCDCrediSISConfig.Create(ChaveCrypt);
end;

destructor TLibPIXCDConfig.Destroy;
begin
  FPIXCDConfig.Free;
  FPIXCDBradescoConfig.Free;
  FPIXCDSicrediConfig.Free;
  FPIXCDSiccobConfig.Free;
  FPIXCDShipayConfig.Free;
  FPIXCDSantanderConfig.Free;
  FPIXCDPixPDVConfig.Free;
  FPIXCDPagSeguroConfig.Free;
  FPIXCDItauConfig.Free;
  FPIXCDInterConfig.Free;
  FPIXCDGerenciaNetConfig.Free;
  FPIXCDBancoDoBrasilConfig.Free;
  FPIXCDAilosConfig.Free;
  FPIXCDMateraConfig.Free;
  FPIXCDCieloConfig.Free;
  FPIXCDMercadoPagoConfig.Free;
  FPIXCDGate2All.Free;
  FPIXCDBanrisul.Free;
  FPIXCDC6Bank.Free;
  FPIXCDAppLess.Free;
  FPIXCDQQPag.Free;
  FPIXCDCrediSIS.Free;

  inherited Destroy;
end;

function TLibPIXCDConfig.AtualizarArquivoConfiguracao: Boolean;
var
  Versao: String;
begin
  Versao := Ini.ReadString(CSessaoVersao, CLibPIXCDNome, '0');
  Result := (CompareVersions(CLibPIXCDVersao, Versao) > 0 ) or
             (inherited AtualizarArquivoConfiguracao);
end;

procedure TLibPIXCDConfig.INIParaClasse;
begin
  inherited INIParaClasse;

  FPIXCDConfig.LerIni(Ini);
  FPIXCDBradescoConfig.LerIni(Ini);
  FPIXCDSicrediConfig.LerIni(Ini);
  FPIXCDSiccobConfig.LerIni(Ini);
  FPIXCDShipayConfig.LerIni(Ini);
  FPIXCDSantanderConfig.LerIni(Ini);
  FPIXCDPixPDVConfig.LerIni(Ini);
  FPIXCDPagSeguroConfig.LerIni(Ini);
  FPIXCDItauConfig.LerIni(Ini);
  FPIXCDInterConfig.LerIni(Ini);
  FPIXCDGerenciaNetConfig.LerIni(Ini);
  FPIXCDBancoDoBrasilConfig.LerIni(Ini);
  FPIXCDAilosConfig.LerIni(Ini);
  FPIXCDMateraConfig.LerIni(Ini);
  FPIXCDCieloConfig.LerIni(Ini);
  FPIXCDMercadoPagoConfig.LerIni(Ini);
  FPIXCDGate2All.LerIni(Ini);
  FPIXCDBanrisul.LerIni(Ini);
  FPIXCDC6Bank.LerIni(Ini);
  FPIXCDAppLess.LerIni(Ini);
  FPIXCDQQPag.LerIni(Ini);
  FPIXCDCrediSIS.LerIni(Ini);
end;

procedure TLibPIXCDConfig.ClasseParaINI;
begin
  inherited ClasseParaINI;

  Ini.WriteString(CSessaoVersao, CLibPIXCDNome, CLibPIXCDVersao);

  FPIXCDConfig.GravarIni(Ini);
  FPIXCDBradescoConfig.GravarIni(Ini);
  FPIXCDSicrediConfig.GravarIni(Ini);
  FPIXCDSiccobConfig.GravarIni(Ini);
  FPIXCDShipayConfig.GravarIni(Ini);
  FPIXCDSantanderConfig.GravarIni(Ini);
  FPIXCDPixPDVConfig.GravarIni(Ini);
  FPIXCDPagSeguroConfig.GravarIni(Ini);
  FPIXCDItauConfig.GravarIni(Ini);
  FPIXCDInterConfig.GravarIni(Ini);
  FPIXCDGerenciaNetConfig.GravarIni(Ini);
  FPIXCDBancoDoBrasilConfig.GravarIni(Ini);
  FPIXCDAilosConfig.GravarIni(Ini);
  FPIXCDMateraConfig.GravarIni(Ini);
  FPIXCDCieloConfig.GravarIni(Ini);
  FPIXCDMercadoPagoConfig.GravarIni(Ini);
  FPIXCDGate2All.GravarIni(Ini);
  FPIXCDBanrisul.GravarIni(Ini);
  FPIXCDC6Bank.GravarIni(Ini);
  FPIXCDAppLess.GravarIni(Ini);
  FPIXCDQQPag.GravarIni(Ini);
  FPIXCDCrediSIS.GravarIni(Ini);
end;

procedure TLibPIXCDConfig.ClasseParaComponentes;
begin
  if Assigned(Owner) then
  TACBrLibPIXCD(Owner).PIXCDDM.AplicarConfiguracoes;
end;

procedure TLibPIXCDConfig.Travar;
begin
  if Assigned(Owner) then
    begin
      with TACBrLibPIXCD(Owner) do
        PIXCDDM.Travar;
    end;
end;

procedure TLibPIXCDConfig.Destravar;
begin
  if Assigned(Owner) then
  begin
    with TACBrLibPIXCD(Owner) do
    PIXCDDM.Destravar;
  end;
end;

function TLibPIXCDConfig.ChaveUsaCryp(const AChave: String): Boolean;
begin
  Result := SameText(AChave, CChaveClientIDBradesco) or
            SameText(AChave, CChaveClientSecretBradesco) or
            SameText(AChave, CChaveSenhaPFXBradesco) or
            SameText(AChave, CChaveSecretKeyShipay) or
            SameText(AChave, CChaveAccessKeyShipay) or
            SameText(AChave, CChaveTokenSandboxSicoob) or
            SameText(AChave, CChaveConsumerKeySantander) or
            SameText(AChave, CChaveConsumerSecretSantander) or
            SameText(AChave, CChaveSenhaCertificadoPFXSantander) or
            SameText(AChave, CChaveToken) or
            SameText(AChave, CChaveDeveloperApplicationKeyBancoBrasil) or
            SameText(AChave, CChaveAccesTokenMercadoPago) or
            SameText(AChave, CChaveAuthenticationApiGate2All) or
            SameText(AChave, CChaveAuthenticationKeyGate2All) or
            SameText(AChave, CChaveSecretKeyHMACAppLess) or
            SameText(AChave, CChaveProxyPass);
end;

function TLibPIXCDConfig.PrecisaCriptografar(ASessao, AChave: String): Boolean;
begin
  Result := ChaveUsaCryp(AChave);

  if (not Result) then
    Result := inherited PrecisaCriptografar(ASessao, AChave)
  else
  begin
    with TACBrLib(Owner) do
    begin
      if (Config.Log.Nivel > logCompleto) then
        GravarLog(ClassName + '.PrecisaCriptografar(' + ASessao + ',' + AChave + ')', logParanoico);

      if (Config.Log.Nivel > logCompleto) then
        GravarLog(ClassName + '.PrecisaCriptografar - Feito Result: ' + BoolToStr(Result, True), logParanoico);
    end;
  end;
end;

function TLibPIXCDConfig.AjustarValor(Tipo: TTipoFuncao; ASessao, AChave, AValor: Ansistring): Ansistring;
begin
  if (not ChaveUsaCryp(AChave)) then
  begin
    Result := inherited AjustarValor(Tipo, ASessao, AChave, AValor);
    Exit;
  end;

  TACBrLib(Owner).GravarLog(ClassName + '.AjustarValor(' + GetEnumName(TypeInfo(TTipoFuncao), Integer(Tipo)) + ','
                                                         + ASessao + ',' + AChave + ',' +
                                                         StringOfChar('*', Length(AValor)) + ')', logParanoico);
  Result := AValor;
  case Tipo of
    tfGravar: Result := StringToCryp(AValor, ChaveCrypt);
    tfLer: Result := CrypToString(AValor, ChaveCrypt);
  end;

  TACBrLib(Owner).GravarLog(ClassName + '.AjustarValor - Feito', logParanoico);
end;

{ TPIXCDConfig }
constructor TPIXCDConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create;
  FChaveCrypt := AChaveCrypt;
  FPSP := PSP;
  FAmbiente := ambTeste;
  FArqLOG := EmptyStr;
  FDadosAutomacao := TACBrPixDadosAutomacao.Create;
  FNivelLog := 1;
  FProxy := TACBrHttpProxy.Create;
  FQuandoGravarLog := Nil;
  FRecebedor := TACBrPixRecebedor.Create;
  FTimeOut := ChttpTimeOutDef;
  FValidarCopiaECola := True;
end;

destructor TPIXCDConfig.Destroy;
begin
  FRecebedor.Free;
  FDadosAutomacao.Free;
  FProxy.Free;

  inherited Destroy
end;

procedure TPIXCDConfig.LerIni(const AIni: TCustomIniFile);
begin
  Ambiente := TACBrPixCDAmbiente(AIni.ReadInteger(CSessaoPixCDConfig, CChaveAmbiente, integer(Ambiente)));
  ArqLog   := AIni.ReadString(CSessaoPixCDConfig, CChaveArqLogPixCD, ArqLog);
  NivelLog := AIni.ReadInteger(CSessaoPixCDConfig, CChaveNivelLog, NivelLog);
  TipoChave:= TACBrPIXTipoChave(AIni.ReadInteger(CSessaoPixCDConfig, CChaveTipoChave, Integer(TipoChave)));
  PSP := TACBrPIXPSP(AIni.ReadInteger(CSessaoPixCDConfig, CChavePSP, Integer(PSP)));
  TimeOut:= AIni.ReadInteger(CSessaoPixCDConfig, CChaveTimeOut, TimeOut);
  ValidarCopiaECola := AIni.ReadBool(CSessaoPixCDConfig, CChaveValidarCopiaECola, ValidarCopiaECola);

  with DadosAutomacao do
  begin
    CNPJSoftwareHouse := AIni.ReadString(CSessaoPixCDConfig, CChaveCNPJSoftwareHouse, CNPJSoftwareHouse);
    NomeAplicacao := AIni.ReadString(CSessaoPixCDConfig, CChaveNomeAplicacao, NomeAplicacao);
    NomeSoftwareHouse := AIni.ReadString(CSessaoPixCDConfig, CChaveNomeSoftwareHouse, NomeSoftwareHouse);
    VersaoAplicacao := AIni.ReadString(CSessaoPixCDConfig, CChaveVersaoAplicacao, VersaoAplicacao);
  end;

  with Proxy do
  begin
    Host := AIni.ReadString(CSessaoPixCDConfig, CChaveProxyHost, Host);
    Pass := CrypToString(AIni.ReadString(CSessaoPixCDConfig, CChaveProxyPass, Pass), FChaveCrypt);
    Port := AIni.ReadString(CSessaoPixCDConfig, CChaveProxyPort, Port);
    User := AIni.ReadString(CSessaoPixCDConfig, CChaveProxyUser, User);
  end;

  with Recebedor do
  begin
    CodCategoriaComerciante := AIni.ReadInteger(CSessaoPixCDConfig, CChaveCodCategoriaComerciante, CodCategoriaComerciante);
    CEP := AIni.ReadString(CSessaoPixCDConfig, CChaveCEPRecebedor, CEP);
    Cidade := AIni.ReadString(CSessaoPixCDConfig, CChaveCidadeRecebedor, Cidade);
    Nome := AIni.ReadString(CSessaoPixCDConfig, CChaveNomeRecebedor, Nome);
    UF := AIni.ReadString(CSessaoPixCDConfig, CChaveUFRecebedor, UF);
  end;
end;

procedure TPIXCDConfig.GravarIni(const AIni: TCustomIniFile);
begin
  AIni.WriteInteger(CSessaoPixCDConfig, CChaveAmbiente, integer(Ambiente));
  AIni.WriteString(CSessaoPixCDConfig, CChaveArqLogPixCD, ArqLog);
  AIni.WriteInteger(CSessaoPixCDConfig, CChaveNivelLog, NivelLog);
  AIni.WriteInteger(CSessaoPixCDConfig, CChaveTipoChave, Integer(TipoChave));
  AIni.WriteInteger(CSessaoPixCDConfig, CChavePSP, Integer(PSP));
  AIni.WriteInteger(CSessaoPixCDConfig, CChaveTimeOut, TimeOut);
  AIni.WriteBool(CSessaoPixCDConfig, CChaveValidarCopiaECola, ValidarCopiaECola);

  with DadosAutomacao do
  begin
    AIni.WriteString(CSessaoPixCDConfig, CChaveCNPJSoftwareHouse, CNPJSoftwareHouse);
    AIni.WriteString(CSessaoPixCDConfig, CChaveNomeAplicacao, NomeAplicacao);
    AIni.WriteString(CSessaoPixCDConfig, CChaveNomeSoftwareHouse, NomeSoftwareHouse);
    AIni.WriteString(CSessaoPixCDConfig, CChaveVersaoAplicacao, VersaoAplicacao);
  end;

  with Proxy do
  begin
    AIni.WriteString(CSessaoPixCDConfig, CChaveProxyHost, Host);
    AIni.WriteString(CSessaoPixCDConfig, CChaveProxyPass, StringToCryp(Pass, FChaveCrypt));
    AIni.WriteString(CSessaoPixCDConfig, CChaveProxyPort, Port);
    AIni.WriteString(CSessaoPixCDConfig, CChaveProxyUser, User);
  end;

  with Recebedor do
  begin
    AIni.WriteInteger(CSessaoPixCDConfig, CChaveCodCategoriaComerciante, CodCategoriaComerciante);
    AIni.WriteString(CSessaoPixCDConfig, CChaveCEPRecebedor, CEP);
    AIni.WriteString(CSessaoPixCDConfig, CChaveCidadeRecebedor, Cidade);
    AIni.WriteString(CSessaoPixCDConfig, CChaveNomeRecebedor, Nome);
    AIni.WriteString(CSessaoPixCDConfig, CChaveUFRecebedor, UF);
  end;
end;

{ TPIXCDBradescoConfig }
constructor TPIXCDBradescoConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FArqPFX := EmptyStr;
  FSenhaPFX := EmptyStr;
  FArqChavePrivada := EmptyStr;
  FArqCertificado := EmptyStr;
  FAPIVersao:= TACBrBradescoAPIVersao.braVersao1;
  FSessaoPSP := CSessaoPIXCDBradescoConfig;
end;

procedure TPIXCDBradescoConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := Aini.ReadString(CSessaoPIXCDBradescoConfig, CChavePIXBradesco, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDBradescoConfig, CChaveClientIDBradesco, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDBradescoConfig, CChaveClientSecretBradesco, ClientSecret), FChaveCrypt);
  ArqPFX := AIni.ReadString(CSessaoPIXCDBradescoConfig, CChaveArqPFXBradesco, ArqPFX);
  SenhaPFX := CrypToString(AIni.ReadString(CSessaoPIXCDBradescoConfig, CChaveSenhaPFXBradesco, SenhaPFX), FChaveCrypt);
  ArqChavePrivada := AIni.ReadString(CSessaoPIXCDBradescoConfig, CChaveArqChavePrivadaBradesco, ArqChavePrivada);
  ArqCertificado := AIni.ReadString(CSessaoPIXCDBradescoConfig, CChaveArqCertificadoBradesco, ArqCertificado);
  APIVersao := TACBrBradescoAPIVersao(AIni.ReadInteger(CSessaoPIXCDBradescoConfig, CChaveBradescoAPIVersao, Integer(APIVersao)));
end;

procedure TPIXCDBradescoConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDBradescoConfig, CChavePIXBradesco, ChavePIX);
  AIni.WriteString(CSessaoPIXCDBradescoConfig, CChaveClientIDBradesco, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDBradescoConfig, CChaveClientSecretBradesco, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDBradescoConfig, CChaveArqPFXBradesco, ArqPFX);
  AIni.WriteString(CSessaoPIXCDBradescoConfig, CChaveSenhaPFXBradesco, StringToCryp(SenhaPFX, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDBradescoConfig, CChaveArqChavePrivadaBradesco, ArqChavePrivada);
  AIni.WriteString(CSessaoPIXCDBradescoConfig, CChaveArqCertificadoBradesco, ArqCertificado);
  AIni.WriteInteger(CSessaoPIXCDBradescoConfig, CChaveBradescoAPIVersao, Integer(APIVersao));
end;

{ TPIXCDSicrediConfig }
constructor TPIXCDSicrediConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FArqChavePrivada := EmptyStr;
  FArqCertificado := EmptyStr;
  FSessaoPSP := CSessaoPIXCDSicrediConfig;
end;

procedure TPIXCDSicrediConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDSicrediConfig, CChavePIXSicredi, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDSicrediConfig, CChaveClientIDSicredi, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDSicrediConfig, CChaveClientSecretSicredi, ClientSecret), FChaveCrypt);
  ArqChavePrivada := AIni.ReadString(CSessaoPIXCDSicrediConfig, CChaveArqChavePrivadaSicredi, ArqChavePrivada);
  ArqCertificado := AIni.ReadString(CSessaoPIXCDSicrediConfig, CChaveArqCertificadoSicredi, ArqCertificado);
end;

procedure TPIXCDSicrediConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDSicrediConfig, CChavePIXSicredi, ChavePIX);
  AIni.WriteString(CSessaoPIXCDSicrediConfig, CChaveClientIDSicredi, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDSicrediConfig, CChaveClientSecretSicredi, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDSicrediConfig, CChaveArqChavePrivadaSicredi, ArqChavePrivada);
  AIni.WriteString(CSessaoPIXCDSicrediConfig, CChaveArqCertificadoSicredi, ArqCertificado);
end;

{ TPIXCDSiccobConfig }
constructor TPIXCDSiccobConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FTokenSandbox := EmptyStr;
  FArqChavePrivada := EmptyStr;
  FArqCertificado := EmptyStr;
  FSessaoPSP := CSessaoPIXCDSicoobConfig;
end;

procedure TPIXCDSiccobConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDSicoobConfig, CChavePIXSicoob, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDSicoobConfig, CChaveClientIDSicoob, ClientID), FChaveCrypt);
  TokenSandbox := CrypToString(AIni.ReadString(CSessaoPIXCDSicoobConfig, CChaveTokenSandboxSicoob, TokenSandbox), FChaveCrypt);
  ArqChavePrivada := AIni.ReadString(CSessaoPIXCDSicoobConfig, CChaveArqChavePrivadaSicoob, ArqChavePrivada);
  ArqCertificado := AIni.ReadString(CSessaoPIXCDSicoobConfig, CChaveArqCertificadoSicoob, ArqCertificado);
end;

procedure TPIXCDSiccobConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDSicoobConfig, CChavePIXSicoob, ChavePIX);
  AIni.WriteString(CSessaoPIXCDSicoobConfig, CChaveClientIDSicoob, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDSicoobConfig, CChaveTokenSandboxSicoob, StringToCryp(TokenSandbox, FChaveCrypt));
  Aini.WriteString(CSessaoPIXCDSicoobConfig, CChaveArqChavePrivadaSicoob, ArqChavePrivada);
  AIni.WriteString(CSessaoPIXCDSicoobConfig, CChaveArqCertificadoSicoob, ArqCertificado);
end;

{ TPIXCDShipayConfig }
constructor TPIXCDShipayConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FClientID := EmptyStr;
  FSecretKey := EmptyStr;
  FAccessKey := EmptyStr;
  FSessaoPSP := CSessaoPIXCDShipayConfig;
end;

procedure TPIXCDShipayConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDShipayConfig, CChaveClientIDShipay, ClientID), FChaveCrypt);
  SecretKey := CrypToString(AIni.ReadString(CSessaoPIXCDShipayConfig, CChaveSecretKeyShipay, SecretKey), FChaveCrypt);
  AccessKey := CrypToString(AIni.ReadString(CSessaoPIXCDShipayConfig, CChaveAccessKeyShipay, AccessKey), FChaveCrypt);
end;

procedure TPIXCDShipayConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDShipayConfig, CChaveClientIDShipay, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDShipayConfig, CChaveSecretKeyShipay, StringToCryp(SecretKey, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDShipayConfig, CChaveAccessKeyShipay, StringToCryp(AccessKey, FChaveCrypt));
end;

{ TPIXCDSantanderConfig }
constructor TPIXCDSantanderConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FConsumerKey := EmptyStr;
  FConsumerSecret := EmptyStr;
  FArqCertificadoPFX := EmptyStr;
  FSenhaCertificadoPFX := EmptyStr;
  FSessaoPSP := CSessaoPIXCDSantanderConfig;
end;

procedure TPIXCDSantanderConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDSantanderConfig, CChavePIXSantander, ChavePIX);
  ConsumerKey := CrypToString(AIni.ReadString(CSessaoPIXCDSantanderConfig, CChaveConsumerKeySantander, ConsumerKey), FChaveCrypt);
  ConsumerSecret := CrypToString(AIni.ReadString(CSessaoPIXCDSantanderConfig, CChaveConsumerSecretSantander, ConsumerSecret), FChaveCrypt);
  ArqCertificadoPFX := AIni.ReadString(CSessaoPIXCDSantanderConfig, CChaveArqCertificadoPFXSantander, ArqCertificadoPFX);
  SenhaCertificadoPFX := CrypToString(AIni.ReadString(CSessaoPIXCDSantanderConfig, CChaveSenhaCertificadoPFXSantander, SenhaCertificadoPFX), FChaveCrypt);
end;

procedure TPIXCDSantanderConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDSantanderConfig, CChavePIXSantander, ChavePIX);
  AIni.WriteString(CSessaoPIXCDSantanderConfig, CChaveConsumerKeySantander, StringToCryp(ConsumerKey, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDSantanderConfig, CChaveConsumerSecretSantander, StringToCryp(ConsumerSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDSantanderConfig, CChaveArqCertificadoPFXSantander, ArqCertificadoPFX);
  AIni.WriteString(CSessaoPIXCDSantanderConfig, CChaveSenhaCertificadoPFXSantander, StringToCryp(SenhaCertificadoPFX, FChaveCrypt));
end;

{ TPIXCDPixPDVConfig }
constructor TPIXCDPixPDVConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FCNPJ := EmptyStr;
  FToken := EmptyStr;
  FSecretKey := EmptyStr;
  FPixPDVAPIVersao := TACBrPIXPDVAPIVersao.apiVersao1;
  FSessaoPSP := CSessaoPIXCDPixPDVConfig;
end;

procedure TPIXCDPixPDVConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  CNPJ := AIni.ReadString(CSessaoPIXCDPixPDVConfig, CChaveCNPJPixPDV, CNPJ);
  Token := CrypToString(AIni.ReadString(CSessaoPIXCDPixPDVConfig, CChaveToken, Token), FChaveCrypt);
  SecretKey := CrypToString(AIni.ReadString(CSessaoPIXCDPixPDVConfig, CChaveSecretKeyPixPDV, SecretKey), FChaveCrypt);
  PixPDVAPIVersao := TACBrPIXPDVAPIVersao(AIni.ReadInteger(CSessaoPIXCDPixPDVConfig, CChaveAPIVersaoPixPDV, Integer(PixPDVAPIVersao)));
end;

procedure TPIXCDPixPDVConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDPixPDVConfig, CChaveCNPJPixPDV, CNPJ);
  AIni.WriteString(CSessaoPIXCDPixPDVConfig, CChaveToken, StringToCryp(Token, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDPixPDVConfig, CChaveSecretKeyPixPDV, StringToCryp(SecretKey, FChaveCrypt));
  AIni.WriteInteger(CSessaoPIXCDPixPDVConfig, CChaveAPIVersaoPixPDV, Integer(PixPDVAPIVersao));
end;

{ TPIXCDPagSeguroConfig }
constructor TPIXCDPagSeguroConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FArqChavePrivada := EmptyStr;
  FArqCertificado := EmptyStr;
  FSessaoPSP := CSessaoPIXCDPagSeguroConfig;
end;

procedure TPIXCDPagSeguroConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDPagSeguroConfig, CChavePIXPagSeguro, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDPagSeguroConfig, CChaveClientIDPagSeguro, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDPagSeguroConfig, CChaveClientSecretPagSeguro, ClientSecret), FChaveCrypt);
  ArqChavePrivada := AIni.ReadString(CSessaoPIXCDPagSeguroConfig, CChaveArqChavePrivadaPagSeguro, ArqChavePrivada);
  ArqCertificado := AIni.ReadString(CSessaoPIXCDPagSeguroConfig, CChaveArqCertificadoPagSeguro, ArqCertificado);
end;

procedure TPIXCDPagSeguroConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDPagSeguroConfig, CChavePIXPagSeguro, ChavePIX);
  AIni.WriteString(CSessaoPIXCDPagSeguroConfig, CChaveClientIDPagSeguro, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDPagSeguroConfig, CChaveClientSecretPagSeguro, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDPagSeguroConfig, CChaveArqChavePrivadaPagSeguro, ArqChavePrivada);
  AIni.WriteString(CSessaoPIXCDPagSeguroConfig, CChaveArqCertificadoPagSeguro, ArqCertificado);
end;

{ TPIXCDItauConfig }
constructor TPIXCDItauConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FArqChavePrivada := EmptyStr;
  FArqCertificado := EmptyStr;
  FSessaoPSP := CSessaoPIXCDItauConfig;
end;

procedure TPIXCDItauConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDItauConfig, CChavePIXItau, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDItauConfig, CChaveClientIDItau, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDItauConfig, CChaveClientSecretItau, ClientSecret), FChaveCrypt);
  ArqChavePrivada := AIni.ReadString(CSessaoPIXCDItauConfig, CChaveArqChavePrivadaItau, ArqChavePrivada);
  ArqCertificado := AIni.ReadString(CSessaoPIXCDItauConfig, CChaveArqCertificadoItau, ArqCertificado);
end;

procedure TPIXCDItauConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDItauConfig, CChavePIXItau, ChavePIX);
  AIni.WriteString(CSessaoPIXCDItauConfig, CChaveClientIDItau, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDItauConfig, CChaveClientSecretItau, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDItauConfig, CChaveArqChavePrivadaItau, ArqChavePrivada);
  AIni.WriteString(CSessaoPIXCDItauConfig, CChaveArqCertificadoItau, ArqCertificado);
end;

{ TPIXCDInterConfig }
constructor TPIXCDInterConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FArqChavePrivada := EmptyStr;
  FArqCertificado := EmptyStr;
  FSessaoPSP := CSessaoPIXCDInterConfig;
end;

procedure TPIXCDInterConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDInterConfig, CChavePIXInter, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDInterConfig, CChaveClientIDInter, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDInterConfig, CChaveClientSecretInter, ClientSecret), FChaveCrypt);
  ArqChavePrivada := AIni.ReadString(CSessaoPIXCDInterConfig, CChaveArqChavePrivadaInter, ArqChavePrivada);
  ArqCertificado := AIni.ReadString(CSessaoPIXCDInterConfig, CChaveArqCertificadoInter, ArqCertificado);
end;

procedure TPIXCDInterConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDInterConfig, CChavePIXInter, ChavePIX);
  AIni.WriteString(CSessaoPIXCDInterConfig, CChaveClientIDInter, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDInterConfig, CChaveClientSecretInter, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDInterConfig, CChaveArqChavePrivadaInter, ArqChavePrivada);
  AIni.WriteString(CSessaoPIXCDInterConfig, CChaveArqCertificadoInter, ArqCertificado);
end;

{ TPIXCDGerenciaNetConfig }
constructor TPIXCDGerenciaNetConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FArqPFX := EmptyStr;
  FSessaoPSP := CSessaoPIXCDGerenciaNetConfig;
end;

procedure TPIXCDGerenciaNetConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDGerenciaNetConfig, CChavePIXGerenciaNet, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDGerenciaNetConfig, CChaveClientIDGerenciaNet, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDGerenciaNetConfig, CChaveClientSecretGerenciaNet, ClientSecret), FChaveCrypt);
  ArqPFX := AIni.ReadString(CSessaoPIXCDGerenciaNetConfig, CChaveArqPFXGerenciaNet, ArqPFX);
end;

procedure TPIXCDGerenciaNetConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDGerenciaNetConfig, CChavePIXGerenciaNet, ChavePIX);
  AIni.WriteString(CSessaoPIXCDGerenciaNetConfig, CChaveClientIDGerenciaNet, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDGerenciaNetConfig, CChaveClientSecretGerenciaNet, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDGerenciaNetConfig, CChaveArqPFXGerenciaNet, ArqPFX);
end;

{ TPIXCDBancoDoBrasilConfig }
constructor TPIXCDBancoDoBrasilConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FDeveloperApplicationKey := EmptyStr;
  FArqChavePrivada := EmptyStr;
  FArqCertificado := EmptyStr;
  FArqPFX := EmptyStr;
  FSenhaPFX := EmptyStr;
  FBBAPIVersao := TACBrBBAPIVersao.apiVersao1;
  FSessaoPSP := CSessaoPIXCDBancoBrasilConfig;
end;

procedure TPIXCDBancoDoBrasilConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDBancoBrasilConfig, CChavePIXBancoBrasil, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDBancoBrasilConfig, CChaveClientIDBancoBrasil, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDBancoBrasilConfig, CChaveClientSecretBancoBrasil, ClientSecret), FChaveCrypt);
  DeveloperApplicationKey := CrypToString(AIni.ReadString(CSessaoPIXCDBancoBrasilConfig, CChaveDeveloperApplicationKeyBancoBrasil, DeveloperApplicationKey), FChaveCrypt);
  ArqChavePrivada := AIni.ReadString(CSessaoPIXCDBancoBrasilConfig, CChaveArqChavePrivadaBancoBrasil, ArqChavePrivada);
  ArqCertificado := AIni.ReadString(CSessaoPIXCDBancoBrasilConfig, CChaveArqCertificadoBancoBrasil, ArqCertificado);
  ArqPFX := AIni.ReadString(CSessaoPIXCDBancoBrasilConfig, CChaveArqPFXBancoBrasil, ArqPFX);
  SenhaPFX := CrypToString(AIni.ReadString(CSessaoPIXCDBancoBrasilConfig, CChaveSenhaPFXBancoBrasil, SenhaPFX), FChaveCrypt);
  BBAPIVersao := TACBrBBAPIVersao(AIni.ReadInteger(CSessaoPIXCDBancoBrasilConfig, CChaveBBAPIVersaoBancoBrasil, Integer(BBAPIVersao)));
end;

procedure TPIXCDBancoDoBrasilConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDBancoBrasilConfig, CChavePIXBancoBrasil, ChavePIX);
  AIni.WriteString(CSessaoPIXCDBancoBrasilConfig, CChaveClientIDBancoBrasil, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDBancoBrasilConfig, CChaveClientSecretBancoBrasil, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDBancoBrasilConfig, CChaveDeveloperApplicationKeyBancoBrasil, StringToCryp(DeveloperApplicationKey, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDBancoBrasilConfig, CChaveArqChavePrivadaBancoBrasil, ArqChavePrivada);
  AIni.WriteString(CSessaoPIXCDBancoBrasilConfig, CChaveArqCertificadoBancoBrasil, ArqCertificado);
  AIni.WriteString(CSessaoPIXCDBancoBrasilConfig, CChaveArqPFXBancoBrasil, ArqPFX);
  AIni.WriteString(CSessaoPIXCDBancoBrasilConfig, CChaveSenhaPFXBancoBrasil, StringToCryp(SenhaPFX, FChaveCrypt));
  AIni.WriteInteger(CSessaoPIXCDBancoBrasilConfig, CChaveBBAPIVersaoBancoBrasil, Integer(BBAPIVersao));
end;

{ TPIXCDAilosConfig }
constructor TPIXCDAilosConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FArqChavePrivada := EmptyStr;
  FArqCertificado := EmptyStr;
  FArqCertificadoRoot := EmptyStr;
  FSessaoPSP := CSessaoPIXCDAilosConfig;
end;

procedure TPIXCDAilosConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDAilosConfig, CChavePIXAilos, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDAilosConfig, CChaveClientIDAilos, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDAilosConfig, CChaveClientSecretAilos, ClientSecret), FChaveCrypt);
  ArqChavePrivada := AIni.ReadString(CSessaoPIXCDAilosConfig, CChaveArqChavePrivadaAilos, ArqChavePrivada);
  ArqCertificado := AIni.ReadString(CSessaoPIXCDAilosConfig, CChaveArqCertificadoAilos, ArqCertificado);
  ArqCertificadoRoot := AIni.ReadString(CSessaoPIXCDAilosConfig, CChaveArqCertificadoRootAilos, ArqCertificadoRoot);
end;

procedure TPIXCDAilosConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDAilosConfig, CChavePIXAilos, ChavePIX);
  AIni.WriteString(CSessaoPIXCDAilosConfig, CChaveClientIDAilos, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDAilosConfig, CChaveClientSecretAilos, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDAilosConfig, CChaveArqChavePrivadaAilos, ArqChavePrivada);
  AIni.WriteString(CSessaoPIXCDAilosConfig, CChaveArqCertificadoAilos, ArqCertificado);
  AIni.WriteString(CSessaoPIXCDAilosConfig, CChaveArqCertificadoRootAilos, ArqCertificadoRoot);
end;

{ TPIXCDMateraConfig }
constructor TPIXCDMateraConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FClientID := EmptyStr;
  FSecretKey := EmptyStr;
  FClientSecret := EmptyStr;
  FArqCertificado := EmptyStr;
  FArqChavePrivada := EmptyStr;
  FAccountID := EmptyStr;
  FChavePIX := EmptyStr;
  FMediatorFee  := 0;
  FSessaoPSP := CSessaoPIXCDMateraConfig;
end;

procedure TPIXCDMateraConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDMateraConfig, CChavePIXMatera, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDMateraConfig, CChaveClientIDMatera, ClientID), FChaveCrypt);
  SecretKey := CrypToString(AIni.ReadString(CSessaoPIXCDMateraConfig, CChaveSecretKeyMatera, SecretKey), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDMateraConfig, CChaveClientSecretMatera, ClientSecret), FChaveCrypt);
  ArqCertificado := AIni.ReadString(CSessaoPIXCDMateraConfig, CChaveArqCertificadoMatera, ArqCertificado);
  ArqChavePrivada := AIni.ReadString(CSessaoPIXCDMateraConfig, CChaveArqChavePrivadaMatera, ArqChavePrivada);
  AccountID := AIni.ReadString(CSessaoPIXCDMateraConfig, CChaveAccountIDMatera, AccountID);
  MediatorFee := AIni.ReadFloat(CSessaoPIXCDMateraConfig, CChaveMediatorFeeMatera, MediatorFee);
end;

procedure TPIXCDMateraConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDMateraConfig, CChavePIXMatera, ChavePIX);
  AIni.WriteString(CSessaoPIXCDMateraConfig, CChaveClientIDMatera, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDMateraConfig, CChaveSecretKeyMatera, StringToCryp(SecretKey, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDMateraConfig, CChaveClientSecretMatera, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDMateraConfig, CChaveArqCertificadoMatera, ArqCertificado);
  AIni.WriteString(CSessaoPIXCDMateraConfig, CChaveArqChavePrivadaMatera, ArqChavePrivada);
  AIni.WriteString(CSessaoPIXCDMateraConfig, CChaveAccountIDMatera, AccountID);
  AIni.WriteFloat(CSessaoPIXCDMateraConfig, CChaveMediatorFeeMatera, MediatorFee);
end;

{ TPIXCDCieloConfig }
constructor TPIXCDCieloConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FArqChavePrivada:= EmptyStr;
  FArqCertificado := EmptyStr;
  FSessaoPSP := CSessaoPIXCDCieloConfig;
end;

procedure TPIXCDCieloConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDCieloConfig, CChavePIXCielo, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDCieloConfig, CChaveClientIDCielo, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDCieloConfig, CChaveClientSecretCielo, ClientSecret), FChaveCrypt);
  ArqChavePrivada := AIni.ReadString(CSessaoPIXCDCieloConfig, CChaveArqChavePrivadaCielo, ArqChavePrivada);
  ArqCertificado := AIni.ReadString(CSessaoPIXCDCieloConfig, CChaveArqCertificadoCielo, ArqCertificado);
end;

procedure TPIXCDCieloConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDCieloConfig, CChavePIXCielo, ChavePIX);
  AIni.WriteString(CSessaoPIXCDCieloConfig, CChaveClientIDCielo, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDCieloConfig, CChaveClientSecretCielo, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDCieloConfig, CChaveArqChavePrivadaCielo, ArqChavePrivada);
  AIni.WriteString(CSessaoPIXCDCieloConfig, CChaveArqCertificadoCielo, ArqCertificado);
end;

{ TPIXCDMercadoPagoConfig }
constructor TPIXCDMercadoPagoConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX:= EmptyStr;
  FAccessToken:= EmptyStr;
  FSessaoPSP := CSessaoPIXCDMercadoPagoConfig;
end;

procedure TPIXCDMercadoPagoConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDMercadoPagoConfig, CChavePIXMercadoPago, ChavePIX);
  AccessToken := CrypToString(AIni.ReadString(CSessaoPIXCDMercadoPagoConfig, CChaveAccesTokenMercadoPago, AccessToken), FChaveCrypt);
end;

procedure TPIXCDMercadoPagoConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDMercadoPagoConfig, CChavePIXMercadoPago, ChavePIX);
  AIni.WriteString(CSessaoPIXCDMercadoPagoConfig, CChaveAccesTokenMercadoPago, StringToCryp(AccessToken, FChaveCrypt));
end;

{ TPIXCDGate2AllConfig }
constructor TPIXCDGate2AllConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FAuthenticationApi := EmptyStr;
  FAuthenticationKey := EmptyStr;
  FSessaoPSP := CSessaoPIXCDGate2AllConfig;
end;

procedure TPIXCDGate2AllConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  AuthenticationApi := CrypToString(AIni.ReadString(CSessaoPIXCDGate2AllConfig, CChaveAuthenticationApiGate2All, AuthenticationApi), FChaveCrypt);
  AuthenticationKey := CrypToString(AIni.ReadString(CSessaoPIXCDGate2AllConfig, CChaveAuthenticationKeyGate2All, AuthenticationKey), FChaveCrypt);
end;

procedure TPIXCDGate2AllConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDGate2AllConfig, CChaveAuthenticationApiGate2All, StringToCryp(AuthenticationApi, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDGate2AllConfig, CChaveAuthenticationKeyGate2All, StringToCryp(AuthenticationKey, FChaveCrypt));
end;

{ TPIXCDBanrisulConfig }
constructor TPIXCDBanrisulConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FArquivoPFX := EmptyStr;
  FArquivoCertificado := EmptyStr;
  FSenhaPFX := EmptyStr;
  FSessaoPSP := CSessaoPIXCDBanrisulConfig;
end;

procedure TPIXCDBanrisulConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDBanrisulConfig, CChavePIXBanrisul, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDBanrisulConfig, CChaveClientIDBanrisul, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDBanrisulConfig, CChaveClientSecretBanrisul, ClientSecret), FChaveCrypt);
  ArquivoPFX := AIni.ReadString(CSessaoPIXCDBanrisulConfig, CChaveArquivoPFXBanrisul, ArquivoPFX);
  ArquivoCertificado := AIni.ReadString(CSessaoPIXCDBanrisulConfig, CChaveArquivoCertificadoBanrisul, ArquivoCertificado);
  SenhaPFX := CrypToString(AIni.ReadString(CSessaoPIXCDBanrisulConfig, CChaveSenhaPFXBanrisul, SenhaPFX), FChaveCrypt);
end;

procedure TPIXCDBanrisulConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDBanrisulConfig, CChavePIXBanrisul, ChavePIX);
  AIni.WriteString(CSessaoPIXCDBanrisulConfig, CChaveClientIDBanrisul, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDBanrisulConfig, CChaveClientSecretBanrisul, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDBanrisulConfig, CChaveArquivoPFXBanrisul, ArquivoPFX);
  AIni.WriteString(CSessaoPIXCDBanrisulConfig, CChaveArquivoCertificadoBanrisul, ArquivoCertificado);
  AIni.WriteString(CSessaoPIXCDBanrisulConfig, CChaveSenhaPFXBanrisul, StringToCryp(SenhaPFX, FChaveCrypt));
end;

{ TPIXCDC6BankConfig }
constructor TPIXCDC6BankConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FArqChavePrivada := EmptyStr;
  FArqCertificado := EmptyStr;
  FSessaoPSP := CSessaoPIXCDC6BankConfig;
end;

procedure TPIXCDC6BankConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDC6BankConfig, CChavePIXC6Bank, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDC6BankConfig, CChaveClientIDC6Bank, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDC6BankConfig, CChaveClientSecretC6Bank, ClientSecret), FChaveCrypt);
  ArqChavePrivada := AIni.ReadString(CSessaoPIXCDC6BankConfig, CChaveArqChavePrivadaC6Bank, ArqChavePrivada);
  ArqCertificado := AIni.ReadString(CSessaoPIXCDC6BankConfig, CChaveArqCertificadoC6Bank, ArqCertificado);
end;

procedure TPIXCDC6BankConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDC6BankConfig, CChavePIXC6Bank, ChavePIX);
  AIni.WriteString(CSessaoPIXCDC6BankConfig, CChaveClientIDC6Bank, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDC6BankConfig, CChaveClientSecretC6Bank, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDC6BankConfig, CChaveArqChavePrivadaC6Bank, ArqChavePrivada);
  AIni.WriteString(CSessaoPIXCDC6BankConfig, CChaveArqCertificadoC6Bank, ArqCertificado);
end;

{ TPIXCDAppLessConfig }
constructor TPIXCDAppLessConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FSecretKeyHMAC := EmptyStr;
  FSessaoPSP := CSessaoPIXCDAppLessConfig;
end;

procedure TPIXCDAppLessConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDAppLessConfig, CChaveClientIDAppLess, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDAppLessConfig, CChaveClientSecretAppLess, ClientSecret), FChaveCrypt);
  SecretKeyHMAC := CrypToString(AIni.ReadString(CSessaoPIXCDAppLessConfig, CChaveSecretKeyHMACAppLess, SecretKeyHMAC), FChaveCrypt);
end;

procedure TPIXCDAppLessConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDAppLessConfig, CChaveClientIDAppLess, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDAppLessConfig, CChaveClientSecretAppLess, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDAppLessConfig, CChaveSecretKeyHMACAppLess, StringToCryp(SecretKeyHMAC, FChaveCrypt));
end;

{ TPIXCDQQPagConfig }
constructor TPIXCDQQPagConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FSessaoPSP := CSessaoPIXCDQQPagConfig;
end;

procedure TPIXCDQQPagConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDQQPagConfig, CChavePIXQQPag, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDQQPagConfig, CChaveClientIDQQPag, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDQQPagConfig, CChaveClientSecretQQPag, ClientSecret), FChaveCrypt);
end;

procedure TPIXCDQQPagConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDQQPagConfig, CChavePIXQQPag, ChavePIX);
  AIni.WriteString(CSessaoPIXCDQQPagConfig, CChaveClientIDQQPag, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDQQPagConfig, CChaveClientSecretQQPag, StringToCryp(ClientSecret, FChaveCrypt));
end;

{ TPIXCDCrediSISConfig }
constructor TPIXCDCrediSISConfig.Create(AChaveCrypt: AnsiString);
begin
  inherited Create(AChaveCrypt);
  FChavePIX := EmptyStr;
  FClientID := EmptyStr;
  FClientSecret := EmptyStr;
  FAgencia := EmptyStr;
  FConta := EmptyStr;
  FSessaoPSP := CSessaoPIXCDCrediSISConfig;
end;

procedure TPIXCDCrediSISConfig.LerIni(const AIni: TCustomIniFile);
begin
  inherited LerIni(AIni);
  ChavePIX := AIni.ReadString(CSessaoPIXCDCrediSISConfig, CChavePIXCrediSIS, ChavePIX);
  ClientID := CrypToString(AIni.ReadString(CSessaoPIXCDCrediSISConfig, CChaveClientIDCrediSIS, ClientID), FChaveCrypt);
  ClientSecret := CrypToString(AIni.ReadString(CSessaoPIXCDCrediSISConfig, CChaveClientSecretCrediSIS, ClientSecret), FChaveCrypt);
  Agencia := AIni.ReadString(CSessaoPIXCDCrediSISConfig, CChaveAgenciaCrediSIS, Agencia);
  Conta := AIni.ReadString(CSessaoPIXCDCrediSISConfig, CChaveContaCrediSIS, Conta);
end;

procedure TPIXCDCrediSISConfig.GravarIni(const AIni: TCustomIniFile);
begin
  inherited GravarIni(AIni);
  AIni.WriteString(CSessaoPIXCDCrediSISConfig, CChavePIXCrediSIS, ChavePIX);
  AIni.WriteString(CSessaoPIXCDCrediSISConfig, CChaveClientIDCrediSIS, StringToCryp(ClientID, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDCrediSISConfig, CChaveClientSecretCrediSIS, StringToCryp(ClientSecret, FChaveCrypt));
  AIni.WriteString(CSessaoPIXCDCrediSISConfig, CChaveAgenciaCrediSIS, Agencia);
  AIni.WriteString(CSessaoPIXCDCrediSISConfig, CChaveContaCrediSIS, Conta);
end;

{ TPIXCDPSPConfig }
constructor TPIXCDPSPConfig.Create(AChaveCrypt: AnsiString);
begin
  FChaveCrypt := AChaveCrypt;
  FScopes := [scCobWrite,scCobRead,scPixWrite,scPixRead];
end;

procedure TPIXCDPSPConfig.GravarIni(const AIni: TCustomIniFile);
var
  LScopesStr: String;
begin
  LScopesStr := SetOfPSPScopesToString(Scopes);
  AIni.WriteString(FSessaoPSP, CChaveScopes, LScopesStr);
  AIni.WriteString(FSessaoPSP, CChaveURLProducao, URLProducao);
  AIni.WriteString(FSessaoPSP, CChaveURLSandBox, URLSandBox);
end;

procedure TPIXCDPSPConfig.LerIni(const AIni: TCustomIniFile);
var
  LScopesStr: String;
begin
  LScopesStr := SetOfPSPScopesToString(Scopes);
  Scopes := StringToSetOfPSPScopes(AIni.ReadString(FSessaoPSP, CChaveScopes, LScopesStr));
  URLProducao := AIni.ReadString(FSessaoPSP, CChaveURLProducao, URLProducao);
  URLSandBox := AIni.ReadString(FSessaoPSP, CChaveURLSandBox, URLSandBox);
end;

function StringToSetOfPSPScopes(const AOriginalString: String): TACBrPSPScopes;
var
  LScopesString, LScopeName: String;
  LScopesList: TStringList;
  LTotalOfScopes: Integer;
  I: Integer;
  LScope: TACBrPSPScope;
begin
  Result := [];

  LScopesString := RetornarConteudoEntre(AOriginalString, '[', ']');


  if LScopesString.IsEmpty then
    LScopesString := AOriginalString;

  LScopesString := Trim(LScopesString);

  LScopesList := TStringList.Create;
  try
    LTotalOfScopes := AddDelimitedTextToList(LScopesString, ',', LScopesList, #0);
    for I:=0 to Pred(LTotalOfScopes) do
    begin
      LScopeName := Trim(LScopesList.Strings[I]);
      LScope := TACBrPSPScope(GetEnumValue(TypeInfo(TACBrPSPScope), LScopeName));
      Result := Result + [LScope];
    end;

  finally
    LScopesList.Free;
  end;
end;

function SetOfPSPScopesToString(const ASetOfScopes: TACBrPSPScopes): String;
var
  LScope: TACBrPSPScope;
begin
  Result := '';
  for LScope in ASetOfScopes do
  begin
    Result := Result + GetEnumName(TypeInfo(TACBrPSPScope), Ord(LScope)) + ',';
  end;

  Result := '[' + Copy(Result, 0, Length(Result)-1) + ']';
end;

function StringToCryp(const AValor, AChaveCrypt: AnsiString): AnsiString;
begin
  // Vazio ou já criptografado, mantém como está
  if (AValor = '') or (Pos(CPrefixoCryp, B64CryptToString(AValor, AChaveCrypt)) = 1) then
    Result := AValor
  else
    Result := StringToB64Crypt(CPrefixoCryp + AValor, AChaveCrypt);
end;

function CrypToString(const AValor, AChaveCrypt: AnsiString): AnsiString;
begin
  Result := B64CryptToString(AValor, AChaveCrypt);

  // Sem o prefixo, o valor está em texto puro (INI de versões anteriores)
  if (Pos(CPrefixoCryp, Result) = 1) then
    Delete(Result, 1, Length(CPrefixoCryp))
  else
    Result := AValor;
end;

end.

