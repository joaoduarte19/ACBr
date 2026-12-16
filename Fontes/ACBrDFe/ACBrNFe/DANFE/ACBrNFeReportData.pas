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

  { TACBrNFeReportData }

  TACBrNFeReportData = class
  private
    FDANFe: TACBrDFeReport;
    FNFe: TNFe;

    procedure SetNFe(const AValue: TNFe);
    function CalcularTroco: Currency;
    function ValorCobrado: Currency;
    function UsaValorComercial: Boolean;
    function TributosTotais: Currency;
    function CBSItem(ADet: TDetCollectionItem): Currency;
    function IBSItem(ADet: TDetCollectionItem): Currency;
    function TributosItem(ADet: TDetCollectionItem): Currency;
    function TributosPorQuantidadeItem(ADet: TDetCollectionItem): Currency;
    function NovoTributo(const ARotulo: String; const AValor: Currency): TACBrNFeReportDataTributo;
    function ListarTributos: TACBrNFeReportDataTributosLista;
    function ItemXML(AIndex: Integer): TACBrNFeReportDataItem;
    function ItemComercial(AIndex: Integer): TACBrNFeReportDataItem;
  public
    // ADANFe deve ser um TACBrDFeDANFeReport. É declarado como TACBrDFeReport para que
    // ACBrDFeDANFeReport possa usar esta unit na interface, sem referência circular
    constructor Create(ADANFe: TACBrDFeReport; ANFe: TNFe);

    function TipoDocumento: TACBrNFeReportDataTipo;
    // Homologação: sempre. Produção: emissão a partir de 01/01/2027
    function AplicaRegras2027: Boolean;
    // True quando AplicaRegras2027 e IBS, CBS e IS foram cobrados além do vNF, ou seja, não
    // estão no vProd. Compara com o vNFTot; se não informado, com os pagamentos
    function TributosPorFora: Boolean;
    function Totais: TACBrNFeReportDataTotais;
    function QuantidadeItens: Integer;
    function Item(AIndex: Integer): TACBrNFeReportDataItem;

    // Bloco "TRIBUTOS MERAMENTE INFORMATIVOS": totais do XML, só os que têm valor.
    // Sem AplicaRegras2027 nenhum é informado: os tributos ainda não integram o valor a pagar.
    // Tributos: um campo por tributo, para layout fixo (datasets do FastReport)
    function Tributos: TACBrNFeReportDataTributos;
    // QuantidadeTributos e Tributo: os mesmos dados em lista, para imprimir linha a linha
    function QuantidadeTributos: Integer;
    function Tributo(AIndex: Integer): TACBrNFeReportDataTributo;
    function TituloTributos: String;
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
  cAnoInicioRegras2027 = 2027;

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
            (YearOf(FNFe.Ide.dEmi) >= cAnoInicioRegras2027);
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

// O Simplificado Tipo 2 imprime IBS, CBS e IS como linhas somadas ao total. Com o valor
// comercial nos itens, os tributos apareceriam duas vezes
function TACBrNFeReportData.UsaValorComercial: Boolean;
begin
  Result := TributosPorFora and (TipoDocumento <> rdtNFeSimplificadoTipo2);
end;

function TACBrNFeReportData.Totais: TACBrNFeReportDataTotais;
var
  LTot: TICMSTot;
  LXML, LComercial: TACBrNFeReportDataItem;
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
    Result.ValorAPagar := LTot.vNF;

  if not UsaValorComercial then
    Exit;

  // soma só a diferença de cada item, para preservar os totais do XML
  for I := 0 to QuantidadeItens - 1 do
  begin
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
  if UsaValorComercial then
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

end.
