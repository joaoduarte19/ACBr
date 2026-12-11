/* {******************************************************************************}
// { Projeto: Componentes ACBr                                                    }
// {  Biblioteca multiplataforma de componentes Delphi para interação com equipa- }
// { mentos de Automação Comercial utilizados no Brasil                           }
// {                                                                              }
// { Direitos Autorais Reservados (c) 2026 Daniel Simoes de Almeida               }
// {                                                                              }
// { Colaboradores nesse arquivo: Renato Rubinho                                  }
// {                                                                              }
// {  Você pode obter a última versão desse arquivo na pagina do  Projeto ACBr    }
// { Componentes localizado em      http://www.sourceforge.net/projects/acbr      }
// {                                                                              }
// {  Esta biblioteca é software livre; você pode redistribuí-la e/ou modificá-la }
// { sob os termos da Licença Pública Geral Menor do GNU conforme publicada pela  }
// { Free Software Foundation; tanto a versão 2.1 da Licença, ou (a seu critério) }
// { qualquer versão posterior.                                                   }
// {                                                                              }
// {  Esta biblioteca é distribuída na expectativa de que seja útil, porém, SEM   }
// { NENHUMA GARANTIA; nem mesmo a garantia implícita de COMERCIABILIDADE OU      }
// { ADEQUAÇÃO A UMA FINALIDADE ESPECÍFICA. Consulte a Licença Pública Geral Menor}
// { do GNU para mais detalhes. (Arquivo LICENÇA.TXT ou LICENSE.TXT)              }
// {                                                                              }
// {  Você deve ter recebido uma cópia da Licença Pública Geral Menor do GNU junto}
// { com esta biblioteca; se não, escreva para a Free Software Foundation, Inc.,  }
// { no endereço 59 Temple Street, Suite 330, Boston, MA 02111-1307 USA.          }
// { Você também pode obter uma copia da licença em:                              }
// { http://www.opensource.org/licenses/lgpl-license.php                          }
// {                                                                              }
// { Daniel Simões de Almeida - daniel@projetoacbr.com.br - www.projetoacbr.com.br}
// {       Rua Coronel Aureliano de Camargo, 963 - Tatuí - SP - 18270-170         }
// {******************************************************************************}
*/

int eSocial_Inicializar(const char* eArqConfig, const char* eChaveCrypt);
int eSocial_ConfigLer(const char* eArqConfig);
int eSocial_ConfigLerValor (const char* eSessao, const char* eChave, char* sValor, long* esTamanho);
int eSocial_ConfigGravar(const char* eArqConfig);
int eSocial_ConfigGravarValor(const char* eSessao, const char* eChave, const char* eValor);
int eSocial_UltimoRetorno(char* sMensagem, long* esTamanho);
int eSocial_Finalizar();

int eSocial_Nome(const char* sNome, long* esTamanho);
int eSocial_Versao(const char* sVersao, long* esTamanho);
int eSocial_OpenSSLInfo(const char* sOpenSSLInfo, long* esTamanho);
int eSocial_ConfigImportar(const char* eArqConfig);
int eSocial_ConfigExportar(const char* sMensagem, long* esTamanho);

int eSocial_CriarEventoeSocial(const char* eArqIni);
int eSocial_EnviareSocial(int aGrupo, const char* sResposta, long* esTamanho);
int eSocial_ConsultareSocial(const char* eProtocolo, const char* sResposta, long* esTamanho);
int eSocial_CriarEnviareSocial(const char* eArqIni, int aGrupo);
int eSocial_LimpareSocial();
int eSocial_CarregarXMLEventoeSocial (const char* eArquivoOuXML);
int eSocial_SetIDEmpregador (const char* aIdEmpregador);
int eSocial_SetIDTransmissor (const char* aIdTransmissor);
int eSocial_SetTipoEmpregador (int aTipoEmpregador);
int eSocial_SetVersaoDF (const char* sVersao);
int eSocial_ConsultaIdentificadoresEventosEmpregador(const char* aIdEmpregador, int aTipoEvento, double aPeriodoApuracao, const char* sResposta, long* esTamanho);
int eSocial_ConsultaIdentificadoresEventosTabela(const char* aIdEmpregador, int aTipoEvento, const char* aChave, double aDataInicial, double aDataFinal, const char* sResposta, long* esTamanho);
int eSocial_ConsultaIdentificadoresEventosTrabalhador(const char* aIdEmpregador, const char* aCPFTrabalhador, double aDataInicial, double aDataFinal, const char* sResposta, long* esTamanho);
int eSocial_DownloadEventosRecibos(const char* aIdEmpregador, const char* aIdEvento, const char* aNrRecibo, const char* sResposta, long* esTamanho);
int eSocial_ListaTiposEvento(const char* sResposta, long* esTamanho);
int eSocial_ObterCertificados (const char* sResposta, long* esTamanho);
int eSocial_Validar();
