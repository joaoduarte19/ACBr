{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2020 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Italo Giurizzato Junior                         }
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

unit Setfocus.GravarJson;

interface

uses
  SysUtils, Classes, Variants, StrUtils,
  ACBrJSON,
  ACBrNFSeXGravarXml,
  ACBrNFSeXConversao;

type
  { TNFSeW_Setfocus }

  TNFSeW_Setfocus = class(TNFSeWClass)
  protected
    procedure Configuracao; override;

    function GerarDadosNota: String;
    function GerarServico: TACBrJSONObject;
    function GerarObras: TACBrJSONArray;
    function GerarTomador: TACBrJSONObject;
    function GerarTomadorEndereco: TACBrJSONObject;
    function GerarValores: TACBrJSONObject;
  public
    function GerarXml: Boolean; override;
  end;

implementation

uses
  ACBrUtil.Base,
  ACBrUtil.Strings,
  ACBrConsts;

//==============================================================================
// Essa unit tem por finalidade exclusiva gerar o Json do RPS do provedor:
//     Setfocus
//==============================================================================

{ TNFSeW_Setfocus }

procedure TNFSeW_Setfocus.Configuracao;
begin
  inherited Configuracao;

end;

function TNFSeW_Setfocus.GerarXml: Boolean;
begin
  Configuracao;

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

  FConteudoTxt.Text := GerarDadosNota;
  Result := True;
end;

function TNFSeW_Setfocus.GerarDadosNota: String;
var
  AJSon: TACBrJSONObject;
begin
  AJSon := TACBrJsonObject.Create;
  try
    AJSon
      .AddPairJSONObject('gerarNfse', EmptyStr)
      .AsJSONObject['gerarNfse']
        .AddPair('servico', GerarServico)
        .AddPair('tomadorServico', GerarTomador)
        .AddPair('valorServico', GerarValores);

    Result := AJSon.ToJSON;
  finally
    AJSon.Free;
  end;
end;

function TNFSeW_Setfocus.GerarServico: TACBrJSONObject;
begin
  Result := TACBrJSONObject.Create
      .AddPair('servicoCnae', NFSe.Servico.CodigoAnexoCnae)
      .AddPair('cnae', StrToIntDef(NFSe.Servico.CodigoCnae, 0))
      .AddPair('codigoMunicipio', StrToIntDef(NFSe.Servico.CodigoMunicipio, 0))
      .AddPair('exigibilidadeIss', StrToIntDef(FpAOwner.ExigibilidadeISStoStr(NFSe.Servico.ExigibilidadeISS), 0))
      .AddPair('discriminacao', NFSe.Servico.Discriminacao)
      .AddPair('informacoes', NFSe.OutrasInformacoes)
      .AddPair('servicoForaDoPais', false)
      .AddPair('pais', NFSe.Servico.CodigoPais);

  if NFSe.ConstrucaoCivil.inscImobFisc <> '' then
    Result
      .AddPair('obras', GerarObras);
end;

function TNFSeW_Setfocus.GerarObras: TACBrJSONArray;
var
  jo: TACBrJSONObject;
begin
  Result := TACBrJSONArray.Create;

  jo := TACBrJSONObject.Create
    .AddPair('id',  0)
    .AddPair('idNfse', 0)
    .AddPair('inscricaoImobiliaria', NFSe.ConstrucaoCivil.inscImobFisc)
    .AddPair('numeroIdentificacao', NFSe.ConstrucaoCivil.CodigoObra)
    .AddPair('obraCEP', NFSe.ConstrucaoCivil.Endereco.CEP)
    .AddPair('obraEndereco', NFSe.ConstrucaoCivil.Endereco.Endereco)
    .AddPair('obraNumero', NFSe.ConstrucaoCivil.Endereco.Numero)
    .AddPair('obraComplemento', NFSe.ConstrucaoCivil.Endereco.Complemento)
    .AddPair('obraBairro', NFSe.ConstrucaoCivil.Endereco.Bairro)
    .AddPair('obraForaPais', false)
    .AddPair('obraEndExtPais', 0)
    .AddPair('obraEndExtEnderecoPostal',  '')
    .AddPair('obraEndExtCidade',  '')
    .AddPair('obraEndExtEstProvRegiao',  '')
    .AddPair('observacoes',  '')
    .AddPair('dataCadastro', NFSe.ConstrucaoCivil.DataInicio);

  Result.AddElementJSON(jo);
end;

function TNFSeW_Setfocus.GerarTomador: TACBrJSONObject;
begin
  Result := TACBrJSONObject.Create
    .AddPair('naoDesejaInformarTomador', false)
    .AddPair('cnpjCpf', NFSe.Tomador.IdentificacaoTomador.CpfCnpj)
    .AddPair('inscricaoMunicipal', NFSe.Tomador.IdentificacaoTomador.InscricaoMunicipal)
    .AddPair('inscricaoEstadual', NFSe.Tomador.IdentificacaoTomador.InscricaoEstadual)
    .AddPair('nomeRazaoSocial', NFSe.Tomador.RazaoSocial)
    .AddPair('email', NFSe.Tomador.Contato.Email)
    .AddPair('produtorRural', false)
    .AddPair('residenteForaDoPais', false)
    .AddPair('endereco', GerarTomadorEndereco);
end;

function TNFSeW_Setfocus.GerarTomadorEndereco: TACBrJSONObject;
begin
  Result := TACBrJSONObject.Create
    .AddPair('endereco', NFSe.Tomador.Endereco.Endereco)
    .AddPair('numero', StrToIntDef(NFSe.Tomador.Endereco.Numero, 0))
    .AddPair('complemento', NFSe.Tomador.Endereco.Complemento)
    .AddPair('bairro', NFSe.Tomador.Endereco.Bairro)
    .AddPair('cep', NFSe.Tomador.Endereco.CEP)
    .AddPair('postal', NFSe.Tomador.Endereco.CEP)
    .AddPair('cidade', NFSe.Tomador.Endereco.xMunicipio)
    .AddPair('codigoMunicipio', StrToIntDef(NFSe.Tomador.Endereco.CodigoMunicipio, 0))
    .AddPair('estadoProvinciaRegiao', '')
    .AddPair('pais', NFSe.Tomador.Endereco.CodigoPais);
end;

function TNFSeW_Setfocus.GerarValores: TACBrJSONObject;
begin
  Result := TACBrJSONObject.Create
    .AddPair('valorServico',  NFSe.Servico.Valores.ValorServicos)
    .AddPair('deducoes', NFSe.Servico.Valores.ValorDeducoes)
    .AddPair('desconto', NFSe.Servico.Valores.DescontoIncondicionado)
    .AddPair('pis', NFSe.Servico.Valores.ValorPis)
    .AddPair('cofins', NFSe.Servico.Valores.ValorCofins)
    .AddPair('inss', NFSe.Servico.Valores.ValorInss)
    .AddPair('ir', NFSe.Servico.Valores.ValorIr)
    .AddPair('csll', NFSe.Servico.Valores.ValorCsll)
    .AddPair('issRetido', false)
    .AddPair('issRetidoPeloTomador', NFSe.Servico.Valores.ValorIss);
end;

end.
