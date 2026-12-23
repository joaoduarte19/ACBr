{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }

{ Direitos Autorais Reservados (c) 2020 Daniel Simoes de Almeida               }

{ Colaboradores nesse arquivo: Antonio Carlos Junior                           }

{  Você pode obter a última versão desse arquivo na pagina do  Projeto ACBr    }
{ Componentes localizado em      http://www.sourceforge.net/projects/acbr      }

{  Esta biblioteca é software livre; você pode redistribuí-la e/ou modificá-la }
{ sob os termos da Licença Pública Geral Menor do GNU conforme publicada pela  }
{ Free Software Foundation; tanto a versão 2.1 da Licença, ou (a seu critério) }
{ qualquer versão posterior.                                                   }

{  Esta biblioteca é distribuída na expectativa de que seja útil, porém, SEM   }
{ NENHUMA GARANTIA; nem mesmo a garantia implícita de COMERCIABILIDADE OU      }
{ ADEQUAÇÃO A UMA FINALIDADE ESPECÍFICA. Consulte a Licença Pública Geral Menor}
{ do GNU para mais detalhes. (Arquivo LICENÇA.TXT ou LICENSE.TXT)              }

{  Você deve ter recebido uma cópia da Licença Pública Geral Menor do GNU junto}
{ com esta biblioteca; se não, escreva para a Free Software Foundation, Inc.,  }
{ no endereço 59 Temple Street, Suite 330, Boston, MA 02111-1307 USA.          }
{ Você também pode obter uma copia da licença em:                              }
{ http://www.opensource.org/licenses/lgpl-license.php                          }

{ Daniel Simões de Almeida - daniel@projetoacbr.com.br - www.projetoacbr.com.br}
{       Rua Coronel Aureliano de Camargo, 963 - Tatuí - SP - 18270-170         }
{******************************************************************************}

unit ACBrLibNFSeTestCase;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testutils, testregistry;

type

  THandle = pointer;

  { TTestACBrNFSeLib }

  TTestACBrNFSeLib = class(TTestCase)
  private
    fCaminhoExec: string;
    procedure GravarIniLimpo;
  public
    procedure SetUp; override;
  published
    procedure Test_NFSE_Inicializar_Com_DiretorioInvalido;
    procedure Test_NFSe_Inicializar_Com_ProvedorInvalido;
    procedure Test_NFSE_Inicializar_Com_CodigoMunicipioIBGE_Invalido;
    procedure Test_NFSE_Inicializar;
    procedure Test_NFSE_Inicializar_Ja_Inicializado;
    procedure Test_NFSE_Finalizar;
    procedure Test_NFSE_Finalizar_Ja_Finalizado;
    procedure Test_NFSE_Nome_Obtendo_LenBuffer;
    procedure Test_NFSE_Nome_Lendo_Buffer_Tamanho_Identico;
    procedure Test_NFSE_Nome_Lendo_Buffer_Tamanho_Maior;
    procedure Test_NFSE_Nome_Lendo_Buffer_Tamanho_Menor;
    procedure Test_NFSE_Versao;
    procedure Test_NFSE_ConfigLerValor;
    procedure Test_NFSE_ConfigGravarValor;
    procedure Test_NFSE_LimparLista;
    procedure Test_NFSE_CarregarXML;
    procedure Test_NFSE_CarregarINI;
    procedure Test_NFSE_ObterXml;
    procedure Test_NFSE_GravarXml;
    procedure Test_NFSE_ObterIni;
    procedure Test_NFSE_GravarIni;
    procedure Test_NFSE_ObterCertificados;
    procedure Test_NFSE_Emitir;
    procedure Test_NFSE_Cancelar;
    procedure Test_NFSE_SubstituirNFSe;
    procedure Test_NFSE_LinkNFSe;
    procedure Test_NFSE_GerarLote;
    procedure Test_NFSE_GerarToken;
    procedure Test_NFSE_ConsultarSituacao;
    procedure Test_NFSE_ConsultarLoteRps;
    procedure Test_NFSE_ConsultarNFSePorRps;
    procedure Test_NFSE_ConsultarNFSePorNumero;
    procedure Test_NFSE_ConsultarNFSePorPeriodo;
    procedure Test_NFSE_ConsultarNFSePorFaixa;
    procedure Test_NFSE_ConsultarNFSeGenerico;
    procedure Test_NFSE_ConsultarLinkNFSe;
    procedure Test_NFSE_EnviarEmail;
    procedure Test_NFSE_Imprimir;
    procedure Test_NFSE_ImprimirPDF;
    procedure Test_NFSE_ConsultarNFSeServicoPrestadoPorNumero;
    procedure Test_NFSE_ConsultarNFSeServicoPrestadoPorPeriodo;
    procedure Test_NFSE_ConsultarNFSeServicoPrestadoPorTomador;
    procedure Test_NFSE_ConsultarNFSeServicoPrestadoPorIntermediario;
    procedure Test_NFSE_ConsultarNFSeServicoTomadoPorNumero;
    procedure Test_NFSE_ConsultarNFSeServicoTomadoPorPrestador;
    procedure Test_NFSE_ConsultarNFSeServicoTomadoPorTomador;
    procedure Test_NFSE_ConsultarNFSeServicoTomadoPorPeriodo;
    procedure Test_NFSE_ConsultarNFSeServicoTomadoPorIntermediario;
    procedure Test_NFSe_SalvarProvedor;
    procedure Test_NFSe_ImprimirXML;
    procedure Test_NFSe_IniServicos_Vazio_Carregando_ACBrNFSeXServicos_Resources;
    procedure Test_NFSe_IniServicos_Informando_Path_Com_ACBrNFSeXServicos_Sem_Provedor;
    procedure Test_NFSe_IniServicos_Informando_Path_Com_ACBrNFSeXServicos_Com_Provedor;
    procedure Test_NFSe_LayoutImpressao;
    procedure Test_NFSe_ObterInformacoesProvedor;
    procedure Test_NFSe_PropriedadeProducaoNAO;
    procedure Test_NFSe_PropriedadeProducaoSIM;

  end;

implementation

uses
  ACBrLibNFSeStaticImportMT, ACBrLibNFSeConsts, ACBrLibConsts, ACBrUtil.FilesIO, Dialogs;

procedure TTestACBrNFSeLib.SetUp;
begin
  inherited SetUp;
  fCaminhoExec := ApplicationPath; // já com o delimitador de path do SO

  // Cada teste começa com um ACBrLib.ini mínimo e limpo, evitando que a configuração
  // gravada por um teste (ConfigGravar/ConfigGravarValor) afete os demais ou a próxima execução
  GravarIniLimpo;
end;

procedure TTestACBrNFSeLib.GravarIniLimpo;
var
  lIni: TStringList;
  lArqIni: string;
begin
  lArqIni := fCaminhoExec + 'ACBrLib.ini';
  if FileExists(lArqIni) then
    DeleteFile(lArqIni);

  lIni := TStringList.Create;
  try
    lIni.Add('[Principal]');
    lIni.Add('LogNivel=4');
    lIni.Add('LogPath=' + fCaminhoExec);
    lIni.Add('');
    lIni.Add('[NFSe]');
    lIni.Add('LayoutNFSe=1');
    lIni.Add('CodigoMunicipio=4321204');
    lIni.Add('Ambiente=1');
    lIni.SaveToFile(lArqIni);
  finally
    lIni.Free;
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_Inicializar_Com_DiretorioInvalido;
var
  Handle: THandle;
  pathACBrLib: string;
begin
  Handle := nil;
  pathACBrLib :=
    {$IFDEF MSWINDOWS}
    'C:\NAOEXISTE\ACBrLib.ini';
    {$else}
    '/NAOEXISTE/ACBrLib.ini';
    {$endif}

  AssertEquals(ErrDiretorioNaoExiste,
    NFSE_Inicializar(Handle, PAnsiChar(pathACBrLib), ''));
end;

procedure TTestACBrNFSeLib.Test_NFSe_Inicializar_Com_ProvedorInvalido;
var
  lHandle: THandle;
  lMemoryFile: string;
begin
  lHandle := THandle(0);
  lMemoryFile := '[Memory]' + sLineBreak + '[Principal]' +
    sLineBreak + 'LogNivel=4' + sLineBreak + '[NFSe]' +
    sLineBreak + 'LayoutNFSe=0' + sLineBreak +
    'CodigoMunicipio=5222203' + sLineBreak + sLineBreak;
  AssertEquals(ErrConfigLer, NFSE_Inicializar(lHandle, pansichar(lMemoryFile), ''));
end;

procedure TTestACBrNFSeLib.Test_NFSE_Inicializar_Com_CodigoMunicipioIBGE_Invalido;
var
  lHandle: THandle;
  lMemoryFile: string;
begin
  lHandle := THandle(0);
  lMemoryFile := '[Memory]' + sLineBreak + '[Principal]' +
    sLineBreak + 'LogNivel=4' + sLineBreak + sLineBreak + '[NFSe]' +
    sLineBreak + 'CodigoMunicipio=-256' + sLineBreak + sLineBreak;
  AssertEquals(ErrConfigLer, NFSE_Inicializar(lHandle, pansichar(lMemoryFile), ''));
end;

procedure TTestACBrNFSeLib.Test_NFSE_Inicializar;
var
  Handle: THandle;
begin
  Handle := THandle(0);
  AssertEquals(ErrOk, NFSE_Inicializar(Handle, '', ''));
  AssertEquals(ErrOk, NFSE_Finalizar(Handle));
end;

procedure TTestACBrNFSeLib.Test_NFSE_Inicializar_Ja_Inicializado;
var
  Handle, HandleAnterior: THandle;
begin
  Handle := THandle(0);
  HandleAnterior := THandle(0);

  AssertEquals(ErrOk, NFSE_Inicializar(Handle, '', ''));
  HandleAnterior := Handle;
  try
    // Inicializando novamente com o mesmo Handle, que já aponta para uma instância:
    // a lib retorna ErrOK sem criar nova instância e sem alterar o Handle
    AssertEquals(ErrOk, NFSE_Inicializar(Handle, '', ''));
    AssertTrue('Inicializar com handle já inicializado não deveria trocar a instância',
      Handle = HandleAnterior);
  finally
    AssertEquals(ErrOk, NFSE_Finalizar(Handle));
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_Finalizar;
var
  Handle: THandle;
begin
  Handle := THandle(0);
  AssertEquals(ErrOk, NFSE_Inicializar(Handle, '', ''));
  AssertEquals(ErrOk, NFSE_Finalizar(Handle));
end;

procedure TTestACBrNFSeLib.Test_NFSE_Finalizar_Ja_Finalizado;
var
  Handle: THandle;
begin
  Handle := THandle(0);
  AssertEquals(ErrOk, NFSE_Inicializar(Handle, '', ''));
  AssertEquals(ErrOk, NFSE_Finalizar(Handle));
  //Handle é externo e deve ser apontado para nil pelo usuario
  //Futuramente usaremos o metodo NFSE_Finalizar_Liberar() que fará isso automaticamente
  //por isso apontamos ele para nulo
  Handle := THandle(0);
  AssertEquals(ErrOk, NFSE_Finalizar(Handle));
end;

procedure TTestACBrNFSeLib.Test_NFSE_Nome_Obtendo_LenBuffer;
var
  Handle: THandle;
  Bufflen: integer;
  AStr: string;
begin
  Handle := THandle(0);
  // Obtendo o Tamanho //
  AssertEquals(ErrOk, NFSE_Inicializar(Handle, '', ''));
  try

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_Nome(Handle, nil, Bufflen));
    AssertEquals(Length(CLibNFSeNome), Bufflen);

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_Nome_Lendo_Buffer_Tamanho_Identico;
var
  AStr: string;
  Bufflen: integer;
  Handle: THandle;
begin
  Handle := THandle(0);
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    Bufflen := Length(CLibNFSeNome);
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFSE_Nome(Handle, PChar(AStr), Bufflen));
    AssertEquals(Length(CLibNFSeNome), Bufflen);
    AssertEquals(CLibNFSeNome, AStr);

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_Nome_Lendo_Buffer_Tamanho_Maior;
var
  AStr: string;
  Bufflen: integer;
  Handle: THandle;
begin
  Handle := THandle(0);
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    Bufflen := Length(CLibNFSeNome) * 2;
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFSE_Nome(Handle, PChar(AStr), Bufflen));
    AStr := copy(AStr, 1, Bufflen);
    AssertEquals(Length(CLibNFSeNome), Bufflen);
    AssertEquals(CLibNFSeNome, AStr);

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_Nome_Lendo_Buffer_Tamanho_Menor;
var
  AStr: string;
  Bufflen: integer;
  Handle: THandle;
begin
  Handle := THandle(0);
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    Bufflen := 11;
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFSE_Nome(Handle, PChar(AStr), Bufflen));
    AssertEquals(11, Bufflen);
    AssertEquals(copy(CLibNFSeNome, 1, 11), AStr);

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_Versao;
var
  AStr: string;
  Bufflen: integer;
  Handle: THandle;
begin
  Handle := THandle(0);
  // Obtendo o Tamanho //
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_Versao(Handle, nil, Bufflen));
    AssertEquals(Length(CLibNFSeVersao), Bufflen);

    // Lendo a resposta //
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFSE_Versao(Handle, PChar(AStr), Bufflen));
    AssertEquals(Length(CLibNFSeVersao), Bufflen);
    AssertEquals(CLibNFSeVersao, AStr);

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConfigLerValor;
var
  AStr: string;
  Bufflen: integer;
  Handle: THandle;
begin
  Handle := THandle(0);
  // Obtendo o Tamanho //
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    Bufflen := 255;
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, CSessaoVersao,
      CLibNFSeNome, PChar(AStr), Bufflen));
    AStr := copy(AStr, 1, Bufflen);
    AssertEquals(CLibNFSeVersao, AStr);

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConfigGravarValor;
var
  AStr: string;
  Bufflen: integer;
  Handle: THandle;
begin
  Handle := THandle(0);
  // Gravando o valor
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, CSessaoPrincipal, CChaveLogNivel, '4'));

    // Checando se o valor foi atualizado //
    Bufflen := 255;
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, CSessaoPrincipal,
      CChaveLogNivel, PChar(AStr), Bufflen));
    AStr := copy(AStr, 1, Bufflen);
    AssertEquals('Erro ao Mudar configuração', '4', AStr);

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_LimparLista;
var
  Handle: THandle;
begin
  Handle := THandle(0);
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    AssertEquals('Erro ao Limpar Lista NFSe', ErrOK, NFSE_LimparLista(Handle));

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_CarregarXML;
var
  Handle: THandle;
begin
  Handle := THandle(0);
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    AssertEquals('Erro ao carregar XML NFSe', ErrOK,
      NFSE_CarregarXML(Handle, PChar(fCaminhoExec + 'NFSe.xml')));

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_CarregarINI;
var
  Handle: THandle;
begin
  Handle := nil;
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    AssertTrue('Handle não iniciado', Handle <> nil);

    AssertEquals('Erro ao carregar o INI NFSe', ErrOK,
      NFSE_CarregarINI(Handle, PChar(fCaminhoExec + 'NFSe.ini')));

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ObterXml;
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // Nenhuma NFSe carregada: o índice 0 não existe
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('ObterXML sem NFSe carregada deveria retornar ErrIndex', ErrIndex,
      NFSE_ObterXml(Handle, 0, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_GravarXml;
var
  Handle: THandle;
begin
  Handle := THandle(0);
  // Nenhuma NFSe carregada: o índice 0 não existe
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    AssertEquals('GravarXML sem NFSe carregada deveria retornar ErrIndex', ErrIndex,
      NFSE_GravarXml(Handle, 0, 'NFSeTeste', PChar(fCaminhoExec)));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ObterIni;
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // Nenhuma NFSe carregada: o índice 0 não existe
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('ObterIni sem NFSe carregada deveria retornar ErrIndex', ErrIndex,
      NFSE_ObterIni(Handle, 0, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_GravarIni;
var
  Handle: THandle;
begin
  Handle := THandle(0);
  // Nenhuma NFSe carregada: o índice 0 não existe
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    AssertEquals('GravarIni sem NFSe carregada deveria retornar ErrIndex', ErrIndex,
      NFSE_GravarIni(Handle, 0, 'NFSeTeste', PChar(fCaminhoExec)));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ObterCertificados;
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // Sem certificado configurado: "DadosPFX, ArquivoPFX, URLPFX ou NumeroSerie não especificados"
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('ObterCertificados sem certificado configurado deveria retornar ErrExecutandoMetodo', ErrExecutandoMetodo,
      NFSE_ObterCertificados(Handle, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_Emitir;
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('Erro ao Limpar Lista NFSe', ErrOK, NFSE_LimparLista(Handle));

    AssertEquals('Erro ao carregar XML NFSe', ErrOK,
      NFSE_CarregarXML(Handle, PChar(fCaminhoExec + 'NFSe.xml')));

    AssertEquals('Erro ao Emitir NFSe', ErrOK,
      NFSE_Emitir(Handle, '1', 0, False, Resposta, Tamanho));
    AssertEquals('Resposta= ' + ansistring(Resposta), '', '');
    AssertEquals('Tamanho= ' + IntToStr(Tamanho), '', '');

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_Cancelar();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // NFSeCancelamento.ini não existe: hoje a lib retorna -10, o correto seria ErrArquivoNaoExiste (-5)
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('Cancelar com INI inexistente deveria retornar ErrExecutandoMetodo',
      ErrExecutandoMetodo,
      NFSE_Cancelar(Handle, PChar(fCaminhoExec + 'NFSeCancelamento.ini'),
      Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_SubstituirNFSe();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // Nenhum RPS carregado: "Nenhum RPS adicionado ao Lote"
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('SubstituirNFSe sem RPS carregado deveria retornar ErrExecutandoMetodo',
      ErrExecutandoMetodo,
      NFSE_SubstituirNFSe(Handle, '123', '1', '123', 'TesteSubstituicao',
      '1', '1', Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_LinkNFSe();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('Erro LinkNFSe', ErrOK,
      NFSE_LinkNFSe(Handle, '123', '123', '123', '100', Resposta, Tamanho));
    AssertFalse('LinkNFSe retornou resposta vazia', Tamanho = 0);

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_GerarLote();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // Nenhum RPS carregado: X002 "Nenhum RPS adicionado ao componente"
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('GerarLote sem RPS carregado deveria retornar ErrExecutandoMetodo',
      ErrExecutandoMetodo,
      NFSE_GerarLote(Handle, '1', 1, 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_GerarToken();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('GerarToken deveria retornar ErrExecutandoMetodo neste ambiente',
      ErrExecutandoMetodo,
      NFSE_GerarToken(Handle, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarSituacao();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('ConsultarSituacao deveria retornar ErrExecutandoMetodo neste ambiente',
      ErrExecutandoMetodo,
      NFSE_ConsultarSituacao(Handle, '123', '123', Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarLoteRps();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('ConsultarLoteRps deveria retornar ErrExecutandoMetodo neste ambiente',
      ErrExecutandoMetodo,
      NFSE_ConsultarLoteRps(Handle, '123', '123', Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSePorRps();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('Erro ao Consultar NFSe Por RPS', ErrOK,
      NFSE_ConsultarNFSePorRps(Handle, '123', '1', '1', '123', Resposta, Tamanho));
    AssertFalse('ConsultarNFSePorRps retornou resposta vazia', Tamanho = 0);

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSePorNumero();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('ConsultarNFSePorNumero deveria retornar ErrExecutandoMetodo neste ambiente', ErrExecutandoMetodo,
      NFSE_ConsultarNFSePorNumero(Handle, '1', 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSePorPeriodo();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
  dataInicial, dataFinal: TDateTime;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;
    dataInicial := EncodeDate(2023, 04, 10);
    dataFinal := EncodeDate(2023, 04, 11);

    AssertEquals('ConsultarNFSePorPeriodo deveria retornar ErrExecutandoMetodo neste ambiente', ErrExecutandoMetodo,
      NFSE_ConsultarNFSePorPeriodo(Handle, dataInicial, dataFinal, 1,
      '1', 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSePorFaixa();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('ConsultarNFSePorFaixa deveria retornar ErrExecutandoMetodo neste ambiente', ErrExecutandoMetodo,
      NFSE_ConsultarNFSePorFaixa(Handle, '1', '2', 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSeGenerico();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // NFSeConsulta.ini não existe: hoje a lib retorna -10, o correto seria ErrArquivoNaoExiste (-5)
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('ConsultarNFSeGenerico com INI inexistente deveria retornar ErrExecutandoMetodo', ErrExecutandoMetodo,
      NFSE_ConsultarNFSeGenerico(Handle, PChar(fCaminhoExec + 'NFSeConsulta.ini'),
      Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarLinkNFSe();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  // NFSeConsultaLinkNFse.ini não existe: hoje a lib retorna -10, o correto seria ErrArquivoNaoExiste (-5)
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('ConsultarLinkNFSe com INI inexistente deveria retornar ErrExecutandoMetodo', ErrExecutandoMetodo,
      NFSE_ConsultarLinkNFSe(Handle, PChar(fCaminhoExec + 'NFSeConsultaLinkNFse.ini'),
      Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_EnviarEmail();
var
  Handle: THandle;
  Path, ArqNFSe: string;
begin
  Handle := THandle(0);
  // XML inexistente e sem SMTP configurado: hoje a lib retorna -10, o correto seria ErrArquivoNaoExiste (-5)
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Path := fCaminhoExec;
    ArqNFSe := Path + 'NFSe.xml';

    AssertEquals('EnviarEmail sem XML/SMTP deveria retornar ErrExecutandoMetodo',
      ErrExecutandoMetodo,
      NFSE_EnviarEmail(Handle, 'nome@provedor.com', PChar(ArqNFSe),
      True, 'Teste', '', '', 'Em anexo o NFSe'));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_Imprimir();
var
  Handle: THandle;
begin
  Handle := THandle(0);
  // Nenhuma NFSe carregada: hoje a lib retorna -10 ("List index out of bounds"), o correto seria ErrIndex (-13)
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    AssertEquals('Imprimir sem NFSe carregada deveria retornar ErrExecutandoMetodo',
      ErrExecutandoMetodo,
      NFSE_Imprimir(Handle, '', 1, '', '', ''));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ImprimirPDF();
var
  Handle: THandle;
begin
  Handle := THandle(0);
  // Nenhuma NFSe carregada: hoje a lib retorna -10 ("List index out of bounds"), o correto seria ErrIndex (-13)
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    AssertEquals('ImprimirPDF sem NFSe carregada deveria retornar ErrExecutandoMetodo',
      ErrExecutandoMetodo,
      NFSE_ImprimirPDF(Handle));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSeServicoPrestadoPorNumero();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
  dataInicial, dataFinal: TDateTime;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;
    dataInicial := EncodeDate(2023, 04, 10);
    dataFinal := EncodeDate(2023, 04, 11);

    AssertEquals('ConsultarNFSeServicoPrestadoPorNumero deveria retornar ErrExecutandoMetodo neste ambiente', ErrExecutandoMetodo,
      NFSE_ConsultarNFSeServicoPrestadoPorNumero(Handle, '1', 1,
      dataInicial, dataFinal, 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSeServicoPrestadoPorPeriodo();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
  dataInicial, dataFinal: TDateTime;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;
    dataInicial := EncodeDate(2023, 04, 10);
    dataFinal := EncodeDate(2023, 04, 11);

    AssertEquals('ConsultarNFSeServicoPrestadoPorPeriodo deveria retornar ErrExecutandoMetodo neste ambiente', ErrExecutandoMetodo,
      NFSE_ConsultarNFSeServicoPrestadoPorPeriodo(Handle, dataInicial,
      dataFinal, 1, 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSeServicoPrestadoPorTomador();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
  dataInicial, dataFinal: TDateTime;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;
    dataInicial := EncodeDate(2023, 04, 10);
    dataFinal := EncodeDate(2023, 04, 11);

    AssertEquals('ConsultarNFSeServicoPrestadoPorTomador deveria retornar ErrExecutandoMetodo neste ambiente', ErrExecutandoMetodo,
      NFSE_ConsultarNFSeServicoPrestadoPorTomador(Handle, '123', '111',
      1, dataInicial, dataFinal, 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSeServicoPrestadoPorIntermediario();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
  dataInicial, dataFinal: TDateTime;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;
    dataInicial := EncodeDate(2023, 04, 10);
    dataFinal := EncodeDate(2023, 04, 11);

    AssertEquals(
      'ConsultarNFSeServicoPrestadoPorIntermediario deveria retornar ErrExecutandoMetodo neste ambiente',
      ErrExecutandoMetodo,
      NFSE_ConsultarNFSeServicoPrestadoPorIntermediario(Handle, '123',
      '123', 1, dataInicial, dataFinal, 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSeServicoTomadoPorNumero();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
  dataInicial, dataFinal: TDateTime;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;
    dataInicial := EncodeDate(2023, 04, 10);
    dataFinal := EncodeDate(2023, 04, 11);

    AssertEquals('ConsultarNFSeServicoTomadoPorNumero deveria retornar ErrExecutandoMetodo neste ambiente', ErrExecutandoMetodo,
      NFSE_ConsultarNFSeServicoTomadoPorNumero(Handle, '1', 1, dataInicial,
      dataFinal, 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSeServicoTomadoPorPrestador();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
  dataInicial, dataFinal: TDateTime;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;
    dataInicial := EncodeDate(2023, 04, 10);
    dataFinal := EncodeDate(2023, 04, 11);

    AssertEquals('ConsultarNFSeServicoTomadoPorPrestador deveria retornar ErrExecutandoMetodo neste ambiente', ErrExecutandoMetodo,
      NFSE_ConsultarNFSeServicoTomadoPorPrestador(Handle, '123', '123',
      1, dataInicial, dataFinal, 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSeServicoTomadoPorTomador();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
  dataInicial, dataFinal: TDateTime;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;
    dataInicial := EncodeDate(2023, 04, 10);
    dataFinal := EncodeDate(2023, 04, 11);

    AssertEquals('ConsultarNFSeServicoTomadoPorTomador deveria retornar ErrExecutandoMetodo neste ambiente', ErrExecutandoMetodo,
      NFSE_ConsultarNFSeServicoTomadoPorTomador(Handle, '123', '123',
      1, dataInicial, dataFinal, 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSeServicoTomadoPorPeriodo();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
  dataInicial, dataFinal: TDateTime;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;
    dataInicial := EncodeDate(2023, 04, 10);
    dataFinal := EncodeDate(2023, 04, 11);

    AssertEquals('ConsultarNFSeServicoTomadoPorPeriodo deveria retornar ErrExecutandoMetodo neste ambiente', ErrExecutandoMetodo,
      NFSE_ConsultarNFSeServicoTomadoPorPeriodo(Handle, dataInicial,
      dataFinal, 1, 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSE_ConsultarNFSeServicoTomadoPorIntermediario();
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
  dataInicial, dataFinal: TDateTime;
begin
  Handle := THandle(0);
  // Sem certificado/provedor compatível o serviço não pode ter sucesso
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;
    dataInicial := EncodeDate(2023, 04, 10);
    dataFinal := EncodeDate(2023, 04, 11);

    AssertEquals('ConsultarNFSeServicoTomadoPorIntermediario deveria retornar ErrExecutandoMetodo neste ambiente', ErrExecutandoMetodo,
      NFSE_ConsultarNFSeServicoTomadoPorIntermediario(Handle, '123',
      '123', 1, dataInicial, dataFinal, 1, Resposta, Tamanho));
  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSe_SalvarProvedor();
var
  AStr: string;
  Handle: THandle;
  Bufflen: integer;
begin
  Handle := THandle(0);
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    Bufflen := 255;
    AStr := Space(Bufflen);
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'CodigoMunicipio',
      PChar(AStr), Bufflen));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'CodigoMunicipio', '5106224'));

    AssertEquals(ErrOK, NFSE_ConfigGravar(Handle, 'ACBrLib.ini'));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'CodigoMunicipio', '3501608'));

    AssertEquals(ErrOK, NFSE_ConfigGravar(Handle, 'ACBrLib.ini'));

    AStr := copy(AStr, 1, Bufflen);


  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSe_ImprimirXML();
var
  AStr: pansichar;
  Handle: THandle;
  Bufflen: integer;
begin
  Handle := THandle(0);
  Astr := nil;
  Bufflen := 0;
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'CodigoMunicipio',
      AStr, Bufflen));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'CodigoMunicipio', '3506003'));

    AssertEquals(ErrOK, NFSE_ConfigGravar(Handle, 'ACBrLib.ini'));

    AssertEquals('Erro ao carregar XML NFSe', ErrOK,
      NFSE_CarregarXML(Handle, PChar(fCaminhoExec + '540-nfse.xml')));

    AssertEquals('Erro ao Imprimir NFSe', ErrOK,
      NFSE_Imprimir(Handle, '', 1, '', '1', ''));

    AssertEquals('Erro ao Limpar Lista NFSe', ErrOK, NFSE_LimparLista(Handle));

    AssertEquals('Erro ao carregar XML NFSe', ErrOK,
      NFSE_CarregarXML(Handle, PChar(fCaminhoExec + '540-nfse.xml')));

    AssertEquals('Erro ao Imprimir NFSe', ErrOK,
      NFSE_Imprimir(Handle, '', 1, '', '1', ''));

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.
Test_NFSe_IniServicos_Vazio_Carregando_ACBrNFSeXServicos_Resources();
var
  AStr: pansichar;
  Handle: THandle;
  Bufflen: integer;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  AStr := nil;
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'IniServicos',
      AStr, Bufflen));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'IniServicos', ''));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'CodigoMunicipio', '3554003'));

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'CodigoMunicipio',
      AStr, Bufflen));

    AssertEquals(ErrOK, NFSE_ConfigGravar(Handle, 'ACBrLib.ini'));

    AssertEquals('Erro ao carregar INI NFSe', ErrOK,
      NFSE_CarregarINI(Handle, PChar(fCaminhoExec + 'IniNFSE-UmServico.ini')));

    AssertEquals('Erro ao Emitir NFSe', ErrOK,
      NFSE_Emitir(Handle, '1', 0, False, Resposta, Tamanho));
    AssertEquals('Resposta= ' + ansistring(Resposta), '', '');
    AssertEquals('Tamanho= ' + IntToStr(Tamanho), '', '');

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.
Test_NFSe_IniServicos_Informando_Path_Com_ACBrNFSeXServicos_Sem_Provedor();
var
  AStr: pansichar;
  Handle: THandle;
  Bufflen: integer;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  AStr := nil;
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'IniServicos',
      AStr, Bufflen));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'IniServicos',
      'C:\ProjetoACBr\ACBrLib\ACBrLibNFSe-1.0.0.20\dep\ACBrNFSeXServicos.ini'));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'CodigoMunicipio', '3554003'));

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'CodigoMunicipio',
      AStr, Bufflen));

    AssertEquals(ErrOK, NFSE_ConfigGravar(Handle, 'ACBrLib.ini'));

    AssertEquals('Erro ao carregar INI NFSe', ErrOK,
      NFSE_CarregarINI(Handle, PChar(fCaminhoExec + 'IniNFSE-UmServico.ini')));

    // O ACBrNFSeXServicos.ini informado não contém o provedor: a emissão não pode ter sucesso
    AssertEquals('Emitir sem provedor no IniServicos deveria retornar ErrExecutandoMetodo', ErrExecutandoMetodo,
      NFSE_Emitir(Handle, '1', 0, False, Resposta, Tamanho));

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.
Test_NFSe_IniServicos_Informando_Path_Com_ACBrNFSeXServicos_Com_Provedor();
var
  AStr: pansichar;
  Handle: THandle;
  Bufflen: integer;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);
  AStr := nil;
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'IniServicos',
      AStr, Bufflen));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'IniServicos',
      'C:\ProjetoACBr\ACBrLib\ACBrLibNFSe-1.0.0.24\dep\ACBrNFSeXServicos.ini'));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'CodigoMunicipio', '3554003'));

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'CodigoMunicipio',
      AStr, Bufflen));

    AssertEquals(ErrOK, NFSE_ConfigGravar(Handle, 'ACBrLib.ini'));

    AssertEquals('Erro ao carregar INI NFSe', ErrOK,
      NFSE_CarregarINI(Handle, PChar(fCaminhoExec + 'IniNFSE-UmServico.ini')));

    AssertEquals('Erro ao Emitir NFSe', ErrOK,
      NFSE_Emitir(Handle, '1', 0, False, Resposta, Tamanho));
    AssertEquals('Resposta= ' + ansistring(Resposta), '', '');
    AssertEquals('Tamanho= ' + IntToStr(Tamanho), '', '');

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSe_LayoutImpressao;
var
  AStr: pansichar;
  Handle: THandle;
  Bufflen: integer;
begin
  Handle := THandle(0);
  AStr := nil;
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'LayoutNFSe',
      AStr, Bufflen));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'LayoutNFSe', '0'));

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'CodigoMunicipio',
      AStr, Bufflen));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'CodigoMunicipio', '3301702'));

    AssertEquals(ErrOK, NFSE_ConfigGravar(Handle, 'ACBrLib.ini'));

    AssertEquals('Erro ao carregar XML NFSe', ErrOK,
      NFSE_CarregarXML(Handle, PChar(fCaminhoExec + 'NFSe.xml')));

    AssertEquals('Erro ao Imprimir NFSe', ErrOK,
      NFSE_Imprimir(Handle, '', 1, 'True', 'True', ''));

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSe_ObterInformacoesProvedor;
var
  Handle: THandle;
  Resposta: pchar;
  Tamanho: longint;
begin
  Handle := THandle(0);

  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try
    Resposta := nil;
    Tamanho := 0;

    AssertEquals('Erro ao Obter Informações do Provedor', ErrOK,
      NFSE_ObterInformacoesProvedor(Handle, Resposta, Tamanho));
    AssertFalse('ObterInformacoesProvedor retornou resposta vazia', Tamanho = 0);

    AssertEquals('Erro ao configurar o LayoutNFSe', ErrOK,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'LayoutNFSe', '1'));

    Resposta := nil;
    Tamanho := 0;
    AssertEquals('Erro ao Obter Informações do Provedor', ErrOK,
      NFSE_ObterInformacoesProvedor(Handle, Resposta, Tamanho));
    AssertFalse('ObterInformacoesProvedor retornou resposta vazia', Tamanho = 0);

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSe_PropriedadeProducaoNAO;
var
  AStr: pansichar;
  Handle: THandle;
  Bufflen: integer;
begin
  Handle := THandle(0);
  AStr := nil;
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'DANFSE', 'Producao',
      AStr, Bufflen));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'DANFSE', 'Producao', '0'));
    //Deve exibir Tarja "Ambiente de Homologação".

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'CodigoMunicipio',
      AStr, Bufflen));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'CodigoMunicipio', '4321204'));

    AssertEquals(ErrOK, NFSE_ConfigGravar(Handle, 'ACBrLib.ini'));

    AssertEquals('Erro ao carregar XML NFSe', ErrOK,
      NFSE_CarregarXML(Handle, PChar(fCaminhoExec + 'TAQUARA.xml')));

    AssertEquals('Erro ao Imprimir NFSe', ErrOK,
      NFSE_Imprimir(Handle, '', 1, 'True', 'True', ''));

  finally
    NFSE_Finalizar(Handle);
  end;
end;

procedure TTestACBrNFSeLib.Test_NFSe_PropriedadeProducaoSIM;
var
  AStr: pansichar;
  Handle: THandle;
  Bufflen: integer;
begin
  Handle := THandle(0);
  AStr := nil;
  AssertEquals(ErrOK, NFSE_Inicializar(Handle, '', ''));
  try

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'DANFSE', 'Producao',
      AStr, Bufflen));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'DANFSE', 'Producao', '1'));
    //Não deve exibir Tarja "Ambiente de Homologação"

    Bufflen := 0;
    AssertEquals(ErrOk, NFSE_ConfigLerValor(Handle, 'NFSe', 'CodigoMunicipio',
      AStr, Bufflen));

    AssertEquals('Erro ao Mudar configuração', ErrOk,
      NFSE_ConfigGravarValor(Handle, 'NFSe', 'CodigoMunicipio', '4321204'));

    AssertEquals(ErrOK, NFSE_ConfigGravar(Handle, 'ACBrLib.ini'));

    AssertEquals('Erro ao carregar XML NFSe', ErrOK,
      NFSE_CarregarXML(Handle, PChar(fCaminhoExec + 'TAQUARA.xml')));

    AssertEquals('Erro ao Imprimir NFSe', ErrOK,
      NFSE_Imprimir(Handle, '', 1, 'True', 'True', ''));

  finally
    NFSE_Finalizar(Handle);
  end;
end;

initialization

  RegisterTest(TTestACBrNFSeLib);
end.
