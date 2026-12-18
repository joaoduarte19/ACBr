object frmTransferencias: TfrmTransferencias
  Left = 509
  Top = 218
  Width = 916
  Height = 555
  Caption = 'Transfer'#234'ncias'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = True
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object pgTransferencias: TPageControl
    Left = 0
    Top = 0
    Width = 900
    Height = 516
    ActivePage = tsLoteTransferencia
    Align = alClient
    TabHeight = 25
    TabOrder = 0
    TabWidth = 220
    object tsLoteTransferencia: TTabSheet
      Caption = 'Lote de Transfer'#234'ncia'
      ImageIndex = 33
      object pnLote: TPanel
        Left = 0
        Top = 0
        Width = 892
        Height = 483
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object pnLoteDados: TPanel
          Left = 0
          Top = 0
          Width = 892
          Height = 432
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 0
          object lbLoteTipo: TLabel
            Left = 30
            Top = 10
            Width = 24
            Height = 15
            Caption = 'Tipo'
            Color = clBtnFace
            ParentColor = False
          end
          object cbLoteTipo: TComboBox
            Left = 30
            Top = 25
            Width = 200
            Height = 23
            ItemHeight = 13
            ItemIndex = 0
            Style = csDropDownList
            TabOrder = 0
            Text = 'Transfer'#234'ncia banc'#225'ria'
            Items.Strings = (
              'Transfer'#234'ncia banc'#225'ria'
              'Transfer'#234'ncia PIX')
            OnSelect = cbLoteTipoSelect
          end
          object lbNumRequisicao: TLabel
            Left = 30
            Top = 56
            Width = 79
            Height = 15
            Caption = 'N'#186' Requisi'#231#227'o*'
            Color = clBtnFace
            Hint = 'N'#250'mero da requisi'#231#227'o para confer'#234'ncia posterior'
            ParentColor = False
            ParentShowHint = False
            ShowHint = True
          end
          object edNumRequisicao: TEdit
            Left = 30
            Top = 71
            Width = 130
            Height = 23
            ParentShowHint = False
            ShowHint = True
            TabOrder = 1
          end
          object lbCodigoContrato: TLabel
            Left = 170
            Top = 56
            Width = 94
            Height = 15
            Caption = 'C'#243'digo Contrato*'
            Color = clBtnFace
            Hint = 'Contrato (ou conv'#234'nio) de pagamento entre o terceiro e o Banco'
            ParentColor = False
            ParentShowHint = False
            ShowHint = True
          end
          object edCodigoContrato: TEdit
            Left = 170
            Top = 71
            Width = 130
            Height = 23
            ParentShowHint = False
            ShowHint = True
            TabOrder = 2
          end
          object lbNumeroAgenciaDebito: TLabel
            Left = 310
            Top = 56
            Width = 86
            Height = 15
            Caption = 'Ag'#234'ncia D'#233'bito*'
            Color = clBtnFace
            Hint = 
              'Ag'#234'ncia da Conta Corrente onde ser'#225' debitado o valor total do lo' +
              'te'
            ParentColor = False
            ParentShowHint = False
            ShowHint = True
          end
          object edNumeroAgenciaDebito: TEdit
            Left = 310
            Top = 71
            Width = 100
            Height = 23
            ParentShowHint = False
            ShowHint = True
            TabOrder = 3
          end
          object lbNumeroContaCorrenteDebito: TLabel
            Left = 420
            Top = 56
            Width = 124
            Height = 15
            Caption = 'Conta Corrente D'#233'bito*'
            Color = clBtnFace
            Hint = 'Conta Corrente onde ser'#225' debitado o valor total do lote'
            ParentColor = False
            ParentShowHint = False
            ShowHint = True
          end
          object edNumeroContaCorrenteDebito: TEdit
            Left = 420
            Top = 71
            Width = 130
            Height = 23
            ParentShowHint = False
            ShowHint = True
            TabOrder = 4
          end
          object lbDigitoCCDebito: TLabel
            Left = 560
            Top = 56
            Width = 56
            Height = 15
            Caption = 'D'#237'gito CC*'
            Color = clBtnFace
            Hint = 'D'#237'gito verificador da Conta Corrente de d'#233'bito'
            ParentColor = False
            ParentShowHint = False
            ShowHint = True
          end
          object edDigitoCCDebito: TEdit
            Left = 560
            Top = 71
            Width = 61
            Height = 23
            MaxLength = 1
            ParentShowHint = False
            ShowHint = True
            TabOrder = 5
          end
          object lbTipoPagamento: TLabel
            Left = 631
            Top = 56
            Width = 93
            Height = 15
            Caption = 'Tipo Pagamento*'
            Color = clBtnFace
            Hint = 
              '126 - Pagamento a Fornecedores 127 - Pagamento de Sal'#225'rios 128 -' +
              ' Pagamentos Diversos'
            ParentColor = False
            ParentShowHint = False
            ShowHint = True
          end
          object edTipoPagamento: TEdit
            Left = 631
            Top = 71
            Width = 97
            Height = 23
            Hint = 
              '126 - Pagamento a Fornecedores 127 - Pagamento de Sal'#225'rios 128 -' +
              ' Pagamentos Diversos'
            ParentShowHint = False
            ShowHint = True
            TabOrder = 6
          end
          object pnLancamentos: TPanel
            Left = 30
            Top = 103
            Width = 840
            Height = 243
            BevelOuter = bvNone
            TabOrder = 7
            object pgLancamentos: TPageControl
              Left = 0
              Top = 0
              Width = 840
              Height = 243
              ActivePage = tsTransfLancamento
              Align = alClient
              TabOrder = 0
              object tsTransfLancamento: TTabSheet
                Caption = 'Transfer'#234'ncia'
                object pnTransfLancamentos: TPanel
                  Left = 0
                  Top = 0
                  Width = 832
                  Height = 215
                  Align = alClient
                  BevelOuter = bvNone
                  TabOrder = 0
                  object gbTransferenciaLancamento: TGroupBox
                    Left = 0
                    Top = 0
                    Width = 832
                    Height = 215
                    Align = alClient
                    Caption = 'Lan'#231'amento Transfer'#234'ncia'
                    TabOrder = 0
                    object lbTransfNumeroCOMPE: TLabel
                      Left = 17
                      Top = 23
                      Width = 93
                      Height = 15
                      Caption = 'N'#250'mero COMPE*'
                      Color = clBtnFace
                      Hint = 'C'#243'digo da institui'#231#227'o financeira (COMPE)'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfNumeroCOMPE: TEdit
                      Left = 17
                      Top = 38
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 0
                    end
                    object lbTransfNumeroISPB: TLabel
                      Left = 212
                      Top = 23
                      Width = 70
                      Height = 15
                      Caption = 'N'#250'mero ISPB'
                      Color = clBtnFace
                      Hint = 'N'#250'mero ISPB da institui'#231#227'o financeira de destino'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfNumeroISPB: TEdit
                      Left = 212
                      Top = 38
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 1
                    end
                    object lbTransfAgenciaCredito: TLabel
                      Left = 422
                      Top = 23
                      Width = 90
                      Height = 15
                      Caption = 'Ag'#234'ncia Cr'#233'dito*'
                      Color = clBtnFace
                      Hint = 'Ag'#234'ncia da conta de cr'#233'dito'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfAgenciaCredito: TEdit
                      Left = 422
                      Top = 38
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 2
                    end
                    object lbTransfContaCorrenteCredito: TLabel
                      Left = 632
                      Top = 23
                      Width = 128
                      Height = 15
                      Caption = 'Conta Corrente Cr'#233'dito*'
                      Color = clBtnFace
                      Hint = 'N'#250'mero da Conta Corrente a ser creditada'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfContaCorrenteCredito: TEdit
                      Left = 632
                      Top = 38
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 3
                    end
                    object lbTransfDigitoVerificadorCC: TLabel
                      Left = 17
                      Top = 70
                      Width = 93
                      Height = 15
                      Caption = 'D'#237'gito CC Cr'#233'dito'
                      Color = clBtnFace
                      Hint = 'D'#237'gito verificador da Conta Corrente de cr'#233'dito'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfDigitoVerificadorCC: TEdit
                      Left = 17
                      Top = 85
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 4
                    end
                    object lbTransfContaPagamentoCredito: TLabel
                      Left = 212
                      Top = 70
                      Width = 105
                      Height = 15
                      Caption = 'Conta Pgto. Cr'#233'dito'
                      Color = clBtnFace
                      Hint = 'Conta de pagamento (contas digitais) a ser creditada'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfContaPagamentoCredito: TEdit
                      Left = 212
                      Top = 85
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 5
                    end
                    object lbTransfCpfBeneficiario: TLabel
                      Left = 422
                      Top = 70
                      Width = 86
                      Height = 15
                      Caption = 'CPF Benefici'#225'rio'
                      Color = clBtnFace
                      Hint = 'CPF do Benefici'#225'rio (somente d'#237'gitos)'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfCpfBeneficiario: TEdit
                      Left = 422
                      Top = 85
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 6
                    end
                    object lbTransfCnpjBeneficiario: TLabel
                      Left = 632
                      Top = 70
                      Width = 92
                      Height = 15
                      Caption = 'CNPJ Benefici'#225'rio'
                      Color = clBtnFace
                      Hint = 'CNPJ do Benefici'#225'rio (somente d'#237'gitos)'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfCnpjBeneficiario: TEdit
                      Left = 632
                      Top = 85
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 7
                    end
                    object lbTransfDataTransferencia: TLabel
                      Left = 17
                      Top = 117
                      Width = 102
                      Height = 15
                      Caption = 'Data Transfer'#234'ncia*'
                      Color = clBtnFace
                      Hint = 'Data da transfer'#234'ncia'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object dtTransfDataTransferencia: TDateTimePicker
                      Left = 17
                      Top = 132
                      Width = 180
                      Height = 23
                      Date = 46134.433728657408209983
                      MaxDate = 2958465.000000000000000000
                      MinDate = -53780.000000000000000000
                      TabOrder = 8
                      Time = 46134.433728657408209983
                    end
                    object lbTransfValorTransferencia: TLabel
                      Left = 212
                      Top = 117
                      Width = 104
                      Height = 15
                      Caption = 'Valor Transfer'#234'ncia*'
                      Color = clBtnFace
                      Hint = 'Valor da transfer'#234'ncia'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfValorTransferencia: TEdit
                      Left = 212
                      Top = 132
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 9
                    end
                    object lbTransfDocumentoDebito: TLabel
                      Left = 422
                      Top = 117
                      Width = 118
                      Height = 15
                      Caption = 'N'#186' Documento D'#233'bito'
                      Color = clBtnFace
                      Hint = 'N'#250'mero do documento de d'#233'bito (controle do cliente)'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfDocumentoDebito: TEdit
                      Left = 422
                      Top = 132
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 10
                    end
                    object lbTransfDocumentoCredito: TLabel
                      Left = 632
                      Top = 117
                      Width = 122
                      Height = 15
                      Caption = 'N'#186' Documento Cr'#233'dito'
                      Color = clBtnFace
                      Hint = 'N'#250'mero do documento de cr'#233'dito (controle do cliente)'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfDocumentoCredito: TEdit
                      Left = 632
                      Top = 132
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 11
                    end
                    object lbTransfCodigoFinalidadeDOC: TLabel
                      Left = 17
                      Top = 165
                      Width = 110
                      Height = 15
                      Caption = 'C'#243'd. Finalidade DOC'
                      Color = clBtnFace
                      Hint = 'C'#243'digo da finalidade para DOC (quando aplic'#225'vel)'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfCodigoFinalidadeDOC: TEdit
                      Left = 17
                      Top = 180
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 12
                    end
                    object lbTransfCodigoFinalidadeTED: TLabel
                      Left = 212
                      Top = 165
                      Width = 106
                      Height = 15
                      Caption = 'C'#243'd. Finalidade TED'
                      Color = clBtnFace
                      Hint = 'C'#243'digo da finalidade para TED (quando aplic'#225'vel)'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfCodigoFinalidadeTED: TEdit
                      Left = 212
                      Top = 180
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 13
                    end
                    object lbTransfNumeroDepositoJudicial: TLabel
                      Left = 422
                      Top = 165
                      Width = 106
                      Height = 15
                      Caption = 'N'#186' Dep'#243'sito Judicial'
                      Color = clBtnFace
                      Hint = 'N'#250'mero do Dep'#243'sito Judicial (se houver)'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfNumeroDepositoJudicial: TEdit
                      Left = 422
                      Top = 180
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 14
                    end
                    object lbTransfDescricaoTransferencia: TLabel
                      Left = 632
                      Top = 165
                      Width = 124
                      Height = 15
                      Caption = 'Descri'#231#227'o Transfer'#234'ncia'
                      Color = clBtnFace
                      Hint = 'Descri'#231#227'o livre para a transfer'#234'ncia'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edTransfDescricaoTransferencia: TEdit
                      Left = 632
                      Top = 180
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 15
                    end
                  end
                end
              end
              object tsTransfPixLancamento: TTabSheet
                Caption = 'PIX'
                object pnTransPixLancamento: TPanel
                  Left = 0
                  Top = 0
                  Width = 832
                  Height = 215
                  Align = alClient
                  BevelOuter = bvNone
                  TabOrder = 0
                  object gbTransfPixLancamento: TGroupBox
                    Left = 0
                    Top = 0
                    Width = 832
                    Height = 215
                    Align = alClient
                    Caption = 'Lan'#231'amento PIX'
                    TabOrder = 0
                    object lbPixDataTransferencia: TLabel
                      Left = 17
                      Top = 23
                      Width = 102
                      Height = 15
                      Caption = 'Data Transfer'#234'ncia*'
                      Color = clBtnFace
                      Hint = 'Data da transfer'#234'ncia PIX'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object dtPixDataTransferencia: TDateTimePicker
                      Left = 17
                      Top = 38
                      Width = 180
                      Height = 23
                      Date = 46134.433728668984258547
                      MaxDate = 2958465.000000000000000000
                      MinDate = -53780.000000000000000000
                      TabOrder = 0
                      Time = 46134.433728668984258547
                    end
                    object lbPixValorTransferencia: TLabel
                      Left = 211
                      Top = 23
                      Width = 104
                      Height = 15
                      Caption = 'Valor Transfer'#234'ncia*'
                      Color = clBtnFace
                      Hint = 'Valor do PIX'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixValorTransferencia: TEdit
                      Left = 211
                      Top = 38
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 1
                    end
                    object lbPixDocumentoDebito: TLabel
                      Left = 421
                      Top = 23
                      Width = 118
                      Height = 15
                      Caption = 'N'#186' Documento D'#233'bito'
                      Color = clBtnFace
                      Hint = 'N'#250'mero do documento de d'#233'bito'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixDocumentoDebito: TEdit
                      Left = 421
                      Top = 38
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 2
                    end
                    object lbPixDocumentoCredito: TLabel
                      Left = 631
                      Top = 23
                      Width = 122
                      Height = 15
                      Caption = 'N'#186' Documento Cr'#233'dito'
                      Color = clBtnFace
                      Hint = 'N'#250'mero do documento de cr'#233'dito'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixDocumentoCredito: TEdit
                      Left = 631
                      Top = 38
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 3
                    end
                    object lbPixFormaIdentificacao: TLabel
                      Left = 17
                      Top = 70
                      Width = 105
                      Height = 15
                      Caption = 'Forma Identifica'#231#227'o'
                      Color = clBtnFace
                      Hint = '1-CPF, 2-CNPJ, 3-Telefone, 4-E-mail, 5-Chave Aleat'#243'ria'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object cbPixFormaIdentificacao: TComboBox
                      Left = 17
                      Top = 85
                      Width = 180
                      Height = 23
                      ItemHeight = 13
                      Style = csDropDownList
                      TabOrder = 4
                      Items.Strings = (
                        'CPF'
                        'CNPJ'
                        'Telefone'
                        'E-mail'
                        'Chave Aleat'#243'ria')
                    end
                    object lbPixChave: TLabel
                      Left = 211
                      Top = 70
                      Width = 53
                      Height = 15
                      Caption = 'Chave PIX'
                      Color = clBtnFace
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixChave: TEdit
                      Left = 211
                      Top = 85
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 5
                    end
                    object lbPixTipoConta: TLabel
                      Left = 421
                      Top = 70
                      Width = 59
                      Height = 15
                      Caption = 'Tipo Conta'
                      Color = clBtnFace
                      Hint = 'Tipo da conta benefici'#225'ria (quando forma = dados banc'#225'rios)'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object cbPixTipoConta: TComboBox
                      Left = 419
                      Top = 85
                      Width = 197
                      Height = 23
                      ItemHeight = 13
                      Style = csDropDownList
                      TabOrder = 6
                      Items.Strings = (
                        'Conta Corrente'
                        'Poupan'#231'a'
                        'Pagamento')
                    end
                    object lbPixNumeroCOMPE: TLabel
                      Left = 631
                      Top = 70
                      Width = 88
                      Height = 15
                      Caption = 'N'#250'mero COMPE'
                      Color = clBtnFace
                      Hint = 'C'#243'digo COMPE da institui'#231#227'o do benefici'#225'rio'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixNumeroCOMPE: TEdit
                      Left = 631
                      Top = 85
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 7
                    end
                    object lbPixNumeroISPB: TLabel
                      Left = 17
                      Top = 117
                      Width = 70
                      Height = 15
                      Caption = 'N'#250'mero ISPB'
                      Color = clBtnFace
                      Hint = 'N'#250'mero ISPB da institui'#231#227'o do benefici'#225'rio'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixNumeroISPB: TEdit
                      Left = 17
                      Top = 132
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 8
                    end
                    object lbPixAgencia: TLabel
                      Left = 211
                      Top = 117
                      Width = 43
                      Height = 15
                      Caption = 'Ag'#234'ncia'
                      Color = clBtnFace
                      Hint = 'Ag'#234'ncia do benefici'#225'rio'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixAgencia: TEdit
                      Left = 211
                      Top = 132
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 9
                    end
                    object lbPixConta: TLabel
                      Left = 421
                      Top = 117
                      Width = 32
                      Height = 15
                      Caption = 'Conta'
                      Color = clBtnFace
                      Hint = 'Conta do benefici'#225'rio'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixConta: TEdit
                      Left = 421
                      Top = 132
                      Width = 195
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 10
                    end
                    object lbPixDigitoVerificadorConta: TLabel
                      Left = 631
                      Top = 117
                      Width = 67
                      Height = 15
                      Caption = 'D'#237'gito Conta'
                      Color = clBtnFace
                      Hint = 'D'#237'gito verificador da conta do benefici'#225'rio'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixDigitoVerificadorConta: TEdit
                      Left = 631
                      Top = 132
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 11
                    end
                    object lbPixContaPagamento: TLabel
                      Left = 17
                      Top = 165
                      Width = 96
                      Height = 15
                      Caption = 'Conta Pagamento'
                      Color = clBtnFace
                      Hint = 'Conta de pagamento (contas digitais) do benefici'#225'rio'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixContaPagamento: TEdit
                      Left = 17
                      Top = 180
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 12
                    end
                    object lbPixDescricaoPagamento: TLabel
                      Left = 211
                      Top = 165
                      Width = 115
                      Height = 15
                      Caption = 'Descri'#231#227'o Pagamento'
                      Color = clBtnFace
                      Hint = 'Descri'#231#227'o do pagamento (registro interno)'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixDescricaoPagamento: TEdit
                      Left = 211
                      Top = 180
                      Width = 405
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 13
                    end
                    object lbPixDescricaoPagamentoInstantaneo: TLabel
                      Left = 631
                      Top = 165
                      Width = 107
                      Height = 15
                      Caption = 'Descri'#231#227'o Pgto. Inst.'
                      Color = clBtnFace
                      Hint = 'Descri'#231#227'o exibida ao benefici'#225'rio (PIX)'
                      ParentColor = False
                      ParentShowHint = False
                      ShowHint = True
                    end
                    object edPixDescricaoPagamentoInstantaneo: TEdit
                      Left = 631
                      Top = 180
                      Width = 180
                      Height = 23
                      ParentShowHint = False
                      ShowHint = True
                      TabOrder = 14
                    end
                  end
                end
              end
            end
          end
          object btPreencher: TBitBtn
            Left = 30
            Top = 356
            Width = 180
            Height = 28
            Caption = 'Preencher Dados Fict'#237'cios'
            TabOrder = 8
            OnClick = btPreencherClick
          end
          object btIncluirLancamento: TBitBtn
            Left = 224
            Top = 356
            Width = 180
            Height = 28
            Caption = 'Incluir Lan'#231'amento'
            TabOrder = 9
            OnClick = btIncluirLancamentoClick
          end
          object btLimparLancamentos: TBitBtn
            Left = 419
            Top = 356
            Width = 180
            Height = 28
            Caption = 'Limpar Lan'#231'amentos'
            TabOrder = 10
            OnClick = btLimparLancamentosClick
          end
          object lbLancamentos: TLabel
            Left = 720
            Top = 356
            Width = 99
            Height = 21
            Caption = 'Lan'#231'amentos: '
            Color = clBtnFace
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -16
            Font.Name = 'MS Sans Serif'
            Font.Style = []
            ParentColor = False
            ParentFont = False
          end
          object lbLancamentosQtd: TLabel
            Left = 819
            Top = 356
            Width = 51
            Height = 21
            Alignment = taRightJustify
            AutoSize = False
            Caption = '00'
            Color = clBtnFace
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clBlue
            Font.Height = -16
            Font.Name = 'MS Sans Serif'
            Font.Style = [fsBold]
            ParentColor = False
            ParentFont = False
          end
        end
        object pnLoteRodape: TPanel
          Left = 0
          Top = 432
          Width = 892
          Height = 51
          Align = alBottom
          BevelOuter = bvNone
          TabOrder = 1
          object btLoteEnviar: TBitBtn
            Left = 19
            Top = 9
            Width = 139
            Height = 28
            Caption = 'Enviar Lote'
            TabOrder = 0
            OnClick = btLoteEnviarClick
          end
        end
      end
    end
    object tsTransfConsultas: TTabSheet
      Caption = 'Consultas'
      ImageIndex = 8
      object pgTransferenciasConsultas: TPageControl
        Left = 0
        Top = 0
        Width = 892
        Height = 483
        ActivePage = tsLoteConsultar
        Align = alClient
        TabHeight = 25
        TabOrder = 0
        TabWidth = 200
        object tsLoteConsultar: TTabSheet
          Caption = 'Consultar Lote'
          object pnLoteConsultar: TPanel
            Left = 0
            Top = 0
            Width = 884
            Height = 450
            Align = alClient
            BevelOuter = bvNone
            TabOrder = 0
            object lbConsultaLoteTipo: TLabel
              Left = 30
              Top = 10
              Width = 24
              Height = 15
              Caption = 'Tipo'
              Color = clBtnFace
              ParentColor = False
            end
            object cbConsultaLoteTipo: TComboBox
              Left = 30
              Top = 25
              Width = 200
              Height = 23
              ItemHeight = 13
              ItemIndex = 0
              Style = csDropDownList
              TabOrder = 0
              Text = 'Transfer'#234'ncia banc'#225'ria'
              Items.Strings = (
                'Transfer'#234'ncia banc'#225'ria'
                'Transfer'#234'ncia PIX')
            end
            object lbConsultaIdLote: TLabel
              Left = 244
              Top = 10
              Width = 36
              Height = 15
              Caption = 'Id Lote'
              Color = clBtnFace
              ParentColor = False
            end
            object edConsultarIdLote: TEdit
              Left = 244
              Top = 25
              Width = 180
              Height = 23
              ParentShowHint = False
              ShowHint = True
              TabOrder = 1
            end
            object btConsultarLote: TBitBtn
              Left = 436
              Top = 23
              Width = 120
              Height = 25
              Caption = 'Consultar'
              TabOrder = 2
              OnClick = btConsultarLoteClick
            end
            object mmConsultaLog: TMemo
              Left = 30
              Top = 72
              Width = 826
              Height = 400
              ScrollBars = ssBoth
              TabOrder = 3
            end
          end
        end
        object tsPagamentoConsultar: TTabSheet
          Caption = 'Transfer'#234'ncia Espec'#237'fica'
          object pnPagamentoConsultar: TPanel
            Left = 0
            Top = 0
            Width = 884
            Height = 450
            Align = alClient
            BevelOuter = bvNone
            TabOrder = 0
            object lbConsultarIdPagamentoTipo: TLabel
              Left = 30
              Top = 10
              Width = 24
              Height = 15
              Caption = 'Tipo'
              Color = clBtnFace
              ParentColor = False
            end
            object cbConsultarIdPagamentoTipo: TComboBox
              Left = 30
              Top = 25
              Width = 200
              Height = 23
              ItemHeight = 13
              ItemIndex = 0
              Style = csDropDownList
              TabOrder = 0
              Text = 'Transfer'#234'ncia banc'#225'ria'
              Items.Strings = (
                'Transfer'#234'ncia banc'#225'ria'
                'Transfer'#234'ncia PIX')
            end
            object lbConsultarIdPagamento: TLabel
              Left = 244
              Top = 10
              Width = 74
              Height = 15
              Caption = 'Id Pagamento'
              Color = clBtnFace
              ParentColor = False
            end
            object edConsultarIdPagamento: TEdit
              Left = 244
              Top = 25
              Width = 180
              Height = 23
              ParentShowHint = False
              ShowHint = True
              TabOrder = 1
            end
            object btConsultarIdPagamento: TBitBtn
              Left = 436
              Top = 23
              Width = 120
              Height = 25
              Caption = 'Consultar'
              TabOrder = 2
              OnClick = btConsultarIdPagamentoClick
            end
            object mmConsultarPagamentoLog: TMemo
              Left = 30
              Top = 72
              Width = 826
              Height = 400
              ScrollBars = ssBoth
              TabOrder = 3
            end
          end
        end
      end
    end
  end
end
