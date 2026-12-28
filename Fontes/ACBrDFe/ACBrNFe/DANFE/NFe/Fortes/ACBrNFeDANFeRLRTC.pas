{******************************************************************************}
{ Projeto: Componentes ACBr                                                    }
{  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
{ mentos de Automação Comercial utilizados no Brasil                           }
{                                                                              }
{ Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
{                                                                              }
{ Colaboradores nesse arquivo: Daniel Morais                                   }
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

unit ACBrNFeDANFeRLRTC;

interface

uses
  SysUtils,
  Classes,
  Controls,
  Forms,
  ACBrNFe.Classes,
  ACBrNFeDANFeRTC,
  ACBrNFeReportData,
  ACBrNFeDANFeRLClass,
  RLReport,
  RLPDFFilter,
  RLFilters;

const
  cDuplicatasPorLinha = 3;
  cCelulasPorDuplicata = 3;

type

  { TfrlDANFeRLRTC }

  TfrlDANFeRLRTC = class(TForm)
    RLNFe: TRLReport;
    RLPDFFilter1: TRLPDFFilter;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    FFontesAjustadas: Boolean;
    FTitulosImpressos: array of TRLBand;
    FBandaFatura: TRLBand;
    FTopoCelulas: Integer;
    FAlturaCelula: Integer;
    FLinhasImpressas: Integer;
    FFaturaIniciada: Boolean;
    procedure AdicionaInformacaoPDF;
    procedure AjustarEscala;
    procedure AjustarFontesControle(AControle: TWinControl);
    procedure AjustarEmitente;
    function LocalizarPorTag(AControle: TWinControl; ATag: Integer): TControl;
    class function CriarReport(ADANFe: TACBrNFeDANFeRL; ANFe: TNFe): TfrlDANFeRLRTC;
    procedure rlbTituloBeforePrint(Sender: TObject; var PrintIt: Boolean);
    procedure rlbTituloAfterPrint(Sender: TObject);
    procedure rlbFaturaBeforePrint(Sender: TObject; var PrintIt: Boolean);
  protected
    fpNFe: TNFe;
    fpDANFe: TACBrNFeDANFeRL;
    fpRTC: TACBrNFeDANFeRTC;
    fpReportData: TACBrNFeReportData;
    fpCelulasFatura: array of TRLPanel;
    fpCelulasDuplicatas: array of TRLPanel;
    fpLinhasDuplicatas: Integer;

    procedure AjustarFontes;
    procedure PrepararTitulos(ABandaFatura: TRLBand; ATopoCelulas, AAlturaCelula: Integer);
    function AlturaLivreFatura: Integer; virtual; abstract;
  public
    class procedure Imprimir(ADANFe: TACBrNFeDANFeRL; ANotas: array of TNFe);
    class procedure SalvarPDF(ADANFe: TACBrNFeDANFeRL; ANFe: TNFe; const AFile: String); overload;
    class procedure SalvarPDF(ADANFe: TACBrNFeDANFeRL; ANFe: TNFe; AStream: TStream); overload;
  end;

implementation

uses
  Graphics,
  Math,
  ACBrUtil.Base,
  ACBrUtil.Strings,
  ACBrUtil.DateTime,
  ACBrDFeReportFortes;

type
  THackRLBand = class(TRLBand);

const
  { Valores padrão de TFonte (ACBrNFeDANFeRLClass) }
  cTamanhoFontePadrao = 8;
  cTamanhoFonteEnderecoClassico = 7;

{$IfNDef FPC}
 {$R *.dfm}
{$Else}
 {$R *.lfm}
{$EndIf}

{ TfrlDANFeRLRTC }

class function TfrlDANFeRLRTC.CriarReport(ADANFe: TACBrNFeDANFeRL;
  ANFe: TNFe): TfrlDANFeRLRTC;
begin
  Result := Create(nil);
  try
    Result.fpNFe := ANFe;
    Result.fpDANFe := ADANFe;
    Result.fpRTC := TACBrNFeDANFeRTC.Create(ANFe);
    Result.fpReportData := TACBrNFeReportData.Create(ADANFe, ANFe);
    Result.AjustarEscala;
  except
    Result.Free;
    raise;
  end;
end;

procedure TfrlDANFeRLRTC.AdicionaInformacaoPDF;
var
  LNNF: String;
begin
  if fpDANFe.FormatarNumeroDocumento then
    LNNF := FormatFloat('000,000,000', fpNFe.Ide.nNF)
  else
    LNNF := IntToStr(fpNFe.Ide.nNF);

  RLPDFFilter1.DocumentInfo.Title := ACBrStr('DANFE - Nota fiscal nº ') + LNNF;
  RLPDFFilter1.DocumentInfo.KeyWords := ACBrStr('Número:') + LNNF +
    ACBrStr('; Data de emissão: ') + FormatDateBr(fpNFe.Ide.dEmi) + ACBrStr('; Destinatário: ') + fpNFe.Dest.xNome +
    '; CNPJ: ' + fpNFe.Dest.CNPJCPF + '; Valor total: ' + FormatFloatBr(fpNFe.Total.ICMSTot.vNF);
end;

procedure TfrlDANFeRLRTC.AjustarEscala;
begin
  if fpDANFe.AlterarEscalaPadrao then
  begin
    Scaled := False;
    ScaleBy(fpDANFe.NovaEscala, Screen.PixelsPerInch);
  end;
end;

procedure TfrlDANFeRLRTC.AjustarFontes;
var
  I: Integer;
begin
  { Aplica as propriedades de Fonte somente quando diferentes do padrão de
    TFonte. Sem configuração, o DANFe RTC mantém as fontes do leiaute }
  if FFontesAjustadas then
    Exit;

  FFontesAjustadas := True;

  for I := 0 to (RLNFe.ControlCount - 1) do
  begin
    if (RLNFe.Controls[I] is TRLBand) then
      AjustarFontesControle(TRLBand(RLNFe.Controls[I]));
  end;

  AjustarEmitente;
end;

procedure TfrlDANFeRLRTC.AjustarFontesControle(AControle: TWinControl);
var
  I: Integer;
  LControle: TControl;
  LFonte: TFont;
  LFonteDANFe: TFonte;
  LValorAlterado: Boolean;
begin
  LFonteDANFe := fpDANFe.Fonte;
  LValorAlterado := (LFonteDANFe.TamanhoFonteDemaisCampos <> cTamanhoFontePadrao) or
    LFonteDANFe.Negrito or (LFonteDANFe.Nome = nfCourierNew);

  for I := 0 to (AControle.ControlCount - 1) do
  begin
    LControle := AControle.Controls[I];

    if (LControle is TRLPanel) then
    begin
      AjustarFontesControle(TRLPanel(LControle));
      Continue;
    end;

    if (LControle is TRLLabel) then
      LFonte := TRLLabel(LControle).Font
    else if (LControle is TRLMemo) then
      LFonte := TRLMemo(LControle).Font
    else if (LControle is TRLSystemInfo) then
      LFonte := TRLSystemInfo(LControle).Font
    else
      Continue;

    case LControle.Tag of
      4:
        if (LFonteDANFe.TamanhoFonteRazaoSocial <> cTamanhoFontePadrao) then
          LFonte.Size := LFonteDANFe.TamanhoFonteRazaoSocial;

      3:
        if (LFonteDANFe.TamanhoFonteEndereco > 0) and
           (LFonteDANFe.TamanhoFonteEndereco <> cTamanhoFonteEnderecoClassico) then
          LFonte.Size := LFonteDANFe.TamanhoFonteEndereco;

      20:
        if (LFonteDANFe.TamanhoFonteInformacoesComplementares <> cTamanhoFontePadrao) then
          LFonte.Size := LFonteDANFe.TamanhoFonteInformacoesComplementares;

      703:
        begin
          if (LFonteDANFe.TamanhoFonteDemaisCampos <> cTamanhoFontePadrao) then
            LFonte.Size := LFonteDANFe.TamanhoFonteDemaisCampos;

          if LFonteDANFe.Negrito then
            LFonte.Style := [fsBold];
        end;
    end;

    { O leiaute RTC já usa Arial; Times New Roman é o padrão de TFonte }
    if (LFonteDANFe.Nome = nfCourierNew) then
    begin
      LFonte.Name := 'Courier New';
      if (LControle.Tag = 703) or (LControle.Tag = 704) then
        LFonte.Size := LFonte.Size - 1;
    end;

    { Valor alinhado à direita passa para a esquerda, como no DANFE clássico:
      com a fonte alterada, o texto pode passar da borda do quadro }
    if LValorAlterado and (LControle.Tag = 703) and (LControle is TRLLabel) and
       (TRLLabel(LControle).Alignment = taRightJustify) then
      TRLLabel(LControle).Alignment := taLeftJustify;
  end;
end;

procedure TfrlDANFeRLRTC.AjustarEmitente;
var
  LRazao, LEndereco: TControl;
  LBitmap: TBitmap;
  LRazaoAlterada: Boolean;
  LAltura, LAlturaLinha: Integer;
begin
  { Razão social e endereço com fonte alterada ficam no quadro do emitente:
    o que não couber é cortado no quadro, como no DANFE clássico }
  LRazaoAlterada := (fpDANFe.Fonte.TamanhoFonteRazaoSocial <> cTamanhoFontePadrao) or
    (fpDANFe.Fonte.Nome = nfCourierNew);
  if not LRazaoAlterada and
     ((fpDANFe.Fonte.TamanhoFonteEndereco = 0) or
      (fpDANFe.Fonte.TamanhoFonteEndereco = cTamanhoFonteEnderecoClassico)) then
    Exit;

  LRazao := LocalizarPorTag(RLNFe, 4);
  LEndereco := LocalizarPorTag(RLNFe, 3);
  if not ((LRazao is TRLMemo) and (LEndereco is TRLMemo)) or
     not (LRazao.Visible and LEndereco.Visible) or (LRazao.Parent <> LEndereco.Parent) then
    Exit;

  LBitmap := TBitmap.Create;
  try
    LBitmap.Width := 1;
    LBitmap.Height := 1;

    { Razão social com altura para duas linhas da nova fonte }
    if LRazaoAlterada then
    begin
      LBitmap.Canvas.Font.Assign(TRLMemo(LRazao).Font);
      TRLMemo(LRazao).AutoSize := False;
      LRazao.Height := Max(LRazao.Height, 2 * LBitmap.Canvas.TextHeight('Hg'));
    end;

    { Endereço logo abaixo da razão social, até o fim do quadro, só com
      linhas inteiras: a última linha não passa da borda do quadro }
    LEndereco.Top := Max(LEndereco.Top, LRazao.Top + LRazao.Height);
    TRLMemo(LEndereco).AutoSize := False;
    LAltura := Max(0, LEndereco.Parent.Height - LEndereco.Top - 2);
    LBitmap.Canvas.Font.Assign(TRLMemo(LEndereco).Font);
    LAlturaLinha := LBitmap.Canvas.TextHeight('Hg');
    if (LAlturaLinha > 0) then
      LAltura := (LAltura div LAlturaLinha) * LAlturaLinha;
    LEndereco.Height := LAltura;
  finally
    LBitmap.Free;
  end;
end;

procedure TfrlDANFeRLRTC.PrepararTitulos(ABandaFatura: TRLBand;
  ATopoCelulas, AAlturaCelula: Integer);
var
  I, LLinhasFolha: Integer;
  LBand: TRLBand;
begin
  { Quando os quadros iniciais (btTitle) nao cabem na primeira folha, o Fortes
    reimprime na folha seguinte os que ja foram impressos. Cada quadro deve
    sair uma unica vez }
  SetLength(FTitulosImpressos, 0);
  for I := 0 to (RLNFe.ControlCount - 1) do
  begin
    if not (RLNFe.Controls[I] is TRLBand) then
      Continue;

    LBand := TRLBand(RLNFe.Controls[I]);
    if (LBand.BandType = btTitle) then
    begin
      LBand.BeforePrint := rlbTituloBeforePrint;
      LBand.AfterPrint := rlbTituloAfterPrint;
    end;
  end;

  FBandaFatura := ABandaFatura;
  FTopoCelulas := ATopoCelulas;
  FAlturaCelula := AAlturaCelula;
  FLinhasImpressas := 0;
  FFaturaIniciada := False;
  FBandaFatura.BeforePrint := rlbFaturaBeforePrint;
  FBandaFatura.AfterPrint := nil;
  LLinhasFolha := Max(1, (AlturaLivreFatura - FTopoCelulas - 1) div (FAlturaCelula - 1));
  FBandaFatura.CarbonCopies := (fpLinhasDuplicatas div LLinhasFolha) + 2;
end;

procedure TfrlDANFeRLRTC.rlbFaturaBeforePrint(Sender: TObject;
  var PrintIt: Boolean);
var
  I, LAlturaLivre, LTopo, LLinhas, LRestantes, LLinha: Integer;
begin
  LRestantes := fpLinhasDuplicatas - FLinhasImpressas;
  PrintIt := (not FFaturaIniciada) or (LRestantes > 0);
  if not PrintIt then
    Exit;

  LTopo := FTopoCelulas;
  if (not FFaturaIniciada) and (Length(fpCelulasFatura) > 0) then
    LTopo := LTopo + (FAlturaCelula - 1);

  LAlturaLivre := 0;
  THackRLBand(FBandaFatura).HeightFits(0, LAlturaLivre);
  LLinhas := (LAlturaLivre - LTopo - 1) div (FAlturaCelula - 1);
  if (LLinhas < Min(LRestantes, 1)) then
    LLinhas := (AlturaLivreFatura - LTopo - 1) div (FAlturaCelula - 1);
  LLinhas := Max(Min(LLinhas, LRestantes), Min(LRestantes, 1));

  for I := 0 to High(fpCelulasFatura) do
    fpCelulasFatura[I].Visible := not FFaturaIniciada;

  for I := 0 to High(fpCelulasDuplicatas) do
  begin
    LLinha := (I div (cDuplicatasPorLinha * cCelulasPorDuplicata)) - FLinhasImpressas;
    fpCelulasDuplicatas[I].Visible := (LLinha >= 0) and (LLinha < LLinhas);
    if fpCelulasDuplicatas[I].Visible then
      fpCelulasDuplicatas[I].Top := LTopo + LLinha * (FAlturaCelula - 1);
  end;

  FBandaFatura.Height := LTopo + LLinhas * (FAlturaCelula - 1) + 1;
  FLinhasImpressas := FLinhasImpressas + LLinhas;
  FFaturaIniciada := True;
end;

procedure TfrlDANFeRLRTC.rlbTituloBeforePrint(Sender: TObject;
  var PrintIt: Boolean);
var
  I: Integer;
begin
  for I := 0 to High(FTitulosImpressos) do
  begin
    if (FTitulosImpressos[I] = Sender) then
    begin
      PrintIt := False;
      Exit;
    end;
  end;
end;

procedure TfrlDANFeRLRTC.rlbTituloAfterPrint(Sender: TObject);
begin
  SetLength(FTitulosImpressos, Length(FTitulosImpressos) + 1);
  FTitulosImpressos[High(FTitulosImpressos)] := TRLBand(Sender);
end;

function TfrlDANFeRLRTC.LocalizarPorTag(AControle: TWinControl; ATag: Integer): TControl;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to (AControle.ControlCount - 1) do
  begin
    if (AControle.Controls[I].Tag = ATag) then
      Result := AControle.Controls[I]
    else if (AControle.Controls[I] is TWinControl) then
      Result := LocalizarPorTag(TWinControl(AControle.Controls[I]), ATag);

    if Assigned(Result) then
      Exit;
  end;
end;

class procedure TfrlDANFeRLRTC.Imprimir(ADANFe: TACBrNFeDANFeRL; ANotas: array of TNFe);
var
  I: Integer;
  LReport: TRLReport;
  LReportNext: TRLCustomReport;
  LReports: array of TfrlDANFeRLRTC;
begin
  if (Length(ANotas) < 1) then
    Exit;

  SetLength(LReports, Length(ANotas));
  try
    for I := 0 to High(ANotas) do
    begin
      LReports[I] := CriarReport(ADANFe, ANotas[I]);
      LReports[I].RLNFe.CompositeOptions.ResetPageNumber := True;
    end;

    LReport := LReports[0].RLNFe;
    for I := 1 to High(LReports) do
    begin
      LReportNext := LReport;
      while (LReportNext.NextReport <> nil) do
        LReportNext := LReportNext.NextReport;

      LReportNext.NextReport := LReports[I].RLNFe;
    end;

    TDFeReportFortes.AjustarReport(LReport, ADANFe);

    if ADANFe.MostraPreview then
    begin
      SelectedFilter := LReports[High(LReports)].RLPDFFilter1;
      LReport.PreviewModal;
    end
    else
      LReport.Print;
  finally
    for I := 0 to High(LReports) do
      FreeAndNil(LReports[I]);

    SetLength(LReports, 0);
  end;
end;

class procedure TfrlDANFeRLRTC.SalvarPDF(ADANFe: TACBrNFeDANFeRL; ANFe: TNFe;
  const AFile: String);
var
  LDANFeReport: TfrlDANFeRLRTC;
begin
  LDANFeReport := CriarReport(ADANFe, ANFe);
  try
    TDFeReportFortes.AjustarReport(LDANFeReport.RLNFe, ADANFe);
    TDFeReportFortes.AjustarFiltroPDF(LDANFeReport.RLPDFFilter1, ADANFe, AFile);

    LDANFeReport.AdicionaInformacaoPDF;

    LDANFeReport.RLNFe.Prepare;
    LDANFeReport.RLPDFFilter1.FilterPages(LDANFeReport.RLNFe.Pages);
  finally
    FreeAndNil(LDANFeReport);
  end;
end;

class procedure TfrlDANFeRLRTC.SalvarPDF(ADANFe: TACBrNFeDANFeRL; ANFe: TNFe;
  AStream: TStream);
var
  LDANFeReport: TfrlDANFeRLRTC;
begin
  LDANFeReport := CriarReport(ADANFe, ANFe);
  try
    TDFeReportFortes.AjustarReport(LDANFeReport.RLNFe, ADANFe);
    LDANFeReport.RLPDFFilter1.ShowProgress := ADANFe.MostraStatus;

    LDANFeReport.AdicionaInformacaoPDF;

    LDANFeReport.RLNFe.Prepare;
    LDANFeReport.RLPDFFilter1.FilterPages(LDANFeReport.RLNFe.Pages, AStream);
  finally
    FreeAndNil(LDANFeReport);
  end;
end;

procedure TfrlDANFeRLRTC.FormCreate(Sender: TObject);
begin
  {$IfNDef FPC}
  Self.Scaled := False;
  {$EndIf}
end;

procedure TfrlDANFeRLRTC.FormDestroy(Sender: TObject);
begin
  FreeAndNil(fpReportData);
  FreeAndNil(fpRTC);
end;

end.
