{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Victor Hugo Gonzales - Pandaaa                  }
{                                                                              }
{                                                                              }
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

unit ACBrNFeReportData;

{ Dados já processados para a impressão do DANFE (NF-e e NFC-e).

  As regras de negócio ficam nesta unit. O gerador (ESC/POS, Fortes, FastReport,
  FPDF) apenas lê os valores e cuida do layout: fonte, posição e máscara. }

interface

uses
  SysUtils,
  ACBrDFeReport,
  ACBrNFe.Classes;

type
  TACBrNFeReportDataTipo = (rdtNFe, rdtNFeSimplificadoTipo2, rdtNFCe);

  // Tributo sem valor: Rotulo vazio e Valor zero
  TACBrNFeReportDataTributo = record
    Rotulo: String;
    Valor: Currency;
  end;

  // Com os tributos por fora (ver TributosPorFora), os valores são os comerciais, já com
  // IBS, CBS e IS. Nos demais casos, e no Simplificado Tipo 2, são os valores do XML.
  TACBrNFeReportDataTotais = record
    QtdItens: Integer;
    ValorTotal: Currency;  // produtos + serviços
    Desconto: Currency;    // inclui o ICMS desonerado, conforme ExibeICMSDesoneradoComoDesconto
    Acrescimo: Currency;   // seguro + outras despesas, sem o frete
    Frete: Currency;
    ValorAPagar: Currency; // vNFTot; se não informado, o valor cobrado
    Troco: Currency;
  end;

  TACBrNFeReportDataItem = record
    ValorUnitario: Double; // sem arredondamento, a máscara é do gerador
    ValorTotal: Currency;
    Desconto: Currency;
    Acrescimo: Currency;
    Frete: Currency;
    ValorLiquido: Currency;
    // Linha "Meramente informativo" do item, com os monofásicos somados
    CBS: TACBrNFeReportDataTributo;
    IBS: TACBrNFeReportDataTributo;
    ISel: TACBrNFeReportDataTributo;
  end;

  TACBrNFeReportDataTributos = record
    CBS: TACBrNFeReportDataTributo;
    IBSUF: TACBrNFeReportDataTributo;
    IBSMun: TACBrNFeReportDataTributo;
    ISel: TACBrNFeReportDataTributo;
    CBSMono: TACBrNFeReportDataTributo;
    IBSMono: TACBrNFeReportDataTributo; // o total do XML não separa UF e Município
  end;

  TACBrNFeReportDataTributosLista = array of TACBrNFeReportDataTributo;

  // Parcela monofásica (gIBSCBSMono) de um tributo nas colunas do item do DANFE modelo 55.
  // Rotulo vazio: posição sem conteúdo. AdRem: alíquota em valor por unidade, sem "%"
  TACBrNFeReportDataMonoTributo = record
    Rotulo: String;
    AdRem: Boolean;
    Aliquota: Double;
    Valor: Currency;
  end;

  // NT 2026.010 item 4.4. O IBS só é separado em UF e Município no Ad Valorem sem retenção;
  // nos demais casos vai inteiro em IBSUF, com o rótulo "IBS", e IBSMun fica vazio
  TACBrNFeReportDataItemMono = record
    Monofasico: Boolean;
    BaseAdRem: Boolean; // base em quantidade
    Base: Double;
    CBS: TACBrNFeReportDataMonoTributo;
    IBSUF: TACBrNFeReportDataMonoTributo;
    IBSMun: TACBrNFeReportDataMonoTributo;
  end;

  // NT 2026.010 item 4.5: parcela Ad Rem do IS do item. ColunasAdRem: sem Ad Valorem,
  // as colunas do IS mostram a quantidade e a alíquota por unidade
  TACBrNFeReportDataItemIS = record
    AdRem: Boolean;
    ColunasAdRem: Boolean;
    uTrib: String;
    qTrib: Double;
    adRemIS: Double;
  end;

  // NT 2026.010 itens 4.10 e 4.11: quadro de totais do DANFE modelo 55 com os valores
  // comerciais. Seguro e outras despesas separados; desconto sem o ICMS desonerado
  TACBrNFeReportDataTotaisNFe = record
    ValorProdutos: Currency;
    Frete: Currency;
    Seguro: Currency;
    Desconto: Currency;
    Outras: Currency;
    ValorNota: Currency;
  end;

  { TACBrNFeReportData }

  TACBrNFeReportData = class
  private
    FDANFe: TACBrDFeReport;
    FNFe: TNFe;

    procedure SetNFe(const AValue: TNFe);
    function CalcularTroco: Currency;
    function ValorCobrado: Currency;
    function UsaValorComercial: Boolean;
    function TributosPorForaItem(AIndex: Integer): Boolean;
    function UsaValorComercialItem(AIndex: Integer): Boolean;
    function TributosPorForaItens: Currency;
    function TributosInclusosNoValorAPagar: Boolean;
    function TributosTotais: Currency;
    function IgnoraItensForaDoTotal: Boolean;
    function CBSItem(ADet: TDetCollectionItem): Currency;
    function IBSItem(ADet: TDetCollectionItem): Currency;
    function TributosItem(ADet: TDetCollectionItem): Currency;
    function TributosPorQuantidadeItem(ADet: TDetCollectionItem): Currency;
    function NovoTributo(const ARotulo: String; const AValor: Currency): TACBrNFeReportDataTributo;
    function ListarTributos: TACBrNFeReportDataTributosLista;
    function ItemXML(AIndex: Integer): TACBrNFeReportDataItem;
    function ItemComercial(AIndex: Integer): TACBrNFeReportDataItem;
    function NovoTributoMono(const ARotulo: String; AAdRem: Boolean; AAliquota: Double;
      AValor: Currency): TACBrNFeReportDataMonoTributo;
  public
    // ADANFe deve ser um TACBrDFeDANFeReport. É declarado como TACBrDFeReport para que
    // ACBrDFeDANFeReport possa usar esta unit na interface, sem referência circular
    constructor Create(ADANFe: TACBrDFeReport; ANFe: TNFe);

    function TipoDocumento: TACBrNFeReportDataTipo;
    // Homologação: sempre. Produção: emissão a partir de 01/03/2027 (ADI 8053, STF)
    function AplicaRegras2027: Boolean;
    // True quando AplicaRegras2027 e IBS, CBS e IS foram cobrados além do vNF, ou seja, não
    // estão no vProd. Compara com o vNFTot; se não informado, com os pagamentos.
    // Vale para a nota inteira; a decisão por item (TributosPorForaItem) também usa o vItem
    function TributosPorFora: Boolean;
    function Totais: TACBrNFeReportDataTotais;
    // NT 2026.010 itens 4.10 e 4.11: valores comerciais do quadro de totais do modelo 55.
    // False: sem valores comerciais, imprimir os campos do XML
    function TotaisComerciaisNFe(out ATotais: TACBrNFeReportDataTotaisNFe): Boolean;
    // NT 2026.010 item 4.6: os campos de retenção monofásica só são preenchidos quando houver
    // retenção; sem ela, o DANFE deixa os campos em branco
    function ExibeICMSMonoReten: Boolean;
    function ExibeIBSCBSMonoReten: Boolean;
    // NT 2026.010 item 4.6: campo de exibição condicionada só é preenchido quando houver valor
    function ExibeCampoFacultativo(const AValor: Double): Boolean;
    function QuantidadeItens: Integer;
    function Item(AIndex: Integer): TACBrNFeReportDataItem;
    // Valor unitário na unidade tributável, comercial quando Item usa os valores comerciais
    function ValorUnitarioTributavel(AIndex: Integer): Double;
    // Colunas do item monofásico no DANFE modelo 55. Monofasico = False: usar o gIBSCBS
    function ItemMonofasico(AIndex: Integer): TACBrNFeReportDataItemMono;
    function ItemIS(AIndex: Integer): TACBrNFeReportDataItemIS;

    // Bloco "TRIBUTOS MERAMENTE INFORMATIVOS": totais do XML, só os que têm valor.
    // Sem AplicaRegras2027 nenhum é informado: os tributos ainda não integram o valor a pagar.
    // Tributos: um campo por tributo, para layout fixo (datasets do FastReport)
    function Tributos: TACBrNFeReportDataTributos;
    // QuantidadeTributos e Tributo: os mesmos dados em lista, para imprimir linha a linha
    function QuantidadeTributos: Integer;
    function Tributo(AIndex: Integer): TACBrNFeReportDataTributo;
    function TituloTributos: String;
    // Vazio quando não há como saber se o ValorAPagar contém os tributos: não imprimir a linha
    function SubtituloTributos: String;
    function LegendaTributos: String;
    function TituloTributosItem: String;

    property NFe: TNFe read FNFe write SetNFe;
  end;

implementation

uses
  DateUtils,
  ACBrDFeException,
  ACBrDFe.Conversao,
  ACBrNFe.Conversao,
  ACBrDFe.RTC.Classes,
  ACBrDFeDANFeReport,
  ACBrNFeDANFEClass,
  ACBrUtil.Math,
  ACBrUtil.Strings;

const
  cToleranciaTotal: Currency = 0.01;
  // Início das regras em produção: 01/03/2027 (ADI 8053, julgada pelo STF em 21/12/2026)
  cAnoInicioRegras2027 = 2027;
  cMesInicioRegras2027 = 3;
  cDiaInicioRegras2027 = 1;
  cRotuloMonoCBS = 'CBS';
  cRotuloMonoIBS = 'IBS';
  cRotuloMonoIBSUF = 'IBS UF';
  cRotuloMonoIBSMun = 'IBS MUN';

{ TACBrNFeReportData }

constructor TACBrNFeReportData.Create(ADANFe: TACBrDFeReport; ANFe: TNFe);
begin
  inherited Create;

  if not (ADANFe is TACBrDFeDANFeReport) then
    raise EACBrDFeReportException.Create('Componente de DANFE não informado ou inválido');

  FDANFe := ADANFe;
  SetNFe(ANFe);
end;

procedure TACBrNFeReportData.SetNFe(const AValue: TNFe);
begin
  if not Assigned(AValue) then
    raise EACBrDFeReportException.Create('NFe não informada');

  FNFe := AValue;
end;

function TACBrNFeReportData.TipoDocumento: TACBrNFeReportDataTipo;
begin
  if FNFe.Ide.modelo = 65 then
    Result := rdtNFCe
  else if (FNFe.Ide.tpImp = tiSimplificadoTipo2) or
          (TACBrDFeDANFeReport(FDANFe).TipoDANFE = tiSimplificadoTipo2) then
    Result := rdtNFeSimplificadoTipo2
  else
    Result := rdtNFe;
end;

// O troco do XML tem prioridade; a propriedade vTroco só existe no DANFE da NFC-e
function TACBrNFeReportData.CalcularTroco: Currency;
begin
  Result := FNFe.pag.vTroco;

  if (Result = 0) and (FDANFe is TACBrNFeDANFCEClass) then
    Result := TACBrNFeDANFCEClass(FDANFe).vTroco;
end;

// Pagamentos menos troco. Zero quando os pagamentos não mostram o valor da operação
function TACBrNFeReportData.ValorCobrado: Currency;
var
  I: Integer;
begin
  Result := 0;

  for I := 0 to FNFe.pag.Count - 1 do
  begin
    if FNFe.pag[I].tPag in [fpSemPagamento, fpPagamentoPosterior] then
    begin
      Result := 0;
      Exit;
    end;

    Result := Result + FNFe.pag[I].vPag;
  end;

  Result := Result - CalcularTroco;
end;

function TACBrNFeReportData.TributosTotais: Currency;
var
  LTot: TIBSCBSTot;
begin
  LTot := FNFe.Total.IBSCBSTot;

  Result := LTot.gIBS.vIBS + LTot.gCBS.vCBS + FNFe.Total.ISTot.vIS +
            LTot.gMono.vIBSMono + LTot.gMono.vCBSMono +
            LTot.gMono.vIBSMonoReten + LTot.gMono.vCBSMonoReten;
end;

function TACBrNFeReportData.CBSItem(ADet: TDetCollectionItem): Currency;
begin
  Result := ADet.Imposto.IBSCBS.gIBSCBS.gCBS.vCBS +
            ADet.Imposto.IBSCBS.gIBSCBSMono.vTotCBSMonoItem;
end;

function TACBrNFeReportData.IBSItem(ADet: TDetCollectionItem): Currency;
begin
  Result := ADet.Imposto.IBSCBS.gIBSCBS.vIBS +
            ADet.Imposto.IBSCBS.gIBSCBSMono.vTotIBSMonoItem;
end;

function TACBrNFeReportData.TributosItem(ADet: TDetCollectionItem): Currency;
begin
  Result := CBSItem(ADet) + IBSItem(ADet) + ADet.Imposto.ISel.vIS;
end;

// Parcela Ad Rem: depende da quantidade, não varia com desconto, frete e despesas
function TACBrNFeReportData.TributosPorQuantidadeItem(ADet: TDetCollectionItem): Currency;
var
  LMono: TgIBSCBSMono;
  LIS: TgIS;
begin
  LMono := ADet.Imposto.IBSCBS.gIBSCBSMono;
  LIS := ADet.Imposto.ISel;

  Result := LMono.gIBSMonoAdRem.gMonoPadrao.vIBSMono +
            LMono.gIBSMonoAdRem.gMonoReten.vIBSMonoReten +
            LMono.gCBSMonoAdRem.gMonoPadrao.vCBSMono +
            LMono.gCBSMonoAdRem.gMonoReten.vCBSMonoReten;

  // o XML só traz o total do IS, que pode somar Ad Valorem e Ad Rem
  if LIS.adRemIS > 0 then
    Result := Result + LIS.vIS - RoundABNT(LIS.vBCIS * LIS.pIS / 100, 2);
end;

function TACBrNFeReportData.AplicaRegras2027: Boolean;
begin
  Result := (FNFe.Ide.tpAmb = taHomologacao) or
            (DateOf(FNFe.Ide.dEmi) >= EncodeDate(cAnoInicioRegras2027,
               cMesInicioRegras2027, cDiaInicioRegras2027));
end;

{ A NT 2025.002 e a NT 2026.008 divergem sobre o vProd conter IBS, CBS e IS. Por isso a
  composição é identificada pelos valores do próprio XML, sem assumir uma das duas.
  Sem o vNFTot, a NT 2026.010 (item 4.11) manda imprimir o valor efetivamente cobrado. }
function TACBrNFeReportData.TributosPorFora: Boolean;
var
  LTributos, LTotal, LDiferenca: Currency;
begin
  Result := False;

  if not AplicaRegras2027 then
    Exit;

  LTotal := FNFe.Total.vNFTot;
  if LTotal <= 0 then
    LTotal := ValorCobrado;

  LTributos := TributosTotais;
  LDiferenca := LTotal - FNFe.Total.ICMSTot.vNF;

  Result := (LTributos > 0) and (LDiferenca > 0) and
            (Abs(LDiferenca - LTributos) <= cToleranciaTotal);
end;

// True quando ao menos um item usa os valores comerciais
function TACBrNFeReportData.UsaValorComercial: Boolean;
var
  I: Integer;
begin
  Result := False;

  for I := 0 to QuantidadeItens - 1 do
  begin
    if UsaValorComercialItem(I) then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

{ A nota pode ter itens com IBS, CBS e IS dentro do vProd e outros com os tributos cobrados
  por fora. O vItem mostra a situação de cada item, e a rejeição 1094 (vNFTot = soma dos vItem)
  garante que ele fecha com o total. O item é considerado "por fora" quando a diferença entre o
  vItem e o valor do item sem tributos é igual aos tributos do item: o vItem também pode somar
  IPI, ST e outros valores, que não devem ser confundidos com preço de gôndola.
  Se a nota inteira já foi identificada como "por fora", vale para todos os itens }
function TACBrNFeReportData.TributosPorForaItem(AIndex: Integer): Boolean;
var
  LDet: TDetCollectionItem;
  LTributos, LDiferenca: Currency;
begin
  Result := False;

  if not AplicaRegras2027 then
    Exit;

  if TributosPorFora then
  begin
    Result := True;
    Exit;
  end;

  LDet := FNFe.Det[AIndex];
  if LDet.vItem <= 0 then
    Exit;

  LTributos := TributosItem(LDet);
  LDiferenca := LDet.vItem - (LDet.Prod.vProd - LDet.Prod.vDesc + LDet.Prod.vFrete +
                              LDet.Prod.vSeg + LDet.Prod.vOutro);

  Result := (LTributos > 0) and (LDiferenca > 0) and
            (Abs(LDiferenca - LTributos) <= cToleranciaTotal);
end;

// O Simplificado Tipo 2 imprime IBS, CBS e IS como linhas somadas ao total. Com o valor
// comercial nos itens, os tributos apareceriam duas vezes
function TACBrNFeReportData.UsaValorComercialItem(AIndex: Integer): Boolean;
begin
  Result := (TipoDocumento <> rdtNFeSimplificadoTipo2) and TributosPorForaItem(AIndex);
end;

// Soma dos tributos dos itens cobrados por fora que compõem o total da nota
function TACBrNFeReportData.TributosPorForaItens: Currency;
var
  I: Integer;
begin
  Result := 0;

  for I := 0 to QuantidadeItens - 1 do
  begin
    if (FNFe.Det[I].Prod.IndTot = itSomaTotalNFe) and TributosPorForaItem(I) then
      Result := Result + TributosItem(FNFe.Det[I]);
  end;
end;

// Sem o vNFTot, só os pagamentos mostram se o ValorAPagar contém os tributos. Com "sem
// pagamento" ou pagamento posterior não há como saber
function TACBrNFeReportData.TributosInclusosNoValorAPagar: Boolean;
var
  LCobrado, LDiferenca: Currency;
begin
  Result := (FNFe.Total.vNFTot > 0) or TributosPorFora or (TributosPorForaItens > 0);
  if Result then
    Exit;

  LCobrado := ValorCobrado;
  LDiferenca := LCobrado - FNFe.Total.ICMSTot.vNF;

  Result := (LCobrado > 0) and (Abs(LDiferenca) <= cToleranciaTotal);
end;

// True quando os tributos totais do XML fecham somente sem os itens com indTot = 0.
// Se não for possível confirmar, todos os itens são considerados
function TACBrNFeReportData.IgnoraItensForaDoTotal: Boolean;
var
  LTotal, LTodos, LSomaTotal, LValor: Currency;
  I: Integer;
begin
  LTotal := TributosTotais;
  LTodos := 0;
  LSomaTotal := 0;

  for I := 0 to QuantidadeItens - 1 do
  begin
    LValor := TributosItem(FNFe.Det[I]);
    LTodos := LTodos + LValor;

    if FNFe.Det[I].Prod.IndTot = itSomaTotalNFe then
      LSomaTotal := LSomaTotal + LValor;
  end;

  Result := (Abs(LTodos - LTotal) > cToleranciaTotal) and
            (Abs(LSomaTotal - LTotal) <= cToleranciaTotal);
end;

function TACBrNFeReportData.Totais: TACBrNFeReportDataTotais;
var
  LTot: TICMSTot;
  LXML, LComercial: TACBrNFeReportDataItem;
  LIgnoraForaDoTotal: Boolean;
  I: Integer;
begin
  LTot := FNFe.Total.ICMSTot;

  Result.QtdItens := QuantidadeItens;
  Result.ValorTotal := LTot.vProd + FNFe.Total.ISSQNtot.vServ;
  Result.Desconto := TACBrDFeDANFeReport(FDANFe).CalcularValorDescontoTotal(FNFe);
  Result.Acrescimo := LTot.vSeg + LTot.vOutro;
  Result.Frete := LTot.vFrete;
  Result.Troco := CalcularTroco;

  if FNFe.Total.vNFTot > 0 then
    Result.ValorAPagar := FNFe.Total.vNFTot
  else if TributosPorFora then
    Result.ValorAPagar := LTot.vNF + TributosTotais
  else
    Result.ValorAPagar := LTot.vNF + TributosPorForaItens;

  if not UsaValorComercial then
    Exit;

  LIgnoraForaDoTotal := IgnoraItensForaDoTotal;

  // soma só a diferença de cada item, para preservar os totais do XML
  for I := 0 to QuantidadeItens - 1 do
  begin
    if LIgnoraForaDoTotal and (FNFe.Det[I].Prod.IndTot = itNaoSomaTotalNFe) then
      Continue;

    if not UsaValorComercialItem(I) then
      Continue;

    LXML := ItemXML(I);
    LComercial := ItemComercial(I);

    Result.ValorTotal := Result.ValorTotal + LComercial.ValorTotal - LXML.ValorTotal;
    Result.Desconto := Result.Desconto + LComercial.Desconto - LXML.Desconto;
    Result.Acrescimo := Result.Acrescimo + LComercial.Acrescimo - LXML.Acrescimo;
    Result.Frete := Result.Frete + LComercial.Frete - LXML.Frete;
  end;
end;

function TACBrNFeReportData.QuantidadeItens: Integer;
begin
  Result := FNFe.Det.Count;
end;

function TACBrNFeReportData.Item(AIndex: Integer): TACBrNFeReportDataItem;
begin
  if UsaValorComercialItem(AIndex) then
    Result := ItemComercial(AIndex)
  else
    Result := ItemXML(AIndex);
end;

function TACBrNFeReportData.NovoTributo(const ARotulo: String;
  const AValor: Currency): TACBrNFeReportDataTributo;
begin
  Result.Rotulo := '';
  Result.Valor := 0;

  if AplicaRegras2027 and (AValor > 0) then
  begin
    Result.Rotulo := ARotulo;
    Result.Valor := AValor;
  end;
end;

function TACBrNFeReportData.Tributos: TACBrNFeReportDataTributos;
var
  LTot: TIBSCBSTot;
begin
  LTot := FNFe.Total.IBSCBSTot;

  Result.CBS := NovoTributo('CBS', LTot.gCBS.vCBS);
  Result.IBSUF := NovoTributo('IBS UF', LTot.gIBS.gIBSUFTot.vIBSUF);
  Result.IBSMun := NovoTributo('IBS Mun', LTot.gIBS.gIBSMunTot.vIBSMun);
  Result.ISel := NovoTributo('IS', FNFe.Total.ISTot.vIS);
  Result.CBSMono := NovoTributo('CBS Monof.', LTot.gMono.vCBSMono + LTot.gMono.vCBSMonoReten);
  Result.IBSMono := NovoTributo('IBS Monof.', LTot.gMono.vIBSMono + LTot.gMono.vIBSMonoReten);
end;

function TACBrNFeReportData.ListarTributos: TACBrNFeReportDataTributosLista;
var
  LLista: TACBrNFeReportDataTributosLista;
  LTributos: TACBrNFeReportDataTributos;

  procedure Adicionar(const ATributo: TACBrNFeReportDataTributo);
  begin
    if ATributo.Valor <= 0 then
      Exit;

    SetLength(LLista, Length(LLista) + 1);
    LLista[High(LLista)] := ATributo;
  end;

begin
  SetLength(LLista, 0);
  LTributos := Tributos;

  Adicionar(LTributos.CBS);
  Adicionar(LTributos.IBSUF);
  Adicionar(LTributos.IBSMun);
  Adicionar(LTributos.ISel);
  Adicionar(LTributos.CBSMono);
  Adicionar(LTributos.IBSMono);

  Result := LLista;
end;

function TACBrNFeReportData.QuantidadeTributos: Integer;
begin
  Result := Length(ListarTributos);
end;

function TACBrNFeReportData.Tributo(AIndex: Integer): TACBrNFeReportDataTributo;
var
  LLista: TACBrNFeReportDataTributosLista;
begin
  LLista := ListarTributos;

  if (AIndex < 0) or (AIndex > High(LLista)) then
    raise EACBrDFeReportException.Create('Tributo não encontrado: ' + IntToStr(AIndex));

  Result := LLista[AIndex];
end;

function TACBrNFeReportData.TituloTributos: String;
begin
  Result := 'TRIBUTOS MERAMENTE INFORMATIVOS';
end;

function TACBrNFeReportData.SubtituloTributos: String;
begin
  Result := '';

  if TributosInclusosNoValorAPagar then
    Result := ACBrStr('(Já incluídos no valor a pagar)');
end;

function TACBrNFeReportData.LegendaTributos: String;
begin
  Result := ACBrStr('Valores exibidos apenas para transparência tributária. ' +
                    'Não alteram o valor total da NF-e nem o valor a pagar.');
end;

function TACBrNFeReportData.TituloTributosItem: String;
begin
  Result := 'Meramente informativo';
end;

function TACBrNFeReportData.ItemXML(AIndex: Integer): TACBrNFeReportDataItem;
var
  LDet: TDetCollectionItem;
  LProd: TProd;
begin
  LDet := FNFe.Det[AIndex];
  LProd := LDet.Prod;

  Result.ValorUnitario := LProd.vUnCom;
  Result.ValorTotal := LProd.vProd;
  Result.Desconto := TACBrDFeDANFeReport(FDANFe).CalcularValorDescontoItem(FNFe, AIndex);
  Result.Acrescimo := LProd.vSeg + LProd.vOutro;
  Result.Frete := LProd.vFrete;
  Result.ValorLiquido := TACBrDFeDANFeReport(FDANFe).CalcularValorLiquidoItem(FNFe, AIndex);
  Result.CBS := NovoTributo('CBS', CBSItem(LDet));
  Result.IBS := NovoTributo('IBS', IBSItem(LDet));
  Result.ISel := NovoTributo('IS', LDet.Imposto.ISel.vIS);
end;

{ O XML não tem campo para o preço anunciado, então ele é recomposto. O tributo também incide
  sobre frete, despesas e desconto, por isso é distribuído na mesma proporção entre eles. O
  restante (parcela Ad Rem e arredondamento) fica no produto, para o valor líquido fechar. }
function TACBrNFeReportData.ItemComercial(AIndex: Integer): TACBrNFeReportDataItem;
var
  LDet: TDetCollectionItem;
  LTributos: Currency;
  LBase, LFatorTributos: Double;
begin
  Result := ItemXML(AIndex);

  LDet := FNFe.Det[AIndex];
  LTributos := TributosItem(LDet);
  if LTributos = 0 then
    Exit;

  // Fator = tributos / valor sem tributos. Ex.: vProd 90,91, vDesc 9,09 e tributos 8,18:
  // 8,18 / 81,82 = 0,10; desconto 9,09 + 10% = 10,00; total 81,82 + 8,18 + 10,00 = 100,00.
  // Com desconto de 100% a base é zero, e o tributo vai todo para o produto
  LBase := LDet.Prod.vProd - LDet.Prod.vDesc + Result.Acrescimo + Result.Frete;
  LFatorTributos := 0;
  if LBase > 0 then
    LFatorTributos := (LTributos - TributosPorQuantidadeItem(LDet)) / LBase;

  // o ICMS desonerado, quando exibido como desconto, não é ajustado: é valor fiscal
  Result.Desconto := Result.Desconto + RoundABNT(LDet.Prod.vDesc * LFatorTributos, 2);
  Result.Acrescimo := Result.Acrescimo + RoundABNT(Result.Acrescimo * LFatorTributos, 2);
  Result.Frete := Result.Frete + RoundABNT(Result.Frete * LFatorTributos, 2);
  Result.ValorLiquido := Result.ValorLiquido + LTributos;
  Result.ValorTotal := Result.ValorLiquido + Result.Desconto - Result.Acrescimo - Result.Frete;

  if LDet.Prod.qCom > 0 then
    Result.ValorUnitario := Result.ValorTotal / LDet.Prod.qCom;
end;

function TACBrNFeReportData.NovoTributoMono(const ARotulo: String; AAdRem: Boolean;
  AAliquota: Double; AValor: Currency): TACBrNFeReportDataMonoTributo;
begin
  Result.Rotulo := ARotulo;
  Result.AdRem := AAdRem;
  Result.Aliquota := AAliquota;
  Result.Valor := AValor;
end;

{ NT 2026.010 item 4.4: o item monofásico usa os campos do grupo informado. O grupo padrão tem
  prioridade sobre a retenção na base e na alíquota; o valor é o total do item, que soma os dois.
  O gMonoRet (cobrado anteriormente) não tem base nem alíquota e não é impresso no item }
function TACBrNFeReportData.ItemMonofasico(AIndex: Integer): TACBrNFeReportDataItemMono;
var
  LMono: TgIBSCBSMono;
  LIBSRem: TgIBSMonoAdRem;
  LIBSVal: TgIBSMonoAdValorem;
  LCBSRem: TgCBSMonoAdRem;
  LCBSVal: TgCBSMonoAdValorem;
  LVazio: TACBrNFeReportDataMonoTributo;
  LIBSBaseAdRem, LCBSBaseAdRem: Boolean;
  LIBSBase, LCBSBase: Double;
begin
  LMono := FNFe.Det[AIndex].Imposto.IBSCBS.gIBSCBSMono;
  LIBSRem := LMono.gIBSMonoAdRem;
  LIBSVal := LMono.gIBSMonoAdValorem;
  LCBSRem := LMono.gCBSMonoAdRem;
  LCBSVal := LMono.gCBSMonoAdValorem;

  LVazio := NovoTributoMono('', False, 0, 0);
  Result.CBS := LVazio;
  Result.IBSUF := LVazio;
  Result.IBSMun := LVazio;
  LIBSBaseAdRem := False;
  LIBSBase := 0;
  LCBSBaseAdRem := False;
  LCBSBase := 0;

  // IBS
  if (LIBSRem.gMonoPadrao.qBCMono > 0) or (LIBSRem.gMonoPadrao.vIBSMono > 0) then
  begin
    Result.IBSUF := NovoTributoMono(cRotuloMonoIBS, True, LIBSRem.gMonoPadrao.adRemIBS,
      LMono.vTotIBSMonoItem);
    LIBSBaseAdRem := True;
    LIBSBase := LIBSRem.gMonoPadrao.qBCMono;
  end
  else if (LIBSRem.gMonoReten.qBCMonoReten > 0) or (LIBSRem.gMonoReten.vIBSMonoReten > 0) then
  begin
    Result.IBSUF := NovoTributoMono(cRotuloMonoIBS, True, LIBSRem.gMonoReten.adRemIBSReten,
      LMono.vTotIBSMonoItem);
    LIBSBaseAdRem := True;
    LIBSBase := LIBSRem.gMonoReten.qBCMonoReten;
  end
  else if (LIBSVal.gMonoPadrao.vBCMono > 0) or (LIBSVal.gMonoPadrao.vIBSMono > 0) then
  begin
    // a retenção não é separada em UF e Município
    if (LIBSVal.gMonoReten.vIBSMonoReten > 0) then
      Result.IBSUF := NovoTributoMono(cRotuloMonoIBS, False,
        LIBSVal.gMonoPadrao.pAliqMonoUF + LIBSVal.gMonoPadrao.pAliqMonoMun,
        LMono.vTotIBSMonoItem)
    else
    begin
      Result.IBSUF := NovoTributoMono(cRotuloMonoIBSUF, False,
        LIBSVal.gMonoPadrao.pAliqMonoUF, LIBSVal.gMonoPadrao.vIBSMonoUF);
      Result.IBSMun := NovoTributoMono(cRotuloMonoIBSMun, False,
        LIBSVal.gMonoPadrao.pAliqMonoMun, LIBSVal.gMonoPadrao.vIBSMonoMun);
    end;
    LIBSBase := LIBSVal.gMonoPadrao.vBCMono;
  end
  else if (LIBSVal.gMonoReten.vBCMonoReten > 0) or (LIBSVal.gMonoReten.vIBSMonoReten > 0) then
  begin
    Result.IBSUF := NovoTributoMono(cRotuloMonoIBS, False, LIBSVal.gMonoReten.pAliqMonoReten,
      LMono.vTotIBSMonoItem);
    LIBSBase := LIBSVal.gMonoReten.vBCMonoReten;
  end;

  // CBS
  if (LCBSRem.gMonoPadrao.qBCMono > 0) or (LCBSRem.gMonoPadrao.vCBSMono > 0) then
  begin
    Result.CBS := NovoTributoMono(cRotuloMonoCBS, True, LCBSRem.gMonoPadrao.adRemCBS,
      LMono.vTotCBSMonoItem);
    LCBSBaseAdRem := True;
    LCBSBase := LCBSRem.gMonoPadrao.qBCMono;
  end
  else if (LCBSRem.gMonoReten.qBCMonoReten > 0) or (LCBSRem.gMonoReten.vCBSMonoReten > 0) then
  begin
    Result.CBS := NovoTributoMono(cRotuloMonoCBS, True, LCBSRem.gMonoReten.adRemCBSReten,
      LMono.vTotCBSMonoItem);
    LCBSBaseAdRem := True;
    LCBSBase := LCBSRem.gMonoReten.qBCMonoReten;
  end
  else if (LCBSVal.gMonoPadrao.vBCMono > 0) or (LCBSVal.gMonoPadrao.vCBSMono > 0) then
  begin
    Result.CBS := NovoTributoMono(cRotuloMonoCBS, False, LCBSVal.gMonoPadrao.pAliqMonoCBS,
      LMono.vTotCBSMonoItem);
    LCBSBase := LCBSVal.gMonoPadrao.vBCMono;
  end
  else if (LCBSVal.gMonoReten.vBCMonoReten > 0) or (LCBSVal.gMonoReten.vCBSMonoReten > 0) then
  begin
    Result.CBS := NovoTributoMono(cRotuloMonoCBS, False, LCBSVal.gMonoReten.pAliqMonoReten,
      LMono.vTotCBSMonoItem);
    LCBSBase := LCBSVal.gMonoReten.vBCMonoReten;
  end;

  Result.Monofasico := (Result.IBSUF.Rotulo <> '') or (Result.CBS.Rotulo <> '');

  // a coluna tem uma base só para IBS e CBS: a do IBS, ou a da CBS quando não houver IBS
  if (Result.IBSUF.Rotulo <> '') then
  begin
    Result.BaseAdRem := LIBSBaseAdRem;
    Result.Base := LIBSBase;
  end
  else
  begin
    Result.BaseAdRem := LCBSBaseAdRem;
    Result.Base := LCBSBase;
  end;
end;

{ NT 2026.010 item 4.5: o Ad Rem e o Ad Valorem podem coexistir no item; o vIS é o total.
  O schema exige vBCIS e pIS, por isso o Ad Rem puro tem os dois zerados }
function TACBrNFeReportData.ItemIS(AIndex: Integer): TACBrNFeReportDataItemIS;
var
  LIS: TgIS;
begin
  LIS := FNFe.Det[AIndex].Imposto.ISel;

  Result.AdRem := (LIS.adRemIS > 0);
  Result.ColunasAdRem := Result.AdRem and (LIS.vBCIS = 0) and (LIS.pIS = 0);
  Result.uTrib := Trim(LIS.uTrib);
  Result.qTrib := LIS.qTrib;
  Result.adRemIS := LIS.adRemIS;
end;

// NT 2026.010 item 4.8: com os valores comerciais, o unitário tributável sai do total comercial
function TACBrNFeReportData.ValorUnitarioTributavel(AIndex: Integer): Double;
var
  LProd: TProd;
begin
  LProd := FNFe.Det[AIndex].Prod;
  Result := LProd.vUnTrib;

  if UsaValorComercialItem(AIndex) and (LProd.qTrib > 0) then
    Result := Item(AIndex).ValorTotal / LProd.qTrib;
end;

function TACBrNFeReportData.TotaisComerciaisNFe(out ATotais: TACBrNFeReportDataTotaisNFe): Boolean;
var
  LTot: TICMSTot;
  LProd: TProd;
  LTotais: TACBrNFeReportDataTotais;
  LXML, LComercial: TACBrNFeReportDataItem;
  LAjuste, LSeguro: Currency;
  LvSeg, LvOutro: Double;
  I: Integer;
begin
  FillChar(ATotais, SizeOf(ATotais), 0);
  Result := UsaValorComercial;
  if not Result then
    Exit;

  // frete e valor a pagar já são calculados por Totais
  LTotais := Totais;
  ATotais.Frete := LTotais.Frete;
  ATotais.ValorNota := LTotais.ValorAPagar;

  // os demais partem do XML e somam a diferença comercial de cada item. O acréscimo é
  // dividido entre seguro e outras despesas na proporção do XML; as outras ficam com o
  // arredondamento. O desconto não inclui o ICMS desonerado, como o quadro do DANFE
  LTot := FNFe.Total.ICMSTot;
  ATotais.ValorProdutos := LTot.vProd;
  ATotais.Desconto := LTot.vDesc;
  ATotais.Seguro := LTot.vSeg;
  ATotais.Outras := LTot.vOutro;

  for I := 0 to QuantidadeItens - 1 do
  begin
    if not UsaValorComercialItem(I) then
      Continue;

    LXML := ItemXML(I);
    LComercial := ItemComercial(I);
    LProd := FNFe.Det[I].Prod;

    ATotais.ValorProdutos := ATotais.ValorProdutos + LComercial.ValorTotal - LXML.ValorTotal;
    ATotais.Desconto := ATotais.Desconto + LComercial.Desconto - LXML.Desconto;

    LAjuste := LComercial.Acrescimo - LXML.Acrescimo;
    LSeguro := 0;
    LvSeg := LProd.vSeg;
    LvOutro := LProd.vOutro;
    if (LvSeg + LvOutro) > 0 then
      LSeguro := RoundABNT(LAjuste * LvSeg / (LvSeg + LvOutro), 2);

    ATotais.Seguro := ATotais.Seguro + LSeguro;
    ATotais.Outras := ATotais.Outras + LAjuste - LSeguro;
  end;
end;

function TACBrNFeReportData.ExibeICMSMonoReten: Boolean;
begin
  Result := (FNFe.Total.ICMSTot.qBCMonoReten > 0) or
            (FNFe.Total.ICMSTot.vICMSMonoReten > 0);
end;

function TACBrNFeReportData.ExibeIBSCBSMonoReten: Boolean;
begin
  Result := (FNFe.Total.IBSCBSTot.gMono.vIBSMonoReten > 0) or
            (FNFe.Total.IBSCBSTot.gMono.vCBSMonoReten > 0);
end;

function TACBrNFeReportData.ExibeCampoFacultativo(const AValor: Double): Boolean;
begin
  Result := (AValor > 0);
end;

end.
