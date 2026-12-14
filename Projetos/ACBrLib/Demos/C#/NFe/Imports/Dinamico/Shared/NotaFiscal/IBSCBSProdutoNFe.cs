using System;
using ACBrLib.Core.DFe;

namespace ACBrLib.NFe
{
    /// <summary>
    /// Informações do IBS e da CBS do item
    /// </summary>
    public class IBSCBSProdutoNFe
    {
        #region Constructors
        public IBSCBSProdutoNFe()
        {
            gIBSCBS = new gIBSCBS();
            gALCZFMCBS = new gALCZFMCBS();
            gRedBC = new gRedBC();
            gIBSSN = new gIBSSN();
            gCBSSN = new gCBSSN();
            gIBSCBSMono = new gIBSCBSMono();
            gMonoPadraoIBSQtde = new gMonoPadraoIBSQtde();
            gMonoRetenIBSQtde = new gMonoRetenIBSQtde();
            gMonoRetIBSQtde = new gMonoRetIBSQtde();
            gpBioDiferencaIBS = new gpBioDiferencaIBS();
            gMonoPadraoIBSAliq = new gMonoPadraoIBSAliq();
            gMonoRetenIBSAliq = new gMonoRetenIBSAliq();
            gMonoRetIBSAliq = new gMonoRetIBSAliq();
            gMonoPadraoCBSQtde = new gMonoPadraoCBSQtde();
            gMonoRetenCBSQtde = new gMonoRetenCBSQtde();
            gMonoRetCBSQtde = new gMonoRetCBSQtde();
            gpBioDiferencaCBS = new gpBioDiferencaCBS();
            gMonoPadraoCBSAliq = new gMonoPadraoCBSAliq();
            gMonoRetenCBSAliq = new gMonoRetenCBSAliq();
            gMonoRetCBSAliq = new gMonoRetCBSAliq();
#pragma warning disable CS0618
            gMonoPadrao = new gMonoPadrao();
            gMonoReten = new gMonoReten();
            gMonoRet = new gMonoRet();
            gMonoDif = new gMonoDif();
#pragma warning restore CS0618
            gTransfCred = new gTransfCred();
            gCredPresIBSZFM = new gCredPresIBSZFM();
            gCredPresOper = new gCredPresOper();
            gAjusteCompet = new gAjusteCompet();
            gEstornoCred = new gEstornoCred();
        }
        #endregion Constructors

        #region Properties

        /// <summary>
        /// Código de Situação Tributária do IBS e CBS
        /// </summary>
        public CSTIBSCBS CST { get; set; }

        /// <summary>
        /// Código de Classificação Tributária do IBS e CBS
        /// </summary>
        public string cClassTrib { get; set; }

        /// <summary>
        /// Indicador de doação
        /// </summary>
        public IndDoacao indDoacao { get; set; }

        /// <summary>
        /// Grupo de Informações do IBS e da CBS (seções gIBSCBS, gIBSUF, gIBSMun, gCBS, gTribRegular e gTribCompraGov)
        /// </summary>
        public gIBSCBS gIBSCBS { get; }

        /// <summary>
        /// Grupo de informações da CBS para ALC/ZFM (seção gALCZFMCBS)
        /// </summary>
        public gALCZFMCBS gALCZFMCBS { get; }

        /// <summary>
        /// Grupo de redução da base de cálculo (seção gRedBC)
        /// </summary>
        public gRedBC gRedBC { get; }

        /// <summary>
        /// Grupo de informações do IBS do Simples Nacional (seção gIBSSN)
        /// </summary>
        public gIBSSN gIBSSN { get; }

        /// <summary>
        /// Grupo de informações da CBS do Simples Nacional (seção gCBSSN)
        /// </summary>
        public gCBSSN gCBSSN { get; }

        /// <summary>
        /// Grupo de informações da tributação monofásica (seção gIBSCBSMono)
        /// </summary>
        public gIBSCBSMono gIBSCBSMono { get; }

        /// <summary>
        /// Monofásico IBS ad rem - padrão (seção gMonoPadraoIBSQtde)
        /// </summary>
        public gMonoPadraoIBSQtde gMonoPadraoIBSQtde { get; }

        /// <summary>
        /// Monofásico IBS ad rem - retenção (seção gMonoRetenIBSQtde)
        /// </summary>
        public gMonoRetenIBSQtde gMonoRetenIBSQtde { get; }

        /// <summary>
        /// Monofásico IBS ad rem - retido anteriormente (seção gMonoRetIBSQtde)
        /// </summary>
        public gMonoRetIBSQtde gMonoRetIBSQtde { get; }

        /// <summary>
        /// Diferença do percentual de biocombustível - IBS (seção gpBioDiferencaIBS)
        /// </summary>
        public gpBioDiferencaIBS gpBioDiferencaIBS { get; }

        /// <summary>
        /// Monofásico IBS ad valorem - padrão (seção gMonoPadraoIBSAliq)
        /// </summary>
        public gMonoPadraoIBSAliq gMonoPadraoIBSAliq { get; }

        /// <summary>
        /// Monofásico IBS ad valorem - retenção (seção gMonoRetenIBSAliq)
        /// </summary>
        public gMonoRetenIBSAliq gMonoRetenIBSAliq { get; }

        /// <summary>
        /// Monofásico IBS ad valorem - retido anteriormente (seção gMonoRetIBSAliq)
        /// </summary>
        public gMonoRetIBSAliq gMonoRetIBSAliq { get; }

        /// <summary>
        /// Monofásico CBS ad rem - padrão (seção gMonoPadraoCBSQtde)
        /// </summary>
        public gMonoPadraoCBSQtde gMonoPadraoCBSQtde { get; }

        /// <summary>
        /// Monofásico CBS ad rem - retenção (seção gMonoRetenCBSQtde)
        /// </summary>
        public gMonoRetenCBSQtde gMonoRetenCBSQtde { get; }

        /// <summary>
        /// Monofásico CBS ad rem - retido anteriormente (seção gMonoRetCBSQtde)
        /// </summary>
        public gMonoRetCBSQtde gMonoRetCBSQtde { get; }

        /// <summary>
        /// Diferença do percentual de biocombustível - CBS (seção gpBioDiferencaCBS)
        /// </summary>
        public gpBioDiferencaCBS gpBioDiferencaCBS { get; }

        /// <summary>
        /// Monofásico CBS ad valorem - padrão (seção gMonoPadraoCBSAliq)
        /// </summary>
        public gMonoPadraoCBSAliq gMonoPadraoCBSAliq { get; }

        /// <summary>
        /// Monofásico CBS ad valorem - retenção (seção gMonoRetenCBSAliq)
        /// </summary>
        public gMonoRetenCBSAliq gMonoRetenCBSAliq { get; }

        /// <summary>
        /// Monofásico CBS ad valorem - retido anteriormente (seção gMonoRetCBSAliq)
        /// </summary>
        public gMonoRetCBSAliq gMonoRetCBSAliq { get; }

        [Obsolete("Layout anterior da tributação monofásica, não é mais lido pela ACBrLib. Utilize gMonoPadraoIBSQtde/gMonoPadraoIBSAliq/gMonoPadraoCBSQtde/gMonoPadraoCBSAliq.")]
        public gMonoPadrao gMonoPadrao { get; }

        [Obsolete("Layout anterior da tributação monofásica, não é mais lido pela ACBrLib. Utilize gMonoRetenIBSQtde/gMonoRetenIBSAliq/gMonoRetenCBSQtde/gMonoRetenCBSAliq.")]
        public gMonoReten gMonoReten { get; }

        [Obsolete("Layout anterior da tributação monofásica, não é mais lido pela ACBrLib. Utilize gMonoRetIBSQtde/gMonoRetIBSAliq/gMonoRetCBSQtde/gMonoRetCBSAliq.")]
        public gMonoRet gMonoRet { get; }

        [Obsolete("Layout anterior da tributação monofásica, não é mais lido pela ACBrLib. Utilize gpBioDiferencaIBS/gpBioDiferencaCBS.")]
        public gMonoDif gMonoDif { get; }

        /// <summary>
        /// Transferência de crédito (seção gTransfCred)
        /// </summary>
        public gTransfCred gTransfCred { get; }

        /// <summary>
        /// Crédito presumido do IBS para ZFM (seção gCredPresIBSZFM)
        /// </summary>
        public gCredPresIBSZFM gCredPresIBSZFM { get; }

        /// <summary>
        /// Crédito presumido da operação (seções gCredPresOper, gIBSCredPres e gCBSCredPres)
        /// </summary>
        public gCredPresOper gCredPresOper { get; }

        /// <summary>
        /// Ajuste de competência (seção gAjusteCompet)
        /// </summary>
        public gAjusteCompet gAjusteCompet { get; }

        /// <summary>
        /// Estorno de crédito (seção gEstornoCred)
        /// </summary>
        public gEstornoCred gEstornoCred { get; }

        #endregion Properties
    }
}
