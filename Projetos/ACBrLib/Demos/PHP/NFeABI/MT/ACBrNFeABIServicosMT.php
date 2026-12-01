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

include 'ACBrNFeABIMT.php';
include '../../ACBrComum/ACBrComum.php';

$nomeLib = "ACBrNFeABI";
$metodo = $_POST['metodo'];

if (ValidaFFI() != 0)
    exit;

$dllPath = CarregaDll(__DIR__, $nomeLib);

if ($dllPath == -10)
    exit;

$importsPath = CarregaImports(__DIR__, $nomeLib, 'MT');

if ($importsPath == -10)
    exit;

$iniPath = CarregaIniPath(__DIR__, $nomeLib);

$processo = "file_get_contents";
$ffi = CarregaContents($importsPath, $dllPath);
$handle = FFI::new("uintptr_t");

try {
    $resultado = "";
    $processo = "Inicializar";

    $processo = "NFeABI_Inicializar";
    if (Inicializar($handle, $ffi, $iniPath) != 0)
        exit;

    if ($metodo == "salvarConfiguracoes") {
        $processo = $metodo . "/" . "NFeABI_ConfigGravarValor";

        if (ConfigGravarValor($handle, $ffi, "Principal", "LogPath", $_POST['LogPath']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "Principal", "LogNivel", $_POST['LogNivel']) != 0) exit;

        if (ConfigGravarValor($handle, $ffi, "NFeABI", "ExibirErroSchema", $_POST['exibirErroSchema']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "FormatoAlerta", $_POST['formatoAlerta']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "FormaEmissao", $_POST['formaEmissao']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "VersaoDF", $_POST['versaoDF']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "RetirarAcentos", $_POST['retirarAcentos']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "SalvarGer", $_POST['SalvarGer']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "PathSalvar", $_POST['pathSalvar']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "PathSchemas", $_POST['pathSchemas']) != 0) exit;

        if (ConfigGravarValor($handle, $ffi, "NFeABI", "SSLType", $_POST['SSLType']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "Timeout", $_POST['timeout']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "Ambiente", $_POST['ambiente']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "Visualizar", $_POST['visualizar']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "SalvarWS", $_POST['SalvarWS']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "AjustaAguardaConsultaRet", $_POST['ajustaAguardaConsultaRet']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "AguardarConsultaRet", $_POST['aguardarConsultaRet']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "Tentativas", $_POST['tentativas']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "IntervaloTentativas", $_POST['intervaloTentativas']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "SalvarArq", $_POST['SalvarArq']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "SepararPorMes", $_POST['SepararPorMes']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "AdicionarLiteral", $_POST['AdicionarLiteral']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "EmissaoPathNFeABI", $_POST['EmissaoPathNFeABI']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "SalvarEvento", $_POST['SalvarEvento']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "SepararPorCNPJ", $_POST['SepararPorCNPJ']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "SepararPorModelo", $_POST['SepararPorModelo']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "PathNFeABI", $_POST['PathNFeABI']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "NFeABI", "PathEvento", $_POST['PathEvento']) != 0) exit;

        if (ConfigGravarValor($handle, $ffi, "Proxy", "Servidor", $_POST['proxyServidor']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "Proxy", "Porta", $_POST['proxyPorta']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "Proxy", "Usuario", $_POST['proxyUsuario']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "Proxy", "Senha", $_POST['proxySenha']) != 0) exit;

        if (ConfigGravarValor($handle, $ffi, "DFe", "UF", $_POST['UF']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "DFe", "SSLCryptLib", $_POST['SSLCryptLib']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "DFe", "SSLHttpLib", $_POST['SSLHttpLib']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "DFe", "SSLXmlSignLib", $_POST['SSLXmlSignLib']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "DFe", "ArquivoPFX", $_POST['ArquivoPFX']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "DFe", "DadosPFX", $_POST['DadosPFX']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "DFe", "Senha", $_POST['senhaCertificado']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "DFe", "NumeroSerie", $_POST['NumeroSerie']) != 0) exit;

        if (ConfigGravarValor($handle, $ffi, "DANFeABI", "PathLogo", $_POST['PathLogo']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "DANFeABI", "PathPDF", $_POST['PathPDF']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "PosPrinter", "Modelo", $_POST['PosPrinterModelo']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "PosPrinter", "PaginaDeCodigo", $_POST['PaginaDeCodigo']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "PosPrinter", "Porta", $_POST['PosPrinterPorta']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "PosPrinter", "ColunasFonteNormal", $_POST['ColunasFonteNormal']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "PosPrinter", "EspacoEntreLinhas", $_POST['EspacoEntreLinhas']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "PosPrinter", "LinhasBuffer", $_POST['LinhasBuffer']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "PosPrinter", "LinhasEntreCupons", $_POST['LinhasEntreCupons']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "PosPrinter", "CortaPapel", $_POST['CortaPapel']) != 0) exit;

        if (ConfigGravarValor($handle, $ffi, "Email", "Nome", $_POST['emailNome']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "Email", "Conta", $_POST['emailConta']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "Email", "Servidor", $_POST['emailServidor']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "Email", "Porta", $_POST['emailPorta']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "Email", "SSL", $_POST['emailSSL']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "Email", "TLS", $_POST['emailTLS']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "Email", "Usuario", $_POST['emailUsuario']) != 0) exit;
        if (ConfigGravarValor($handle, $ffi, "Email", "Senha", $_POST['emailSenha']) != 0) exit;

        $resultado = "Configurações salvas com sucesso.";
    }

    if ($metodo == "carregarConfiguracoes") {
        $processo = $metodo . "/" . "NFeABI_ConfigLer";

        if (ConfigLerValor($handle, $ffi, "Principal", "LogPath", $LogPath) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "Principal", "LogNivel", $LogNivel) != 0) exit;

        if (ConfigLerValor($handle, $ffi, "NFeABI", "ExibirErroSchema", $exibirErroSchema) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "FormatoAlerta", $formatoAlerta) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "FormaEmissao", $formaEmissao) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "VersaoDF", $versaoDF) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "RetirarAcentos", $retirarAcentos) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "SalvarGer", $SalvarGer) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "PathSalvar", $pathSalvar) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "PathSchemas", $pathSchemas) != 0) exit;

        if (ConfigLerValor($handle, $ffi, "NFeABI", "SSLType", $SSLType) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "Timeout", $timeout) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "Ambiente", $ambiente) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "Visualizar", $visualizar) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "SalvarWS", $SalvarWS) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "AjustaAguardaConsultaRet", $ajustaAguardaConsultaRet) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "AguardarConsultaRet", $aguardarConsultaRet) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "Tentativas", $tentativas) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "IntervaloTentativas", $intervaloTentativas) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "SalvarArq", $SalvarArq) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "SepararPorMes", $SepararPorMes) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "AdicionarLiteral", $AdicionarLiteral) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "EmissaoPathNFeABI", $EmissaoPathNFeABI) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "SalvarEvento", $SalvarEvento) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "SepararPorCNPJ", $SepararPorCNPJ) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "SepararPorModelo", $SepararPorModelo) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "PathNFeABI", $PathNFeABI) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "NFeABI", "PathEvento", $PathEvento) != 0) exit;

        if (ConfigLerValor($handle, $ffi, "Proxy", "Servidor", $proxyServidor) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "Proxy", "Porta", $proxyPorta) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "Proxy", "Usuario", $proxyUsuario) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "Proxy", "Senha", $proxySenha) != 0) exit;

        if (ConfigLerValor($handle, $ffi, "DFe", "UF", $UF) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "DFe", "SSLCryptLib", $SSLCryptLib) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "DFe", "SSLHttpLib", $SSLHttpLib) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "DFe", "SSLXmlSignLib", $SSLXmlSignLib) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "DFe", "ArquivoPFX", $ArquivoPFX) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "DFe", "DadosPFX", $DadosPFX) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "DFe", "Senha", $senhaCertificado) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "DFe", "NumeroSerie", $NumeroSerie) != 0) exit;

        if (ConfigLerValor($handle, $ffi, "DANFeABI", "PathLogo", $PathLogo) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "DANFeABI", "PathPDF", $PathPDF) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "PosPrinter", "Modelo", $PosPrinterModelo) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "PosPrinter", "PaginaDeCodigo", $PaginaDeCodigo) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "PosPrinter", "Porta", $PosPrinterPorta) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "PosPrinter", "ColunasFonteNormal", $ColunasFonteNormal) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "PosPrinter", "EspacoEntreLinhas", $EspacoEntreLinhas) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "PosPrinter", "LinhasBuffer", $LinhasBuffer) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "PosPrinter", "LinhasEntreCupons", $LinhasEntreCupons) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "PosPrinter", "CortaPapel", $CortaPapel) != 0) exit;

        if (ConfigLerValor($handle, $ffi, "Email", "Nome", $emailNome) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "Email", "Conta", $emailConta) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "Email", "Servidor", $emailServidor) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "Email", "Porta", $emailPorta) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "Email", "SSL", $emailSSL) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "Email", "TLS", $emailTLS) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "Email", "Usuario", $emailUsuario) != 0) exit;
        if (ConfigLerValor($handle, $ffi, "Email", "Senha", $emailSenha) != 0) exit;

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
                'EmissaoPathNFeABI' => $EmissaoPathNFeABI ?? '',
                'SalvarEvento' => $SalvarEvento ?? '',
                'SepararPorCNPJ' => $SepararPorCNPJ ?? '',
                'SepararPorModelo' => $SepararPorModelo ?? '',
                'PathNFeABI' => $PathNFeABI ?? '',
                'PathEvento' => $PathEvento ?? '',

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
                'NumeroSerie' => $NumeroSerie ?? '',

                'PathLogo' => $PathLogo ?? '',
                'PathPDF' => $PathPDF ?? '',
                'PosPrinterModelo' => $PosPrinterModelo ?? '',
                'PaginaDeCodigo' => $PaginaDeCodigo ?? '',
                'PosPrinterPorta' => $PosPrinterPorta ?? '',
                'ColunasFonteNormal' => $ColunasFonteNormal ?? '',
                'EspacoEntreLinhas' => $EspacoEntreLinhas ?? '',
                'LinhasBuffer' => $LinhasBuffer ?? '',
                'LinhasEntreCupons' => $LinhasEntreCupons ?? '',
                'CortaPapel' => $CortaPapel ?? '',

                'emailNome' => $emailNome ?? '',
                'emailConta' => $emailConta ?? '',
                'emailServidor' => $emailServidor ?? '',
                'emailPorta' => $emailPorta ?? '',
                'emailSSL' => $emailSSL ?? '',
                'emailTLS' => $emailTLS ?? '',
                'emailUsuario' => $emailUsuario ?? '',
                'emailSenha' => $emailSenha ?? ''
            ]
        ];
    }

    if ($metodo == "statusServico") {
        $processo = "NFeABI_StatusServico";

        if (StatusServico($handle, $ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "OpenSSLInfo") {
        $processo = "NFeABI_OpenSSLInfo";

        if (OpenSSLInfo($handle, $ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "ObterCertificados") {
        $processo = "NFeABI_ObterCertificados";

        if (ObterCertificados($handle, $ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "CarregarXmlNFeABI") {
        $processo = "NFeABI_CarregarXml";

        if (CarregarXmlNFeABI($handle, $ffi, $_POST['conteudoArquivo01'], $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "CarregarIniNFeABI") {
        $processo = "NFeABI_CarregarINI";

        if (CarregarINI($handle, $ffi, $_POST['conteudoArquivo01'], $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "Enviar") {
        if ($_POST['tipoArquivo'] == "xml") {
            $processo = "NFeABI_CarregarXml";

            if (CarregarXmlNFeABI($handle, $ffi, $_POST['AeArquivoNFeABI'], $resultado) != 0) {
                exit;
            }
        } else {
            $processo = "NFeABI_CarregarINI";

            if (CarregarINI($handle, $ffi, $_POST['AeArquivoNFeABI'], $resultado) != 0) {
                exit;
            }
        }

        $processo = "NFeABI_AssinarNFeABI";

        if (AssinarNFeABI($handle, $ffi, $resultado) != 0) {
            exit;
        }

        $processo = "NFeABI_Enviar";

        if (Enviar(
            $handle,
            $ffi,
            $_POST['ALote'],
            $_POST['AImprimir'],
            $_POST['AZipado'],
            $resultado
        ) != 0) {
            exit;
        }
    }

    if ($metodo == "AssinarNFeABI") {
        $processo = "NFeABI_AssinarNFeABI";

        if (AssinarNFeABI($handle, $ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "ValidarNFeABI") {
        $processo = "NFeABI_ValidarNFeABI";

        if (ValidarNFeABI($handle, $ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "ValidarRegrasdeNegocios") {
        $processo = "NFeABI_CarregarXml";

        if (CarregarXmlNFeABI($handle, $ffi, $_POST['AeArquivoXmlNFeABI'], $resultado) != 0) {
            exit;
        }

        $processo = "NFeABI_ValidarRegrasdeNegocios";

        if (ValidarRegrasdeNegocios($handle, $ffi, $resultado) != 0) {
            exit;
        }

        $resultado = "ok";
    }

    if ($metodo == "EnviarEmail") {
        $processo = "NFeABI_EnviarEmail";

        if (EnviarEmail($handle, $ffi, $_POST['AePara'], $_POST['AeArquivoXmlNFeABI'], $_POST['AEnviaPDF'], $_POST['AeAssunto'], $_POST['AeCC'], $_POST['AeAnexos'], $_POST['AeMensagem'], $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "Consultar") {
        $processo = "NFeABI_Consultar";

        if (Consultar($handle, $ffi, $_POST['eChaveOuNFeABI'], $_POST['AExtrairEventos'], $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "Cancelar") {
        $processo = "NFeABI_Cancelar";

        if (Cancelar($handle, $ffi, $_POST['AeChave'], $_POST['AeJustificativa'], $_POST['AeCNPJCPF'], $_POST['ALote'], $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "CarregarEventoXML") {
        $processo = "NFeABI_CarregarEventoXML";

        if (CarregarEventoXML($handle, $ffi, $_POST['conteudoArquivo01'], $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "CarregarEventoINI") {
        $processo = "NFeABI_CarregarEventoINI";

        if (CarregarEventoINI($handle, $ffi, $_POST['conteudoArquivo01'], $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "EnviarEvento") {
        if ($_POST['tipoArquivo'] == "xml") {
            $processo = "NFeABI_CarregarEventoXML";

            if (CarregarEventoXML($handle, $ffi, $_POST['AeArquivoNFeABI'], $resultado) != 0) {
                exit;
            }
        } else {
            $processo = "NFeABI_CarregarEventoINI";

            if (CarregarEventoINI($handle, $ffi, $_POST['AeArquivoNFeABI'], $resultado) != 0) {
                exit;
            }
        }

        $processo = "NFeABI_EnviarEvento";

        if (EnviarEvento($handle, $ffi, $_POST['ALote'], $resultado) != 0) {
            exit;
        }
    }


    if ($metodo == "LimparListaNFeABI") {
        $processo = "NFeABI_LimparListaNFeABI";

        if (LimparListaNFeABI($handle, $ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "LimparListaEventos") {
        $processo = "NFeABI_LimparListaEventos";

        if (LimparListaEventos($handle, $ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "EnviarEmailEvento") {
        $processo = "NFeABI_EnviarEmailEvento";

        if (EnviarEmailEvento($handle, $ffi, $_POST['AePara'], $_POST['AeArquivoXmlEvento'], $_POST['AeArquivoXmlNFeABI'], $_POST['AEnviaPDF'], $_POST['AeAssunto'], $_POST['AeCC'], $_POST['AeAnexos'], $_POST['AeMensagem'], $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "ObterXml") {
        $processo = "NFeABI_CarregarXml";

        if (CarregarXmlNFeABI($handle, $ffi, $_POST['AeArquivoXmlNFeABI'], $resultado) != 0) {
            exit;
        }

        $processo = "NFeABI_ObterXml";

        if (ObterXml($handle, $ffi, $_POST['AeIndex'], $resultado) != 0) {
            exit;
        }

    }

    if ($metodo == "GravarXml") {
        $processo = "NFeABI_CarregarXml";

        if (CarregarXmlNFeABI($handle, $ffi, $_POST['AeArquivoXmlNFeABI'], $resultado) != 0) {
            exit;
        }

        $processo = "NFeABI_GravarXml";

        if (GravarXml($handle, $ffi, $_POST['AeIndex'], $_POST['AeNomeArquivo'], $_POST['AePath'], $resultado) != 0) {
            exit;
        }

    }

    if ($metodo == "ObterIni") {
        $processo = "NFeABI_CarregarXml";

        if (CarregarXmlNFeABI($handle, $ffi, $_POST['AeArquivoXmlNFeABI'], $resultado) != 0) {
            exit;
        }

        $processo = "NFeABI_ObterIni";

        if (ObterIni($handle, $ffi, $_POST['AeIndex'], $resultado) != 0) {
            exit;
        }

    }

    if ($metodo == "GravarIni") {
        $processo = "NFeABI_CarregarXml";

        if (CarregarXmlNFeABI($handle, $ffi, $_POST['AeArquivoXmlNFeABI'], $resultado) != 0) {
            exit;
        }

        $processo = "NFeABI_GravarIni";

        if (GravarIni($handle, $ffi, $_POST['AeIndex'], $_POST['AeNomeArquivo'], $_POST['AePath'], $resultado) != 0) {
            exit;
        }

    }

    if ($metodo == "VerificarAssinatura") {
        $processo = "NFeABI_VerificarAssinatura";

        if (CarregarXmlNFeABI($handle, $ffi, $_POST['AeArquivoXmlNFeABI'], $resultado) != 0) {
            exit;
        }

        $processo = "NFeABI_VerificarAssinatura";

        if (VerificarAssinatura($handle, $ffi, $resultado) != 0) {
            exit;
        }

    }

    if ($metodo == "GetPath") {
        $processo = "NFeABI_GetPath";

        if (GetPath($handle, $ffi, $_POST['AeTipo'], $resultado) != 0) {
            exit;
        }

    }

    if ($metodo == "GetPathEvento") {
        $processo = "NFeABI_GetPathEvento";

        if (GetPathEvento($handle, $ffi, $_POST['AeCodEvento'], $resultado) != 0) {
            exit;
        }

    }

    if ($metodo == "ImprimirPDF") {
        $processo = "NFeABI_CarregarXml";

        if (CarregarXmlNFeABI($handle, $ffi, $_POST['AeArquivoXmlNFeABI'], $resultado) != 0) {
            exit;
        }

        $processo = "NFeABI_ImprimirPDF";

        if (ImprimirPDF($handle, $ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "SalvarPDF") {
        $processo = "NFeABI_CarregarXml";

        if (CarregarXmlNFeABI($handle, $ffi, $_POST['AeArquivoXmlNFeABI'], $resultado) != 0) {
            exit;
        }

        $processo = "NFeABI_SalvarPDF";

        if (SalvarPDF($handle, $ffi, $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "ImprimirEventoPDF") {
        $processo = "NFeABI_ImprimirEventoPDF";

        if (ImprimirEventoPDF($handle, $ffi, $_POST['AeArquivoXmlNFeABI'], $_POST['AeArquivoXmlEvento'], $resultado) != 0) {
            exit;
        }
    }

    if ($metodo == "SalvarEventoPDF") {
        $processo = "NFeABI_SalvarEventoPDF";

        if (SalvarEventoPDF($handle, $ffi, $_POST['AeArquivoXmlNFeABI'], $_POST['AeArquivoXmlEvento'], $resultado) != 0) {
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
    if ($processo != "NFeABI_Inicializar") {
        $processo = "NFeABI_Finalizar";
        if (Finalizar($handle, $ffi) != 0)
            exit;
    }
} catch (Exception $e) {
    $erro = $e->getMessage();
    echo json_encode(["mensagem" => "Exceção[$processo]: $erro"]);
    exit;
}

echo json_encode($responseData);
