using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using ACBrLib.Core;
using ACBrLib.Core.DFe;
using ACBrLib.Core.NFe;

namespace ACBrLib.NFe
{
    public sealed class NotaFiscal
    {
        CSTPIS[] CSTPISValues = { CSTPIS.pis04, CSTPIS.pis05, CSTPIS.pis06, CSTPIS.pis07, CSTPIS.pis08, CSTPIS.pis09 };
        CSTCofins[] CSTCofinsValues = { CSTCofins.cof04, CSTCofins.cof05, CSTCofins.cof06, CSTCofins.cof07, CSTCofins.cof08, CSTCofins.cof09 };

        #region Constructor

        public NotaFiscal()
        {
            ProcNFe = new ProcNFe();
            InfNFe = new InfNFe();
            Identificacao = new IdentificacaoNFe();
            Emitente = new EmitenteNFe();
            Avulsa = new AvulsaNFe();
            Destinatario = new DestinatarioNFe();
            Retirada = new RetiradaEntregaNFe();
            Entrega = new RetiradaEntregaNFe();
            AutXML = new List<AutXML>(10);
            Produtos = new List<ProdutoNFe>(990);
            Total = new TotalNFe();
            ISSQNtot = new ISSQNtotNFe();
            RetTrib = new RetTribNFe();
            Transportador = new TransportadorNFe();
            Volumes = new List<VolumeNFe>();
            Fatura = new FaturaNFe();
            Duplicatas = new List<DuplicataNFe>();
            Pagamentos = new List<PagamentoNFe>();
            PgtoVinc = new List<PgtoVincNFe>();
            InfIntermed = new InfIntermedNFe();
            DadosAdicionais = new DadosAdicionaisNFe();
            Exporta = new ExportaNFe();
            Compra = new CompraNFe();
            Cana = new CanaNFe();
            InfNFeSupl = new InfNFeSupl();
            InfRespTec = new InfRespTec();
            Agropecuario = new Agropecuario();

            InfNFe.Versao = "4.00";
        }

        internal NotaFiscal(ACBrIniFile ini) : this()
        {
            ReadFromIni(ini);
        }

        #endregion Constructor

        #region Properties

        public ProcNFe ProcNFe { get; }

        public InfNFe InfNFe { get; }

        public IdentificacaoNFe Identificacao { get; }

        public EmitenteNFe Emitente { get; }

        public AvulsaNFe Avulsa { get; }

        public DestinatarioNFe Destinatario { get; }

        public RetiradaEntregaNFe Retirada { get; }

        public RetiradaEntregaNFe Entrega { get; }

        public List<AutXML> AutXML { get; }

        public List<ProdutoNFe> Produtos { get; }

        public TotalNFe Total { get; }

        public ISSQNtotNFe ISSQNtot { get; }

        public RetTribNFe RetTrib { get; }

        public TransportadorNFe Transportador { get; }

        public List<VolumeNFe> Volumes { get; }

        public FaturaNFe Fatura { get; }

        public List<DuplicataNFe> Duplicatas { get; }

        public List<PagamentoNFe> Pagamentos { get; }

        /// <summary>
        /// Pagamentos vinculados (seções [pgtoVincNN])
        /// </summary>
        public List<PgtoVincNFe> PgtoVinc { get; }

        public InfIntermedNFe InfIntermed { get; }

        public DadosAdicionaisNFe DadosAdicionais { get; }

        public ExportaNFe Exporta { get; }

        public CompraNFe Compra { get; }

        public CanaNFe Cana { get; }

        public InfNFeSupl InfNFeSupl { get; }

        public InfRespTec InfRespTec { get; }

        public Agropecuario Agropecuario { get; }

        #endregion Properties

        #region Methods

        /// <inheritdoc/>
        public override string ToString()
        {
            return WriteToIni().ToString();
        }

        private ACBrIniFile WriteToIni()
        {
            var iniData = new ACBrIniFile();

            if (!string.IsNullOrEmpty(ProcNFe.nProt))
                iniData.WriteToIni(ProcNFe, "procNFe");

            iniData.WriteToIni(InfNFe, "infNFe");
            iniData.WriteToIni(Identificacao, "Identificacao");

            if (Identificacao.gCompraGov.tpEnteGov != TipoEnteGov.tcgNenhum)
                iniData.WriteToIni(Identificacao.gCompraGov, "gCompraGov");

            for (var i = 0; i < Identificacao.gCompraGov.refDFeAnt.Count; i++)
                iniData.WriteToIni(Identificacao.gCompraGov.refDFeAnt[i], $"refDFeAnt{i + 1:000}");

            for (var i = 0; i < Identificacao.gPagAntecipado.Count; i++)
                iniData.WriteToIni(Identificacao.gPagAntecipado[i], $"gPagAntecipado{i + 1:00}");

            for (var i = 0; i < Identificacao.NFref.Count; i++)
                iniData.WriteToIni(Identificacao.NFref[i], $"NFRef{i + 1:000}");

            iniData.WriteToIni(Emitente, "Emitente");
            if (!string.IsNullOrEmpty(Avulsa.CNPJ))
                iniData.WriteToIni(Avulsa, "Avulsa");

            iniData.WriteToIni(Destinatario, "Destinatario");

            if (!string.IsNullOrEmpty(Retirada.xLgr))
                iniData.WriteToIni(Retirada, "Retirada");

            if (!string.IsNullOrEmpty(Entrega.xLgr))
                iniData.WriteToIni(Entrega, "Entrega");

            for (var i = 0; i < AutXML.Count; i++)
                iniData.WriteToIni(AutXML[i], $"autXML{i + 1:00}");

            for (var i = 0; i < Produtos.Count; i++)
                WriteProdutoToIni(iniData, Produtos[i], i + 1);

            if (Agropecuario.GuiaTransito.tpGuia != tpGuiaTransito.tpgNenhum || Agropecuario.Defensivo?.Count > 0)
            {
                iniData.WriteToIni(Agropecuario, "agropecuario");

                for (var i = 0; i < Agropecuario.Defensivo.Count; i++)
                    iniData.WriteToIni(Agropecuario.Defensivo[i], $"defensivo{i + 1:00}");

                iniData.WriteToIni(Agropecuario.GuiaTransito, "guiaTransito");
            }

            iniData.WriteToIni(Total, "Total");
            if (ISSQNtot.vBC.HasValue)
                iniData.WriteToIni(ISSQNtot, "ISSQNtot");

            if (Total.ISTot.vIS > 0)
                iniData.WriteToIni(Total.ISTot, "ISTot");

            iniData.WriteToIni(Total.IBSCBSTot, "IBSCBSTot");
            iniData.WriteToIni(Total.IBSCBSTot.gIBS, "gIBS");
            iniData.WriteToIni(Total.IBSCBSTot.gIBS.gIBSUF, "gIBSUFTot");
            iniData.WriteToIni(Total.IBSCBSTot.gIBS.gIBSMun, "gIBSMunTot");
            iniData.WriteToIni(Total.IBSCBSTot.gCBS, "gCBSTot");

            if (Total.IBSCBSTot.gTribSN.vIBSSN > 0 || Total.IBSCBSTot.gTribSN.vCBSSN > 0)
                iniData.WriteToIni(Total.IBSCBSTot.gTribSN, "gTribSNTot");

            iniData.WriteToIni(Total.IBSCBSTot.gMono, "gMono");
            iniData.WriteToIni(Total.IBSCBSTot.gEstornoCredTot, "gEstornoCredTot");

            iniData.WriteToIni(RetTrib, "retTrib");

            iniData.WriteToIni(Transportador, "Transportador");
            for (var i = 0; i < Transportador.Reboque.Count; i++)
                iniData.WriteToIni(Transportador.Reboque[i], $"Reboque{i + 1:000}");

            for (var i = 0; i < Volumes.Count; i++)
            {
                iniData.WriteToIni(Volumes[i], $"Volume{i + 1:000}");
                for (var k = 0; k < Volumes[i].Lacres.Count; k++)
                    iniData.WriteToIni(Volumes[i].Lacres[k], $"Lacre{i + 1:000}{k + 1:000}");
            }

            iniData.WriteToIni(Fatura, "Fatura");

            for (var i = 0; i < Duplicatas.Count; i++)
                iniData.WriteToIni(Duplicatas[i], $"Duplicata{i + 1:000}");

            for (var i = 0; i < Pagamentos.Count; i++)
                iniData.WriteToIni(Pagamentos[i], $"pag{i + 1:000}");

            if (!string.IsNullOrEmpty(InfIntermed.CNPJ))
                iniData.WriteToIni(InfIntermed, "infIntermed");

            for (var i = 0; i < PgtoVinc.Count; i++)
                iniData.WriteToIni(PgtoVinc[i], $"pgtoVinc{i + 1:00}");

            if (!string.IsNullOrEmpty(DadosAdicionais.infAdFisco) || !string.IsNullOrEmpty(DadosAdicionais.infCpl))
                iniData.WriteToIni(DadosAdicionais, "DadosAdicionais");

            for (var i = 0; i < DadosAdicionais.ObsCont.Count; i++)
                iniData.WriteToIni(DadosAdicionais.ObsCont[i], $"obsCont{i + 1:000}");

            for (var i = 0; i < DadosAdicionais.ObsFisco.Count; i++)
                iniData.WriteToIni(DadosAdicionais.ObsFisco[i], $"obsFisco{i + 1:000}");

            for (var i = 0; i < DadosAdicionais.ProcRef.Count; i++)
                iniData.WriteToIni(DadosAdicionais.ProcRef[i], $"procRef{i + 1:000}");

            if (!string.IsNullOrEmpty(Exporta.UFSaidaPais))
                iniData.WriteToIni(Exporta, "Exporta");

            if (!string.IsNullOrEmpty(Compra.xNEmp) ||
                !string.IsNullOrEmpty(Compra.xCont) ||
                !string.IsNullOrEmpty(Compra.xPed))
                iniData.WriteToIni(Compra, "compra");

            if (!string.IsNullOrEmpty(Cana.safra))
            {
                iniData.WriteToIni(Cana, "cana");
                for (var i = 0; i < Cana.forDia.Count; i++)
                    iniData.WriteToIni(Cana.forDia[i], $"forDia{i + 1:000}");

                for (var i = 0; i < Cana.deduc.Count; i++)
                    iniData.WriteToIni(Cana.deduc[i], $"deduc{i + 1:000}");
            }

            iniData.WriteToIni(InfNFeSupl, "infNFeSupl");

            if (!string.IsNullOrEmpty(InfRespTec.CNPJ))
                iniData.WriteToIni(InfRespTec, "infRespTec");

            return iniData;
        }

        private void WriteProdutoToIni(ACBrIniFile iniData, ProdutoNFe produto, int i)
        {
            iniData.WriteToIni(produto, $"Produto{i:000}");

            if (produto.identProd.tpIdentProd != TipoIdentProd.tipNenhum ||
                produto.identProd.indAutomotor != IndicadorEx.tieNenhum ||
                produto.identProd.cIdentProd.Count > 0)
            {
                iniData.WriteToIni(produto.identProd, $"identProd{i:000}");

                for (var k = 0; k < produto.identProd.cIdentProd.Count; k++)
                    iniData.WriteToIni(produto.identProd.cIdentProd[k], $"cIdentProd{i:000}{k + 1:000}");
            }

            for (var k = 0; k < produto.NVE.Count; k++)
                iniData.WriteToIni(produto.NVE[k], $"NVE{i:000}{k + 1:000}");

            for (var k = 0; k < produto.DI.Count; k++)
            {
                iniData.WriteToIni(produto.DI[k], $"DI{i:000}{k + 1:000}");
                for (var j = 0; j < produto.DI[k].LADI.Count; j++)
                    iniData.WriteToIni(produto.DI[k].LADI[j], $"LADI{i:000}{k + 1:000}{j + 1:000}");
            }

            for (var k = 0; k < produto.DetExport.Count; k++)
                iniData.WriteToIni(produto.DetExport[k], $"detExport{i:000}{k + 1:000}");

            for (var k = 0; k < produto.Rastro.Count; k++)
                iniData.WriteToIni(produto.Rastro[k], $"Rastro{i:000}{k + 1:000}");

            for (var k = 0; k < produto.Medicamento.Count; k++)
                iniData.WriteToIni(produto.Medicamento[k], $"Medicamento{i:000}{k + 1:000}");

            for (var k = 0; k < produto.Arma.Count; k++)
                iniData.WriteToIni(produto.Arma[k], $"Arma{i:000}{k + 1:000}");

            if (produto.ImpostoDevol.pDevol > 0)
                iniData.WriteToIni(produto.ImpostoDevol, $"impostoDevol{i:000}");

            if (!string.IsNullOrEmpty(produto.Veiculo.chassi))
                iniData.WriteToIni(produto.Veiculo, $"Veiculo{i:000}");

            for (var k = 0; k < produto.gCred.Count; k++)
                iniData.WriteToIni(produto.gCred[k], $"gCred{i:000}{k + 1:0}");

            if (produto.Combustivel.cProdANP > 0)
            {
                iniData.WriteToIni(produto.Combustivel, $"Combustivel{i:000}");

                if (produto.Combustivel.CIDE.qBCprod > 0 || produto.Combustivel.CIDE.vAliqProd > 0 ||
                    produto.Combustivel.CIDE.vCIDE > 0)
                    iniData.WriteToIni(produto.Combustivel.CIDE, $"CIDE{i:000}");

                if (produto.Combustivel.Encerrante.nBico > 0)
                    iniData.WriteToIni(produto.Combustivel.Encerrante, $"encerrante{i:000}");

                for (var k = 0; k < produto.Combustivel.OrigComb.Count; k++)
                    iniData.WriteToIni(produto.Combustivel.OrigComb[k], $"origComb{i:000}{k + 1:00}");
            }

            if (!string.IsNullOrEmpty(produto.ObsContItem.xCampo))
                iniData.WriteToIni(produto.ObsContItem, $"obsContItem{i:000}");

            if (!string.IsNullOrEmpty(produto.ObsFiscoItem.xCampo))
                iniData.WriteToIni(produto.ObsFiscoItem, $"obsFiscoItem{i:000}");

            for (var k = 0; k < produto.DFeReferenciados.Count; k++)
                iniData.WriteToIni(produto.DFeReferenciados[k], $"DFeReferenciado{i:000}{k + 1:00}");

#pragma warning disable CS0618
            // Compatibilidade: propriedade antiga (um único DF-e), lida pela ACBrLib somente se a lista estiver vazia
            if (produto.DFeReferenciados.Count == 0 && !string.IsNullOrEmpty(produto.DFeReferenciado.chaveAcesso))
                iniData.WriteToIni(produto.DFeReferenciado, $"DFeReferenciado{i:000}");
#pragma warning restore CS0618

            for (var k = 0; k < produto.gPagAntecipado.Count; k++)
                iniData.WriteToIni(produto.gPagAntecipado[k], $"gPagAntecipado{i:000}{k + 1:00}");

            iniData.WriteToIni(produto.ICMS, $"ICMS{i:000}");
            if (produto.ICMSUFDEST.pICMSInterPart.HasValue)
                iniData.WriteToIni(produto.ICMSUFDEST, $"ICMSUFDEST{i:000}");

            if (!string.IsNullOrEmpty(produto.IPI.cEnq))
                iniData.WriteToIni(produto.IPI, $"IPI{i:000}");

            if (produto.II.vBC.HasValue)
                iniData.WriteToIni(produto.II, $"II{i:000}");

            if (produto.PIS.vBC.HasValue || CSTPISValues.Contains(produto.PIS.CST))
                iniData.WriteToIni(produto.PIS, $"PIS{i:000}");

            if (produto.PISST.vBC.HasValue)
                iniData.WriteToIni(produto.PISST, $"PISST{i:000}");

            if (produto.COFINS.vBC.HasValue || CSTCofinsValues.Contains(produto.COFINS.CST))
                iniData.WriteToIni(produto.COFINS, $"COFINS{i:000}");

            if (produto.COFINSST.vBC.HasValue)
                iniData.WriteToIni(produto.COFINSST, $"COFINSST{i:000}");

            if (produto.ISSQN.vBC.HasValue)
                iniData.WriteToIni(produto.ISSQN, $"ISSQN{i:000}");

            if (produto.IS.CSTIS != CSTIS.cstisNenhum)
                iniData.WriteToIni(produto.IS, $"IS{i:000}");

            WriteIBSCBSToIni(iniData, produto.IBSCBS, i, Identificacao.tpNFDebito == TipoNFeDebito.tdPerdaEmEstoque);
        }

        private static void WriteIBSCBSToIni(ACBrIniFile iniData, IBSCBSProdutoNFe ibscbs, int i, bool perdaEmEstoque)
        {
            if (ibscbs.CST == CSTIBSCBS.cstNenhum) return;

            iniData.WriteToIni(ibscbs, $"IBSCBS{i:000}");

            switch (ibscbs.CST)
            {
                case CSTIBSCBS.cst000:
                case CSTIBSCBS.cst200:
                case CSTIBSCBS.cst220:
                case CSTIBSCBS.cst510:
                case CSTIBSCBS.cst515:
                case CSTIBSCBS.cst550:
                case CSTIBSCBS.cst830:
                    iniData.WriteToIni(ibscbs.gIBSCBS, $"gIBSCBS{i:000}");
                    iniData.WriteToIni(ibscbs.gIBSCBS.gIBSUF, $"gIBSUF{i:000}");
                    iniData.WriteToIni(ibscbs.gIBSCBS.gIBSMun, $"gIBSMun{i:000}");
                    iniData.WriteToIni(ibscbs.gIBSCBS.gCBS, $"gCBS{i:000}");

                    // Só gera a seção se houver algum valor informado (propriedades anuláveis)
                    iniData.WriteToIni(ibscbs.gALCZFMCBS, $"gALCZFMCBS{i:000}");

                    if (ibscbs.gIBSCBS.gTribRegular.CSTReg != CSTIBSCBS.cstNenhum)
                        iniData.WriteToIni(ibscbs.gIBSCBS.gTribRegular, $"gTribRegular{i:000}");

                    if (ibscbs.gIBSCBS.gTribCompraGov.pAliqIBSMun > 0 ||
                        ibscbs.gIBSCBS.gTribCompraGov.pAliqIBSUF > 0 ||
                        ibscbs.gIBSCBS.gTribCompraGov.pAliqCBS > 0)
                        iniData.WriteToIni(ibscbs.gIBSCBS.gTribCompraGov, $"gTribCompraGov{i:000}");

                    // Só gera a seção se houver algum valor informado (propriedades anuláveis)
                    if (ibscbs.gRedBC.vRedBCIBS > 0 || ibscbs.gRedBC.vRedBCCBS > 0)
                        iniData.WriteToIni(ibscbs.gRedBC, $"gRedBC{i:000}");
                    break;

                case CSTIBSCBS.cst620:
                    iniData.WriteToIni(ibscbs.gIBSCBSMono, $"gIBSCBSMono{i:000}");

                    // As seções abaixo só são geradas se houver algum valor informado (propriedades anuláveis)
                    iniData.WriteToIni(ibscbs.gMonoPadraoIBSQtde, $"gMonoPadraoIBSQtde{i:000}");
                    iniData.WriteToIni(ibscbs.gMonoRetenIBSQtde, $"gMonoRetenIBSQtde{i:000}");
                    iniData.WriteToIni(ibscbs.gMonoRetIBSQtde, $"gMonoRetIBSQtde{i:000}");
                    iniData.WriteToIni(ibscbs.gpBioDiferencaIBS, $"gpBioDiferencaIBS{i:000}");
                    iniData.WriteToIni(ibscbs.gMonoPadraoIBSAliq, $"gMonoPadraoIBSAliq{i:000}");
                    iniData.WriteToIni(ibscbs.gMonoRetenIBSAliq, $"gMonoRetenIBSAliq{i:000}");
                    iniData.WriteToIni(ibscbs.gMonoRetIBSAliq, $"gMonoRetIBSAliq{i:000}");
                    iniData.WriteToIni(ibscbs.gMonoPadraoCBSQtde, $"gMonoPadraoCBSQtde{i:000}");
                    iniData.WriteToIni(ibscbs.gMonoRetenCBSQtde, $"gMonoRetenCBSQtde{i:000}");
                    iniData.WriteToIni(ibscbs.gMonoRetCBSQtde, $"gMonoRetCBSQtde{i:000}");
                    iniData.WriteToIni(ibscbs.gpBioDiferencaCBS, $"gpBioDiferencaCBS{i:000}");
                    iniData.WriteToIni(ibscbs.gMonoPadraoCBSAliq, $"gMonoPadraoCBSAliq{i:000}");
                    iniData.WriteToIni(ibscbs.gMonoRetenCBSAliq, $"gMonoRetenCBSAliq{i:000}");
                    iniData.WriteToIni(ibscbs.gMonoRetCBSAliq, $"gMonoRetCBSAliq{i:000}");
                    break;

                case CSTIBSCBS.cst800:
                    iniData.WriteToIni(ibscbs.gTransfCred, $"gTransfCred{i:000}");
                    break;

                case CSTIBSCBS.cst811:
                    iniData.WriteToIni(ibscbs.gAjusteCompet, $"gAjusteCompet{i:000}");
                    break;
            }

            // Simples Nacional: só gera as seções se houver algum valor informado (propriedades anuláveis)
            iniData.WriteToIni(ibscbs.gIBSSN, $"gIBSSN{i:000}");
            iniData.WriteToIni(ibscbs.gCBSSN, $"gCBSSN{i:000}");

            if (ibscbs.gEstornoCred.vIBSEstCred > 0 || ibscbs.gEstornoCred.vCBSEstCred > 0 || perdaEmEstoque)
                iniData.WriteToIni(ibscbs.gEstornoCred, $"gEstornoCred{i:000}");

            if (ibscbs.gCredPresOper.cCredPres != TcCredPres.cpNenhum)
            {
                iniData.WriteToIni(ibscbs.gCredPresOper, $"gCredPresOper{i:000}");

                if (ibscbs.gCredPresOper.gIBSCredPres.pCredPres > 0)
                    iniData.WriteToIni(ibscbs.gCredPresOper.gIBSCredPres, $"gIBSCredPres{i:000}");

                if (ibscbs.gCredPresOper.gCBSCredPres.pCredPres > 0)
                    iniData.WriteToIni(ibscbs.gCredPresOper.gCBSCredPres, $"gCBSCredPres{i:000}");
            }
            else if (ibscbs.gCredPresIBSZFM.tpCredPresIBSZFM != TipoCredPresIBSZFM.tcpNenhum)
            {
                iniData.WriteToIni(ibscbs.gCredPresIBSZFM, $"gCredPresIBSZFM{i:000}");
            }
        }

        private void ReadFromIni(ACBrIniFile iniData)
        {
            Ler(iniData, ProcNFe, "procNFe");
            Ler(iniData, InfNFe, "infNFe");
            Ler(iniData, Identificacao, "Identificacao");
            Ler(iniData, Identificacao.gCompraGov, "gCompraGov");
            LerLista(iniData, Identificacao.gCompraGov.refDFeAnt, i => $"refDFeAnt{i:000}");
            LerLista(iniData, Identificacao.gPagAntecipado, i => $"gPagAntecipado{i:00}");
            LerLista(iniData, Identificacao.NFref, i => $"NFRef{i:000}");

            Ler(iniData, Emitente, "Emitente");
            Ler(iniData, Avulsa, "Avulsa");
            Ler(iniData, Destinatario, "Destinatario");
            Ler(iniData, Retirada, "Retirada");
            Ler(iniData, Entrega, "Entrega");

            LerLista(iniData, AutXML, i => $"autXML{i:00}");
            if (AutXML.Count == 0)
                LerLista(iniData, AutXML, i => $"autXML{i:000}");

            for (var i = 1; ; i++)
            {
                var produto = Ler<ProdutoNFe>(iniData, $"Produto{i:000}");
                if (produto == null) break;

                ReadProdutoFromIni(iniData, produto, i);
                Produtos.Add(produto);
            }

            Ler(iniData, Total, "Total");
            Ler(iniData, ISSQNtot, "ISSQNtot");
            Ler(iniData, Total.ISTot, "ISTot");
            Ler(iniData, Total.IBSCBSTot, "IBSCBSTot");
            Ler(iniData, Total.IBSCBSTot.gIBS, "gIBS");
            Ler(iniData, Total.IBSCBSTot.gIBS.gIBSUF, "gIBSUFTot");
            Ler(iniData, Total.IBSCBSTot.gIBS.gIBSMun, "gIBSMunTot");
            Ler(iniData, Total.IBSCBSTot.gCBS, "gCBSTot");
            Ler(iniData, Total.IBSCBSTot.gTribSN, "gTribSNTot");
            Ler(iniData, Total.IBSCBSTot.gMono, "gMono");
            Ler(iniData, Total.IBSCBSTot.gEstornoCredTot, "gEstornoCredTot");
            Ler(iniData, RetTrib, "retTrib");
            Ler(iniData, Transportador, "Transportador");

            LerLista(iniData, Transportador.Reboque, i => $"Reboque{i:000}");

            for (var i = 1; ; i++)
            {
                var volume = Ler<VolumeNFe>(iniData, $"Volume{i:000}");
                if (volume == null) break;

                LerLista(iniData, volume.Lacres, k => $"Lacre{i:000}{k:000}");
                Volumes.Add(volume);
            }

            Ler(iniData, Fatura, "Fatura");
            LerLista(iniData, Duplicatas, i => $"Duplicata{i:000}");
            LerLista(iniData, Pagamentos, i => $"pag{i:000}");
            Ler(iniData, InfIntermed, "infIntermed");
            LerLista(iniData, PgtoVinc, i => $"pgtoVinc{i:00}");

            Ler(iniData, DadosAdicionais, "DadosAdicionais");
            LerLista(iniData, DadosAdicionais.ObsCont, i => $"obsCont{i:000}");
            LerLista(iniData, DadosAdicionais.ObsFisco, i => $"obsFisco{i:000}");
            LerLista(iniData, DadosAdicionais.ProcRef, i => $"procRef{i:000}");

            Ler(iniData, Exporta, "Exporta");
            Ler(iniData, Compra, "compra");
            Ler(iniData, Cana, "cana");
            LerLista(iniData, Cana.forDia, i => $"forDia{i:000}");
            LerLista(iniData, Cana.deduc, i => $"deduc{i:000}");

            Ler(iniData, InfNFeSupl, "infNFeSupl");
            Ler(iniData, InfRespTec, "infRespTec");

            Ler(iniData, Agropecuario, "agropecuario");
            LerLista(iniData, Agropecuario.Defensivo, i => $"defensivo{i:00}");
            Ler(iniData, Agropecuario.GuiaTransito, "guiaTransito");
        }

        private static void ReadProdutoFromIni(ACBrIniFile iniData, ProdutoNFe produto, int i)
        {
            Ler(iniData, produto.identProd, $"identProd{i:000}");
            LerLista(iniData, produto.identProd.cIdentProd, k => $"cIdentProd{i:000}{k:000}");
            LerLista(iniData, produto.gPagAntecipado, k => $"gPagAntecipado{i:000}{k:00}");

            LerLista(iniData, produto.NVE, k => $"NVE{i:000}{k:000}");

            for (var k = 1; ; k++)
            {
                var diItem = Ler<DINFe>(iniData, $"DI{i:000}{k:000}");
                if (diItem == null) break;

                LerLista(iniData, diItem.LADI, j => $"LADI{i:000}{k:000}{j:000}");
                produto.DI.Add(diItem);
            }

            LerLista(iniData, produto.DetExport, k => $"detExport{i:000}{k:000}");
            LerLista(iniData, produto.Rastro, k => $"Rastro{i:000}{k:000}");
            LerLista(iniData, produto.Medicamento, k => $"Medicamento{i:000}{k:000}");
            LerLista(iniData, produto.Arma, k => $"Arma{i:000}{k:000}");
            LerLista(iniData, produto.gCred, k => $"gCred{i:000}{k:0}");

            Ler(iniData, produto.ImpostoDevol, $"impostoDevol{i:000}");
            Ler(iniData, produto.Veiculo, $"Veiculo{i:000}");
            Ler(iniData, produto.Combustivel, $"Combustivel{i:000}");
            Ler(iniData, produto.Combustivel.CIDE, $"CIDE{i:000}");
            Ler(iniData, produto.Combustivel.Encerrante, $"encerrante{i:000}");
            LerLista(iniData, produto.Combustivel.OrigComb, k => $"origComb{i:000}{k:00}");

            Ler(iniData, produto.ObsContItem, $"obsContItem{i:000}");
            Ler(iniData, produto.ObsFiscoItem, $"obsFiscoItem{i:000}");
            LerLista(iniData, produto.DFeReferenciados, k => $"DFeReferenciado{i:000}{k:00}");

#pragma warning disable CS0618
            // Formato anterior (um único DF-e por item): mesmo critério da ACBrLib, usado só se a lista estiver vazia
            if (produto.DFeReferenciados.Count == 0)
            {
                Ler(iniData, produto.DFeReferenciado, $"DFeReferenciado{i:000}");
                if (!string.IsNullOrEmpty(produto.DFeReferenciado.chaveAcesso))
                    produto.DFeReferenciados.Add(produto.DFeReferenciado);
            }
            else
            {
                produto.DFeReferenciado.chaveAcesso = produto.DFeReferenciados[0].chaveAcesso;
                produto.DFeReferenciado.nItem = produto.DFeReferenciados[0].nItem;
                produto.DFeReferenciado.indRefPerda = produto.DFeReferenciados[0].indRefPerda;
            }
#pragma warning restore CS0618

            Ler(iniData, produto.ICMS, $"ICMS{i:000}");
            Ler(iniData, produto.ICMSUFDEST, $"ICMSUFDEST{i:000}");
            Ler(iniData, produto.IPI, $"IPI{i:000}");
            Ler(iniData, produto.II, $"II{i:000}");
            produto.PIS.CST = CSTPIS.pisVazio;
            Ler(iniData, produto.PIS, $"PIS{i:000}");
            Ler(iniData, produto.PISST, $"PISST{i:000}");
            produto.COFINS.CST = CSTCofins.cofVazio;
            Ler(iniData, produto.COFINS, $"COFINS{i:000}");
            Ler(iniData, produto.COFINSST, $"COFINSST{i:000}");
            Ler(iniData, produto.ISSQN, $"ISSQN{i:000}");
            Ler(iniData, produto.IS, $"IS{i:000}");

            var ibscbs = produto.IBSCBS;
            Ler(iniData, ibscbs, $"IBSCBS{i:000}");
            Ler(iniData, ibscbs.gIBSCBS, $"gIBSCBS{i:000}");
            Ler(iniData, ibscbs.gIBSCBS.gIBSUF, $"gIBSUF{i:000}");
            Ler(iniData, ibscbs.gIBSCBS.gIBSMun, $"gIBSMun{i:000}");
            Ler(iniData, ibscbs.gIBSCBS.gCBS, $"gCBS{i:000}");
            Ler(iniData, ibscbs.gALCZFMCBS, $"gALCZFMCBS{i:000}");
            Ler(iniData, ibscbs.gIBSCBS.gTribRegular, $"gTribRegular{i:000}");
            Ler(iniData, ibscbs.gIBSCBS.gTribCompraGov, $"gTribCompraGov{i:000}");
            Ler(iniData, ibscbs.gRedBC, $"gRedBC{i:000}");
            Ler(iniData, ibscbs.gIBSSN, $"gIBSSN{i:000}");
            Ler(iniData, ibscbs.gCBSSN, $"gCBSSN{i:000}");
            Ler(iniData, ibscbs.gEstornoCred, $"gEstornoCred{i:000}");

            Ler(iniData, ibscbs.gIBSCBSMono, $"gIBSCBSMono{i:000}");
            Ler(iniData, ibscbs.gMonoPadraoIBSQtde, $"gMonoPadraoIBSQtde{i:000}");
            Ler(iniData, ibscbs.gMonoRetenIBSQtde, $"gMonoRetenIBSQtde{i:000}");
            Ler(iniData, ibscbs.gMonoRetIBSQtde, $"gMonoRetIBSQtde{i:000}");
            Ler(iniData, ibscbs.gpBioDiferencaIBS, $"gpBioDiferencaIBS{i:000}");
            Ler(iniData, ibscbs.gMonoPadraoIBSAliq, $"gMonoPadraoIBSAliq{i:000}");
            Ler(iniData, ibscbs.gMonoRetenIBSAliq, $"gMonoRetenIBSAliq{i:000}");
            Ler(iniData, ibscbs.gMonoRetIBSAliq, $"gMonoRetIBSAliq{i:000}");
            Ler(iniData, ibscbs.gMonoPadraoCBSQtde, $"gMonoPadraoCBSQtde{i:000}");
            Ler(iniData, ibscbs.gMonoRetenCBSQtde, $"gMonoRetenCBSQtde{i:000}");
            Ler(iniData, ibscbs.gMonoRetCBSQtde, $"gMonoRetCBSQtde{i:000}");
            Ler(iniData, ibscbs.gpBioDiferencaCBS, $"gpBioDiferencaCBS{i:000}");
            Ler(iniData, ibscbs.gMonoPadraoCBSAliq, $"gMonoPadraoCBSAliq{i:000}");
            Ler(iniData, ibscbs.gMonoRetenCBSAliq, $"gMonoRetenCBSAliq{i:000}");
            Ler(iniData, ibscbs.gMonoRetCBSAliq, $"gMonoRetCBSAliq{i:000}");

            Ler(iniData, ibscbs.gTransfCred, $"gTransfCred{i:000}");
            Ler(iniData, ibscbs.gAjusteCompet, $"gAjusteCompet{i:000}");
            Ler(iniData, ibscbs.gCredPresOper, $"gCredPresOper{i:000}");
            Ler(iniData, ibscbs.gCredPresOper.gIBSCredPres, $"gIBSCredPres{i:000}");
            Ler(iniData, ibscbs.gCredPresOper.gCBSCredPres, $"gCBSCredPres{i:000}");
            Ler(iniData, ibscbs.gCredPresIBSZFM, $"gCredPresIBSZFM{i:000}");
        }

        /// <summary>
        /// Retorna o nome da seção como está no INI, sem diferenciar maiúsculas de minúsculas
        /// (mesmo comportamento do TMemIniFile utilizado pela ACBrLib).
        /// </summary>
        private static string NomeSecao(ACBrIniFile iniData, string secao)
        {
            if (iniData.Contains(secao)) return secao;

            var encontrada = iniData.FirstOrDefault(x => string.Equals(x.Name, secao, StringComparison.OrdinalIgnoreCase));
            return encontrada?.Name ?? secao;
        }

        private static void Ler<T>(ACBrIniFile iniData, T obj, string secao) where T : class
        {
            iniData.ReadFromIni(obj, NomeSecao(iniData, secao));
        }

        private static T Ler<T>(ACBrIniFile iniData, string secao) where T : class, new()
        {
            return iniData.ReadFromIni<T>(NomeSecao(iniData, secao));
        }

        private static void LerLista<T>(ACBrIniFile iniData, ICollection<T> lista, Func<int, string> secao) where T : class, new()
        {
            for (var i = 1; ; i++)
            {
                var item = Ler<T>(iniData, secao(i));
                if (item == null) break;

                lista.Add(item);
            }
        }

        public static NotaFiscal Load(string conteudo) => ACBrIniFile.Parse(conteudo);

        public static NotaFiscal LoadFromFile(string filePath) => ACBrIniFile.Load(filePath);

        public static NotaFiscal LoadFromFile(Stream stream) => ACBrIniFile.Load(stream);

        #endregion Methods

        #region Operators

        public static implicit operator NotaFiscal(ACBrIniFile source) => new NotaFiscal(source);

        public static implicit operator ACBrIniFile(NotaFiscal source) => source.WriteToIni();

        #endregion Operators
    }
}
