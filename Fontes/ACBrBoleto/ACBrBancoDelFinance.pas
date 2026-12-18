{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Grupo IN4, Renato Rubinho                       }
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

unit ACBrBancoDelFinance;

interface

uses
  Classes, Contnrs, SysUtils, ACBrBoleto, ACBrBoletoConversao;

type

  { TACBrBancoDelFinance }

  TACBrBancoDelFinance = class(TACBrBancoClass)
  private
    function ConverterJurosValorDiario(const ACBrTitulo: TACBrTitulo): Double;
  protected
    function DefineCampoLivreCodigoBarras(const ACBrTitulo: TACBrTitulo): String; override;
    function DefineNossoNumeroRetorno(const Retorno: String): String; override;
    function DefinePosicaoNossoNumeroRetorno: Integer; override;
  public
    Constructor create(AOwner: TACBrBanco);
    function CalcularDigitoVerificador(const ACBrTitulo: TACBrTitulo): String; override;
    function MontarCampoNossoNumero(const ACBrTitulo: TACBrTitulo): String; override;

    function GerarRegistroHeader240(NumeroRemessa: Integer): String; override;
    function GerarRegistroTransacao240(ACBrTitulo: TACBrTitulo): String; override;
    procedure LerRetorno240(ARetorno: TStringList); override;

    procedure GerarRegistroHeader400(NumeroRemessa: Integer; aRemessa: TStringList); override;
    procedure GerarRegistroTransacao400(ACBrTitulo: TACBrTitulo; aRemessa: TStringList); override;
    procedure GerarRegistroTrailler400(ARemessa: TStringList); override;
    procedure GerarRegistrosNFe(ACBrTitulo: TACBrTitulo; aRemessa: TStringList);
    procedure MontarRegistroMensagem400(ACBrTitulo: TACBrTitulo; aRemessa: TStringList);
    procedure MontarRegistroBeneficiarioFinal400(ACBrTitulo: TACBrTitulo; aRemessa: TStringList);
    procedure LerRetorno400(ARetorno: TStringList); override;

    function TipoOcorrenciaToDescricao(const TipoOcorrencia: TACBrTipoOcorrencia): String; override;
    function CodOcorrenciaToTipo(const CodOcorrencia: Integer): TACBrTipoOcorrencia; override;
    function TipoOcorrenciaToCod(const TipoOcorrencia: TACBrTipoOcorrencia): String; override;
    function CodMotivoRejeicaoToDescricao(const TipoOcorrencia: TACBrTipoOcorrencia; const CodMotivo: String): String; override;

    function CodOcorrenciaToTipoRemessa(const CodOcorrencia: Integer): TACBrTipoOcorrencia; override;
    function TipoOcorrenciaToCodRemessa(const TipoOcorrencia: TACBrTipoOcorrencia): String; override;
  end;

implementation

uses
  {$IFDEF COMPILER6_UP} dateutils {$ELSE} ACBrD5 {$ENDIF},
  StrUtils, ACBrUtil.Base, ACBrValidador, ACBrUtil.Strings, ACBrUtil.DateTime;

{ TACBrBancoDelFinance }

constructor TACBrBancoDelFinance.create(AOwner: TACBrBanco);
begin
  inherited create(AOwner);
  fpDigito                 := 9;
  fpNome                   := 'DELFINANCE';
  fpNumero                 := 435;
  fpTamanhoMaximoNossoNum  := 10;
  fpTamanhoAgencia         := 4;
  fpTamanhoConta           := 7;
  fpTamanhoCarteira        := 3;
  fpLayoutVersaoArquivo    := 84;
  fpLayoutVersaoLote       := 42;
  fpDensidadeGravacao      := '06250';
  fpCodigosMoraAceitos     := '123';
  FDigitosSequencialArquivoRemessa := 3;
end;

function TACBrBancoDelFinance.CalcularDigitoVerificador(const ACBrTitulo: TACBrTitulo): String;
begin
  Modulo.FormulaDigito        := frModulo10;
  Modulo.MultiplicadorFinal   := 1;
  Modulo.MultiplicadorInicial := 2;
  Modulo.Documento :=
    PadLeft(OnlyNumber(ACBrTitulo.ACBrBoleto.Cedente.Agencia), 4, '0')
    + PadLeft(ACBrTitulo.Carteira, 3, '0')
    + PadLeft(ACBrTitulo.NossoNumero, fpTamanhoMaximoNossoNum, '0');
  Modulo.Calcular;
  Result := IntToStr(Modulo.DigitoFinal);
end;

function TACBrBancoDelFinance.DefineCampoLivreCodigoBarras(
  const ACBrTitulo: TACBrTitulo): String;
begin
  with ACBrTitulo.ACBrBoleto do
  begin
    Result := PadLeft(OnlyNumber(Cedente.Agencia), fpTamanhoAgencia, '0') +              // 01-04 Código da Agência (Sem DV)
              PadLeft(ACBrTitulo.Carteira, 3, '0') +                                     // 05-07 Número da Carteira do Título
              PadLeft(OnlyNumber(Copy(Cedente.CodigoCedente, 4, 7)), 7, '0') +          // 08-14 Número da Operação
              PadLeft(ACBrTitulo.NossoNumero, fpTamanhoMaximoNossoNum, '0') +            // 15-24 Nosso Número
              CalcularDigitoVerificador(ACBrTitulo);                                     // 25-25 DV do Nosso Número
  end;
end;

function TACBrBancoDelFinance.MontarCampoNossoNumero(const ACBrTitulo: TACBrTitulo): String;
begin
  with ACBrTitulo do
  begin
    Result := PadLeft(OnlyNumber(ACBrBoleto.Cedente.Agencia), 4, '0') +
              ACBrBoleto.Cedente.AgenciaDigito + '/' +
              PadLeft(Carteira, 3, '0') + '/' +
              PadLeft(NossoNumero, TamanhoMaximoNossoNum, '0') + '-' +
              CalcularDigitoVerificador(ACBrTitulo);
  end;
end;

function TACBrBancoDelFinance.ConverterJurosValorDiario(
  const ACBrTitulo: TACBrTitulo): Double;
begin
  Result := 0;
  with ACBrTitulo do
  begin
    case CodigoMoraJuros of
      cjValorDia: Result := ValorMoraJuros;
      cjTaxaMensal: Result := (ValorMoraJuros * ValorDocumento / 100 / 30);
      cjIsento: Result := 0;
      cjValorMensal: Result := (ValorMoraJuros / 30);
      cjTaxaDiaria: Result := (ValorMoraJuros * ValorDocumento / 100);
    end;
    if (Result = 0) and (ValorMoraJuros > 0) then
      Result := ValorMoraJuros;
  end;
end;

function TACBrBancoDelFinance.GerarRegistroHeader240(NumeroRemessa: Integer): String;
var
  ListHeader: TStringList;
  vCodigoCedente: String;
begin
  Result := '';

  vCodigoCedente := PadRight(ACBrBanco.ACBrBoleto.Cedente.CodigoCedente, 20, ' ');

  ListHeader:= TStringList.Create;
  try
    with ACBrBanco.ACBrBoleto.Cedente do
    begin

      { GERAR REGISTRO-HEADER DO ARQUIVO }
      ListHeader.Add(IntToStrZero(fpNumero, 3)         + //1 a 3 - Código do banco
      '0000'                                           + //4 a 7 - Lote de serviço
      '0'                                              + //8 - Tipo de registro - Registro header de arquivo
      PadRight('', 9, ' ')                             + //9 a 17 Uso exclusivo FEBRABAN/CNAB
      DefineTipoInscricao                              + //18 - Tipo de inscrição do cedente
      PadLeft(OnlyCPFCNPJAlphaNum(CNPJCPF), 14, '0')   + //19 a 32 -Número de inscrição do cedente
      DefineCampoConvenio(20)                          + //33 a 52 - Código do convênio no banco-Alfa
      vCodigoCedente                                   + //53 a 72 - Header do convênio
      PadRight(nome, 30, ' ')                          + //73 102 - Nome da Empresa-Alfa
      PadRight(fpNome, 30, ' ')                        + //103 a 132 - Nome do banco-Alfa
      PadRight('', 10, ' ')                            + //133 a 142 - Uso exclusivo FEBRABAN/CNAB  -Alfa
      '1'                                              + //143 a 143 - 1-Remessa / 2-Retorno
      FormatDateTime('ddmmyyyy', Now)                  + //144 a 151 - Data do de geração do arquivo
      FormatDateTime('hhmmss', Now)                    + //152 a 157 - Hora de geração do arquivo
      PadLeft(IntToStr(NumeroRemessa), 6, '0')         + //158 a 163 - Número seqüencial do arquivo
      PadLeft(IntToStr(fpLayoutVersaoArquivo), 3, '0') + //164 a 166 - Número da versão do layout do arquivo
      PadLeft(fpDensidadeGravacao, 5, '0')             + //167 a 171 - Densidade de gravação do arquivo (BPI)  fixo 06250
      DefinePosicaoUsoExclusivo                        );// 172 a 240 - Uso Exclusivo FEBRABAN / CNAB

      { GERAR REGISTRO HEADER DO LOTE }

      ListHeader.Add(IntToStrZero(fpNumero, 3)   + //1 a 3 - Código do banco
      '0001'                                     + //4 a 7 - Lote de serviço
      '1'                                        + //8 - Tipo de registro - Registro header de arquivo
      'R'                                        + //9 - Tipo de operação 'R'
      '01'                                       + //10 a 11 - Tipo de serviço: 01 (Cobrança)
      '  '                                       + //12 a 13 - Uso Exclusivo FEBRABAN/CNAB /Alfa
      PadLeft(IntToStr(fpLayoutVersaoLote), 3, '0') + //14 a 16 - Número da versão do layout do lote
      ' '                                        + //17 - Uso exclusivo FEBRABAN/CNAB
      DefineTipoInscricao                        + //18 - Tipo de inscrição do cedente
      PadLeft(OnlyCPFCNPJAlphaNum(CNPJCPF), 15, '0') + //19 a 33 -Número de inscrição do cedente
      DefineCampoConvenio(20)                    + //34 a 53 - Código do convênio no banco-Alfa
      vCodigoCedente                             + //54 a 73 - Header do convênio
      PadRight(Nome, 30, ' ')                    + //74 a 103 - Nome do cedente
      PadRight('', 40, ' ')                      + //104 a 143 - Mensagem 1
      PadRight('', 40, ' ')                      + //144 a 183 - Mensagen 2
      PadLeft(IntToStr(NumeroRemessa), 8, '0')   + //184 a 191 - Número seqüencial do registro no lote
      FormatDateTime('ddmmyyyy', date)           + //192 a 199 Data de Gravação Remessa/Retorno
      Padleft('0', 8 , '0')                      + //200 -207 Data do Crédito
      PadRight('', 33, ' '));                      //208 a 240 - Uso exclusivo FEBRABAN/CNAB

    end;

    Result := RemoverQuebraLinhaFinal(ListHeader.Text);
  finally
    ListHeader.Free;
  end;

end;

function TACBrBancoDelFinance.GerarRegistroTransacao240(ACBrTitulo: TACBrTitulo): String;
var
  ATipoOcorrencia,
  ATipoBoleto,
  ADataMoraJuros,
  ACodigoMoraJuros,
  ACodigoDesconto: String;
  ADataDesconto,
  ACodigoMulta,
  ADataMulta,
  ATipoAceite,
  AEspecieDoc: String;
  FdigitoNossoNumero: String;
  FcodCarteira: String;
  ACodProtesto: String;
  ATipoInscricaoAvalista: String;
  ListTransacao: TStringList;
  vCodigoCedente: string;
  LMensagem: array[0..4] of String;
  LTextos: TStrings;
  LIndex, LIndexNFe: Integer;
  LLinha: String;
  LValorMoraJuros: Double;
begin
  //Caracteristica Título
  FcodCarteira := DefineCaracTitulo(ACBrTitulo);

  //Digito Nosso Número
  FdigitoNossoNumero := CalcularDigitoVerificador(ACBrTitulo);

  {Código para Protesto}
  ACodProtesto := DefineTipoDiasProtesto(ACBrTitulo);

  {Tipo de Ocorrencia}
  ATipoOcorrencia := TipoOcorrenciaToCodRemessa(ACBrTitulo.OcorrenciaOriginal.Tipo);

  {Aceite do Titulo }
  ATipoAceite := DefineAceite(ACBrTitulo);

  {Especie Documento}
  AEspecieDoc := DefineEspecieDoc(ACBrTitulo);

  {Responsavel Emissão}
  ATipoBoleto := DefineResponsEmissao;

  {Código Mora}
  ACodigoMoraJuros := DefineCodigoMoraJuros(ACBrTitulo);

  {Taxa diária e valor mensal: enviados como valor por dia (C018 = '1')}
  LValorMoraJuros := ACBrTitulo.ValorMoraJuros;
  if (ACBrTitulo.CodigoMora = '') and (ACBrTitulo.ValorMoraJuros > 0) and
     (ACBrTitulo.CodigoMoraJuros in [cjTaxaDiaria, cjValorMensal]) then
  begin
    ACodigoMoraJuros := '1';
    LValorMoraJuros  := ConverterJurosValorDiario(ACBrTitulo);
  end;

  {Data Mora}
  ADataMoraJuros := DefineDataMoraJuros(ACBrTitulo);

  {Código Desconto}
  ACodigoDesconto := DefineCodigoDesconto(ACBrTitulo);

  {Data Desconto}
  ADataDesconto := DefineDataDesconto(ACBrTitulo);

  {Código Multa: 1 - Valor Fixo / 2 - Percentual}
  if (ACBrTitulo.PercentualMulta > 0) and ACBrTitulo.MultaValorFixo then
    ACodigoMulta := '1'
  else
    ACodigoMulta := DefineCodigoMulta(ACBrTitulo);

  {Data Multa}
  ADataMulta := DefineDataMulta(ACBrTitulo);

  {Tipo de Inscrição do Sacador/Avalista}
  if NaoEstaVazio(ACBrTitulo.Sacado.SacadoAvalista.CNPJCPF) then
    ATipoInscricaoAvalista := IfThen(ACBrTitulo.Sacado.SacadoAvalista.Pessoa = pJuridica, '2', '1')
  else
    ATipoInscricaoAvalista := '0';

  vCodigoCedente := PadRight(ACBrTitulo.ACBrBoleto.Cedente.CodigoCedente, 20, ' ');

  ListTransacao:= TStringList.Create;
  try
    with ACBrTitulo do
    begin
      {REGISTRO P}
      inc(fpQtdRegsLote);
      ListTransacao.Add(IntToStrZero(ACBrBanco.Numero, 3)    + //1 a 3 - Código do banco - *G001
        '0001'                                               + //4 a 7 - Lote de serviço - *G002
        '3'                                                  + //8 - Tipo do registro: Registro detalhe - *G003
        IntToStrZero(fpQtdRegsLote, 5)                       + //Nº Sequencial do Registro no Lote 9 13 5 - Num *G038
        'P'                                                  + //14 - Código do segmento do registro detalhe - *G039
        ' '                                                  + //15 - Uso exclusivo FEBRABAN/CNAB: Branco - *G004
        ATipoOcorrencia                                      + //Código de Movimento Remessa 16 17 2 - Num *C004
        vCodigoCedente                                       + //018 a 037 - Conta Header
        '5'                                                  + //38-Serviço de Classificação - 5-Cobrança com o Banco Cedente *C090
        '000'                                                + //39-41 Modalidade de Cobrança em Bancos Correspondentes *C091
        '00'                                                 + //42-43 Uso Exclusivo DELFINANCE
        PadLeft(ACBrTitulo.Carteira, 3, '0')                 + //44-46 3 Carteira *C092
        PadLeft(NossoNumero, 10, '0')                        + //47-56 10 Nosso Número 47 57 11 Num *C093
        FdigitoNossoNumero                                   + //57 Dígito Nosso Número
        PadLeft(FcodCarteira,1,'0' )                         + //Código da Carteira 58 58 1 - Num *C006
        '1'                                                  + //Forma de Cadastr. do Título no Banco 59 59 1 - Num *C007   1-cobrança Registrada
        '1'                                                  + //Tipo de Documento 60 60 1 - Alfa C008    -1-Tradicional
        ATipoBoleto                                          + //Identificação da Emissão do Bloqueto 61 61 1 - Num *C009
        ATipoBoleto                                          + //Identificação da Distribuição 62 62 1 - Alfa C010  -Quem emite que distribua...
        PadRight(NumeroDocumento, 15, ' ')                   + //Número do Documento de Cobrança 63 77 15 - Alfa *C011
        FormatDateTime('ddmmyyyy', Vencimento)               + //Data de Vencimento do Título 78 85 8 - Num *C012
        IntToStrZero( round( ValorDocumento * 100), 15)      + //Valor Nominal do Título 86 100 13 2 Num *C013
        Padleft('0', 5, '0')                                 + //Agência Encarregada da Cobrança 101 105 5 - Num *C014
        '0'                                                  + //Dígito Verificador da Agência 106 106 1 - Alfa *G009
        PadRight(AEspecieDoc, 2)                             + //Espécie do Título 107 108 2 - Num *C015
        ATipoAceite                                          + //Identific. de Título Aceito/Não Aceito 109 109 1 - Alfa C016
        FormatDateTime('ddmmyyyy', DataDocumento)            + //Data da Emissão do Título 110 117 8 - Num C017
        ACodigoMoraJuros                                     + //Código do Juros de Mora 118 118 1 - Num *C018  '1' = Valor por Dia'2' = Taxa Mensal '3' = Isento
        ADataMoraJuros                                       + //Data do Juros de Mora 119 126 8 - Num *C019
        IfThen(LValorMoraJuros > 0, IntToStrZero(round(LValorMoraJuros * 100), 15),PadRight('', 15, '0')) + //juros de Mora por Dia/Taxa 127 141 13 2 Num C020
        ACodigoDesconto                                      + //Código do Desconto 1 142 142 1 - Num *C021
        ADataDesconto                                        + //Data do Desconto 1 143 150 8 - Num C022
        IfThen(ValorDesconto > 0, IntToStrZero(
        round(ValorDesconto * 100), 15),PadRight('', 15, '0'))
                                                             + //Valor/Percentual a ser Concedido 151 165 13 2 Num C023
        IntToStrZero( round(ValorIOF * 100), 15)             + //Valor do IOF a ser Recolhido 166 180 13 2 Num C024
        IntToStrZero( round(ValorAbatimento * 100), 15)      + //Valor do Abatimento 181 195 13 2 Num G045

        PadRight(IfThen(SeuNumero <> '',SeuNumero,NumeroDocumento), 25, ' ')                + //Identificação do Título na Empresa 196 220 25 - Alfa G072

        IfThen((DataProtesto <> 0) and (DiasDeProtesto > 0), ACodProtesto, '3')            + //Código para Protesto 221 221 1 - Num C026

        IfThen((DataProtesto <> 0) and (DiasDeProtesto > 0),
                        PadLeft(IntToStr(DiasDeProtesto), 2, '0'), '00')                   + //Número de Dias para Protesto 222 223 2 - Num C027

        IfThen((DataBaixa <> 0) and (DataBaixa > Vencimento), '1', '2')                    + //Código para Baixa/Devolução 224 224 1 - Num C028

        IfThen((DataBaixa <> 0) and (DataBaixa > Vencimento),PadLeft(IntToStr(DaysBetween(DataBaixa, Vencimento)), 3, '0'), '000') + //Número de Dias para Baixa/Devolução 225 227 3 - Alfa C029
        '09'                                                + //Código da Moeda 228 229 2 - Num *G065   '09' = Real
        PadRight('', 10 , '0')                              + //Nº do Contrato da Operação de Créd. 230 239 10 - Num C030
        ' ');                                                 //240 - Uso exclusivo FEBRABAN/CNAB

      {SEGMENTO Q}
      inc(fpQtdRegsLote);
      ListTransacao.Add(IntToStrZero(ACBrBanco.Numero, 3) + //Código do Banco na Compensação 1 3 3 - Num G001
        '0001'                                              + //Lote Lote de Serviço 4 7 4 - Num *G002
        '3'                                                 + //Tipo de Registro 8 8 1 - Num ‘3’ *G003
        IntToStrZero(fpQtdRegsLote, 5)                      + //Nº Sequencial do Registro no Lote 9 13 5 - Num *G038
        'Q'                                                 + //Cód. Segmento do Registro Detalhe 14 14 1 - Alfa ‘Q’ *G039
        ' '                                                 + //Uso Exclusivo FEBRABAN/CNAB 15 15 1 - Alfa Brancos G004
        ATipoOcorrencia                                     + //Código de Movimento Remessa 16 17 2 - Num *C004

        {Dados do sacado}
        IfThen(Sacado.Pessoa = pJuridica,'2','1')           + //Tipo Tipo de Inscrição 18 18 1 - Num *G005
        PadLeft(OnlyCPFCNPJAlphaNum(Sacado.CNPJCPF), 15, '0') + //Número Número de Inscrição 19 33 15 - Num *G006
        PadRight(Sacado.NomeSacado, 40, ' ')                + //Nome 34 73 40 - Alfa G013
        PadRight(Sacado.Logradouro + ' ' + Sacado.Numero + ' ' + Sacado.Complemento + ' ' + Sacado.Bairro, 40, ' ') + //Endereço 74 113 40 - Alfa G032
        PadRight(Sacado.Bairro, 15, ' ')                    + //Bairro 114 128 15 - Alfa G032
        PadLeft(OnlyNumber(ACBrTitulo.Sacado.CEP), 8, '0')  + //CEP 129 133 5 - Num G034 + //Sufixo do CEP 134 136 3 - Num G035
        PadRight(Sacado.Cidade, 15, ' ')                    + // Cidade 137 151 15 - Alfa G033
        PadRight(Sacado.UF, 2, ' ')                         + //Unidade da Federação 152 153 2 - Alfa G036
        {Dados do sacador/avalista}
        ATipoInscricaoAvalista                              + // 154 a 154 - Tipo de Inscrição 154 154 1 - Num *G005
        PadLeft(OnlyCPFCNPJAlphaNum(Sacado.SacadoAvalista.CNPJCPF), 15, '0') + // Número de Inscrição 155 169 15 - Num *G006
        PadRight(Sacado.SacadoAvalista.NomeAvalista, 40,' ')+ // Nome do Pagadorr/Avalista 170 209 40 - Alfa G013
        PadRight('0', 3, '0')                               + // Cód. Bco. Corresp. na Compensação 210 212 3 - Num *C031
        PadRight('',20, ' ')                                + // Nosso Nº no Banco Correspondente 213 232 20 - Alfa *C032
        PadRight('', 8, ' '));                                 // FEBRABAN/CNAB 233 240 8 - Alfa Brancos G004

      {SEGMENTO R OPCIONAL }
      if (TipoDesconto2<>tdNaoConcederDesconto) or
         (TipoDesconto3<>tdNaoConcederDesconto) or
         (PercentualMulta > 0) then
      begin
        inc(fpQtdRegsLote);
        ListTransacao.Add(IntToStrZero(ACBrBanco.Numero, 3)    + //Código do Banco na Compensação 1 3 3 - Num G001
          '0001'                                               + //Lote de Serviço 4 7 4 - Num *G002
          '3'                                                  + //Tipo de Registro 8 8 1 - Num ‘3’ *G003
          IntToStrZero(fpQtdRegsLote, 5)                       + //Nº Sequencial do Registro no Lote 9 13 5 - Num *G038
          'R'                                                  + //Cód. Segmento do Registro Detalhe 14 14 1 - Alfa ‘R’ *G039
          ' '                                                  + //CNAB Uso Exclusivo FEBRABAN/CNAB 15 15 1 - Alfa Brancos G004
          ATipoOcorrencia                                      + //Código de Movimento Remessa 16 17 2 - Num *C004
          TipoDescontoToString(TipoDesconto2)                  + //Código do Desconto 2 18 18 1 - Num *C021
          PadLeft(IfThen(TipoDesconto2<>tdNaoConcederDesconto,IfThen(DataDesconto2  > 0, FormatDateTime( 'ddmmyyyy', DataDesconto2),''),''),8,'0') + //Data do Desconto 2 19 26 8 - Num C022
          PadLeft(IfThen(TipoDesconto2<>tdNaoConcederDesconto,IfThen(ValorDesconto2 > 0,IntToStrZero(round(ValorDesconto2 * 100), 15),''),''), 15, '0') + //Valor/Percentual a ser Concedido 27 41 13 2 Num C023
          TipoDescontoToString(TipoDesconto3)                  + //Código do Desconto 3 42 42 1 - Num *C021
          PadLeft(IfThen(TipoDesconto3<>tdNaoConcederDesconto,IfThen(DataDesconto3  > 0, FormatDateTime( 'ddmmyyyy', DataDesconto3),'0'),'0'),8,'0') + //Data do Desconto 3 43 50 8 - Num C022
          PadLeft(IfThen(TipoDesconto3<>tdNaoConcederDesconto,IfThen(ValorDesconto3 > 0,IntToStrZero(round(ValorDesconto3 * 100), 15),''),''), 15, '0') + //Valor/Percentual a Ser Concedido 51 65 13 2 Num C023
          ACodigoMulta                                         + //Código da Multa 66 66 1 - Alfa G073
          ADataMulta                                           + //Data da Multa 67 74 8 - Num G074
          IfThen(PercentualMulta > 0,
            IntToStrZero(round(PercentualMulta * 100), 15),
          PadRight('', 15, '0'))                               + //Multa Valor/Percentual a Ser Aplicado 75 89 13 2 Num G075
          PadRight('', 10, ' ')                                + //Informação ao Pagador Informação ao Pagador 90 99 10 - Alfa *C036
          PadRight('', 40, ' ')                                + //Mensagem 3 100 139 40 - Alfa *C037
          PadRight('', 40, ' ')                                + //Mensagem 4 140 179 40 - Alfa *C037
          PadRight('', 20, ' ')                                + //CNAB Uso Exclusivo FEBRABAN/CNAB 180 199 20 - Alfa Brancos G004
          PadLeft('', 8, '0')                                  + //Cód. Ocor. do Pagador 200 207 8 - Num *C038
          PadLeft('', 3, ' ')                                  + //Cód. do Banco na Conta do Débito 208 210 3 - Brancos (*)
          PadLeft('', 5, ' ')                                  + //Código da Agência do Débito 211 215 5 - Brancos (*)
          PadLeft('', 1, ' ')                                  + //Dígito Verificador da Agência 216 216 1 - Alfa *G009
          PadLeft('', 12, ' ')                                 + //Corrente para Débito 217 228 12 - Brancos (*)
          PadLeft('', 1, ' ')                                  + //Dígito Verificador da Conta 229 229 1 - Alfa *G011
          PadLeft('', 1, ' ')                                  + //DV Dígito Verificador Ag/Conta 230 230 1 - Alfa *G012
          PadLeft('', 1, '3')                                  + //Ident. da Emissão do Aviso Déb. Aviso para Débito Automático 231 231 1 - Num *C039
          PadLeft('',9, ' ')                                     //CNAB Uso Exclusivo FEBRABAN/CNAB 232 240 9 - Alfa Brancos G004
        );
      end;

      {SEGMENTO S OPCIONAL - Tipo de Impressão 3: Mensagens 5 a 9 - somente na entrada do título}
      if NaoEstaVazio(Informativo.Text) then
        LTextos := Informativo
      else
        LTextos := Mensagem;

      if NaoEstaVazio(LTextos.Text) and (OcorrenciaOriginal.Tipo = toRemessaRegistrar) then
      begin
        for LIndex := 0 to 4 do
        begin
          if LIndex < LTextos.Count then
            LMensagem[LIndex] := TiraAcentos(LTextos[LIndex])
          else
            LMensagem[LIndex] := '';
        end;

        inc(fpQtdRegsLote);
        ListTransacao.Add(IntToStrZero(ACBrBanco.Numero, 3)    + //Código do Banco na Compensação 1 3 3 - Num G001
          '0001'                                               + //Lote de Serviço 4 7 4 - Num *G002
          '3'                                                  + //Tipo de Registro 8 8 1 - Num ‘3’ *G003
          IntToStrZero(fpQtdRegsLote, 5)                       + //Nº Sequencial do Registro no Lote 9 13 5 - Num *G038
          'S'                                                  + //Cód. Segmento do Registro Detalhe 14 14 1 - Alfa ‘S’ *G039
          ' '                                                  + //Uso Exclusivo FEBRABAN/CNAB 15 15 1 - Alfa Brancos G004
          ATipoOcorrencia                                      + //Código de Movimento Remessa 16 17 2 - Num *C004
          '3'                                                  + //Tipo de Impressão 18 18 1 - Num *C040 - 3 = Corpo de Instruções da Ficha de Compensação
          PadRight(LMensagem[0], 40, ' ')                      + //Mensagem 5 19 58 40 - Alfa *C037
          PadRight(LMensagem[1], 40, ' ')                      + //Mensagem 6 59 98 40 - Alfa *C037
          PadRight(LMensagem[2], 40, ' ')                      + //Mensagem 7 99 138 40 - Alfa *C037
          PadRight(LMensagem[3], 40, ' ')                      + //Mensagem 8 139 178 40 - Alfa *C037
          PadRight(LMensagem[4], 40, ' ')                      + //Mensagem 9 179 218 40 - Alfa *C037
          Space(22));                                            //Uso Exclusivo FEBRABAN/CNAB 219 240 22 - Alfa Brancos G004
      end;

      {SEGMENTO Y-52 OPCIONAL - Notas Fiscais: até 15 segmentos com 2 notas cada (30 notas)}
      LIndex := 0;
      while (LIndex < ListaDadosNFe.Count) and (LIndex < 30) do
      begin
        inc(fpQtdRegsLote);
        LLinha := IntToStrZero(ACBrBanco.Numero, 3)            + //Código do Banco na Compensação 1 3 3 - Num G001
          '0001'                                               + //Lote de Serviço 4 7 4 - Num *G002
          '3'                                                  + //Tipo de Registro 8 8 1 - Num ‘3’ *G003
          IntToStrZero(fpQtdRegsLote, 5)                       + //Nº Sequencial do Registro no Lote 9 13 5 - Num *G038
          'Y'                                                  + //Cód. Segmento do Registro Detalhe 14 14 1 - Alfa ‘Y’ *G039
          ' '                                                  + //Uso Exclusivo FEBRABAN/CNAB 15 15 1 - Alfa Brancos G004
          ATipoOcorrencia                                      + //Código de Movimento Remessa 16 17 2 - Num *C004
          '52';                                                  //Identificação Registro Opcional 18 19 2 - Num *G067

        for LIndexNFe := LIndex to LIndex + 1 do
        begin
          if LIndexNFe < ListaDadosNFe.Count then
            LLinha := LLinha +
              PadRight(ListaDadosNFe[LIndexNFe].NumNFe, 15, ' ')                     + //Número da Nota Fiscal 15 - Alfa C067
              IntToStrZero(round(ListaDadosNFe[LIndexNFe].ValorNFe * 100), 15)      + //Valor da Nota Fiscal 13 2 Num C068
              IfThen(ListaDadosNFe[LIndexNFe].EmissaoNFe > 0,
                FormatDateTime('ddmmyyyy', ListaDadosNFe[LIndexNFe].EmissaoNFe),
                '00000000')                                                         + //Data Emissão da Nota Fiscal 8 - Num C069
              PadLeft(ListaDadosNFe[LIndexNFe].ChaveNFe, 44, '0')                     //Chave de Acesso DANFE 44 - Num C083
          else
            LLinha := LLinha + Space(15) + StringOfChar('0', 67);
        end;

        ListTransacao.Add(LLinha + Space(57));                   //Uso Exclusivo FEBRABAN/CNAB 184 240 57 - Alfa Brancos G004
        Inc(LIndex, 2);
      end;
    end;
    Result := RemoverQuebraLinhaFinal(ListTransacao.Text);
  finally
    ListTransacao.Free;
  end;
end;

procedure TACBrBancoDelFinance.LerRetorno240(ARetorno: TStringList);
var
  Titulo: TACBrTitulo;
  TempData, Linha, rCedente, rCNPJCPF: String;
  ContLinha, LIdxMotivo: Integer;
  rConvenioCedente, rCodigoCedente, LCodMotivo: String;
  LTamanhoMaximoNossoNum: Integer;
begin
  // Verifica se o arquivo pertence ao banco
  if StrToIntDef(copy(ARetorno.Strings[0], 1, 3),-1) <> Numero then
     raise EACBrBoleto.Create(ACBrStr(ACBrBanco.ACBrBoleto.NomeArqRetorno +
                            ' não é um arquivo de retorno do ' + Nome));

  ACBrBanco.ACBrBoleto.DataArquivo := StringToDateTimeDef(Copy(ARetorno[0],144,2)+'/'+
                                                          Copy(ARetorno[0],146,2)+'/'+
                                                          Copy(ARetorno[0],148,4),0, 'DD/MM/YYYY' );

  ACBrBanco.ACBrBoleto.NumeroArquivo := StrToIntDef(Copy(ARetorno[0],158,6),0);

  rCedente         := trim(copy(ARetorno[0], 73, 30));

  rCNPJCPF         := DefinerCnpjCPFRetorno240(ARetorno[0]);

  rConvenioCedente := Trim(Copy(ARetorno[0], 33, 20));

  rCodigoCedente   := Trim(Copy(ARetorno[0], 53, 20));

  ValidarDadosRetorno('', '', rCNPJCPF);
  with ACBrBanco.ACBrBoleto do
  begin

     if LeCedenteRetorno then
     begin
       Cedente.Nome          := rCedente;
       Cedente.CNPJCPF       := rCNPJCPF;
       Cedente.Convenio      := rConvenioCedente;
       Cedente.CodigoCedente := rCodigoCedente;

       if (StrToIntDef(copy(ARetorno[0], 18, 1), 0) = 1) then
         Cedente.TipoInscricao := pFisica
       else
         Cedente.TipoInscricao := pJuridica;

     end;

     ACBrBanco.ACBrBoleto.ListadeBoletos.Clear;
  end;

  Linha := '';
  Titulo := nil;

  for ContLinha := 1 to ARetorno.Count - 2 do
  begin
     Linha := ARetorno[ContLinha];

     if copy(Linha, 8, 1) <> '3' then // verifica se o registro (linha) é um registro detalhe
        Continue;

     if copy(Linha, 14, 1) = 'T' then // se for segmento T cria um novo titulo
        Titulo := ACBrBanco.ACBrBoleto.CriarTituloNaLista;

     if Assigned(Titulo) then
     with Titulo do
     begin
        if copy(Linha, 14, 1) = 'T' then
        begin
          SeuNumero := DefineSeuNumeroRetorno(Linha);
          NumeroDocumento := DefineNumeroDocumentoRetorno(Linha);
          Carteira := copy(Linha, 44, TamanhoCarteira);

          case StrToIntDef(copy(Linha, 58, 1), 0) of
            1: CaracTitulo := tcSimples;
            2: CaracTitulo := tcVinculada;
            3: CaracTitulo := tcCaucionada;
            4: CaracTitulo := tcDescontada;
            5: CaracTitulo := tcVendor;
          end;

           TempData := copy(Linha, 74, 2) + '/'+copy(Linha, 76, 2)+'/'+copy(Linha, 78, 4);
           if TempData <> '00/00/0000' then
              Vencimento := StringToDateTimeDef(TempData, 0, 'DD/MM/YYYY');

           ValorDocumento := StrToFloatDef(copy(Linha, 82, 15), 0) / 100;
           LTamanhoMaximoNossoNum := fpTamanhoMaximoNossoNum;
           if ACBrBanco.ACBrBoleto.LerNossoNumeroCompleto then
             fpTamanhoMaximoNossoNum := LTamanhoMaximoNossoNum + 1;
           NossoNumero    := DefineNossoNumeroRetorno(Linha);
           fpTamanhoMaximoNossoNum := LTamanhoMaximoNossoNum;

           // Sacado
           if Copy(Linha, 133, 1) = '1' then
           begin
             Sacado.Pessoa  := pFisica;
             Sacado.CNPJCPF := Trim(Copy(Linha, 138, 11));
           end
           else
           begin
             Sacado.Pessoa  := pJuridica;
             Sacado.CNPJCPF := Trim(Copy(Linha, 135, 14));
           end;
           Sacado.NomeSacado := Trim(Copy(Linha, 149, 40));

           ValorDespesaCobranca := StrToFloatDef(copy(Linha, 199, 15), 0) / 100;

           OcorrenciaOriginal.Tipo := CodOcorrenciaToTipo(StrToIntDef(copy(Linha, 16, 2), 0));

           // Motivos da ocorrência 214 a 223
           LIdxMotivo := 214;
           while (LIdxMotivo < 223) do
           begin
             LCodMotivo := Copy(Linha, LIdxMotivo, 2);
             if (Trim(LCodMotivo) <> '') and (Trim(LCodMotivo) <> '00') then
             begin
               MotivoRejeicaoComando.Add(LCodMotivo);
               DescricaoMotivoRejeicaoComando.Add(CodMotivoRejeicaoToDescricao(OcorrenciaOriginal.Tipo, LCodMotivo));
             end;
             Inc(LIdxMotivo, 2);
           end;

        end
        else if copy(Linha, 14, 1) = 'U' then
        begin
           ValorIOF            := StrToFloatDef(copy(Linha, 63, 15), 0) / 100;
           ValorAbatimento     := StrToFloatDef(copy(Linha, 48, 15), 0) / 100;
           ValorDesconto       := StrToFloatDef(copy(Linha, 33, 15), 0) / 100;
           ValorMoraJuros      := StrToFloatDef(copy(Linha, 18, 15), 0) / 100;
           ValorOutrosCreditos := StrToFloatDef(copy(Linha, 123, 15), 0) / 100;
           ValorOutrasDespesas := StrToFloatDef(copy(Linha, 108, 15), 0) / 100;
           ValorPago           := StrToFloatDef(copy(Linha, 78, 15), 0) / 100;
           ValorRecebido       := StrToFloatDef(copy(Linha, 93, 15), 0) / 100;

           TempData            := DefineDataOcorrencia(Linha);
           if TempData <> '00/00/0000' then
               DataOcorrencia  := StringToDateTimeDef(TempData, 0, 'DD/MM/YYYY');

           TempData := copy(Linha, 146, 2)+'/'+copy(Linha, 148, 2)+'/'+copy(Linha, 150, 4);
           if TempData <> '00/00/0000' then
               DataCredito     := StringToDateTimeDef(TempData, 0, 'DD/MM/YYYY');
           DefineCanalLiquidacaoRetorno240(Linha, Titulo);
        end;
     end;

  end;

end;

function TACBrBancoDelFinance.DefineNossoNumeroRetorno(const Retorno: String): String;
begin
  if ACBrBanco.ACBrBoleto.LerNossoNumeroCompleto then
    Result := Copy(Retorno,DefinePosicaoNossoNumeroRetorno,TamanhoMaximoNossoNum)
  else
    Result := Copy(Retorno,DefinePosicaoNossoNumeroRetorno,DefineTamanhoNossoNumeroRetorno);
end;

function TACBrBancoDelFinance.DefinePosicaoNossoNumeroRetorno: Integer;
begin
  if ACBrBanco.ACBrBoleto.LayoutRemessa = c240 then
    Result := 47
  else
    Result := 63;
end;

procedure TACBrBancoDelFinance.GerarRegistroHeader400(NumeroRemessa: Integer; aRemessa: TStringList);
var
  LLinha: string;
  Beneficiario: TACBrCedente;
begin
  Beneficiario := ACBrBanco.ACBrBoleto.Cedente;

  LLinha := '0'                                             + // 001-001 Identificação do registro
  '1'                                                       + // 002-002 Identificação do arquivo remessa
  'REMESSA'                                                 + // 003-009 Literal remessa
  '01'                                                      + // 010-011 Código de serviço
  PadRight('COBRANCA', 15, ' ')                             + // 012-026 Literal serviço
  PadRight(Beneficiario.CodigoCedente, 20, ' ')             + // 027-046 Código da empresa
  PadRight(Beneficiario.Nome, 30, ' ')                      + // 047-076 Nome da empresa Mãe
  IntToStrZero(ACBrBanco.Numero, 3)                         + // 077-079 Número do banco na câmara de compensação
  PadRight(ACBrBanco.Nome, 15, ' ')                         + // 080-094 Nome do banco por extenso
  FormatDateTime('ddmmyy', Now)                             + // 095-100 Data da gravação do arquivo
  Space(294)                                                + // 101-394 Brancos
  '000001';                                                   // 395-400 Nº sequencial do registro

  ARemessa.Add(UpperCase(LLinha));
end;

procedure TACBrBancoDelFinance.GerarRegistroTransacao400(ACBrTitulo: TACBrTitulo; aRemessa: TStringList);
var
  Boleto             : TACBrBoleto;
  Beneficiario       : TACBrCedente;
  Pagador            : TACBrSacado;
  BeneficiarioFinal  : TACBrSacadoAvalista;
  LTipoPessoa        : String;
  LCPFCNPJ           : String;
  LLinha             : String;
  LCodigoMulta       : String;
  LValorMulta        : Integer;
  LDiasMulta         : Integer;
  LCarteira          : String;
  LOcorrencia        : String;
  LEspecieDoc        : String;
  LDiasProtesto      : Integer;
begin
  Boleto            := ACBrTitulo.ACBrBoleto;
  Beneficiario      := Boleto.Cedente;
  Pagador           := ACBrTitulo.Sacado;
  BeneficiarioFinal := ACBrTitulo.Sacado.SacadoAvalista;

  {Código de Inscrição 002 - 003}
  {Número de Inscrição da Empresa 004-017}
  if (BeneficiarioFinal.CNPJCPF <> '') then
  begin
    LTipoPessoa :=  ifThen(BeneficiarioFinal.Pessoa = pFisica, '03', '04');
    LCPFCNPJ    :=  OnlyCPFCNPJAlphaNum(BeneficiarioFinal.CNPJCPF);
  end else
  begin
    LTipoPessoa :=  IfThen(Beneficiario.TipoInscricao = pFisica, '01', '02');
    LCPFCNPJ    :=  OnlyCPFCNPJAlphaNum(Beneficiario.CNPJCPF);
  end;

  {Código da Multa 090-090}
  LCodigoMulta := '0'; //Sem Multa
  if (ACBrTitulo.PercentualMulta > 0) then
  begin
    if (ACBrTitulo.MultaValorFixo) then
      LCodigoMulta := '1' //Valor Fixo
    else
      LCodigoMulta := '2'; //Percentual
  end;

  {Valor ou Taxa de Multa 091-103}
  case StrToInt(LCodigoMulta) of
    1 : LValorMulta := Round(ACBrTitulo.PercentualMulta * 100);
    2 : LValorMulta := Round(ACBrTitulo.PercentualMulta * 10000);
    else
      LValorMulta := 0;
  end;

  {Número de Dias Após o Vencimento para aplicar a Multa 104-105}
  LDiasMulta := 0;
  if (LValorMulta > 0) then
  begin
    if (ACBrTitulo.DataMulta > ACBrTitulo.Vencimento) then
      LDiasMulta := DaysBetween(ACBrTitulo.DataMulta, ACBrTitulo.Vencimento)
    else
      LDiasMulta := 1;
  end;

  {Código da Carteira 108-108}
  case StrToIntDef(ACBrTitulo.Carteira,0) of
    110 : LCarteira := 'D'; // Cobrança Direta
    else
       LCarteira := '6';    // Cobrança Expressa
  end;

  {Código de Ocorrência 109-110}
  LOcorrencia := TipoOcorrenciaToCodRemessa(ACBrTitulo.OcorrenciaOriginal.Tipo);

  {Espécie do título 148-149}
  case AnsiIndexStr(ACBrTitulo.EspecieDoc, ['DM', 'NP', 'CH', 'LC', 'RC', 'AS', 'DS', 'CC', 'OUT']) of
    0 : LEspecieDoc := '01'; //DM duplicata mercantil por indicação
    1 : LEspecieDoc := '02'; //NP nota promissória
    2 : LEspecieDoc := '03'; //CH Cheque
    3 : LEspecieDoc := '04'; //LC letra de câmbio
    4 : LEspecieDoc := '05'; //RC Recibo
    5 : LEspecieDoc := '08'; //AS Apólice de Seguro
    6 : LEspecieDoc := '12'; //DS Duplicata de Serviço
    7 : LEspecieDoc := '31'; //CC Cartão de Crédito
    8 : LEspecieDoc := '99'; //OUT Outros
  else
    LEspecieDoc := '99'; //Outros
  end;

  {Instrução01 157-158}
  {Prazo 392-393}
  LDiasProtesto := ACBrTitulo.DiasDeProtesto;
  if LDiasProtesto = 0 then
    if ACBrTitulo.DataProtesto > 0 then
      LDiasProtesto := DaysBetween(ACBrTitulo.DataProtesto, ACBrTitulo.Vencimento);

  try
    LLinha := '1'                                                    + // 001-001 Identificação do registro de transação
              LTipoPessoa                                            + // 002-003 Identificação do Tipo de Inscrição da empresa
     PadLeft(LCPFCNPJ, 14, '0')                                      + // 004-017 Número de Inscrição da Empresa (CNPJ/CPF)
     PadRight(Beneficiario.CodigoCedente, 20, ' ')                   + // 018-037 Identificação da empresa no banco
     PadRight(ACBrTitulo.SeuNumero, 25, ' ')                         + // 038-062 Identificação do Título na empresa
     PadLeft(ACBrTitulo.NossoNumero, 10, '0')                        + // 063-072 Identificação do Título no Banco
     PadLeft(CalcularDigitoVerificador(ACBrTitulo), 1, '0')          + // 073-073 DV Nosso Número
     Space(13)                                                       + // 074-086 Cobrança Direta Título Correspondente
     Space(03)                                                       + // 087-089 Modalidade de Cobrança com bancos correspondentes
     LCodigoMulta                                                    + // 090-090 Código da Multa 0 - Sem multa 1 - Valor fixo 2 - percentual
     Poem_Zeros(LValorMulta, 13)                                     + // 091-103 Valor ou Taxa de Multa
     Poem_Zeros(LDiasMulta, 2)                                       + // 104-105 Número de Dias Após o Vencimento para aplicar a Multa
     Space(02)                                                       + // 106-107 Brancos
     LCarteira                                                       + // 108-108 Código da Carteira
     LOcorrencia                                                     + // 109-110 Identificação da ocorrência
     PadRight(ACBrTitulo.NumeroDocumento, 10, ' ')                   + // 111-120 N. documento de Cobrança (Duplicata, Promissória etc.)
     FormatDateTime('ddmmyy', ACBrTitulo.Vencimento)                 + // 121-126 Data de vencimento do título
     Poem_Zeros(Round(ACBrTitulo.ValorDocumento * 100), 13)          + // 127-139 Valor do título
     Poem_Zeros(ACBrBanco.Numero, 3)                                 + // 140-142 Código do Banco
     Poem_Zeros(0, 4)                                                + // 143-146  Agência encarregada da cobrança ZEROS
     Poem_Zeros(0, 1)                                                + // 147-147  DV Agência encarregada da cobrança ZEROS
     LEspecieDoc                                                     + // 148-149 Espécie do título
     IfThen(ACBrTitulo.Aceite = atSim, 'A', 'N')                     + // 150-150 Aceite (A ou N)
     FormatDateTime('ddmmyy', ACBrTitulo.DataDocumento)              + // 151-156 Data da emissão do título
     IfThen(LDiasProtesto > 0, '00', '10')                           + // 157-158 Primeira Instrução
     '00'                                                            + // 159-160 Segunda Instrução
     Poem_Zeros(Round(ConverterJurosValorDiario(ACBrTitulo) * 100), 13) + // 161-173 Valor de mora por dia de atraso
     IfThen(ACBrTitulo.DataDesconto > 0,
      FormatDateTime('ddmmyy', ACBrTitulo.DataDesconto), '000000')   + // 174-179 Data Limite para concessão de desconto
     Poem_Zeros(Round(ACBrTitulo.ValorDesconto * 100), 13)           + // 180-192 Valor do desconto a ser concedido
     Poem_Zeros(Round(ACBrTitulo.ValorIOF * 100), 13)                + // 193-205 Valor do I.O.F. a ser recolhido pelo Banco no caso de seguro
     Poem_Zeros(Round(ACBrTitulo.ValorAbatimento * 100), 13)         + // 206-218 Valor do abatimento a ser concedido
     IfThen(Pagador.Pessoa = pFisica, '01', '02')                    + // 219-220 Identificação do tipo de inscrição do sacado
     PadLeft(OnlyCPFCNPJAlphaNum(Pagador.CNPJCPF), 14, '0')          + // 221-234 Número de Inscrição do Sacado
     PadRight(TiraAcentos(Pagador.NomeSacado), 30, ' ')              + // 235-264 Nome do Sacado
     Space(10)                                                       + // 265-274 Complementação do Registro - Brancos
     PadRight(TiraAcentos(Pagador.Logradouro) + ' ' +
                          Pagador.Numero + ' ' +
                          Pagador.Complemento, 40, ' ')              + // 275-314 Rua, Número e Complemento do Sacado
     PadRight(TiraAcentos(Pagador.Bairro), 12, ' ')                  + // 315-326 Bairro do Sacado
     PadLeft(OnlyNumber(Pagador.CEP), 8, '0')                        + // 327-334 CEP do Sacado
     PadRight(TiraAcentos(Pagador.Cidade), 15, ' ')                  + // 335-349 Cidade do Sacado
     PadRight(TiraAcentos(Pagador.UF), 2, ' ')                       + // 350-351 Estado do Sacado
     PadRight(TiraAcentos(BeneficiarioFinal.NomeAvalista), 30, ' ')  + // 352-381 Nome do Sacador ou Avalista
     Space(4)                                                        + // 382-385 Complementação do Registro - Brancos
     Space(6)                                                        + // 386-391 Complementação do Registro - Brancos
     IfThen(LDiasProtesto > 0, Poem_Zeros(LDiasProtesto, 2), '00')   + // 392-393 Quantidade de dias para início da Ação de Protesto
     '0'                                                             + // 394-394 Moeda 0 ou 1 Moeda Corrente Nacional
     Poem_Zeros(ARemessa.Count + 1, 6);                                // 395-400 Número Sequencial do Registro no Arquivo

  finally
    ARemessa.Add(UpperCase(LLinha));
    MontarRegistroBeneficiarioFinal400(ACBrTitulo, aRemessa);
    if ACBrTitulo.OcorrenciaOriginal.Tipo = toRemessaRegistrar then
      MontarRegistroMensagem400(ACBrTitulo, aRemessa);

    if ACBrTitulo.ListaDadosNFe.Count > 0 then
      GerarRegistrosNFe(ACBrTitulo, aRemessa);
  end;
end;

procedure TACBrBancoDelFinance.MontarRegistroBeneficiarioFinal400(
  ACBrTitulo: TACBrTitulo; aRemessa: TStringList);
var
  BeneficiarioFinal  : TACBrSacadoAvalista;
  LLinha             : String;
begin
  BeneficiarioFinal := ACBrTitulo.Sacado.SacadoAvalista;

  if NaoEstaVazio(BeneficiarioFinal.CNPJCPF) then
  begin
    LLinha := '5'                                                           + // 001-001 Identificação registro
     Space(120)                                                             + // 002-121 Complementação do Registro - Brancos
     PadLeft(ifThen(BeneficiarioFinal.Pessoa = pFisica, '01', '02'),2,'0')  + // 122-123 Identificação de Inscrição do Sacador/Avalista
     PadLeft(OnlyCPFCNPJAlphaNum(BeneficiarioFinal.CNPJCPF),14,'0')         + // 124-137 Número de Inscrição do Sacador/Avalista
     PadRight(TiraAcentos(BeneficiarioFinal.Logradouro) + ' ' +
                          BeneficiarioFinal.Numero + ' ' +
                          BeneficiarioFinal.Complemento, 40, ' ')           + // 138-177 Rua, Número de complemento do Sacador/Avalista
     PadRight(TiraAcentos(BeneficiarioFinal.Bairro), 12, ' ')               + // 178-189 Bairro do Sacador/Avalista
     PadLeft(OnlyNumber(BeneficiarioFinal.CEP), 8, '0')                     + // 190-197 CEP do Sacador/Avalista
     PadRight(TiraAcentos(BeneficiarioFinal.Cidade), 15, ' ')               + // 198-212 Cidade do Sacador/Avalista
     PadRight(TiraAcentos(BeneficiarioFinal.UF), 2, ' ')                    + // 213-214 Estado do Sacador/Avalista
     Space(180)                                                             + // 215-394 Complementação do Registro - Brancos
     Poem_Zeros(ARemessa.Count + 1, 6);                                       // 395-400 Número sequencial de registro

    ARemessa.Add(UpperCase(LLinha));
  end;
end;

procedure TACBrBancoDelFinance.MontarRegistroMensagem400(ACBrTitulo: TACBrTitulo; aRemessa: TStringList);
var
  LMensagem: array[0..4] of string;
  LTextos : TStrings;
  Index: integer;
  LLinha: string;
begin
  LLinha := EmptyStr;

  if NaoEstaVazio(ACBrTitulo.Informativo.Text) then
    LTextos := ACBrTitulo.Informativo
  else
    LTextos := ACBrTitulo.Mensagem;

  for Index := 0 to Pred(LTextos.Count) do
  begin
    if Index > 4 then Break;
    LMensagem[Index] := LTextos[Index];
  end;

  if NaoEstaVazio(LTextos.Text) then
  begin
    LLinha := '2'                                   + // 001-001 Identificação registro
     '0'                                            + // 002-002 Zero
     PadRight(TiraAcentos(LMensagem[0]), 69)        + // 003-071 Mensagem Livre 1 69 posições
     PadRight(TiraAcentos(LMensagem[1]), 69)        + // 072-140 Mensagem Livre 2 69 posições
     PadRight(TiraAcentos(LMensagem[2]), 69)        + // 141-209 Mensagem Livre 3 69 posições
     PadRight(TiraAcentos(LMensagem[3]), 69)        + // 210-278 Mensagem Livre 4 69 posições
     PadRight(TiraAcentos(LMensagem[4]), 69)        + // 279-347 Mensagem Livre 5 69 posições
     Space(47)                                      + // 348-394 Brancos
     Poem_Zeros(ARemessa.Count + 1, 6);               // 395-400 Número sequencial de registro

    ARemessa.Add(UpperCase(LLinha));
  end;
end;

procedure TACBrBancoDelFinance.GerarRegistrosNFe(ACBrTitulo: TACBrTitulo; aRemessa: TStringList);
var
  LQtdRegNFes, X, I, LQtdNFeNaLinha: Integer;
  LLinha, LNFeSemDados: String;
  LContinua: Boolean;
begin
   LNFeSemDados:= StringOfChar(' ',15) + StringOfChar('0', 65);
   LQtdRegNFes:= trunc(ACBrTitulo.ListaDadosNFe.Count / 3);

   if (ACBrTitulo.ListaDadosNFe.Count mod 3) <> 0 then
      Inc(LQtdRegNFes);

   X:= 0;
   I:= 0;
   repeat
   begin
      LContinua:=  true;

      LLinha:= '4';
      LQtdNFeNaLinha:= 0;
      while (LContinua) and (X < ACBrTitulo.ListaDadosNFe.Count) do
      begin
         LLinha:= LLinha +
                  PadRight(ACBrTitulo.ListaDadosNFe[X].NumNFe,15) +
                  IntToStrZero(round(ACBrTitulo.ListaDadosNFe[X].ValorNFe  * 100 ), 13) +
                  IfThen(ACBrTitulo.ListaDadosNFe[X].EmissaoNFe > 0,
                    FormatDateTime('ddmmyyyy',ACBrTitulo.ListaDadosNFe[X].EmissaoNFe),
                    '00000000') +
                  PadLeft(ACBrTitulo.ListaDadosNFe[X].ChaveNFe, 44, '0');

         Inc(X);
         Inc(LQtdNFeNaLinha);
         LContinua := (X mod 3) <> 0 ;
      end;

      if LQtdNFeNaLinha < 3 then
      begin
         LLinha:= LLinha + LNFeSemDados;
         if LQtdNFeNaLinha < 2 then
            LLinha:= LLinha + LNFeSemDados;
      end;

      LLinha:= PadRight(LLinha,241) + StringOfChar(' ', 153) +
               IntToStrZero(aRemessa.Count + 1, 6);

      aRemessa.Add(LLinha);
      Inc(I);
   end;
   until (I = LQtdRegNFes);
end;

procedure TACBrBancoDelFinance.GerarRegistroTrailler400(ARemessa: TStringList);
var
  LLinha: string;
begin
  LLinha := '9' + // ID Registro
  StringOfChar(' ', 393) +
    IntToStrZero(ARemessa.Count + 1, 6);

  ARemessa.Text := ARemessa.Text + UpperCase(LLinha);
end;

procedure TACBrBancoDelFinance.LerRetorno400(ARetorno: TStringList);
var
  Index: Integer;
  LLinha: string;
  LTitulo: TACBrTitulo;
  LBoleto: TACBrBoleto;
  LColunaMotivoRejeicao : integer;
  LQtdeMotivosRejeicao : integer;
  LCodMotivo : string;
  LTamanhoMaximoNossoNum : Integer;
begin
  LBoleto := ACBrBanco.ACBrBoleto;

  if (StrToIntDef(copy(ARetorno.Strings[0], 77, 3), -1) <> Numero) then
    raise EACBrBoleto.create(ACBrStr(LBoleto.NomeArqRetorno + ' não é um arquivo de retorno do ' + Nome));

  LBoleto.DataArquivo := StringToDateTimeDef(Copy(ARetorno[0], 95, 2)
    + '/'
    + Copy(ARetorno[0], 97, 2)
    + '/'
    + Copy(ARetorno[0], 99, 2), 0, 'DD/MM/YY');

  LBoleto.NumeroArquivo := StrToIntDef(Copy(ARetorno[0], 109, 5), 0);

  if LBoleto.LeCedenteRetorno then
  begin
    LBoleto.Cedente.Nome          := Trim(Copy(ARetorno[0], 47, 30));
    LBoleto.Cedente.CodigoCedente := Trim(Copy(ARetorno[0], 27, 20));
    if Copy(ARetorno[1], 1, 1) = '1' then
      LBoleto.Cedente.CNPJCPF := Trim(Copy(ARetorno[1], 4, 14));
  end;

  if Trim(LBoleto.Cedente.CodigoCedente) <> Trim(Copy(ARetorno[0], 27, 20)) then
    raise EACBrBoleto.create(ACBrStr(format('O Código de cedente do arquivo %s não é o mesmo do componente %s.',[Copy(ARetorno[0], 27, 20),LBoleto.Cedente.CodigoCedente])));

  if Copy(ARetorno[1], 1, 1) = '1' then
  begin
    case StrToIntDef(Copy(ARetorno[1], 2, 2), 0) of
      01: LBoleto.Cedente.TipoInscricao := pFisica;
    else
      LBoleto.Cedente.TipoInscricao := pJuridica;
    end;
  end;

  LBoleto.ListadeBoletos.Clear;

  for Index := 1 to ARetorno.Count - 2 do
  begin
    LLinha := ARetorno[Index];

    if (Copy(LLinha, 1, 1) <> '1') then
      Continue;

    LTitulo := ACBrBanco.ACBrBoleto.CriarTituloNaLista;

    LTitulo.SeuNumero       := copy(LLinha, 38, 25);
    LTamanhoMaximoNossoNum := fpTamanhoMaximoNossoNum;
    if ACBrBanco.ACBrBoleto.LerNossoNumeroCompleto then
      fpTamanhoMaximoNossoNum := LTamanhoMaximoNossoNum + 1;
    LTitulo.NossoNumero     := DefineNossoNumeroRetorno(LLinha);
    fpTamanhoMaximoNossoNum := LTamanhoMaximoNossoNum;
    LTitulo.Carteira        := copy(LLinha, 83, 3);
    LTitulo.NumeroDocumento := copy(LLinha, 117, 10);

    LTitulo.OcorrenciaOriginal.Tipo := CodOcorrenciaToTipo(StrToIntDef(copy(LLinha, 109, 2), 0));

    if LTitulo.OcorrenciaOriginal.Tipo in [toRetornoRegistroRecusado,
      toRetornoBaixaRejeitada, toRetornoInstrucaoRejeitada] then
    begin
      LColunaMotivoRejeicao := 378; // posição da primeira rejeicao
      for LQtdeMotivosRejeicao := 1 to 4 do
      begin
        LCodMotivo := Copy(LLinha, LColunaMotivoRejeicao, 2);
        if (Trim(LCodMotivo) <> '') and (Trim(LCodMotivo) <> '00') then
        begin
          LTitulo.MotivoRejeicaoComando.Add(LCodMotivo);
          LTitulo.DescricaoMotivoRejeicaoComando.add(CodMotivoRejeicaoToDescricao(LTitulo.OcorrenciaOriginal.Tipo, LCodMotivo));
        end;
        LColunaMotivoRejeicao := LColunaMotivoRejeicao + 2; // incrementa 2 posicoes para próxima rejeicao
      end;
    end;

    LTitulo.DataOcorrencia := StringToDateTimeDef(Copy(LLinha, 111, 2)
       + '/'
       + Copy(LLinha, 113, 2)
       + '/'
       + Copy(LLinha, 115, 2), 0, 'DD/MM/YY');

    case StrToIntDef(Copy(LLinha, 174, 2), 0) of
      01: LTitulo.EspecieDoc := 'DM';
      02: LTitulo.EspecieDoc := 'NP';
      03: LTitulo.EspecieDoc := 'CH';
      04: LTitulo.EspecieDoc := 'LC';
      05: LTitulo.EspecieDoc := 'RC';
      08: LTitulo.EspecieDoc := 'AS';
      12: LTitulo.EspecieDoc := 'DS';
      31: LTitulo.EspecieDoc := 'CC';
      99: LTitulo.EspecieDoc := 'OUT';
    end;

    case StrToIntDef(copy(LLinha, 108, 1), 0) of
      1: LTitulo.CaracTitulo := tcSimples;
      2: LTitulo.CaracTitulo := tcVinculada;
      3: LTitulo.CaracTitulo := tcCaucionada;
      4: LTitulo.CaracTitulo := tcDescontada;
    end;

    if (StrToIntDef(Copy(LLinha, 147, 6), 0) <> 0) then
      LTitulo.Vencimento := StringToDateTimeDef(Copy(LLinha, 147, 2)
        + '/'
        + Copy(LLinha, 149, 2)
        + '/'
        + Copy(LLinha, 151, 2), 0, 'DD/MM/YY');

    LTitulo.ValorDocumento       := StrToFloatDef(Copy(LLinha, 153, 13), 0) / 100;
    LTitulo.ValorDespesaCobranca := StrToFloatDef(Copy(LLinha, 176, 13), 0) / 100;
    LTitulo.ValorIOF             := StrToFloatDef(Copy(LLinha, 215, 13), 0) / 100;
    LTitulo.ValorAbatimento      := StrToFloatDef(Copy(LLinha, 228, 13), 0) / 100;
    LTitulo.ValorDesconto        := StrToFloatDef(Copy(LLinha, 241, 13), 0) / 100;
    LTitulo.ValorRecebido        := StrToFloatDef(Copy(LLinha, 254, 13), 0) / 100;
    LTitulo.ValorMoraJuros       := StrToFloatDef(Copy(LLinha, 267, 13), 0) / 100;

    if (StrToIntDef(Copy(LLinha, 386, 6), 0) <> 0) then
      LTitulo.DataCredito := StringToDateTimeDef(Copy(LLinha, 386, 2)
        + '/'
        + Copy(LLinha, 388, 2)
        + '/'
        + Copy(LLinha, 390, 2), 0, 'DD/MM/YY');
  end;
end;

function TACBrBancoDelFinance.TipoOcorrenciaToDescricao(const TipoOcorrencia: TACBrTipoOcorrencia): String;
var
  CodOcorrencia: Integer;
begin
  Result := '';
  CodOcorrencia := StrToIntDef(TipoOcorrenciaToCod(TipoOcorrencia), 0);

  if (ACBrBanco.ACBrBoleto.LayoutRemessa = c240) then
  begin
    case CodOcorrencia of
      01: Result := '01-Entrada Confirmada na CIP';
      02: Result := '02-Entrada Confirmada';
      03: Result := '03-Entrada Rejeitada';
      04: Result := '04-Transferência de Carteira/Entrada';
      05: Result := '05-Transferência de Carteira/Baixa';
      06: Result := '06-Liquidação';
      07: Result := '07-Confirmação do Recebimento da Instrução de Desconto';
      08: Result := '08-Confirmação do Recebimento do Cancelamento do Desconto';
      09: Result := '09-Baixa';
      11: Result := '11-Títulos em Carteira (Em Ser)';
      12: Result := '12-Confirmação Recebimento Instrução de Abatimento';
      13: Result := '13-Confirmação Recebimento Instrução de Cancelamento Abatimento';
      14: Result := '14-Confirmação Recebimento Instrução Alteração de Vencimento';
      17: Result := '17-Liquidação Após Baixa ou Liquidação Título Não Registrado';
      19: Result := '19-Confirmação Recebimento Instrução de Protesto';
      20: Result := '20-Confirmação Recebimento Instrução de Sustação/Cancelamento de Protesto';
      23: Result := '23-Remessa a Cartório (Aponte em Cartório)';
      24: Result := '24-Retirada de Cartório e Manutenção em Carteira';
      25: Result := '25-Protestado e Baixado (Baixa por Ter Sido Protestado)';
      26: Result := '26-Instrução Rejeitada';
      27: Result := '27-Confirmação do Pedido de Alteração de Outros Dados';
      28: Result := '28-Débito de Tarifas/Custas';
      29: Result := '29-Ocorrências do Sacado';
      30: Result := '30-Alteração de Dados Rejeitada';
      61: Result := '61-Confirmação de Alteração do Valor Nominal do Título';
    end;
  end
  else
  begin
    case CodOcorrencia of
      01: Result := '01-Confirma Entrada Título na CIP';
      02: Result := '02-Entrada Confirmada';
      03: Result := '03-Entrada Rejeitada';
      05: Result := '05-Campo Livre Alterado';
      06: Result := '06-Liquidação Normal';
      08: Result := '08-Liquidação em Cartório';
      09: Result := '09-Baixa Automática';
      10: Result := '10-Baixa por ter sido liquidado';
      12: Result := '12-Confirma Abatimento';
      13: Result := '13-Abatimento Cancelado';
      14: Result := '14-Vencimento Alterado';
      15: Result := '15-Baixa Rejeitada';
      16: Result := '16-Instrução Rejeitada';
      19: Result := '19-Confirma Recebimento de Ordem de Protesto';
      20: Result := '20-Confirma Recebimento de Ordem de Sustação';
      22: Result := '22-Seu número alterado';
      23: Result := '23-Título enviado para cartório';
      24: Result := '24-Confirma recebimento de ordem de não protestar';
      28: Result := '28-Débito de Tarifas/Custas - Correspondentes';
      40: Result := '40-Tarifa de Entrada (debitada na Liquidação)';
      43: Result := '43-Baixado por ter sido protestado';
      96: Result := '96-Tarifa Sobre Instruções - Mês anterior';
      97: Result := '97-Tarifa Sobre Baixas - Mês Anterior';
      98: Result := '98-Tarifa Sobre Entradas - Mês Anterior';
      99: Result := '99-Tarifa Sobre Instruções de Protesto/Sustação - Mês Anterior';
    end;
  end;

  Result := ACBrSTr(Result);
end;

function TACBrBancoDelFinance.CodOcorrenciaToTipo(const CodOcorrencia: Integer): TACBrTipoOcorrencia;
begin
  Result := toTipoOcorrenciaNenhum;

  if (ACBrBanco.ACBrBoleto.LayoutRemessa = c240) then
  begin
    case CodOcorrencia of
      01: Result := toRetornoEntradaConfirmadaNaCip;
      02: Result := toRetornoRegistroConfirmado;
      03: Result := toRetornoRegistroRecusado;
      04: Result := toRetornoTransferenciaCarteiraEntrada;
      05: Result := toRetornoTransferenciaCarteiraBaixa;
      06: Result := toRetornoLiquidado;
      07: Result := toRetornoRecebimentoInstrucaoConcederDesconto;
      08: Result := toRetornoRecebimentoInstrucaoCancelarDesconto;
      09: Result := toRetornoBaixaAutomatica;
      11: Result := toRetornoTituloEmSer;
      12: Result := toRetornoAbatimentoConcedido;
      13: Result := toRetornoAbatimentoCancelado;
      14: Result := toRetornoVencimentoAlterado;
      17: Result := toRetornoLiquidadoAposBaixaOuNaoRegistro;
      19: Result := toRetornoRecebimentoInstrucaoProtestar;
      20: Result := toRetornoRecebimentoInstrucaoSustarProtesto;
      23: Result := toRetornoEntradaEmCartorio;
      24: Result := toRetornoRetiradoDeCartorio;
      25: Result := toRetornoBaixaPorProtesto;
      26: Result := toRetornoInstrucaoRejeitada;
      27: Result := toRetornoRecebimentoInstrucaoAlterarDados;
      28: Result := toRetornoDebitoTarifas;
      29: Result := toRetornoOcorrenciasDoSacado;
      30: Result := toRetornoAlteracaoDadosRejeitados;
      61: Result := toRetornoConfirmacaoAlteracaoValorNominal;
    end;
  end
  else
  begin
    case CodOcorrencia of
      01: Result := toRetornoEntradaConfirmadaNaCip;
      02: Result := toRetornoRegistroConfirmado;
      03: Result := toRetornoRegistroRecusado;
      05: Result := toRetornoAlteracaoUsoCedente;
      06: Result := toRetornoLiquidado;
      08: Result := toRetornoLiquidadoEmCartorio;
      09: Result := toRetornoBaixaAutomatica;
      10: Result := toRetornoBaixaPorTerSidoLiquidado;
      12: Result := toRetornoAbatimentoConcedido;
      13: Result := toRetornoAbatimentoCancelado;
      14: Result := toRetornoVencimentoAlterado;
      15: Result := toRetornoBaixaRejeitada;
      16: Result := toRetornoInstrucaoRejeitada;
      19: Result := toRetornoRecebimentoInstrucaoProtestar;
      20: Result := toRetornoRecebimentoInstrucaoSustarProtesto;
      22: Result := toRetornoAlteracaoSeuNumero;
      23: Result := toRetornoEncaminhadoACartorio;
      24: Result := toRetornoRecebimentoInstrucaoNaoProtestar;
      28: Result := toRetornoDebitoTarifas;
      40: Result := toRetornoTarifaOcorrencias;
      43: Result := toRetornoBaixaPorProtesto;
      96: Result := toRetornoDebitoMensalTarifasOutrasInstrucoes;
      97: Result := toRetornoTarifaMensalBaixasCarteira;
      98: Result := toRetornoTarifaMensalRefEntradasBancosCorrespCarteira;
      99: Result := toRetornoDebitoMensalTarifasProtestos;
    end;
  end;
end;

function TACBrBancoDelFinance.TipoOcorrenciaToCod(const TipoOcorrencia: TACBrTipoOcorrencia): String;
begin
  Result := '';

  if (ACBrBanco.ACBrBoleto.LayoutRemessa = c240) then
  begin
    case TipoOcorrencia of
      toRetornoEntradaConfirmadaNaCip               : Result := '01';
      toRetornoRegistroConfirmado                   : Result := '02';
      toRetornoRegistroRecusado                     : Result := '03';
      toRetornoTransferenciaCarteiraEntrada         : Result := '04';
      toRetornoTransferenciaCarteiraBaixa           : Result := '05';
      toRetornoLiquidado                            : Result := '06';
      toRetornoRecebimentoInstrucaoConcederDesconto : Result := '07';
      toRetornoRecebimentoInstrucaoCancelarDesconto : Result := '08';
      toRetornoBaixaAutomatica                      : Result := '09';
      toRetornoTituloEmSer                          : Result := '11';
      toRetornoAbatimentoConcedido                  : Result := '12';
      toRetornoAbatimentoCancelado                  : Result := '13';
      toRetornoVencimentoAlterado                   : Result := '14';
      toRetornoLiquidadoAposBaixaOuNaoRegistro      : Result := '17';
      toRetornoRecebimentoInstrucaoProtestar        : Result := '19';
      toRetornoRecebimentoInstrucaoSustarProtesto   : Result := '20';
      toRetornoEntradaEmCartorio                    : Result := '23';
      toRetornoRetiradoDeCartorio                   : Result := '24';
      toRetornoBaixaPorProtesto                     : Result := '25';
      toRetornoInstrucaoRejeitada                   : Result := '26';
      toRetornoRecebimentoInstrucaoAlterarDados     : Result := '27';
      toRetornoDebitoTarifas                        : Result := '28';
      toRetornoOcorrenciasDoSacado                  : Result := '29';
      toRetornoAlteracaoDadosRejeitados             : Result := '30';
      toRetornoConfirmacaoAlteracaoValorNominal     : Result := '61';
    end;
  end
  else
  begin
    case TipoOcorrencia of
      toRetornoEntradaConfirmadaNaCip                       : Result := '01';
      toRetornoRegistroConfirmado                           : Result := '02';
      toRetornoRegistroRecusado                             : Result := '03';
      toRetornoAlteracaoUsoCedente                          : Result := '05';
      toRetornoLiquidado                                    : Result := '06';
      toRetornoLiquidadoEmCartorio                          : Result := '08';
      toRetornoBaixaAutomatica                              : Result := '09';
      toRetornoBaixaPorTerSidoLiquidado                     : Result := '10';
      toRetornoAbatimentoConcedido                          : Result := '12';
      toRetornoAbatimentoCancelado                          : Result := '13';
      toRetornoVencimentoAlterado                           : Result := '14';
      toRetornoBaixaRejeitada                               : Result := '15';
      toRetornoInstrucaoRejeitada                           : Result := '16';
      toRetornoRecebimentoInstrucaoProtestar                : Result := '19';
      toRetornoRecebimentoInstrucaoSustarProtesto           : Result := '20';
      toRetornoAlteracaoSeuNumero                           : Result := '22';
      toRetornoEncaminhadoACartorio                         : Result := '23';
      toRetornoRecebimentoInstrucaoNaoProtestar             : Result := '24';
      toRetornoDebitoTarifas                                : Result := '28';
      toRetornoTarifaOcorrencias                            : Result := '40';
      toRetornoBaixaPorProtesto                             : Result := '43';
      toRetornoDebitoMensalTarifasOutrasInstrucoes          : Result := '96';
      toRetornoTarifaMensalBaixasCarteira                   : Result := '97';
      toRetornoTarifaMensalRefEntradasBancosCorrespCarteira : Result := '98';
      toRetornoDebitoMensalTarifasProtestos                 : Result := '99';
    end;
  end;
end;

function TACBrBancoDelFinance.CodMotivoRejeicaoToDescricao(const TipoOcorrencia: TACBrTipoOcorrencia; const CodMotivo: String): String;
var
  vlCodOcorrencia: string;
begin
  Result := '';
  vlCodOcorrencia := TipoOcorrenciaToCod(TipoOcorrencia);

  if (ACBrBanco.ACBrBoleto.LayoutRemessa = c240) then
  begin
    if (vlCodOcorrencia = '02') or    //Entrada Confirmada
      (vlCodOcorrencia = '03') or     //Entrada Rejeitada
      (vlCodOcorrencia = '26') or     //Instrução Rejeitada
      (vlCodOcorrencia = '30') then   //Alteração de Dados Rejeitada
    begin
      if CodMotivo = '01' then
        Result := 'BANCO INVÁLIDO'
      else if CodMotivo = '02' then
        Result := 'CÓDIGO DO REGISTRO DETALHE INVÁLIDO'
      else if CodMotivo = '03' then
        Result := 'CÓDIGO DO SEGMENTO INVÁLIDO'
      else if CodMotivo = '04' then
        Result := 'CÓDIGO DO MOVIMENTO NAO PERMITIDO PARA CARTEIRA'
      else if CodMotivo = '05' then
        Result := 'CÓDIGO DE MOVIMENTO INVÁLIDO'
      else if CodMotivo = '06' then
        Result := 'TIPO/NÚMERO DE INSCRIÇÃO DO CEDENTE INVÁLIDO'
      else if CodMotivo = '07' then
        Result := 'AGÊNCIA/CONTA/DV INVÁLIDO'
      else if CodMotivo = '08' then
        Result := 'NOSSO NÚMERO INVÁLIDO/DV INVÁLIDO'
      else if CodMotivo = '09' then
        Result := 'NOSSO NÚMERO DUPLICADO'
      else if CodMotivo = '10' then
        Result := 'CARTEIRA INVÁLIDA'
      else if CodMotivo = '11' then
        Result := 'FORMA DE CADASTRAMENTO DO TÍTULO INVÁLIDA'
      else if CodMotivo = '12' then
        Result := 'TIPO DE DOCUMENTO INVÁLIDO'
      else if CodMotivo = '13' then
        Result := 'IDENTIFICAÇÃO DA EMISSÃO DO BLOQUETO INVÁLIDA'
      else if CodMotivo = '14' then
        Result := 'IDENTIFICAÇÃO DA DISTRIBUIÇÃO DO BLOQUETO INVÁLIDA'
      else if CodMotivo = '15' then
        Result := 'CARACTERÍSTICAS DA COBRANÇA INCOMPATÍVEIS'
      else if CodMotivo = '16' then
        Result := 'DATA DE VENCIMENTO INVÁLIDA OU IGUAL A ATUAL'
      else if CodMotivo = '17' then
        Result := 'DATA DE VENCIMENTO INVÁLIDA'
      else if CodMotivo = '18' then
        Result := 'VENCIMENTO FORA DO PRAZO DE OPERAÇÃO'
      else if CodMotivo = '19' then
        Result := 'TÍTULO A CARGO DE BANCOS E VENCTO < XX DIAS'
      else if CodMotivo = '20' then
        Result := 'VALOR DO TÍTULO INVÁLIDO'
      else if CodMotivo = '21' then
        Result := 'ESPÉCIE DO TÍTULO INVÁLIDA'
      else if CodMotivo = '22' then
        Result := 'ESPÉCIE NAO PERMITIDA PARA A CARTEIRA'
      else if CodMotivo = '23' then
        Result := 'ACEITE INVÁLIDO'
      else if CodMotivo = '24' then
        Result := 'DATA DE EMISSÃO INVÁLIDA'
      else if CodMotivo = '25' then
        Result := 'DATA DE EMISSÃO POSTERIOR A DATA DE ENTRADA'
      else if CodMotivo = '26' then
        Result := 'CÓDIGO DE JUROS DE MORA INVÁLIDO'
      else if CodMotivo = '27' then
        Result := 'VALOR/TAXA DE JUROS DE MORA INVÁLIDO'
      else if CodMotivo = '28' then
        Result := 'CÓDIGO DO DESCONTO INVÁLIDO'
      else if CodMotivo = '29' then
        Result := 'VALOR DESCONTO MAIOR OU IGUAL AO VALOR DO TÍTULO'
      else if CodMotivo = '30' then
        Result := 'DESCONTO A CONCEDER NÃO CONFERE'
      else if CodMotivo = '31' then
        Result := 'CONCESSÃO DE DESCONTO - JÁ EXISTE DESCTO ANTERIOR'
      else if CodMotivo = '32' then
        Result := 'VALOR DE IOF INVÁLIDO'
      else if CodMotivo = '33' then
        Result := 'VALOR DE ABATIMENTO INVÁLIDO'
      else if CodMotivo = '34' then
        Result := 'VALOR DE ABTO MAIOR OU IGUAL AO VALOR DO TÍTULO'
      else if CodMotivo = '35' then
        Result := 'ABATIMENTO A CONCEDER NÃO CONFERE'
      else if CodMotivo = '36' then
        Result := 'CONCESSÃO DE ABTO - JÁ EXISTE ABTO ANTERIOR'
      else if CodMotivo = '37' then
        Result := 'CÓDIGO PARA PROTESTO INVÁLIDO'
      else if CodMotivo = '38' then
        Result := 'PRAZO PARA PROTESTO INVÁLIDO'
      else if CodMotivo = '39' then
        Result := 'PEDIDO DE PROTESTO NÃO PERMITIDO PARA O TÍTULO'
      else if CodMotivo = '40' then
        Result := 'TÍTULO COM ORDEM DE PROTESTO EMITIDA'
      else if CodMotivo = '41' then
        Result := 'PEDIDO DE CANCEL/SUSTAÇÃO P/ TÍTULO SEM INSTRUÇÃO'
      else if CodMotivo = '42' then
        Result := 'CÓDIGO PARA BAIXA/DEVOLUÇÃO INVÁLIDO'
      else if CodMotivo = '43' then
        Result := 'PRAZO PARA BAIXA/DEVOLUÇÃO INVÁLIDO'
      else if CodMotivo = '44' then
        Result := 'CÓDIGO DA MOEDA INVÁLIDO'
      else if CodMotivo = '45' then
        Result := 'NOME DO SACADO NÃO INFORMADO'
      else if CodMotivo = '46' then
        Result := 'TIPO/NÚMERO DE INSCRIÇÃO DO SACADO INVÁLIDOS'
      else if CodMotivo = '47' then
        Result := 'ENDEREÇO DO SACADO NÃO INFORMADO (TODO BRANCO)'
      else if CodMotivo = '48' then
        Result := 'CEP INVÁLIDO'
      else if CodMotivo = '49' then
        Result := 'CEP SEM PRAÇA DE COBRANÇA (NÃO LOCALIZADO)'
      else if CodMotivo = '50' then
        Result := 'CEP REFERENTE A UM BANCO CORRESPONDENTE'
      else if CodMotivo = '51' then
        Result := 'CEP INCOMPATÍVEL COM A UNIDADE DA FEDERAÇÃO'
      else if CodMotivo = '52' then
        Result := 'UNIDADE DA FEDERAÇÃO INVÁLIDA'
      else if CodMotivo = '53' then
        Result := 'TIPO/NÚMERO DE INSCRIÇÃO SACADOR/AVALISTA INVÁLIDO'
      else if CodMotivo = '54' then
        Result := 'SACADOR/AVALISTA NÃO INFORMADO'
      else if CodMotivo = '55' then
        Result := 'NOSSO NÚMERO NO BANCO CORRESPONDENTE NÃO INFORMADO'
      else if CodMotivo = '56' then
        Result := 'CÓDIGO DO BANCO CORRESPONDENTE INVÁLIDO'
      else if CodMotivo = '57' then
        Result := 'CÓDIGO DA MULTA INVÁLIDO'
      else if CodMotivo = '58' then
        Result := 'DATA DA MULTA INVÁLIDA'
      else if CodMotivo = '59' then
        Result := 'VALOR/PERCENTUAL DA MULTA INVÁLIDO'
      else if CodMotivo = '60' then
        Result := 'MOVIMENTO PARA TÍTULO NÃO CADASTRADO'
      else if CodMotivo = '61' then
        Result := 'ALTERAÇÃO DA AGÊNCIA COBRADORA/DV INVÁLIDA'
      else if CodMotivo = '62' then
        Result := 'TIPO DE IMPRESSÃO INVÁLIDO'
      else if CodMotivo = '63' then
        Result := 'ENTRADA PARA TÍTULO JÁ CADASTRADO'
      else if CodMotivo = '64' then
        Result := 'NÚMERO DA LINHA INVÁLIDO'
      else if CodMotivo = '65' then
        Result := 'CÓDIGO DO BANCO PARA DÉBITO INVÁLIDO'
      else if CodMotivo = '66' then
        Result := 'AGÊNCIA/CONTA/DV PARA DÉBITO INVÁLIDO'
      else if CodMotivo = '67' then
        Result := 'DADOS DÉB. INCOMPATÍVEL COM A IDENT. EMIS. BLOQ.'
      else if CodMotivo = '68' then
        Result := 'DÉBITO AUTOMÁTICO AGENDADO'
      else if CodMotivo = '69' then
        Result := 'DÉBITO NÃO AGENDADO - ERRO NOS DADOS DA REMESSA'
      else if CodMotivo = '70' then
        Result := 'DÉBITO NÃO AGEND.- SAC NÃO CONSTA CAD. AUTORIZANTE'
      else if CodMotivo = '71' then
        Result := 'DÉBITO NÃO AGEND.- CEDENTE NÃO AUTORIZ PELO SACADO'
      else if CodMotivo = '72' then
        Result := 'DÉBITO NÃO AGEND.-CED. NÃO PARTIC. MODAL. DEB. AUT'
      else if CodMotivo = '73' then
        Result := 'DÉBITO NÃO AGEND.- CÓD. MOEDA DIFERENTE DE REAL'
      else if CodMotivo = '74' then
        Result := 'DÉBITO NÃO AGENDADO - DATA VENCIMENTO INVÁLIDA'
      else if CodMotivo = '75' then
        Result := 'DÉBITO NÃO AGEND., CONF. SEU PED., TIT. NÃO REGIST'
      else if CodMotivo = '76' then
        Result := 'DÉBITO NÃO AGEND., TIPO/NUM. INSCR. DEBITADO INVÁL'
      else if CodMotivo = '78' then
        Result := 'DATA INF. OU IGUAL AO VENC. PARA DÉBITO AUTOMATICO'
      else if CodMotivo = '79' then
        Result := 'DATA JUROS DE MORA INVÁLIDO'
      else if CodMotivo = '80' then
        Result := 'DATA DESCONTO INVÁLIDA'
      else if CodMotivo = '81' then
        Result := 'TENTATIVAS DE DÉBITO ESGOTADAS - BAIXADO'
      else if CodMotivo = '82' then
        Result := 'TENTATIVAS DE DÉBITO ESGOTADAS - PENDENTE'
      else if CodMotivo = '83' then
        Result := 'LIMITE EXCEDIDO'
      else if CodMotivo = '84' then
        Result := 'NÚMERO AUTORIZAÇÃO INEXISTENTE'
      else if CodMotivo = '85' then
        Result := 'TÍTULO COM PAGAMENTO VINCULADO'
      else if CodMotivo = '86' then
        Result := 'SEU NÚMERO INVÁLIDO (TODO BRANCO)'
      else if CodMotivo = '87' then
        Result := 'EXCEDE PRAZO MÁXIMO ENTRE EMISSÃO E VENCTO'
      else if CodMotivo = 'A4' then
        Result := 'TÍTULO DDA/TÍTULO EM ONDA EM PRODUÇÃO'
      else if CodMotivo = 'AA' then
        Result := 'SERVIÇO DE COBRANÇA INVÁLIDO'
      else if CodMotivo = 'AB' then
        Result := 'SERVIÇO DE "0" OU "5" E BANCO COBRADOR <> ZEROS'
      else if CodMotivo = 'AC' then
        Result := 'VALOR. DESC + VALOR. ABTO. > VALOR. TITULO'
      else if CodMotivo = 'AD' then
        Result := 'TÍTULO PAGO OU BAIXADO OU PROTESTADO'
      else if CodMotivo = 'AE' then
        Result := 'TÍTULO NÃO POSSUI ABATIMENTO'
      else if CodMotivo = 'AF' then
        Result := 'MOVIMENTO NÃO PERMITIDO P/ A CARTEIRA DE DESCONTO'
      else if CodMotivo = 'AG' then
        Result := 'MOV. NÃO PERMITIDO P/ TIT. A VISTA/CONTRA APRES.'
      else if CodMotivo = 'AH' then
        Result := 'CANCELAMENTO DE VALORES INVÁLIDOS'
      else if CodMotivo = 'AI' then
        Result := 'NOSSA CARTEIRA INVÁLIDA'
      else if CodMotivo = 'AJ' then
        Result := 'MODALIDADE COM BANCOS CORRESPONDENTES INVÁLIDA'
      else if CodMotivo = 'AK' then
        Result := 'TÍTULO PERTENCE A OUTRO CLIENTE'
      else if CodMotivo = 'AL' then
        Result := 'SACADO IMPEDIDO DE ENTRAR'
      else if CodMotivo = 'AN' then
        Result := 'SACADO ISENTO DE PROTESTO E TENTATIVA DE PROTESTO'
      else if CodMotivo = 'AO' then
        Result := 'SACADO INVÁLIDO, ACEITO COM RESTRIÇÕES'
      else if CodMotivo = 'AP' then
        Result := 'NOSSO NÚMERO BANCOS FORA DA FAIXA OU NÃO INFORMADO'
      else if CodMotivo = 'AQ' then
        Result := 'TÍTULO DEVE ESTAR EM ABERTO SEM PROTESTO EFETIVADO'
      else if CodMotivo = 'AR' then
        Result := 'ENTRADA REJEITADA. REPRESAMENTO REPROVADO'
      else if CodMotivo = 'AT' then
        Result := 'INSTRUÇÃO REJEITADA. REPRESAMENTO REPROVADO'
      else if CodMotivo = 'AS' then
        Result := 'VALOR PAGO INVÁLIDO'
      else if CodMotivo = 'AU' then
        Result := 'NOSSO NÚMERO FORA DA FAIXA CEDIDA AO CLIENTE'
      else if CodMotivo = 'AV' then
        Result := 'DATA DA OCORRÊNCIA INVÁLIDA'
      else if CodMotivo = 'AX' then
        Result := 'VALOR DA TARIFA DE COBRANÇA INVÁLIDA'
      else if CodMotivo = 'AY' then
        Result := 'TÍTULO EM PAGAMENTO PARCIAL'
      else if CodMotivo = 'AZ' then
        Result := 'TÍTULO EM ABERTO E VENCIDO PARA ACATAR PROTESTO'
      else if CodMotivo = 'BA' then
        Result := 'SEU NÚMERO DUPLICADO'
      else if CodMotivo = 'BB' then
        Result := 'BANCO CORRESP RECEBEDOR NÃO É O COBRADOR ATUAL.'
      else if CodMotivo = 'BC' then
        Result := 'TÍTULO DEVE ESTAR EM CARTÓRIO PARA BAIXAR.'
      else if CodMotivo = 'BD' then
        Result := 'ANÁLISE GERENCIAL-SACADO INVÁLIDO P/OPERAÇÃO CRED.'
      else if CodMotivo = 'BE' then
        Result := 'ANÁLISE GERENCIAL-SACADO DIFERE DO EXIGIDO'
      else if CodMotivo = 'BF' then
        Result := 'ANÁLISE GERENCIAL-VENCTO EXCEDE VENCTO DA OPCRED'
      else if CodMotivo = 'BG' then
        Result := 'ANÁLISE GERENCIAL-SACADO COM BAIXA LIQUIDEZ'
      else if CodMotivo = 'BH' then
        Result := 'ANÁLISE GERENCIAL-SACADO EXCEDE CONCENTRAÇÃO'
      else if CodMotivo = 'BI' then
        Result := 'NÃO FOI POSSÍVEL O REPASSE DE TARIFAS'
      else if CodMotivo = 'BJ' then
        Result := 'CÓDIGO DE MOVIMENTO INVÁLIDO'
      else if CodMotivo = 'BK' then
        Result := 'SEU NÚMERO INVÁLIDO (EM BRANCO)'
      else if CodMotivo = 'BL' then
        Result := 'DATA DE VENCIMENTO INVÁLIDA OU IGUAL A ATUAL'
      else if CodMotivo = 'BM' then
        Result := 'DATA DE EMISSÃO INVÁLIDA'
      else if CodMotivo = 'BN' then
        Result := 'DATA DE VENCIMENTO INVÁLIDA'
      else if CodMotivo = 'BO' then
        Result := 'VALOR DO TÍTULO INVÁLIDO'
      else if CodMotivo = 'BP' then
        Result := 'DATA DE EMISSÃO POSTERIOR A DATA DE ENTRADA'
      else if CodMotivo = 'BQ' then
        Result := 'ACEITE INVÁLIDO'
      else if CodMotivo = 'BR' then
        Result := 'VALOR/TAXA DE JUROS DE MORA INVÁLIDO'
      else if CodMotivo = 'BS' then
        Result := 'VALOR DE ABATIMENTO INVÁLIDO'
      else if CodMotivo = 'BT' then
        Result := 'VALOR DE ABTO MAIOR OU IGUAL AO VALOR DO TÍTULO'
      else if CodMotivo = 'BU' then
        Result := 'DESCONTO A CONCEDER NÃO CONFERE'
      else if CodMotivo = 'BV' then
        Result := 'VALOR. DESC + VALOR. ABTO > VALOR. TITULO'
      else if CodMotivo = 'BW' then
        Result := 'TIPO/NUMERO DE INSCRIÇÃO DO SACADO INVÁLIDO'
      else if CodMotivo = 'BX' then
        Result := 'VALOR DE IOF INVÁLIDO'
      else if CodMotivo = 'BY' then
        Result := 'NOME DO SACADO NÃO INFORMADO'
      else if CodMotivo = 'BZ' then
        Result := 'ENDEREÇO DO SACADO NÃO INFORMADO (TODO BRANCO)'
      else if CodMotivo = 'CA' then
        Result := 'CEP INVÁLIDO'
      else if CodMotivo = 'CB' then
        Result := 'TÍTULO POSSUI PROTESTO EFETIVADO/A EFETIVAR HOJE'
      else if CodMotivo = 'CC' then
        Result := 'VALOR DE IOF INCOMPATÍVEL COM A ESPÉCIE DOCUMENTO'
      else if CodMotivo = 'CD' then
        Result := 'EFETIVAÇÃO DE PROTESTO SEM AGENDA VÁLIDA'
      else if CodMotivo = 'CE' then
        Result := 'TÍTULO NÃO ACEITO - PESSOA FÍSICA'
      else if CodMotivo = 'CF' then
        Result := 'EXCEDE PRAZO MAX DA ENTRADA AO VENCIMENTO'
      else if CodMotivo = 'CG' then
        Result := 'TÍTULO NÃO ACEITO - POR ANÁLISE GERENCIAL'
      else if CodMotivo = 'CH' then
        Result := 'TÍTULO EM ESPERA - EM ANÁLISE PELO BANCO'
      else if CodMotivo = 'CI' then
        Result := 'ENTRADA NÃO PERMITIDA PARA PRODUTOS DE CESSÃO'
      else if CodMotivo = 'CJ' then
        Result := 'ANÁLISE GERENCIAL-VENCTO DO TITULO ABAIXO PRZCURTO'
      else if CodMotivo = 'CK' then
        Result := 'ANÁLISE GERENCIAL-VENCTO DO TITULO ACIMA PRZLONGO'
      else if CodMotivo = 'CL' then
        Result := 'CÓDIGO DA TARIFA INVÁLIDO PARA O PRODUTO'
      else if CodMotivo = 'CM' then
        Result := 'CÓDIGO DA TARIFA NÃO CONCORDA COM O VALOR INFORMADO'
      else if CodMotivo = 'CN' then
        Result := 'VALOR DA TARIFA INVÁLIDO'
      else if CodMotivo = 'CO' then
        Result := 'VALOR DA TARIFA É MAIOR OU IGUAL AO VALOR NOMINAL.'
      else if CodMotivo = 'CP' then
        Result := 'VALOR DA TARIFA ESTÁ ZERADO.'
      else if CodMotivo = 'CQ' then
        Result := 'VALOR DA TARIFA DEVE SER ZERO.'
      else if CodMotivo = 'CR' then
        Result := 'PRODUTO NÃO PERMITE TARIFA EMBUTIDA.'
      else if CodMotivo = 'CS' then
        Result := 'TITULO REJEITADO PELA CHECAGEM DE DUPLICATAS'
      else if CodMotivo = 'CT' then
        Result := 'TÍTULO JÁ BAIXADO'
      else if CodMotivo = 'CW' then
        Result := 'TÍTULO JÁ TRANSFERIDO'
      else if CodMotivo = 'DA' then
        Result := 'ANÁLISE GERENCIAL - TD COM LIMITE CANCELADO'
      else if CodMotivo = 'DB' then
        Result := 'ANÁLISE GERENCIAL - TD COM LIMITE VENCIDO'
      else if CodMotivo = 'DC' then
        Result := 'ANÁLISE GERENCIAL - CEDENTE COM LIMITE CANCELADO'
      else if CodMotivo = 'DD' then
        Result := 'ANÁLISE GERENCIAL - CED-SAC COM LIMITE CANCELADO'
      else if CodMotivo = 'DE' then
        Result := 'ANÁLISE GERENCIAL - APONTAMENTO NO SERASA'
      else if CodMotivo = 'DF' then
        Result := 'SACADO NÃO PODE SER PROCESSADO PARCIALMENTE'
      else if CodMotivo = 'DG' then
        Result := 'ENDEREÇO SACADOR/AVALISTA NÃO INFORMADO'
      else if CodMotivo = 'DH' then
        Result := 'CEP DO SACADOR/AVALISTA NÃO INFORMADO'
      else if CodMotivo = 'DI' then
        Result := 'CIDADE DO SACADOR/AVALISTA NÃO INFORMADO'
      else if CodMotivo = 'DJ' then
        Result := 'ESTADO DO SACADOR/AVALISTA INVÁLIDO OU N INFORMADO'
      else if CodMotivo = 'DK' then
        Result := 'SOMATÓRIO DE HONORÁRIOS EXCEDE O PERMITIDO'
      else if CodMotivo = 'DL' then
        Result := 'VALOR DO TÍTULO NÃO CONFERE COM AS PARCELAS'
      else if CodMotivo = 'DM' then
        Result := 'CLIENTE SEM CÓDIGO DE FLASH CADASTRADO NO COBRADOR'
      else if CodMotivo = 'DN' then
        Result := 'TÍTULO DESCONTADO COM PRAZO ZERO- RECUSADO'
      else if CodMotivo = 'DO' then
        Result := 'TÍTULO EM PREJUÍZO'
      else if CodMotivo = 'DP' then
        Result := 'DATA DEREFERÊNCIA MENOR QUE DATA DE EMISSÃO DO TÍTULO'
      else if CodMotivo = 'DT' then
        Result := 'NOSSO NUMERO DO CORRESP NÃO DEVE SER INFORMADO'
      else if CodMotivo = 'EB' then
        Result := 'HSBC NÃO ACEITA ENDEREÇO SACADO COM MAIS DE 38 CARACTERES'
      else if CodMotivo = 'EC' then
        Result := 'NB: TITULO NÃO ESTÁ ABERTO!'
      else if CodMotivo = 'ED' then
        Result := 'NB: INSTRUÇÃO NÃO PERMITIDA PARA DESCONTO'
      else if CodMotivo = 'EE' then
        Result := 'NB: DATA VENCTO IGUAL A ANTERIOR'
      else if CodMotivo = 'EF' then
        Result := 'NB: DATA VENCTO MENOR QUE DATA DE HOJE'
      else if CodMotivo = 'EG' then
        Result := 'NB: TITULO NÃO POSSUI ABATIMENTO'
      else if CodMotivo = 'EH' then
        Result := 'NB: VALOR ABATIMENTO MAIOR IGUAL VALOR NOMINAL'
      else if CodMotivo = 'EI' then
        Result := 'NB: DESCONTO NÃO ENCONTRADO PARA CANCELAMENTO'
      else if CodMotivo = 'EJ' then
        Result := 'NB: TITULO VENCIDO!'
      else if CodMotivo = 'EK' then
        Result := 'NB: TITULO JÁ POSSUI 3 DESCONTOS!'
      else if CodMotivo = 'EL' then
        Result := 'NB: OUTRO DESCONTO NÃO PERMITIDO PARA O TÍTULO'
      else if CodMotivo = 'EM' then
        Result := 'NB: VALOR DESCTO MAIOR IGUAL VALOR NOMINAL!'
      else if CodMotivo = 'EN' then
        Result := 'NB: PERCENTUAL DE DESCONTO MAIOR QUE 100%'
      else if CodMotivo = 'EO' then
        Result := 'NB: TÍTULO JÁ POSSUI AGENDA EM ABERTO'
      else if CodMotivo = 'EP' then
        Result := 'NB: TITULO POSSUI AGENDA DE DEVOLUÇÃO'
      else if CodMotivo = 'EQ' then
        Result := 'NB: SACADO DO TÍTULO IMPEDIDO DE PROTESTO'
      else if CodMotivo = 'ER' then
        Result := 'NB: TITULO NÃO POSSUI UMA AGENDA DE CARTÓRIO'
      else if CodMotivo = 'G1' then
        Result := 'ENDEREÇO DO SACADOR INCOMPLETO ( LEI 12.039)'
      else if CodMotivo = 'G2' then
        Result := 'SACADOR IMPEDIDO DE MOVIMENTAR'
      else if CodMotivo = 'G3' then
        Result := 'CONCENTRAÇÃO DE CEP NÃO PERMITIDA'
      else if CodMotivo = 'G4' then
        Result := 'VALOR DO TÍTULO NÃO PERMITIDO'
      else if CodMotivo = 'G5' then
        Result := 'TITULO NÃO ATRASADO MAIS QUE 60 DIAS'
      else if CodMotivo = 'HA' then
        Result := 'SERVIÇO E MODALIDADE INCOMPATÍVEIS'
      else if CodMotivo = 'HB' then
        Result := 'INCONSISTÊNCIAS ENTRE REGISTROS TÍTULO E SACADOR'
      else if CodMotivo = 'HC' then
        Result := 'OCORRÊNCIA NÃO DISPONÍVEL'
      else if CodMotivo = 'HD' then
        Result := 'TÍTULO COM ACEITE'
      else if CodMotivo = 'HE' then
        Result := 'EXISTE REMESSA OU BORDERÔ ANTERIOR PARA A OPERAÇÃO'
      else if CodMotivo = 'HF' then
        Result := 'BAIXA LIQUIDEZ DO SACADO'
      else if CodMotivo = 'HG' then
        Result := 'SACADO INFORMOU QUE NÃO PAGA BOLETOS'
      else if CodMotivo = 'HH' then
        Result := 'SACADO NÃO CONFIRMOU A NOTA FISCAL'
      else if CodMotivo = 'HI' then
        Result := 'CHECAGEM PRÉVIA NÃO EFETUADA'
      else if CodMotivo = 'HJ' then
        Result := 'SACADO DESCONHECE COMPRA E NOTA FISCAL'
      else if CodMotivo = 'HK' then
        Result := 'COMPRA E NOTA FISCAL CANCELADAS PELO SACADO'
      else if CodMotivo = 'HL' then
        Result := 'CONCENTRAÇÃO ALÉM DO PERMITIDO P/ÁREA DE CRÉDITO'
      else if CodMotivo = 'HM' then
        Result := 'VENCIMENTO ACIMA DO PERMITIDO P/ÁREA DE CRÉDITO'
      else if CodMotivo = 'HN' then
        Result := 'EXCEDE O PRAZO LIMITE DA OPERAÇÃO'
      else if CodMotivo = 'IA' then
        Result := 'RECUSADO, POIS EXISTEM OUTRAS RECUSAS NA REMESSA.'
      else if CodMotivo = 'IB' then
        Result := 'TIPO PESSOA DO SACADO <> CLIENTE CONVENIADO.'
      else if CodMotivo = 'IC' then
        Result := 'CNPJ DO SACADO <> CNPJ DO CLIENTE CONVENIADO.'
      else if CodMotivo = 'ID' then
        Result := 'CPF DO SACADO <> CPF DO SACADO CONVENIADO.'
      else if CodMotivo = 'IE' then
        Result := 'CONTA ESPECIAL-OPER. ORIGEM/DESTINO INVÁLIDA'
      else if CodMotivo = 'IF' then
        Result := 'NÃO FOI POSSIVEL EFETUAR A TRANSFERÊNCIA'
      else if CodMotivo = 'IG' then
        Result := 'CADASTRO DO CEDENTE EM MANUTENÇÃO'
      else if CodMotivo = 'IH' then
        Result := 'TÍTULO NÃO ESTÁ EM CARTÓRIO'
      else if CodMotivo = 'IM' then
        Result := 'INSTRUÇÃO DUPLICADA'
      else if CodMotivo = 'IN' then
        Result := 'QUANTIDADE DE PAGAMENTOS PARCIAIS INVÁLIDA'
      else if CodMotivo = 'IO' then
        Result := 'IDENTIFICAÇÃO DO TIPO DE PAGAMENTO INVÁLIDA'
      else if CodMotivo = 'IP' then
        Result := 'TIPO DE PAGAMENTO (MÍNIMO) INVÁLIDO'
      else if CodMotivo = 'IQ' then
        Result := 'VALOR/PERC (MÍNIMO) DO TIPO DE PAGAMENTO INVÁLIDO'
      else if CodMotivo = 'IR' then
        Result := 'TIPO DE PAGAMENTO (MÁXIMO) INVÁLIDO'
      else if CodMotivo = 'IS' then
        Result := 'VALOR/PERC (MÁXIMO) DO TIPO DE PAGAMENTO INVÁLIDO'
      else if CodMotivo = 'IT' then
        Result := 'TIPO DE PAGAMENTO MÍNIMO DIFERENTE DO MÁXIMO'
      else if CodMotivo = 'IU' then
        Result := 'VALOR/PERC MÍNIMO INFORMADO É MAIOR QUE O MÁXIMO'
      else if CodMotivo = 'IV' then
        Result := 'INDICADOR DE PAGAMENTO PARCIAL LIGADO SEM SEG Y-53'
      else if CodMotivo = 'IW' then
        Result := 'INDICADOR DE PAGTO PARCIAL DESLIGADO COM SEG Y-53'
      else if CodMotivo = 'IX' then
        Result := 'TÍTULO DE CARTÃO DE CRÉDITO NÃO ACEITA INSTRUÇÕES'
      else if CodMotivo = 'IY' then
        Result := 'PAGTO PARCIAL LIGADO SEM OPÇÃO DE PAGAMENTOS'
      else if CodMotivo = 'IZ' then
        Result := 'PAGTO PARCIAL LIGADO COM MÍNIMO/MÁXIMO INVÁLIDOS'
      else if CodMotivo = 'JA' then
        Result := 'PAGTO PARCIAL LIGADO COM QTDES PARCELAS INVÁLIDAS'
      else if CodMotivo = 'JB' then
        Result := 'TÍTULO DE CARTÃO CRÉDITO INVALIDO PARA PRODUTO'
      else if CodMotivo = 'JC' then
        Result := 'PRODUTO SOMENTE PARA TÍTULO DE CARTÃO CRÉDITO'
      else if CodMotivo = 'JD' then
        Result := 'TÍTULO COM PAGTO PARCIAL INVÁLIDO PARA PRODUTO'
      else if CodMotivo = 'JE' then
        Result := 'PRODUTO EXIGE TÍTULO COM PAGTO PARCIAL'
      else if CodMotivo = 'JF' then
        Result := 'TÍTULO COM PAGTO PARCIAL INVÁLIDO PARA DESCONTO'
      else if CodMotivo = 'JG' then
        Result := 'TÍTULO COM MÚLTIPLOS DESCONTOS - INVALIDO'
      else if CodMotivo = 'JH' then
        Result := 'CB DIRETA COM OPERAÇÃO AUTOMÁTICA DE DESCONTO'
      else if CodMotivo = 'JI' then
        Result := 'ESPECIE DOC INCOMPATÍVEL COM PRODUTO CARTAO.'
      else if CodMotivo = 'JJ' then
        Result := 'CARTAO : TIPOREC VALOR DIVERGENTE DEVE SER 01'
      else if CodMotivo = 'JK' then
        Result := 'PRODUTO NÃO PERMITE ALTERAR VALOR E VENCIMENTO'
      else if CodMotivo = 'JL' then
        Result := 'PRODUTO NÃO PERMITE PAGAMENTO PARCIAL'
      else if CodMotivo = 'JM' then
        Result := 'VALOR MÍNIMO MAIOR QUE O VALOR MÁXIMO'
      else if CodMotivo = 'JP' then
        Result := 'VALOR MÁXIMO MAIOR QUE O VALOR DO TÍTULO'
      else if CodMotivo = 'JQ' then
        Result := 'TÍTULO EM CORRESPONDENTE-ALTERAÇAO NÃO PERMITIDA'
      else if CodMotivo = 'JR' then
        Result := 'VALOR MÍNIMO/MÁXIMO INVALIDO'
      else if CodMotivo = 'JS' then
        Result := 'TÍTULO POSSUI DESC/ABATIM/MORA/MULTA'
      else if CodMotivo = 'JT' then
        Result := 'TÍTULO POSSUI AGENDA'
      else if CodMotivo = 'JU' then
        Result := 'TIPO DE PAGTO MÍNIMO/MÁXIMO INVÁLIDO.'
      else if CodMotivo = 'JV' then
        Result := 'TIPOS DE PAGTO MÍNIMO/MÁXIMO SÃO DIFERENTES.'
      else if CodMotivo = 'JX' then
        Result := 'PERCENTUAL MÍNIMO/MÁXIMO INVÁLIDO.'
      else if CodMotivo = 'KC' then
        Result := 'TÍTULO JÁ SUSTADO.'
      else if CodMotivo = 'KD' then
        Result := 'SERVIÇO DE COBRANÇA NÃO PERMITIDO PARA CARTEIRA.'
      else if CodMotivo = 'KE' then
        Result := 'TÍTULO POSSUI CARACTERES NÃO PERMITIDOS.'
      else if CodMotivo = 'KF' then
        Result := 'OPERAÇÃO FECHADA PARA NOVAS ENTRADAS.'
      else if CodMotivo = 'KG' then
        Result := 'NOSSO NÚMERO BANCOS DUPLICADO.'
      else if CodMotivo = 'ZQ' then
        Result := 'SEM INFORMAÇÃO DA NOTA FISCAL ELETRONICA'
      else if CodMotivo = 'ZR' then
        Result := 'CHAVE DE ACESSO NF REJEITADA'
      else if CodMotivo = 'ZS' then
        Result := 'CHAVE DE ACESSO NF DUPLICADA'
      else if CodMotivo = 'ZT' then
        Result := 'QUANTIDADE NF EXCEDE A QTDE PERMITIDA (30)'
      else if CodMotivo = 'ZU' then
        Result := 'CHAVE DE ACESSO NOTA FISCAL INVÁLIDA';
    end
    else if vlCodOcorrencia = '28' then //Débito de Tarifas/Custas
    begin
      if CodMotivo = '01' then
        Result := 'Tarifa de Extrato de Posição'
      else if CodMotivo = '02' then
        Result := 'Tarifa de Manutenção de Título Vencido'
      else if CodMotivo = '03' then
        Result := 'Tarifa de Sustação'
      else if CodMotivo = '04' then
        Result := 'Tarifa de Protesto'
      else if CodMotivo = '05' then
        Result := 'Tarifa de Outras Instruções'
      else if CodMotivo = '06' then
        Result := 'Tarifa de Outras Ocorrências'
      else if CodMotivo = '07' then
        Result := 'Tarifa de Envio de Duplicata ao Sacado'
      else if CodMotivo = '08' then
        Result := 'Custas de Protesto'
      else if CodMotivo = '09' then
        Result := 'Custas de Sustação de Protesto'
      else if CodMotivo = '10' then
        Result := 'Custas de Cartório Distribuidor'
      else if CodMotivo = '11' then
        Result := 'Custas de Edital'
      else if CodMotivo = '12' then
        Result := 'Tarifa Sobre Devolução de Título Vencido'
      else if CodMotivo = '13' then
        Result := 'Tarifa Sobre Registro Cobrada na Baixa/Liquidação'
      else if CodMotivo = '16' then
        Result := 'Tarifa Sobre Informações Via Fax'
      else if CodMotivo = '17' then
        Result := 'Tarifa Sobre Prorrogação de Vencimento'
      else if CodMotivo = '18' then
        Result := 'Tarifa Sobre Alteração de Abatimento/Desconto'
      else if CodMotivo = '19' then
        Result := 'Tarifa Sobre Arquivo mensal (Em Ser)'
      else if CodMotivo = '20' then
        Result := 'Tarifa Sobre Emissão de Bloqueto Pré-Emitido pelo Banco'
      else if CodMotivo = '96' then
        Result := 'Tarifa Sobre Instruções - Mês anterior'
      else if CodMotivo = '97' then
        Result := 'Tarifa Sobre Baixas - Mês anterior'
      else if CodMotivo = '98' then
        Result := 'Tarifa Sobre Entradas - Mês anterior'
      else if CodMotivo = '99' then
        Result := 'Tarifa Sobre Instruções de Protesto/Sustação - Mês anterior';
    end
    else if (vlCodOcorrencia = '06') or //Liquidação
      (vlCodOcorrencia = '09') or       //Baixa
      (vlCodOcorrencia = '17') then     //Liquidação Após Baixa ou Liquidação Título Não Registrado
    begin
      if CodMotivo = '01' then
        Result := 'Por Saldo'
      else if CodMotivo = '02' then
        Result := 'Por Conta'
      else if CodMotivo = '03' then
        Result := 'No Próprio Banco'
      else if CodMotivo = '04' then
        Result := 'Compensação Eletrônica'
      else if CodMotivo = '05' then
        Result := 'Compensação Convencional'
      else if CodMotivo = '06' then
        Result := 'Por Meio Eletrônico'
      else if CodMotivo = '07' then
        Result := 'Após Feriado Local'
      else if CodMotivo = '08' then
        Result := 'Em Cartório'
      else if CodMotivo = '09' then
        Result := 'Comandada Banco'
      else if CodMotivo = '10' then
        Result := 'Comandada Cliente Arquivo'
      else if CodMotivo = '11' then
        Result := 'Comandada Cliente On-line'
      else if CodMotivo = '12' then
        Result := 'Decurso Prazo - Cliente'
      else if CodMotivo = '13' then
        Result := 'Decurso Prazo - Banco'
      else if CodMotivo = '14' then
        Result := 'Protestado'
      else if CodMotivo = '15' then
        Result := 'Título Excluído';
    end;
  end
  else
  begin
    if vlCodOcorrencia = '03' then      //Entrada Rejeitada
    begin
      if CodMotivo = '03' then
        Result := 'CEP inválido - Não temos cobrador - Cobrador não Localizado'
      else if CodMotivo = '04' then
        Result := 'Sigla do Estado inválida'
      else if CodMotivo = '05' then
        Result := 'Data de Vencimento inválida ou fora do prazo mínimo'
      else if CodMotivo = '06' then
        Result := 'Código do Banco inválido'
      else if CodMotivo = '08' then
        Result := 'Nome do sacado não informado'
      else if CodMotivo = '10' then
        Result := 'Logradouro não informado'
      else if CodMotivo = '14' then
        Result := 'Registro em duplicidade'
      else if CodMotivo = '19' then
        Result := 'Data de desconto inválida ou maior que a data de vencimento'
      else if CodMotivo = '20' then
        Result := 'Valor de IOF não numérico'
      else if CodMotivo = '21' then
        Result := 'Movimento para título não cadastrado no sistema'
      else if CodMotivo = '22' then
        Result := 'Valor de desconto + abatimento maior que o valor do título'
      else if CodMotivo = '25' then
        Result := 'CNPJ ou CPF do sacado inválido (aceito com restrições)'
      else if CodMotivo = '26' then
        Result := 'Espécie de documento inválida'
      else if CodMotivo = '27' then
        Result := 'Data de emissão do título inválida'
      else if CodMotivo = '28' then
        Result := 'Seu número não informado'
      else if CodMotivo = '29' then
        Result := 'CEP é igual a espaço ou zeros; ou não numérico'
      else if CodMotivo = '30' then
        Result := 'Valor do título não numérico ou inválido'
      else if CodMotivo = '36' then
        Result := 'Valor de permanência (mora) não numérico'
      else if CodMotivo = '37' then
        Result := 'Valor de permanência inconsistente, pois, dentro de um mês, será maior que o valor do título'
      else if CodMotivo = '38' then
        Result := 'Valor de desconto/abatimento não numérico ou inválido'
      else if CodMotivo = '39' then
        Result := 'Valor de abatimento não numérico'
      else if CodMotivo = '42' then
        Result := 'Título já existente em nossos registros. Nosso número não aceito'
      else if CodMotivo = '43' then
        Result := 'Título enviado em duplicidade nesse movimento'
      else if CodMotivo = '44' then
        Result := 'Título zerado ou em branco; ou não numérico na remessa'
      else if CodMotivo = '46' then
        Result := 'Título enviado fora da faixa de Nosso Número, estipulada para o cliente.'
      else if CodMotivo = '51' then
        Result := 'Tipo/Número de Inscrição Sacador/Avalista Inválido'
      else if CodMotivo = '52' then
        Result := 'Sacador/Avalista não informado'
      else if CodMotivo = '53' then
        Result := 'Prazo de vencimento do título excede ao da contratação'
      else if CodMotivo = '54' then
        Result := 'Banco informado não é nosso correspondente 140-142'
      else if CodMotivo = '55' then
        Result := 'Banco correspondente informado não cobra este CEP ou não possui faixas de CEP cadastradas'
      else if CodMotivo = '56' then
        Result := 'Nosso número no correspondente não foi informado'
      else if CodMotivo = '57' then
        Result := 'Remessa contendo duas instruções incompatíveis - não protestar e dias de protesto ou prazo para protesto inválido.'
      else if CodMotivo = '58' then
        Result := 'Entradas Rejeitadas - Reprovado no Represamento para Análise'
      else if CodMotivo = '60' then
        Result := 'CNPJ/CPF do sacado inválido - título recusado'
      else if CodMotivo = '87' then
        Result := 'Excede Prazo máximo entre emissão e vencimento'
      else if CodMotivo = 'AA' then
        Result := 'Serviço de cobrança inválido'
      else if CodMotivo = 'AB' then
        Result := 'Serviço de "0" ou "5" e banco cobrador <> zeros'
      else if CodMotivo = 'AE' then
        Result := 'Título não possui abatimento'
      else if CodMotivo = 'AI' then
        Result := 'Nossa carteira inválida'
      else if CodMotivo = 'AJ' then
        Result := 'Modalidade com bancos correspondentes inválida'
      else if CodMotivo = 'AL' then
        Result := 'Sacado impedido de entrar nesta cobrança'
      else if CodMotivo = 'AU' then
        Result := 'Data da ocorrência inválida'
      else if CodMotivo = 'AV' then
        Result := 'Valor da tarifa de cobrança inválida'
      else if CodMotivo = 'AX' then
        Result := 'Título em pagamento parcial'
      else if CodMotivo = 'BC' then
        Result := 'Análise gerencial-sacado inválido p/operação crédito'
      else if CodMotivo = 'BD' then
        Result := 'Análise gerencial-sacado inadimplente'
      else if CodMotivo = 'BE' then
        Result := 'Análise gerencial-sacado difere do exigido'
      else if CodMotivo = 'BF' then
        Result := 'Análise gerencial-vencto excede vencto da operação de crédito'
      else if CodMotivo = 'BG' then
        Result := 'Análise gerencial-sacado com baixa liquidez'
      else if CodMotivo = 'BH' then
        Result := 'Análise gerencial-sacado excede concentração'
      else if CodMotivo = 'CC' then
        Result := 'Valor de iof incompatível com a espécie documento'
      else if CodMotivo = 'CD' then
        Result := 'Efetivação de protesto sem agenda válida'
      else if CodMotivo = 'CE' then
        Result := 'Título não aceito - pessoa física'
      else if CodMotivo = 'CF' then
        Result := 'Excede prazo máximo da entrada ao vencimento'
      else if CodMotivo = 'CG' then
        Result := 'Título não aceito - por análise gerencial'
      else if CodMotivo = 'CH' then
        Result := 'Título em espera - em análise pelo banco'
      else if CodMotivo = 'CJ' then
        Result := 'Análise gerencial-vencto do titulo abaixo przcurto'
      else if CodMotivo = 'CK' then
        Result := 'Análise gerencial-vencto do titulo abaixo przlongo'
      else if CodMotivo = 'CS' then
        Result := 'Título rejeitado pela checagem de duplicatas'
      else if CodMotivo = 'DA' then
        Result := 'Análise gerencial - Entrada de Título Descontado com limite cancelado'
      else if CodMotivo = 'DB' then
        Result := 'Análise gerencial - Entrada de Título Descontado com limite vencido'
      else if CodMotivo = 'DC' then
        Result := 'Análise gerencial - cedente com limite cancelado'
      else if CodMotivo = 'DD' then
        Result := 'Análise gerencial - cedente é sacado e teve seu limite cancelado'
      else if CodMotivo = 'DE' then
        Result := 'Análise gerencial - apontamento no Serasa'
      else if CodMotivo = 'DG' then
        Result := 'Endereço sacador/avalista não informado'
      else if CodMotivo = 'DH' then
        Result := 'Cep do sacador/avalista não informado'
      else if CodMotivo = 'DI' then
        Result := 'Cidade do sacador/avalista não informado'
      else if CodMotivo = 'DJ' then
        Result := 'Estado do sacador/avalista inválido ou n informado'
      else if CodMotivo = 'DM' then
        Result := 'Cliente sem Código de Flash cadastrado no cobrador'
      else if CodMotivo = 'DN' then
        Result := 'Título Descontado com Prazo ZERO - Recusado'
      else if CodMotivo = 'DP' then
        Result := 'Data de Referência menor que a Data de Emissão do Título'
      else if CodMotivo = 'DT' then
        Result := 'Nosso Número do Correspondente não deve ser informado'
      else if CodMotivo = 'EB' then
        Result := 'HSBC não aceita endereço de sacado com mais de 38 caracteres'
      else if CodMotivo = 'G1' then
        Result := 'Endereço do sacador incompleto ( lei 12.039)'
      else if CodMotivo = 'G2' then
        Result := 'Sacador impedido de movimentar'
      else if CodMotivo = 'G3' then
        Result := 'Concentração de cep não permitida'
      else if CodMotivo = 'G4' then
        Result := 'Valor do título não permitido'
      else if CodMotivo = 'HA' then
        Result := 'Serviço e Modalidade Incompatíveis'
      else if CodMotivo = 'HB' then
        Result := 'Inconsistências entre Registros Título e Sacador'
      else if CodMotivo = 'HC' then
        Result := 'Ocorrência não disponível'
      else if CodMotivo = 'HD' then
        Result := 'Título com Aceite'
      else if CodMotivo = 'HF' then
        Result := 'Baixa Liquidez do Sacado'
      else if CodMotivo = 'HG' then
        Result := 'Sacado Informou que não paga Boletos'
      else if CodMotivo = 'HH' then
        Result := 'Sacado não confirmou a Nota Fiscal'
      else if CodMotivo = 'HI' then
        Result := 'Checagem Prévia não Efetuada'
      else if CodMotivo = 'HJ' then
        Result := 'Sacado desconhece compra e Nota Fiscal'
      else if CodMotivo = 'HK' then
        Result := 'Compra e Nota Fiscal canceladas pelo sacado'
      else if CodMotivo = 'HL' then
        Result := 'Concentração além do permitido pela área de Crédito'
      else if CodMotivo = 'HM' then
        Result := 'Vencimento acima do permitido pelo área de Crédito'
      else if CodMotivo = 'HN' then
        Result := 'Excede o prazo limite da operação'
      else if CodMotivo = 'IX' then
        Result := 'Título de Cartão de Crédito não aceita instruções'
      else if CodMotivo = 'JB' then
        Result := 'Título de Cartão de Crédito inválido para o Produto'
      else if CodMotivo = 'JC' then
        Result := 'Produto somente para Cartão de Crédito'
      else if CodMotivo = 'JH' then
        Result := 'CB Direta com operação de Desconto Automático'
      else if CodMotivo = 'JI' then
        Result := 'Espécie de Documento incompatível para produto de Cartão de Crédito'
      else if CodMotivo = 'JK' then
        Result := 'Produto não permite alterar Valor e Vencimento'
      else if CodMotivo = 'JQ' then
        Result := 'Título em Correspondente - Alteração não permitida'
      else if CodMotivo = 'JS' then
        Result := 'Título possui Desc/Abatim/Mora/Multa'
      else if CodMotivo = 'JT' then
        Result := 'Título possui Agenda'
      else if CodMotivo = 'KC' then
        Result := 'Título já Sustado'
      else if CodMotivo = 'KD' then
        Result := 'Serviço de Cobrança não permitido para carteira'
      else if CodMotivo = 'KE' then
        Result := 'Título possui caracteres não permitidos.'
      else if CodMotivo = 'KF' then
        Result := 'Operação fechada para novas entradas'
      else if CodMotivo = 'KG' then
        Result := 'Nosso número bancos duplicado.'
      else if CodMotivo = 'ZQ' then
        Result := 'Sem informação da Nota Fiscal Eletrônica'
      else if CodMotivo = 'ZR' then
        Result := 'Chave de Acesso NF Rejeitada'
      else if CodMotivo = 'ZS' then
        Result := 'Chave de Acesso NF Duplicada'
      else if CodMotivo = 'ZT' then
        Result := 'Quantidade NF excede a quantidade permitida (30)'
      else if CodMotivo = 'ZU' then
        Result := 'Chave de Acesso NF inválida';
    end
    else if vlCodOcorrencia = '15' then //Baixa Rejeitada
    begin
      if CodMotivo = '05' then
        Result := 'Solicitação de baixa para título já baixado ou liquidado'
      else if CodMotivo = '06' then
        Result := 'Solicitação de baixa para título não registrado no sistema'
      else if CodMotivo = '08' then
        Result := 'Solicitação de baixa para título em float';
    end
    else if vlCodOcorrencia = '16' then //Instrução Rejeitada
    begin
      if CodMotivo = '04' then
        Result := 'Data de vencimento não numérica ou inválida'
      else if CodMotivo = '05' then
        Result := 'Data de Vencimento inválida ou fora do prazo mínimo'
      else if CodMotivo = '14' then
        Result := 'Registro em duplicidade'
      else if CodMotivo = '19' then
        Result := 'Data de desconto inválida ou maior que a data de vencimento'
      else if CodMotivo = '20' then
        Result := 'Campo livre não informado'
      else if CodMotivo = '21' then
        Result := 'Título não registrado no sistema'
      else if CodMotivo = '22' then
        Result := 'Título baixado ou liquidado'
      else if CodMotivo = '26' then
        Result := 'Espécie de documento inválida'
      else if CodMotivo = '27' then
        Result := 'Instrução não aceita, por não ter sido emitida ordem de protesto ao cartório'
      else if CodMotivo = '28' then
        Result := 'Título tem instrução de cartório ativa'
      else if CodMotivo = '29' then
        Result := 'Título não tem instrução de carteira ativa'
      else if CodMotivo = '30' then
        Result := 'Existe instrução de não protestar, ativa para o título'
      else if CodMotivo = '36' then
        Result := 'Valor de permanência (mora) não numérico'
      else if CodMotivo = '37' then
        Result := 'Título Descontado - Instrução não permitida para a carteira'
      else if CodMotivo = '38' then
        Result := 'Valor do abatimento não numérico ou maior que a soma do valor do título +'
      else if CodMotivo = '39' then
        Result := 'Título em cartório'
      else if CodMotivo = '40' then
        Result := 'Instrução recusada - Reprovado no Represamento para Análise'
      else if CodMotivo = '44' then
        Result := 'Título zerado ou em branco; ou não numérico na remessa'
      else if CodMotivo = '51' then
        Result := 'Tipo/Número de Inscrição Sacador/Avalista Inválido'
      else if CodMotivo = '53' then
        Result := 'Prazo de vencimento do título excede ao da contratação'
      else if CodMotivo = '57' then
        Result := 'Remessa contendo duas instruções incompatíveis - não protestar e dias de'
      else if CodMotivo = 'AA' then
        Result := 'Serviço de cobrança inválido'
      else if CodMotivo = 'AE' then
        Result := 'Título não possui abatimento'
      else if CodMotivo = 'AG' then
        Result := 'Movimento não permitido - Título à vista ou contra apresentação'
      else if CodMotivo = 'AH' then
        Result := 'Cancelamento de valores inválidos'
      else if CodMotivo = 'AI' then
        Result := 'Nossa carteira inválida'
      else if CodMotivo = 'AK' then
        Result := 'Título pertence a outro cliente'
      else if CodMotivo = 'AU' then
        Result := 'Data da ocorrência inválida'
      else if CodMotivo = 'AY' then
        Result := 'Título deve estar em aberto e vencido para acatar protesto'
      else if CodMotivo = 'BA' then
        Result := 'Banco Correspondente Recebedor não é o Cobrador Atual'
      else if CodMotivo = 'BB' then
        Result := 'Título deve estar em cartório para baixar'
      else if CodMotivo = 'CB' then
        Result := 'Título possui protesto efetivado/a efetivar hoje'
      else if CodMotivo = 'CT' then
        Result := 'Título já baixado'
      else if CodMotivo = 'CW' then
        Result := 'Título já transferido'
      else if CodMotivo = 'DO' then
        Result := 'Título em Prejuízo'
      else if CodMotivo = 'IX' then
        Result := 'Título de Cartão de Crédito não aceita instruções'
      else if CodMotivo = 'JK' then
        Result := 'Produto não permite alteração de valor de título'
      else if CodMotivo = 'JQ' then
        Result := 'Título em Correspondente - Não alterar Valor'
      else if CodMotivo = 'JS' then
        Result := 'Título possui Descontos/Abto/Mora/Multa'
      else if CodMotivo = 'JT' then
        Result := 'Título possui Agenda de Protesto/Devolução'
      else if CodMotivo = '99' then
        Result := 'Ocorrência desconhecida na remessa';
    end;
  end;

  if (Result = '') then
    Result := CodMotivo + ' - Outros Motivos';

  Result := ACBrSTr(Result);
end;

function TACBrBancoDelFinance.CodOcorrenciaToTipoRemessa(const CodOcorrencia: Integer): TACBrTipoOcorrencia;
begin
  if (ACBrBanco.ACBrBoleto.LayoutRemessa = c240) then
  begin
    case CodOcorrencia of
      02 : Result := toRemessaBaixar;                         {Pedido de Baixa}
      04 : Result := toRemessaConcederAbatimento;             {Concessão de Abatimento}
      05 : Result := toRemessaCancelarAbatimento;             {Cancelamento de Abatimento}
      06 : Result := toRemessaAlterarVencimento;              {Alteração de Vencimento}
      07 : Result := toRemessaConcederDesconto;               {Concessão de Desconto}
      08 : Result := toRemessaCancelarDesconto;               {Cancelamento de Desconto}
      09 : Result := toRemessaProtestar;                      {Protestar}
      10 : Result := toRemessaSustarProtestoBaixarTitulo;     {Sustar Protesto e Baixar Título}
      11 : Result := toRemessaSustarProtestoManterCarteira;   {Sustar Protesto e Manter em Carteira}
      30 : Result := toRemessaRecusaAlegacaoSacado;           {Recusa da Alegação do Sacado}
      47 : Result := toRemessaAlterarValorTitulo;             {Alteração do Valor Nominal do título}
      48 : Result := toRemessaAlterarValorMinimo;             {Alteração do Valor Mínimo/Percentual}
      49 : Result := toRemessaAlterarValorMaximo;             {Alteração do Valor Máximo/Percentual}
    else
      Result := toRemessaRegistrar;                           {Entrada de Títulos}
    end;
  end
  else
  begin
    case CodOcorrencia of
      02 : Result := toRemessaBaixar;                         {Pedido de Baixa}
      04 : Result := toRemessaConcederAbatimento;             {Concessão de Abatimento}
      05 : Result := toRemessaCancelarAbatimento;             {Cancelamento de Abatimento}
      06 : Result := toRemessaAlterarVencimento;              {Alteração de Vencimento}
      09 : Result := toRemessaProtestar;                      {Protestar}
      10 : Result := toRemessaNaoProtestar;                   {Pedido de Não Protestar}
      18 : Result := toRemessaSustarProtesto;                 {Sustar Protesto}
      47 : Result := toRemessaAlterarValorTitulo;             {Alteração do Valor Nominal do título}
    else
      Result := toRemessaRegistrar;                           {Remessa}
    end;
  end;
end;

function TACBrBancoDelFinance.TipoOcorrenciaToCodRemessa(
  const TipoOcorrencia: TACBrTipoOcorrencia): String;
begin
  if (ACBrBanco.ACBrBoleto.LayoutRemessa = c240) then
  begin
    case TipoOcorrencia of
      toRemessaBaixar                         : Result := '02'; {Pedido de Baixa}
      toRemessaConcederAbatimento             : Result := '04'; {Concessão de Abatimento}
      toRemessaCancelarAbatimento             : Result := '05'; {Cancelamento de Abatimento}
      toRemessaAlterarVencimento              : Result := '06'; {Alteração de Vencimento}
      toRemessaConcederDesconto               : Result := '07'; {Concessão de Desconto}
      toRemessaCancelarDesconto               : Result := '08'; {Cancelamento de Desconto}
      toRemessaProtestar                      : Result := '09'; {Protestar}
      toRemessaCancelarInstrucaoProtestoBaixa,
      toRemessaSustarProtestoBaixarTitulo     : Result := '10'; {Sustar Protesto e Baixar Título}
      toRemessaCancelarInstrucaoProtesto,
      toRemessaSustarProtestoManterCarteira   : Result := '11'; {Sustar Protesto e Manter em Carteira}
      toRemessaRecusaAlegacaoSacado           : Result := '30'; {Recusa da Alegação do Sacado}
      toRemessaAlterarValorTitulo             : Result := '47'; {Alteração do Valor Nominal do título}
      toRemessaAlterarValorMinimo             : Result := '48'; {Alteração do Valor Mínimo/Percentual}
      toRemessaAlterarValorMaximo             : Result := '49'; {Alteração do Valor Máximo/Percentual}
    else
      Result := '01';                                           {Entrada de Títulos}
    end;
  end
  else
  begin
    case TipoOcorrencia of
      toRemessaBaixar                         : Result := '02'; {Pedido de Baixa}
      toRemessaConcederAbatimento             : Result := '04'; {Concessão de Abatimento}
      toRemessaCancelarAbatimento             : Result := '05'; {Cancelamento de Abatimento}
      toRemessaAlterarVencimento              : Result := '06'; {Alteração de Vencimento}
      toRemessaProtestar                      : Result := '09'; {Protestar}
      toRemessaNaoProtestar                   : Result := '10'; {Pedido de Não Protestar}
      toRemessaSustarProtesto                 : Result := '18'; {Sustar Protesto}
      toRemessaAlterarValorTitulo             : Result := '47'; {Alteração do Valor Nominal do título}
    else
      Result := '01';                                           {Remessa}
    end;
  end;
end;

end.
