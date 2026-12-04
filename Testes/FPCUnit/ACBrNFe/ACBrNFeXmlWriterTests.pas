unit ACBrNFeXmlWriterTests;

{$mode ObjFPC}{$H+}

interface

uses
  Classes,
  SysUtils,
  ACBrTests.Util,
  ACBrDFe.Conversao,
  ACBrNFe.Conversao,
  ACBrNFe.Classes,
  ACBrNFe.XmlWriter;

type

  { TNFeXmlWriterTestBase
    Monta uma NF-e minima com um item e gera o XML. Os grupos de imposto sao
    verificados pela presenca das tags no XML gerado. Cada teste recebe uma
    NF-e nova (SetUp/TearDown), entao nao e preciso restaurar valores ao final. }

  TNFeXmlWriterTestBase = class(TTestCase)
  protected
    FNFe: TNFe;
    FWriter: TNFeXmlWriter;
    FXml: string;
    procedure SetUp; override;
    procedure TearDown; override;
    procedure Gerar;
    function Contem(const ATrecho: string): Boolean;
  end;

  { TNFeXmlWriterRegraN0110Test

    Regra de validacao N01-10 (Rejeicao 161 - SVRS, modelo 55):
    Se nao informada a IE do emitente (tag emit/IE):
      - Proibido informar ICMS (tag: ICMS)
      - Proibido informar o ICMS Interestadual (tag: ICMSUFDest)
    Excecao 1: finNFe = 4 (Devolucao)
    Excecao 2: tpNFCredito = 03 (Retorno por Recusa Total na Entrega ou
               Nao Localizacao do Destinatario)

    O writer controla isso pelos flags FpGerarGrupoICMS e
    FpGerarGrupoICMSUFDest. Como sao privados, os testes verificam o efeito
    deles no XML gerado. }

  TNFeXmlWriterRegraN0110Test = class(TNFeXmlWriterTestBase)
  published
    procedure ComIE_GeraICMSeICMSUFDest;
    procedure SemIE_NaoGeraICMSnemICMSUFDest;
    procedure IEIsento_GeraICMSeICMSUFDest;
    procedure IESomentePontuacao_NaoGeraICMSnemICMSUFDest;
    procedure SemIE_Devolucao_GeraICMSeICMSUFDest;
    procedure SemIE_CreditoRetorno_GeraICMS;
    procedure NFCeSemIE_GeraICMS;
    procedure SemIE_DebitoPagamentoAntecipado_NaoGeraICMSPrevisto;
  end;

  { TNFeXmlWriterRegraB2580Test

    Regra de validacao B25-80 (Rejeicao 1001 - NF-e com finalidade de debito
    ou credito somente para IBS/CBS), implementada em GerarDetImposto:

    Se finNFe = 5 ou 6 (credito/debito) ou tpOperGov = 2 (Recebimento do
    pagamento), proibido informar ICMS, ISSQN, IPI, II, PIS, PISST, COFINS,
    COFINSST, ICMSUFDest ou impostoDevol.
    Excecao 1: a regra nao se aplica para
      - tpNFCredito = 03 Retorno por Recusa Total / Nao Localizacao
      - tpNFCredito = 04 Reducao de valores
      - tpNFCredito = 06 Retorno por recusa parcial na entrega
      - tpNFDebito  = 07 Perda em estoque
    Excecao 2: tpNFDebito = 06 (Pagamento Antecipado) permite PIS, PISST,
               COFINS e COFINSST em NF-e com data de emissao em 2026.
    Excecao 3: tpNFDebito = 06 permite IPI.
    Excecao 4: tpNFDebito = 06 permite o grupo ICMS/ICMSPrevistoPagtoAntecip.

    Por enquanto estes testes verificam somente o grupo ICMS. }

  TNFeXmlWriterRegraB2580Test = class(TNFeXmlWriterTestBase)
  private
    procedure ConfigurarDebito(ATipo: TtpNFDebito);
    procedure ConfigurarCredito(ATipo: TtpNFCredito);
  published
    // NF-e normal: a regra nao se aplica
    procedure Normal_GeraICMS;

    // tpOperGov (compras governamentais)
    procedure Normal_tpOperGov1Fornecimento_GeraICMS;
    procedure Normal_tpOperGov2RecebimentoPag_NaoGeraICMS;
    procedure Normal_tpOperGov3FornecimentoPagRealizado_GeraICMS;
    procedure Normal_tpOperGov4RecebimentoPagFornecPosterior_GeraICMS;

    // Credito: regra se aplica
    procedure Credito_MultaJuros_NaoGeraICMS;
    procedure Credito_ApropriacaoCreditoPresumido_NaoGeraICMS;
    procedure Credito_TransferenciaCreditoSucessao_NaoGeraICMS;

    // Credito: Excecao 1
    procedure Credito_Retorno_GeraICMS;
    procedure Credito_ReducaoValores_GeraICMS;
    procedure Credito_RetornoRecusaParcial_GeraICMS;

    // Debito: regra se aplica
    procedure Debito_TransferenciaCreditoCooperativa_NaoGeraICMS;
    procedure Debito_Anulacao_NaoGeraICMS;
    procedure Debito_DebitosNaoProcessadas_NaoGeraICMS;
    procedure Debito_MultaJuros_NaoGeraICMS;
    procedure Debito_TransferenciaCreditoSucessao_NaoGeraICMS;
    procedure Debito_DesenquadramentoSN_NaoGeraICMS;

    // Debito: Excecao 1
    procedure Debito_PerdaEmEstoque_GeraICMS;

    // Debito Pagamento Antecipado: Excecao 4
    procedure Debito_PagamentoAntecipado_GeraICMSPrevistoPagtoAntecip;
    procedure Debito_PagamentoAntecipado_ICMSDiferenteDoPrevisto_NaoGeraICMS;
    procedure Debito_PagamentoAntecipado_SimplesNacional_GeraICMSPrevistoPagtoAntecip;

    // tpOperGov=4 com ICMS Previsto (NB01-30)
    procedure Normal_tpOperGov4_ICMSPrevisto_GeraICMSPrevistoPagtoAntecip;
  end;

implementation

{ TNFeXmlWriterTestBase }

procedure TNFeXmlWriterTestBase.SetUp;
begin
  inherited SetUp;
  FNFe := TNFe.Create;
  FNFe.infNFe.Versao := 4.00;
  FNFe.Ide.modelo := 55;
  FNFe.Ide.finNFe := fnNormal;
  FNFe.Emit.CRT := crtRegimeNormal;
  FNFe.Emit.IE := '123456789';

  with FNFe.Det.New do
  begin
    Prod.nItem := 1;
    // CST preenchido: com cstVazio e regime normal o grupo ICMS nunca sai
    Imposto.ICMS.CST := cst00;
    // pICMSInterPart > 0: sem isso o grupo ICMSUFDest nunca sai
    Imposto.ICMSUFDest.pICMSInterPart := 100;
    Imposto.IBSCBS.CST := cst000;
    Imposto.IBSCBS.cClassTrib := '000001';
  end;

  FWriter := TNFeXmlWriter.Create(FNFe);
  FWriter.ModeloDF := moNFe;
  FXml := '';
end;

procedure TNFeXmlWriterTestBase.TearDown;
begin
  FreeAndNil(FWriter);
  FreeAndNil(FNFe);
  inherited TearDown;
end;

procedure TNFeXmlWriterTestBase.Gerar;
begin
  FWriter.GerarXml;
  FXml := string(FWriter.Document.Xml);
end;

function TNFeXmlWriterTestBase.Contem(const ATrecho: string): Boolean;
begin
  // Usar a tag com '>' para nao confundir, por exemplo, <ICMS> com <ICMSTot>
  Result := Pos(ATrecho, FXml) > 0;
end;

{ TNFeXmlWriterRegraN0110Test }

procedure TNFeXmlWriterRegraN0110Test.ComIE_GeraICMSeICMSUFDest;
begin
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'Com IE deveria gerar <ICMS>');
  CheckTrue(Contem('<ICMSUFDest>'), 'Com IE deveria gerar <ICMSUFDest>');
end;

procedure TNFeXmlWriterRegraN0110Test.SemIE_NaoGeraICMSnemICMSUFDest;
begin
  FNFe.Emit.IE := '';
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV N01-10 | Sem IE nao deveria gerar <ICMS>');
  CheckFalse(Contem('<ICMSUFDest>'), 'RV N01-10 | Sem IE nao deveria gerar <ICMSUFDest>');
end;

procedure TNFeXmlWriterRegraN0110Test.IEIsento_GeraICMSeICMSUFDest;
begin
  FNFe.Emit.IE := 'ISENTO';
  Gerar;
  CheckTrue(Contem('<IE>ISENTO</IE>'), 'Pre-condicao: tag emit/IE deveria sair com ISENTO');
  CheckTrue(Contem('<ICMS>'), 'IE=ISENTO e IE informada: deveria gerar <ICMS>');
  CheckTrue(Contem('<ICMSUFDest>'), 'IE=ISENTO e IE informada: deveria gerar <ICMSUFDest>');
end;

procedure TNFeXmlWriterRegraN0110Test.IESomentePontuacao_NaoGeraICMSnemICMSUFDest;
begin
  // A tag emit/IE e escrita com OnlyNumber: so pontuacao resulta em tag omitida
  FNFe.Emit.IE := '.-';
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV N01-10 | IE sem digitos nao deveria gerar <ICMS>');
  CheckFalse(Contem('<ICMSUFDest>'), 'RV N01-10 | IE sem digitos nao deveria gerar <ICMSUFDest>');
end;

procedure TNFeXmlWriterRegraN0110Test.SemIE_Devolucao_GeraICMSeICMSUFDest;
begin
  FNFe.Emit.IE := '';
  FNFe.Ide.finNFe := fnDevolucao;
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'RV N01-10 Excecao 1 | finNFe=4: deveria gerar <ICMS>');
  CheckTrue(Contem('<ICMSUFDest>'), 'RV N01-10 Excecao 1 | finNFe=4: deveria gerar <ICMSUFDest>');
end;

procedure TNFeXmlWriterRegraN0110Test.SemIE_CreditoRetorno_GeraICMS;
begin
  FNFe.Emit.IE := '';
  FNFe.Ide.finNFe := fnCredito;
  FNFe.Ide.tpNFCredito := tcRetorno;
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'RV N01-10 Excecao 2 | tpNFCredito=03: deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraN0110Test.NFCeSemIE_GeraICMS;
begin
  // A condicional usa a propriedade ModeloDF do writer, e nao Ide.modelo:
  // os dois precisam indicar NFC-e
  FNFe.Ide.modelo := 65;
  FWriter.ModeloDF := moNFCe;
  FNFe.Emit.IE := '';
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'RV N01-10 vale so para modelo 55: NFC-e sem IE deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraN0110Test.SemIE_DebitoPagamentoAntecipado_NaoGeraICMSPrevisto;
begin
  { Conflito entre regras da NT:
    - N01-10 proibe o grupo ICMS sem IE (excecoes: finNFe=4 e tpNFCredito=03);
    - NB01-30 (a partir de 2027) exige o ICMSPrevistoPagtoAntecip, que fica
      dentro do grupo ICMS, quando tpNFDebito=06.
    O writer segue a N01-10. Este teste registra esse comportamento; se a NT
    passar a abrir excecao para o NB01, ele deve ser revisto. }
  FNFe.Emit.IE := '';
  FNFe.Ide.finNFe := fnDebito;
  FNFe.Ide.tpNFDebito := tdPagamentoAntecipado;
  FNFe.Det[0].Imposto.ICMS.CST := cstICMSPrevisto;
  FNFe.Det[0].Imposto.ICMS.vICMSPrevisto := 18;
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV N01-10 | Sem IE nao deveria gerar <ICMS>, nem com ICMS Previsto');
  CheckFalse(Contem('<ICMSPrevistoPagtoAntecip>'),
    'RV N01-10 | Sem IE nao deveria gerar <ICMSPrevistoPagtoAntecip>');
end;

{ TNFeXmlWriterRegraB2580Test }

procedure TNFeXmlWriterRegraB2580Test.ConfigurarDebito(ATipo: TtpNFDebito);
begin
  FNFe.Ide.finNFe := fnDebito;
  FNFe.Ide.tpNFDebito := ATipo;
end;

procedure TNFeXmlWriterRegraB2580Test.ConfigurarCredito(ATipo: TtpNFCredito);
begin
  FNFe.Ide.finNFe := fnCredito;
  FNFe.Ide.tpNFCredito := ATipo;
end;

// NF-e normal

procedure TNFeXmlWriterRegraB2580Test.Normal_GeraICMS;
begin
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'NF-e normal deveria gerar <ICMS>');
end;

// tpOperGov

procedure TNFeXmlWriterRegraB2580Test.Normal_tpOperGov1Fornecimento_GeraICMS;
begin
  FNFe.Ide.gCompraGov.tpOperGov := togFornecimento;
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'tpOperGov=1 nao esta na regra, deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Normal_tpOperGov2RecebimentoPag_NaoGeraICMS;
begin
  FNFe.Ide.gCompraGov.tpOperGov := togRecebimentoPag;
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV B25-80 | tpOperGov=2 nao deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Normal_tpOperGov3FornecimentoPagRealizado_GeraICMS;
begin
  FNFe.Ide.gCompraGov.tpOperGov := togFornecimentoPagRealizado;
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'tpOperGov=3 nao esta na regra, deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Normal_tpOperGov4RecebimentoPagFornecPosterior_GeraICMS;
begin
  FNFe.Ide.gCompraGov.tpOperGov := togRecebimentoPagFornecPosterior;
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'tpOperGov=4 nao esta na regra, deveria gerar <ICMS>');
end;

// Credito: regra se aplica

procedure TNFeXmlWriterRegraB2580Test.Credito_MultaJuros_NaoGeraICMS;
begin
  ConfigurarCredito(tcMultaJuros);
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV B25-80 | Credito tpNFCredito=01 nao deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Credito_ApropriacaoCreditoPresumido_NaoGeraICMS;
begin
  ConfigurarCredito(tcApropriacaoCreditoPresumido);
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV B25-80 | Credito tpNFCredito=02 nao deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Credito_TransferenciaCreditoSucessao_NaoGeraICMS;
begin
  ConfigurarCredito(tcTransferenciaCreditoSucessao);
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV B25-80 | Credito tpNFCredito=05 nao deveria gerar <ICMS>');
end;

// Credito: Excecao 1

procedure TNFeXmlWriterRegraB2580Test.Credito_Retorno_GeraICMS;
begin
  ConfigurarCredito(tcRetorno);
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'RV B25-80 Excecao 1 | tpNFCredito=03 deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Credito_ReducaoValores_GeraICMS;
begin
  ConfigurarCredito(tcReducaoValores);
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'RV B25-80 Excecao 1 | tpNFCredito=04 deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Credito_RetornoRecusaParcial_GeraICMS;
begin
  ConfigurarCredito(tcRetornoRecusaParcial);
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'RV B25-80 Excecao 1 | tpNFCredito=06 deveria gerar <ICMS>');
end;

// Debito: regra se aplica

procedure TNFeXmlWriterRegraB2580Test.Debito_TransferenciaCreditoCooperativa_NaoGeraICMS;
begin
  ConfigurarDebito(tdTransferenciaCreditoCooperativa);
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV B25-80 | Debito tpNFDebito=01 nao deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Debito_Anulacao_NaoGeraICMS;
begin
  ConfigurarDebito(tdAnulacao);
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV B25-80 | Debito tpNFDebito=02 nao deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Debito_DebitosNaoProcessadas_NaoGeraICMS;
begin
  ConfigurarDebito(tdDebitosNaoProcessadas);
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV B25-80 | Debito tpNFDebito=03 nao deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Debito_MultaJuros_NaoGeraICMS;
begin
  ConfigurarDebito(tdMultaJuros);
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV B25-80 | Debito tpNFDebito=04 nao deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Debito_TransferenciaCreditoSucessao_NaoGeraICMS;
begin
  ConfigurarDebito(tdTransferenciaCreditoSucessao);
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV B25-80 | Debito tpNFDebito=05 nao deveria gerar <ICMS>');
end;

procedure TNFeXmlWriterRegraB2580Test.Debito_DesenquadramentoSN_NaoGeraICMS;
begin
  ConfigurarDebito(tdDesenquadramentodoSN);
  Gerar;
  CheckFalse(Contem('<ICMS>'), 'RV B25-80 | Debito tpNFDebito=08 nao deveria gerar <ICMS>');
end;

// Debito: Excecao 1

procedure TNFeXmlWriterRegraB2580Test.Debito_PerdaEmEstoque_GeraICMS;
begin
  ConfigurarDebito(tdPerdaEmEstoque);
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'RV B25-80 Excecao 1 | tpNFDebito=07 deveria gerar <ICMS>');
end;

// Debito Pagamento Antecipado: Excecao 4

procedure TNFeXmlWriterRegraB2580Test.Debito_PagamentoAntecipado_GeraICMSPrevistoPagtoAntecip;
begin
  ConfigurarDebito(tdPagamentoAntecipado);
  FNFe.Det[0].Imposto.ICMS.CST := cstICMSPrevisto;
  FNFe.Det[0].Imposto.ICMS.vICMSPrevisto := 18;
  Gerar;
  CheckTrue(Contem('<ICMS>'), 'RV B25-80 Excecao 4 | tpNFDebito=06 deveria gerar <ICMS>');
  CheckTrue(Contem('<ICMSPrevistoPagtoAntecip>'),
    'RV B25-80 Excecao 4 | tpNFDebito=06 deveria gerar <ICMSPrevistoPagtoAntecip>');
end;

procedure TNFeXmlWriterRegraB2580Test.Debito_PagamentoAntecipado_ICMSDiferenteDoPrevisto_NaoGeraICMS;
begin
  // A Excecao 4 libera somente o grupo ICMS/ICMSPrevistoPagtoAntecip
  ConfigurarDebito(tdPagamentoAntecipado);
  FNFe.Det[0].Imposto.ICMS.CST := cst00;
  Gerar;
  CheckFalse(Contem('<ICMS00>'),
    'RV B25-80 Excecao 4 | tpNFDebito=06 so permite ICMSPrevistoPagtoAntecip, nao deveria gerar <ICMS00> com CST 00');
end;

procedure TNFeXmlWriterRegraB2580Test.Debito_PagamentoAntecipado_SimplesNacional_GeraICMSPrevistoPagtoAntecip;
begin
  // No Simples Nacional o ICMS Previsto tem um caminho proprio em
  // GerarDetImpostoICMS e substitui o grupo ICMSSN
  FNFe.Emit.CRT := crtSimplesNacional;
  ConfigurarDebito(tdPagamentoAntecipado);
  FNFe.Det[0].Imposto.ICMS.CST := cstICMSPrevisto;
  FNFe.Det[0].Imposto.ICMS.vICMSPrevisto := 18;
  Gerar;
  CheckTrue(Contem('<ICMSPrevistoPagtoAntecip>'),
    'RV B25-80 Excecao 4 | Simples Nacional com tpNFDebito=06 deveria gerar <ICMSPrevistoPagtoAntecip>');
  CheckFalse(Contem('<ICMSSN'),
    'Simples Nacional com ICMS Previsto nao deveria gerar grupo ICMSSN');
end;

// tpOperGov=4 com ICMS Previsto (NB01-30)

procedure TNFeXmlWriterRegraB2580Test.Normal_tpOperGov4_ICMSPrevisto_GeraICMSPrevistoPagtoAntecip;
begin
  FNFe.Ide.gCompraGov.tpOperGov := togRecebimentoPagFornecPosterior;
  FNFe.Det[0].Imposto.ICMS.CST := cstICMSPrevisto;
  FNFe.Det[0].Imposto.ICMS.vICMSPrevisto := 18;
  Gerar;
  CheckTrue(Contem('<ICMSPrevistoPagtoAntecip>'),
    'RV NB01-30 | tpOperGov=4 deveria gerar <ICMSPrevistoPagtoAntecip>');
end;

initialization
  _RegisterTest('ACBrNFeXmlWriter.RegraN0110', TNFeXmlWriterRegraN0110Test);
  _RegisterTest('ACBrNFeXmlWriter.RegraB2580', TNFeXmlWriterRegraB2580Test);

end.
