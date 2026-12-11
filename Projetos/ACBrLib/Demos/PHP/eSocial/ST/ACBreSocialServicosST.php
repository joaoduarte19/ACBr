<?php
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
header('Content-Type: application/json; charset=UTF-8');

include 'ACBreSocialST.php';
include '../../ACBrComum/ACBrComum.php';

$nomeLib = "ACBreSocial";
$metodo = $_POST['metodo'];

if (ValidaFFI() != 0)
    exit;

$dllPath = CarregaDll(__DIR__, $nomeLib);

if ($dllPath == -10)
    exit;

$importsPath = CarregaImports(__DIR__, $nomeLib, 'ST');

if ($importsPath == -10)
    exit;

$iniPath = CarregaIniPath(__DIR__, $nomeLib);

$processo = "file_get_contents";
$ffi = CarregaContents($importsPath, $dllPath);

try {
    $resultado = "";
    $processo = "Inicializar";

    $processo = "eSocial_Inicializar";
    if (Inicializar($ffi, $iniPath) != 0)
        exit;

    if ($metodo == "salvarConfiguracoes") {
        $processo = $metodo . "/" . "eSocial_ConfigGravarValor";

        if (ConfigGravarValor($ffi, "Principal", "LogPath", $_POST['LogPath']) != 0) exit;
        if (ConfigGravarValor($ffi, "Principal", "LogNivel", $_POST['LogNivel']) != 0) exit;

        if (ConfigGravarValor($ffi, "eSocial", "ExibirErroSchema", $_POST['exibirErroSchema']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "FormatoAlerta", $_POST['formatoAlerta']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "FormaEmissao", $_POST['formaEmissao']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "VersaoDF", $_POST['versaoDF']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "RetirarAcentos", $_POST['retirarAcentos']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "SalvarGer", $_POST['SalvarGer']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "PathSalvar", $_POST['pathSalvar']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "PathSchemas", $_POST['pathSchemas']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "SSLType", $_POST['SSLType']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "Timeout", $_POST['timeout']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "Ambiente", $_POST['ambiente']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "Visualizar", $_POST['visualizar']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "SalvarWS", $_POST['SalvarWS']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "AjustaAguardaConsultaRet", $_POST['ajustaAguardaConsultaRet']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "AguardarConsultaRet", $_POST['aguardarConsultaRet']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "Tentativas", $_POST['tentativas']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "IntervaloTentativas", $_POST['intervaloTentativas']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "SalvarArq", $_POST['SalvarArq']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "SepararPorMes", $_POST['SepararPorMes']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "AdicionarLiteral", $_POST['AdicionarLiteral']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "SepararPorCNPJ", $_POST['SepararPorCNPJ']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "SepararPorModelo", $_POST['SepararPorModelo']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "PatheSocial", $_POST['PatheSocial']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "IdEmpregador", $_POST['IdEmpregador']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "IdTransmissor", $_POST['IdTransmissor']) != 0) exit;
        if (ConfigGravarValor($ffi, "eSocial", "TipoEmpregador", $_POST['TipoEmpregador']) != 0) exit;

        if (ConfigGravarValor($ffi, "Proxy", "Servidor", $_POST['proxyServidor']) != 0) exit;
        if (ConfigGravarValor($ffi, "Proxy", "Porta", $_POST['proxyPorta']) != 0) exit;
        if (ConfigGravarValor($ffi, "Proxy", "Usuario", $_POST['proxyUsuario']) != 0) exit;
        if (ConfigGravarValor($ffi, "Proxy", "Senha", $_POST['proxySenha']) != 0) exit;

        if (ConfigGravarValor($ffi, "DFe", "UF", $_POST['UF']) != 0) exit;
        if (ConfigGravarValor($ffi, "DFe", "SSLCryptLib", $_POST['SSLCryptLib']) != 0) exit;
        if (ConfigGravarValor($ffi, "DFe", "SSLHttpLib", $_POST['SSLHttpLib']) != 0) exit;
        if (ConfigGravarValor($ffi, "DFe", "SSLXmlSignLib", $_POST['SSLXmlSignLib']) != 0) exit;
        if (ConfigGravarValor($ffi, "DFe", "ArquivoPFX", $_POST['ArquivoPFX']) != 0) exit;
        if (ConfigGravarValor($ffi, "DFe", "DadosPFX", $_POST['DadosPFX']) != 0) exit;
        if (ConfigGravarValor($ffi, "DFe", "Senha", $_POST['senhaCertificado']) != 0) exit;
        if (ConfigGravarValor($ffi, "DFe", "NumeroSerie", $_POST['NumeroSerie']) != 0) exit;

        $resultado = "Configurações salvas com sucesso.";
    }

    if ($metodo == "carregarConfiguracoes") {
        $processo = $metodo . "/" . "eSocial_ConfigLer";

        if (ConfigLerValor($ffi, "Principal", "LogPath", $LogPath) != 0) exit;
        if (ConfigLerValor($ffi, "Principal", "LogNivel", $LogNivel) != 0) exit;

        if (ConfigLerValor($ffi, "eSocial", "ExibirErroSchema", $exibirErroSchema) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "FormatoAlerta", $formatoAlerta) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "FormaEmissao", $formaEmissao) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "VersaoDF", $versaoDF) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "RetirarAcentos", $retirarAcentos) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "SalvarGer", $SalvarGer) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "PathSalvar", $pathSalvar) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "PathSchemas", $pathSchemas) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "SSLType", $SSLType) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "Timeout", $timeout) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "Ambiente", $ambiente) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "Visualizar", $visualizar) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "SalvarWS", $SalvarWS) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "AjustaAguardaConsultaRet", $ajustaAguardaConsultaRet) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "AguardarConsultaRet", $aguardarConsultaRet) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "Tentativas", $tentativas) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "IntervaloTentativas", $intervaloTentativas) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "SalvarArq", $SalvarArq) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "SepararPorMes", $SepararPorMes) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "AdicionarLiteral", $AdicionarLiteral) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "SepararPorCNPJ", $SepararPorCNPJ) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "SepararPorModelo", $SepararPorModelo) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "PatheSocial", $PatheSocial) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "IdEmpregador", $IdEmpregador) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "IdTransmissor", $IdTransmissor) != 0) exit;
        if (ConfigLerValor($ffi, "eSocial", "TipoEmpregador", $TipoEmpregador) != 0) exit;

        if (ConfigLerValor($ffi, "Proxy", "Servidor", $proxyServidor) != 0) exit;
        if (ConfigLerValor($ffi, "Proxy", "Porta", $proxyPorta) != 0) exit;
        if (ConfigLerValor($ffi, "Proxy", "Usuario", $proxyUsuario) != 0) exit;
        if (ConfigLerValor($ffi, "Proxy", "Senha", $proxySenha) != 0) exit;

        if (ConfigLerValor($ffi, "DFe", "UF", $UF) != 0) exit;
        if (ConfigLerValor($ffi, "DFe", "SSLCryptLib", $SSLCryptLib) != 0) exit;
        if (ConfigLerValor($ffi, "DFe", "SSLHttpLib", $SSLHttpLib) != 0) exit;
        if (ConfigLerValor($ffi, "DFe", "SSLXmlSignLib", $SSLXmlSignLib) != 0) exit;
        if (ConfigLerValor($ffi, "DFe", "ArquivoPFX", $ArquivoPFX) != 0) exit;
        if (ConfigLerValor($ffi, "DFe", "DadosPFX", $DadosPFX) != 0) exit;
        if (ConfigLerValor($ffi, "DFe", "Senha", $senhaCertificado) != 0) exit;
        if (ConfigLerValor($ffi, "DFe", "NumeroSerie", $NumeroSerie) != 0) exit;

        $processo = $metodo . "/" . "responseData";
        $responseData = [
            'dados' => [
                'LogPath' => $LogPath ?? '',
                'LogNivel' => $LogNivel ?? '',

                'exibirErroSchema' => $exibirErroSchema ?? '',
                'formatoAlerta' => $formatoAlerta ?? '',
                'formaEmissao' => $formaEmissao ?? '',
                'versaoDF' => $versaoDF ?? '',
                'retirarAcentos' => $retirarAcentos ?? '',
                'SalvarGer' => $SalvarGer ?? '',
                'pathSalvar' => $pathSalvar ?? '',
                'pathSchemas' => $pathSchemas ?? '',
                'SSLType' => $SSLType ?? '',
                'timeout' => $timeout ?? '',
                'ambiente' => $ambiente ?? '',
                'visualizar' => $visualizar ?? '',
                'SalvarWS' => $SalvarWS ?? '',
                'ajustaAguardaConsultaRet' => $ajustaAguardaConsultaRet ?? '',
                'aguardarConsultaRet' => $aguardarConsultaRet ?? '',
                'tentativas' => $tentativas ?? '',
                'intervaloTentativas' => $intervaloTentativas ?? '',
                'SalvarArq' => $SalvarArq ?? '',
                'SepararPorMes' => $SepararPorMes ?? '',
                'AdicionarLiteral' => $AdicionarLiteral ?? '',
                'SepararPorCNPJ' => $SepararPorCNPJ ?? '',
                'SepararPorModelo' => $SepararPorModelo ?? '',
                'PatheSocial' => $PatheSocial ?? '',
                'IdEmpregador' => $IdEmpregador ?? '',
                'IdTransmissor' => $IdTransmissor ?? '',
                'TipoEmpregador' => $TipoEmpregador ?? '',

                'proxyServidor' => $proxyServidor ?? '',
                'proxyPorta' => $proxyPorta ?? '',
                'proxyUsuario' => $proxyUsuario ?? '',
                'proxySenha' => $proxySenha ?? '',

                'UF' => $UF ?? '',
                'SSLCryptLib' => $SSLCryptLib ?? '',
                'SSLHttpLib' => $SSLHttpLib ?? '',
                'SSLXmlSignLib' => $SSLXmlSignLib ?? '',
                'ArquivoPFX' => $ArquivoPFX ?? '',
                'DadosPFX' => $DadosPFX ?? '',
                'senhaCertificado' => $senhaCertificado ?? '',
                'NumeroSerie' => $NumeroSerie ?? ''
            ]
        ];
    }

    if ($metodo == "OpenSSLInfo") {
        $processo = "eSocial_OpenSSLInfo";

        if (OpenSSLInfo($ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "ObterCertificados") {
        $processo = "eSocial_ObterCertificados";

        if (ObterCertificados($ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "CriarEnviareSocialIni") {
        $processo = "eSocial_CriarEnviareSocialIni";

        // A Lib recebe o caminho do arquivo INI
        $eArqIni = tempnam(sys_get_temp_dir(), 'eSocial');
        file_put_contents($eArqIni, $_POST['eArqIni']);

        $retornoMetodo = CriarEnviareSocial($ffi, $eArqIni, intval($_POST['aGrupo']), $resultado);
        unlink($eArqIni);

        if ($retornoMetodo != 0) {
            exit;
        }
    }

    if ($metodo == "ConsultarProtocolo") {
        $processo = "eSocial_ConsultarProtocolo";

        if (ConsultarProtocolo($ffi, $_POST['eProtocolo'], $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "CriarEnviareSocialXml") {
        $processo = "eSocial_CarregarXMLEventoeSocial";

        if (CarregarXMLEventoeSocial($ffi, $_POST['eArquivoOuXML'], $resultado) != 0) {
            exit;
        }

        $processo = "eSocial_EnviareSocial";

        if (EnviareSocial($ffi, intval($_POST['aGrupo']), $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "ConsultaIdentificadoresEventosEmpregador") {
        $processo = "eSocial_ConsultaIdentificadoresEventosEmpregador";

        if (ConsultaIdentificadoresEventosEmpregador(
            $ffi,
            $_POST['aIdEmpregador'],
            intval($_POST['aTipoEvento']),
            strDateToDoubleDate($_POST['aPeriodoApuracao']),
            $resultado
        ) != 0) {
            exit;
        }
    }

    if ($metodo == "ConsultaIdentificadoresEventosTabela") {
        $processo = "eSocial_ConsultaIdentificadoresEventosTabela";

        if (ConsultaIdentificadoresEventosTabela(
            $ffi,
            $_POST['aIdEmpregador'],
            intval($_POST['aTipoEvento']),
            $_POST['aChave'],
            strDateToDoubleDate($_POST['aDataInicial']),
            strDateToDoubleDate($_POST['aDataFinal']),
            $resultado
        ) != 0) {
            exit;
        }
    }

    if ($metodo == "ConsultaIdentificadoresEventosTrabalhador") {
        $processo = "eSocial_ConsultaIdentificadoresEventosTrabalhador";

        if (ConsultaIdentificadoresEventosTrabalhador(
            $ffi,
            $_POST['aIdEmpregador'],
            $_POST['aCPFTrabalhador'],
            strDateToDoubleDate($_POST['aDataInicial']),
            strDateToDoubleDate($_POST['aDataFinal']),
            $resultado
        ) != 0) {
            exit;
        }
    }

    if ($metodo == "DownloadEventosRecibos") {
        $processo = "eSocial_DownloadEventosRecibos";

        if (DownloadEventosRecibos($ffi, $_POST['aIdEmpregador'], $_POST['aIdEvento'], $_POST['aNrRecibo'], $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "ListaTiposEvento") {
        $processo = "eSocial_ListaTiposEvento";

        if (ListaTiposEvento($ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "ValidarXml") {
        $processo = "eSocial_ValidarXml";

        if (CarregarXMLEventoeSocial($ffi, $_POST['eArquivoXML'], $resultado) != 0) {
            exit;
        }

        $processo = "eSocial_Validar";

        if (Validar($ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo != "carregarConfiguracoes") {
        $processo = "responseData";
        $responseData = [
            'mensagem' => $resultado
        ];
    }
} catch (Exception $e) {
    $erro = $e->getMessage();
    echo json_encode(["mensagem" => "Exceção[$processo]: $erro"]);
    exit;
}

try {
    if ($processo != "eSocial_Inicializar") {
        $processo = "eSocial_Finalizar";
        if (Finalizar($ffi) != 0)
            exit;
    }
} catch (Exception $e) {
    $erro = $e->getMessage();
    echo json_encode(["mensagem" => "Exceção[$processo]: $erro"]);
    exit;
}

echo json_encode($responseData);
