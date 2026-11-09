//Bibliotecas
#Include "TOTVS.ch"

/*/{Protheus.doc} RMATR660
Relatorio customizado de Resumo de Vendas baseado no padrao MATR660.
Inclui:
  - Cabecalho de Vendedor (Codigo e Nome) com totalizador por vendedor
  - Nome e Codigo do Cliente (SA1)
  - Vencimento(s) dos titulos no Financeiro (SE1)
  - Status de quitacao / baixa no Financeiro (SE1) - Pago / Em Aberto / Parcial

@author Totvs / Customizacao Aamed
@since 28/09/2026
@version 1.1
@type function
/*/

User Function RMATR660()
Local oReport := Nil

// Verifica perguntas no SX1
fAjustaPerg("MTR660")

If FindFunction("TRepInUse") .And. TRepInUse()
	oReport := ReportDef()
	oReport:PrintDialog()
Else
	MsgAlert("Este relatório requer o framework TReport do Protheus.", "Atenção")
EndIf

Return Nil

/*/{Protheus.doc} MATR660A
Alias alternativo de chamada para o relatório customizado.
/*/
User Function MATR660A()
Return U_RMATR660()

/*/{Protheus.doc} ReportDef
Definição da estrutura do relatório (TReport, seções, células e totalizadores).
/*/
Static Function ReportDef()
Local oReport
Local cTitulo    := "Nota Fiscal/Serie"
Local cAliasTemp := GetNextAlias()
Local cPerg      := PadR("MTR660", 10)
Local oSecVend   := Nil
Local oResumoVen := Nil
Local oTemp1     := Nil
Local oTemp2     := Nil

// Criacao do objeto TReport
oReport := TReport():New( ;
	"RMATR660", ;
	"Resumo de Vendas com Dados Financeiros", ;
	cPerg, ;
	{|oReport| ReportPrint(oReport, cAliasTemp)}, ;
	"Emissao do Relatorio de Resumo de Vendas customizado com cabecalho de Vendedor, Cliente, Vencimento e Status de Baixa no Financeiro." ;
)

// Define modo paisagem para melhor acomodacao de todas as colunas
oReport:SetLandscape(.T.)
oReport:SetTotalInLine(.F.)

// Secao Pai - Vendedor (Cabecalho do Vendedor conforme layout solicitado)
oSecVend := TRSection():New( ;
	oReport, ;
	"Vendedor", ;
	{cAliasTemp}, ;
	{ ;
		"Por Tp/Saida + Produto", ;
		"Por Tipo", ;
		"Por Grupo", ;
		"P/Ct.Contab.", ;
		"Por Produto", ;
		"Por Tp/Saida + Serie + Nota" ;
	} ;
)
oSecVend:SetTotalInLine(.F.)

TRCell():New(oSecVend, "D2_VEND1" , /*Tab*/, "Vendedor", PesqPict("SF2", "F2_VEND1"), 10, /*lPixel*/, Nil)
TRCell():New(oSecVend, "D2_NOMVEN", /*Tab*/, "Nome"    , /*Pict*/                   , 40, /*lPixel*/, Nil)

// Secao Filho - Resumo de Vendas (Itens/Titulos)
oResumoVen := TRSection():New( ;
	oSecVend, ;
	"Resumo de Vendas", ;
	{cAliasTemp} ;
)
oResumoVen:SetTotalInLine(.F.)

// Celulas da Secao de Detalhes
TRCell():New(oResumoVen, "CCOLUNA" , /*Tab*/, cTitulo                     , /*Pict*/                         , TamSx3("D2_DOC")[1] + SerieNfId("SD2", 6, "D2_SERIE") + 3, /*lPixel*/, Nil)
TRCell():New(oResumoVen, "DEMISSAO", /*Tab*/, "Emissao"                   , PesqPict("SD2", "D2_EMISSAO")    , 10                                                        , /*lPixel*/, Nil)
TRCell():New(oResumoVen, "CNOMCLI" , /*Tab*/, "Cliente"                   , /*Pict*/                         , 32                                                        , /*lPixel*/, Nil)
TRCell():New(oResumoVen, "CVENCTO" , /*Tab*/, "Vencimento"                , /*Pict*/                         , 18                                                        , /*lPixel*/, Nil)
TRCell():New(oResumoVen, "CPAGO"   , /*Tab*/, "Baixado?"                  , /*Pict*/                         , 10                                                        , /*lPixel*/, Nil)
TRCell():New(oResumoVen, "NQUANT"  , /*Tab*/, "|" + CRLF + "|" + RetTitle("D2_QUANT") , PesqPict("SD2", "D2_QUANT")     , TamSx3("D2_QUANT")[1]                                     , /*lPixel*/, Nil, , , "RIGHT")
TRCell():New(oResumoVen, "NPRCVEN" , /*Tab*/, "Preco Unit." + CRLF + RetTitle("D2_PRCVEN"), PesqPict("SD2", "D2_PRCVEN") , TamSx3("D2_PRCVEN")[1]                                    , /*lPixel*/, Nil, , , "RIGHT")
TRCell():New(oResumoVen, "NTOTAL"  , /*Tab*/, CRLF + RetTitle("D2_TOTAL") , PesqPict("SD2", "D2_TOTAL")      , TamSx3("D2_TOTAL")[1]                                     , /*lPixel*/, Nil, , , "RIGHT")
TRCell():New(oResumoVen, "NVALIPI" , /*Tab*/, CRLF + RetTitle("D2_VALIPI") , PesqPict("SD2", "D2_VALIPI")     , TamSx3("D2_VALIPI")[1]                                    , /*lPixel*/, Nil, , , "RIGHT")
TRCell():New(oResumoVen, "NQUANT1" , /*Tab*/, "|Outros" + CRLF + "|" + RetTitle("D2_QUANT"), PesqPict("SD2", "D2_QUANT") , TamSx3("D2_QUANT")[1]                                     , /*lPixel*/, Nil, , , "RIGHT")
TRCell():New(oResumoVen, "NPRCVEN1", /*Tab*/, "Outros Unit." + CRLF + RetTitle("D2_PRCVEN"), PesqPict("SD2", "D2_PRCVEN") , TamSx3("D2_PRCVEN")[1]                                   , /*lPixel*/, Nil, , , "RIGHT")
TRCell():New(oResumoVen, "NTOTAL1" , /*Tab*/, "Outros Tot." + CRLF + RetTitle("D2_TOTAL") , PesqPict("SD2", "D2_TOTAL") , TamSx3("D2_TOTAL")[1]                                    , /*lPixel*/, Nil, , , "RIGHT")
TRCell():New(oResumoVen, "NVALIPI1", /*Tab*/, "Outros IPI" + CRLF + RetTitle("D2_VALIPI") , PesqPict("SD2", "D2_VALIPI") , TamSx3("D2_VALIPI")[1]                                    , /*lPixel*/, Nil, , , "RIGHT")

// Funcoes de totalizacao da Secao
TRFunction():New(oResumoVen:Cell("NQUANT"  ), /*cID*/, "SUM", /*oBreak*/, /*cTitle*/, /*cPicture*/, /*uFormula*/, .T., .T., /*lEndPage*/)
TRFunction():New(oResumoVen:Cell("NTOTAL"  ), /*cID*/, "SUM", /*oBreak*/, /*cTitle*/, /*cPicture*/, /*uFormula*/, .T., .T., /*lEndPage*/)
TRFunction():New(oResumoVen:Cell("NVALIPI" ), /*cID*/, "SUM", /*oBreak*/, /*cTitle*/, /*cPicture*/, /*uFormula*/, .T., .T., /*lEndPage*/)
TRFunction():New(oResumoVen:Cell("NQUANT1" ), /*cID*/, "SUM", /*oBreak*/, /*cTitle*/, /*cPicture*/, /*uFormula*/, .T., .T., /*lEndPage*/)
TRFunction():New(oResumoVen:Cell("NTOTAL1" ), /*cID*/, "SUM", /*oBreak*/, /*cTitle*/, /*cPicture*/, /*uFormula*/, .T., .T., /*lEndPage*/)
TRFunction():New(oResumoVen:Cell("NVALIPI1"), /*cID*/, "SUM", /*oBreak*/, /*cTitle*/, /*cPicture*/, /*uFormula*/, .T., .T., /*lEndPage*/)

// Secoes auxiliares de query
oTemp1 := TRSection():New(oReport, "Itens - Notas Fiscais Entrada", {"SD1"}, {"Por Tp/Saida + Produto", "Por Tipo", "Por Grupo", "P/Ct.Contab.", "Por Produto", "Por Tp/Saida + Serie + Nota"})
oTemp1:SetTotalInLine(.F.)

oTemp2 := TRSection():New(oReport, "Itens - Notas Fiscais Saida", {"SD2", "SF2"}, {"Por Tp/Saida + Produto", "Por Tipo", "Por Grupo", "P/Ct.Contab.", "Por Produto", "Por Tp/Saida + Serie + Nota"})
oTemp2:SetTotalInLine(.F.)

oSecVend:SetHeaderPage()
oResumoVen:SetHeaderPage()
oTemp1:SetEdit(.F.)
oTemp1:SetEditCell(.F.)
oTemp2:SetEditCell(.F.)

Pergunte(oReport:uParam, .F.)

Return oReport

/*/{Protheus.doc} ReportPrint
ExecuÃ§Ã£o e processamento dos dados do relatÃ³rio.
/*/
Static Function ReportPrint(oReport, cAliasTemp)
Local cAliasSD1    := ""
Local cAliasSD2    := ""
Local cAliasSF2    := ""
Local cQuerySD1    := ""
Local cOrder       := ""
Local nCntFor      := 0
Local nVend        := fa440CntVen()
Local lImprime     := .T.
Local cTexto       := ""
Local cCampo       := ""
Local nX           := 0
Local aCampos      := {}
Local lVend        := .F.
Local cVend        := "1"
Local cVendedor    := ""
Local cEstoq       := If((MV_PAR05 == 1), "S", If((MV_PAR05 == 2), "N", "SN"))
Local cDupli       := If((MV_PAR06 == 1), "S", If((MV_PAR06 == 2), "N", "SN"))
Local cCondicao    := ""
Local cFilSF2      := xFilial("SF2")
Local cFilSD2      := xFilial("SD2")
Local cFilSD1      := xFilial("SD1")
Local cFilSF4      := xFilial("SF4")
Local cFilSBM      := xFilial("SBM")
Local cFilSI1      := xFilial("SI1")
Local cFilSB1      := xFilial("SB1")
Local cFilterSF2   := ""
Local cFilterSD2   := ""
Local cCposSD2     := ""
Local cSelect      := ""
Local cSelectD2    := ""
Local aIndex       := {}
Local cIndex       := ""
Local oTempTable   := Nil
Local cWhere       := ""
Local cSeNFIdSD1   := SerieNfId("SD1", 3, "D1_SERIE")
Local cOrNFIdSD1   := SerieNfId("SD1", 3, "D1_SERIORI")
Local cSeNFIdSD2   := SerieNfId("SD2", 3, "D2_SERIE")
Local cD2ValImp    := ""
Local cValImpSuf   := " 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
Local nDevQtd      := 0
Local nDevVal      := 0
Local nDevIPI      := 0
Local nDevQtd1     := 0
Local nDevVal1     := 0
Local cColuna      := ""
Local cEmissao     := ""
Local cNomCli      := ""
Local cNomVen      := ""
Local cVencto      := ""
Local cPago        := ""
Local nQuant       := 0
Local nPrcVen      := 0
Local nTotal       := 0
Local nValIpi      := 0
Local nQuant1      := 0
Local nPrcVen1     := 0
Local nTotal1      := 0
Local nValIpi1     := 0
Local aTam         := {}
Local cVaria       := ""
Local cCpo         := ""
Local cCodCli      := ""
Local cLojaCli     := ""
Local cCodVend     := ""
Local cStatusPg    := ""
Local cPrfTit      := ""
Local dDtBaixa     := CToD("//")
Local aOrdens      := { ;
	"Por Tp/Saida + Produto", ;
	"Por Tipo", ;
	"Por Grupo", ;
	"P/Ct.Contab.", ;
	"Por Produto", ;
	"Por Tp/Saida + Serie + Nota" ;
}
Local oSecVend     := oReport:Section(1)
Local oResumoVen   := oSecVend:Section(1)
Local cCodVendH    := ""
Local cNomVendH    := ""
Local cCurVend     := ""
Local cCurNomVend  := ""

Private nDecs      := MsDecimais(MV_PAR08)

// Associa blocos de codigo das celulas
oSecVend:Cell("D2_VEND1"):SetBlock({|| cCodVendH })
oSecVend:Cell("D2_NOMVEN"):SetBlock({|| cNomVendH })

oResumoVen:Cell("CCOLUNA"  ):SetBlock({|| cColuna  })
oResumoVen:Cell("DEMISSAO" ):SetBlock({|| cEmissao })
oResumoVen:Cell("CNOMCLI"  ):SetBlock({|| cNomCli  })
oResumoVen:Cell("CVENCTO"  ):SetBlock({|| cVencto  })
oResumoVen:Cell("CPAGO"    ):SetBlock({|| cPago    })
oResumoVen:Cell("NQUANT"   ):SetBlock({|| nQuant   })
oResumoVen:Cell("NPRCVEN"  ):SetBlock({|| nPrcVen  })
oResumoVen:Cell("NTOTAL"   ):SetBlock({|| nTotal   })
oResumoVen:Cell("NVALIPI"  ):SetBlock({|| nValIpi  })
oResumoVen:Cell("NQUANT1"  ):SetBlock({|| nQuant1  })
oResumoVen:Cell("NPRCVEN1" ):SetBlock({|| nPrcVen1 })
oResumoVen:Cell("NTOTAL1"  ):SetBlock({|| nTotal1  })
oResumoVen:Cell("NVALIPI1" ):SetBlock({|| nValIpi1 })

// Atualiza o titulo do relatorio conforme ordem e moeda
If oSecVend:GetOrder() >= 1 .And. oSecVend:GetOrder() <= Len(aOrdens)
	oReport:SetTitle(oReport:Title() + " - " + aOrdens[oSecVend:GetOrder()] + " - " + GetMv("MV_MOEDA" + Str(MV_PAR08, 1)))
EndIf

MakeSqlExpr(oReport:uParam)

// Posiciona SB1 antes da impressao
TRPosition():New(oResumoVen, "SB1", 1, {|| xFilial("SB1") + (cAliasTemp)->D2_COD})

// Query de DevoluÃ§Ãµes (SD1)
cWhere := "%"
If cPaisLoc <> "BRA"
	cWhere += " AND NOT (" + IsRemito(2, "D1_TIPODOC") + ")"
EndIf
cWhere += "%"

cSelect := "%D1_FILIAL,D1_COD,"
cSelect += If(AllTrim(cSeNFIdSD1) <> "D1_SERIE", (cOrNFIdSD1 + ","), "")
cSelect += "D1_SERIORI,D1_NFORI,D1_ITEMORI,D1_FORNECE,D1_LOJA,D1_DOC,"
cSelect += If(AllTrim(cSeNFIdSD1) <> "D1_SERIE", (cSeNFIdSD1 + ","), "")
cSelect += "D1_SERIE,D1_LOCAL,D1_TES,D1_TP,D1_GRUPO,D1_CONTA,D1_DTDIGIT,D1_TIPO,D1_QUANT,D1_TOTAL,D1_VALDESC,"
cSelect += "D1_VALIPI,D1_ITEM,D1_VALIMP1,D1_VUNIT%"

cAliasSD1 := GetNextAlias()
oReport:Section(2):BeginQuery()
BeginSql Alias cAliasSD1
	SELECT %Exp:cSelect%
	FROM %table:SD1% SD1
	WHERE D1_FILIAL  = %xFilial:SD1% AND
	      D1_TIPO    = 'D' AND
	      D1_COD     >= %Exp:MV_PAR13% AND
	      D1_COD     <= %Exp:MV_PAR14% AND
	      D1_DTDIGIT >= %Exp:Dtos(MV_PAR01)% AND
	      D1_DTDIGIT <= %Exp:Dtos(MV_PAR02)% AND
	      SD1.%NotDel%
	      %Exp:cWhere%
EndSql
oReport:Section(2):EndQuery()
cQuerySD1 := cAliasSD1

cOrder    := ""
cCondicao := ""
If MV_PAR04 # 3
	cAliasSD1 := "SD1"
	dbSelectArea(cAliasSD1)
	dbSetOrder(2)
	cOrder := "D1_FILIAL+D1_COD+D1_SERIORI+D1_NFORI+D1_ITEMORI"
	cCondicao := 'D1_FILIAL=="' + cFilSD1 + '".And.D1_TIPO=="D"'
	cCondicao += ".And. D1_COD>='" + MV_PAR13 + "'.And. D1_COD<='" + MV_PAR14 + "'"
	cCondicao += '.And. !(' + IsRemito(2, 'D1_TIPODOC') + ')'
	If (MV_PAR04 == 2)
		cCondicao += ".And.DTOS(D1_DTDIGIT)>='" + DToS(MV_PAR01) + "'.And.DTOS(D1_DTDIGIT)<='" + DToS(MV_PAR02) + "'"
	EndIf
	dbSelectArea(cAliasSD1)
	oReport:Section(2):SetFilter(cCondicao, cOrder)
EndIf

cAliasSF2 := "SF2"
dbSelectArea(cAliasSF2)
dbSetOrder(1)

// Query SD2/SF2
cAliasSD2 := GetNextAlias()
dbSelectArea("SD2")
cWhere := ""
cWhere := "% AND NOT (" + IsRemito(2, 'D2_TIPODOC') + ")"
If MV_PAR04 == 3 .Or. MV_PAR11 == 2
	cWhere += " AND D2_TIPO NOT IN ('B','D','I')"
Else
	cWhere += " AND D2_TIPO NOT IN ('B','I')"
EndIf
cWhere += "%"

If oSecVend:GetOrder() = 1 .Or. oSecVend:GetOrder() = 6
	cOrder := "%D2_FILIAL,D2_TES," + IIf(oSecVend:GetOrder() == 1, "D2_COD", "D2_SERIE,D2_DOC") + "%"
ElseIf oSecVend:GetOrder() = 2
	SD2->(dbSetOrder(2))
	cOrder := "%" + IndexKey() + "%"
ElseIf oSecVend:GetOrder() = 3
	cOrder := "%D2_FILIAL,D2_GRUPO,D2_COD%"
ElseIf oSecVend:GetOrder() = 4
	cOrder := "%D2_FILIAL,D2_CONTA,D2_COD%"
Else
	cOrder := "%D2_FILIAL,D2_COD,D2_LOCAL,D2_SERIE,D2_DOC%"
EndIf

cCposSD2 := "%"
For nX := 1 to Len(cValImpSuf)
	cD2ValImp := AllTrim("D2_VALIMP" + SubStr(cValImpSuf, nX, 1))
	If SD2->(ColumnPos(cD2ValImp)) > 0
		cCposSD2 += ", " + cD2ValImp
	EndIf
Next nX
cCposSD2 += "%"

cSelectD2 := "%D2_FILIAL,D2_COD,D2_LOCAL,"
cSelectD2 += If(AllTrim(cSeNFIdSD2) <> "D2_SERIE", (cSeNFIdSD2 + ","), "")
cSelectD2 += "D2_SERIE,D2_TES,D2_TP,D2_GRUPO,D2_CONTA,D2_EMISSAO,D2_TIPO,D2_DOC,D2_QUANT,D2_TOTAL,"
If cPaisLoc == "BRA"
	cSelectD2 += "D2_ICMSDIF,"
EndIf
cSelectD2 += "%"

oReport:Section(3):BeginQuery()
BeginSql Alias cAliasSD2
	SELECT %Exp:cSelectD2% D2_VALIPI, D2_PRCVEN, D2_ITEM, D2_CLIENTE, D2_LOJA, F2_MOEDA, F2_TXMOEDA, F2_VEND1 %Exp:cCposSD2%
	FROM %Table:SD2% SD2, %table:SF2% SF2
	WHERE D2_FILIAL = %xFilial:SD2%
		AND D2_EMISSAO >= %Exp:DtoS(MV_PAR01)% AND D2_EMISSAO <= %Exp:DtoS(MV_PAR02)%
		AND D2_COD >= %Exp:MV_PAR13% AND D2_COD <= %Exp:MV_PAR14%
		AND D2_ORIGLAN <> 'LF'
		AND SF2.F2_FILIAL  = %xFilial:SF2%
		AND SF2.F2_DOC     = SD2.D2_DOC
		AND SF2.F2_SERIE   = SD2.D2_SERIE
		AND SF2.F2_CLIENTE = SD2.D2_CLIENTE
		AND SF2.F2_LOJA    = SD2.D2_LOJA
		AND SD2.%NotDel%
		AND SF2.%NotDel%
		%Exp:cWhere%
	ORDER BY %Exp:cOrder%
EndSql
oReport:Section(3):EndQuery()
dbGoTop()

// DefiniÃ§Ã£o dos campos da tabela temporÃ¡ria
dbSelectArea("SD2")
Aadd(aCampos, {"D2_FILIAL" , "", 0, 0})
Aadd(aCampos, {"D2_COD"    , "", 0, 0})
Aadd(aCampos, {"D2_LOCAL"  , "", 0, 0})
Aadd(aCampos, {"D2_SERIE"  , "", 0, 0})
If AllTrim(cSeNFIdSD2) <> "D2_SERIE"
	Aadd(aCampos, {"D2_SDOC", "", 0, 0})
EndIf
Aadd(aCampos, {"D2_TES"    , "", 0, 0})
Aadd(aCampos, {"D2_TP"     , "", 0, 0})
Aadd(aCampos, {"D2_GRUPO"  , "", 0, 0})
Aadd(aCampos, {"D2_CONTA"  , "", 0, 0})
Aadd(aCampos, {"D2_EMISSAO", "", 0, 0})
Aadd(aCampos, {"D2_TIPO"   , "", 0, 0})
Aadd(aCampos, {"D2_DOC"    , "", 0, 0})
Aadd(aCampos, {"D2_QUANT"  , "", 0, 0})
Aadd(aCampos, {"D2_TOTAL"  , "", 0, 0})
If cPaisLoc <> "BRA"
	Aadd(aCampos, {"D2_VALIMP1", "", 0, 0})
Else
	Aadd(aCampos, {"D2_ICMSDIF", "", 0, 0})
	Aadd(aCampos, {"D2_VALIPI" , "", 0, 0})
EndIf
Aadd(aCampos, {"D2_PRCVEN" , "", 0, 0})
Aadd(aCampos, {"D2_ITEM"   , "", 0, 0})
Aadd(aCampos, {"D2_CLIENTE", "", 0, 0})
Aadd(aCampos, {"D2_LOJA"   , "", 0, 0})
Aadd(aCampos, {"D2_MOEDA"  , "", 0, 0})
Aadd(aCampos, {"D2_TXMOEDA", "", 0, 0})

// Campos customizados adicionais para o relatório
Aadd(aCampos, {"D2_NOMCLI" , "C", 40, 0})
Aadd(aCampos, {"D2_VEND1"  , "C",  6, 0})
Aadd(aCampos, {"D2_NOMVEN" , "C", 40, 0})
Aadd(aCampos, {"D2_VENCTO" , "C", 30, 0})
Aadd(aCampos, {"D2_PAGO"   , "C", 15, 0})
Aadd(aCampos, {"D2_DTBAIX" , "D",  8, 0})

For nX := 1 to Len(cValImpSuf)
	cD2ValImp := AllTrim("D2_VALIMP" + SubStr(cValImpSuf, nX, 1))
	If SD2->(ColumnPos(cD2ValImp)) > 0 .AND. aScan(aCampos, {|x| x[01] == cD2ValImp}) == 0
		Aadd(aCampos, {cD2ValImp, "", 0, 0})
	EndIf
Next nX

// Preenchimento de tipo e tamanho dos campos para a FWTemporaryTable
For nX := 1 to Len(aCampos)
	If aCampos[nX, 01] == "D2_NOMCLI"
		aCampos[nX, 02] := "C"
		aCampos[nX, 03] := 40
		aCampos[nX, 04] := 0
	ElseIf aCampos[nX, 01] == "D2_VEND1"
		aTam := TamSx3("F2_VEND1")
		aCampos[nX, 02] := aTam[3]
		aCampos[nX, 03] := aTam[1]
		aCampos[nX, 04] := aTam[2]
	ElseIf aCampos[nX, 01] == "D2_NOMVEN"
		aCampos[nX, 02] := "C"
		aCampos[nX, 03] := 40
		aCampos[nX, 04] := 0
	ElseIf aCampos[nX, 01] == "D2_VENCTO"
		aCampos[nX, 02] := "C"
		aCampos[nX, 03] := 30
		aCampos[nX, 04] := 0
	ElseIf aCampos[nX, 01] == "D2_PAGO"
		aCampos[nX, 02] := "C"
		aCampos[nX, 03] := 15
		aCampos[nX, 04] := 0
	ElseIf aCampos[nX, 01] == "D2_DTBAIX"
		aCampos[nX, 02] := "D"
		aCampos[nX, 03] := 8
		aCampos[nX, 04] := 0
	ElseIf aCampos[nX, 01] == "D2_MOEDA"
		aTam := TamSx3("F2_MOEDA")
		aCampos[nX, 02] := aTam[3]
		aCampos[nX, 03] := aTam[1]
		aCampos[nX, 04] := aTam[2]
	ElseIf aCampos[nX, 01] == "D2_TXMOEDA"
		aTam := TamSx3("F2_TXMOEDA")
		aCampos[nX, 02] := aTam[3]
		aCampos[nX, 03] := aTam[1]
		aCampos[nX, 04] := aTam[2]
	Else
		aTam := TamSx3(aCampos[nX, 01])
		aCampos[nX, 02] := aTam[3]
		aCampos[nX, 03] := aTam[1]
		aCampos[nX, 04] := aTam[2]
	EndIf
Next nX

SF4->(DbSetOrder(1))

// Instancia tabela temporÃ¡ria
oTempTable := FWTemporaryTable():New(cAliasTemp)
oTempTable:SetFields(aCampos)

If oSecVend:GetOrder() = 1 .Or. oSecVend:GetOrder() = 6
	cVaria := "D2_TES"
	cIndex := "D2_FILIAL+D2_VEND1+D2_TES+" + IIf(oSecVend:GetOrder() == 1, "D2_COD", "D2_SERIE+D2_DOC")
	aIndex := StrTokArr(cIndex, "+")
ElseIf oSecVend:GetOrder() = 2
	cVaria := "D2_TP"
	cIndex := "D2_FILIAL+D2_VEND1+D2_TP+D2_COD"
	aIndex := StrTokArr(cIndex, "+")
ElseIf oSecVend:GetOrder() = 3
	cVaria := "D2_GRUPO"
	cIndex := "D2_FILIAL+D2_VEND1+D2_GRUPO+D2_COD"
	aIndex := StrTokArr(cIndex, "+")
ElseIf oSecVend:GetOrder() = 4
	cVaria := "D2_CONTA"
	cIndex := "D2_FILIAL+D2_VEND1+D2_CONTA+D2_COD"
	aIndex := StrTokArr(cIndex, "+")
Else
	cVaria := "D2_COD"
	cIndex := "D2_FILIAL+D2_VEND1+D2_COD+D2_LOCAL+D2_SERIE+D2_DOC"
	aIndex := StrTokArr(cIndex, "+")
EndIf

oTempTable:AddIndex("1", aIndex)
oTempTable:Create()

// Filtros do usuário se definidos no TReport
If Len(oReport:Section(3):GetAdvplExp("SF2")) > 0
	cFilterSF2 := oReport:Section(3):GetAdvplExp("SF2")
EndIf
If Len(oReport:Section(3):GetAdvplExp("SD2")) > 0
	cFilterSD2 := oReport:Section(3):GetAdvplExp("SD2")
EndIf

// Carga das Notas Fiscais de Saída
dbSelectArea(cAliasSD2)
dbGoTop()
oReport:SetMeter(RecCount())

While !oReport:Cancel() .And. !(cAliasSD2)->(Eof()) .And. (cAliasSD2)->D2_FILIAL == cFilSD2

	dbSelectArea(cAliasSF2)
	dbSeek(cFilSF2 + (cAliasSD2)->D2_DOC + (cAliasSD2)->D2_SERIE + (cAliasSD2)->D2_CLIENTE + (cAliasSD2)->D2_LOJA)

	If !Empty(cFilterSF2) .And. !(&cFilterSF2)
		dbSelectArea(cAliasSD2)
		dbSkip()
		Loop
	EndIf

	dbSelectArea(cAliasSD2)

	// Validação dos vendedores
	For nCntFor := 1 To nVend
		cVendedor := (cAliasSF2)->(FieldGet((cAliasSF2)->(ColumnPos("F2_VEND" + cVend))))
		If cVendedor >= MV_PAR09 .And. cVendedor <= MV_PAR10
			lVend := .T.
			Exit
		EndIf
		cVend := Soma1(cVend, 1)
	Next nCntFor
	cVend := "1"

	If lVend
		cCodCli  := (cAliasSD2)->D2_CLIENTE
		cLojaCli := (cAliasSD2)->D2_LOJA
		cCodVend := (cAliasSF2)->F2_VEND1
		cNomCli  := Posicione("SA1", 1, xFilial("SA1") + cCodCli + cLojaCli, "A1_NOME")
		cNomVend := Posicione("SA3", 1, xFilial("SA3") + cCodVend, "A3_NOME")

		cVencto   := ""
		cStatusPg := ""
		dDtBaixa  := CToD("//")
		cPrfTit   := IIf((cAliasSF2)->(FieldPos("F2_PREFIXO")) > 0 .And. !Empty((cAliasSF2)->F2_PREFIXO), (cAliasSF2)->F2_PREFIXO, (cAliasSD2)->D2_SERIE)

		// Busca informaçõs financeiras no SE1
		fGetFin(cPrfTit, (cAliasSD2)->D2_DOC, cCodCli, cLojaCli, @cVencto, @cStatusPg, @dDtBaixa)

		dbSelectArea(cAliasTemp)
		RecLock(cAliasTemp, .T.)
		Replace (cAliasTemp)->D2_FILIAL  With (cAliasSD2)->D2_FILIAL
		Replace (cAliasTemp)->D2_COD     With (cAliasSD2)->D2_COD
		Replace (cAliasTemp)->D2_LOCAL   With (cAliasSD2)->D2_LOCAL
		Replace (cAliasTemp)->D2_SERIE   With (cAliasSD2)->D2_SERIE
		If AllTrim(cSeNFIdSD2) <> "D2_SERIE"
			Replace (cAliasTemp)->D2_SDOC With (cAliasSD2)->D2_SDOC
		EndIf
		Replace (cAliasTemp)->D2_TES     With (cAliasSD2)->D2_TES
		Replace (cAliasTemp)->D2_TP      With (cAliasSD2)->D2_TP
		Replace (cAliasTemp)->D2_GRUPO   With (cAliasSD2)->D2_GRUPO
		Replace (cAliasTemp)->D2_CONTA   With (cAliasSD2)->D2_CONTA
		Replace (cAliasTemp)->D2_EMISSAO With (cAliasSD2)->D2_EMISSAO
		Replace (cAliasTemp)->D2_TIPO    With (cAliasSD2)->D2_TIPO
		Replace (cAliasTemp)->D2_DOC     With (cAliasSD2)->D2_DOC
		Replace (cAliasTemp)->D2_QUANT   With (cAliasSD2)->D2_QUANT
		Replace (cAliasTemp)->D2_PRCVEN  With (cAliasSD2)->D2_PRCVEN
		Replace (cAliasTemp)->D2_ITEM    With (cAliasSD2)->D2_ITEM
		Replace (cAliasTemp)->D2_CLIENTE With (cAliasSD2)->D2_CLIENTE
		Replace (cAliasTemp)->D2_LOJA    With (cAliasSD2)->D2_LOJA
		Replace (cAliasTemp)->D2_MOEDA   With (cAliasSF2)->F2_MOEDA
		Replace (cAliasTemp)->D2_TXMOEDA With (cAliasSF2)->F2_TXMOEDA

		SF4->(dbSeek(cFilSF4 + (cAliasTemp)->D2_TES))
		If cPaisLoc <> "BRA"
			Replace (cAliasTemp)->D2_TOTAL With (cAliasSD2)->D2_TOTAL
		Else
			If (cAliasSD2)->D2_TIPO <> "P"
				If SF4->F4_ICMSDIF == "6"
					Replace (cAliasTemp)->D2_TOTAL With (cAliasSD2)->D2_TOTAL - (cAliasSD2)->D2_ICMSDIF
				Else
					Replace (cAliasTemp)->D2_TOTAL With (cAliasSD2)->D2_TOTAL
				EndIf
			EndIf
			Replace (cAliasTemp)->D2_VALIPI With (cAliasSD2)->D2_VALIPI
		EndIf

		// Dados customizados
		Replace (cAliasTemp)->D2_NOMCLI With SubStr(cNomCli, 1, 40)
		Replace (cAliasTemp)->D2_VEND1  With cCodVend
		Replace (cAliasTemp)->D2_NOMVEN With SubStr(cNomVend, 1, 40)
		Replace (cAliasTemp)->D2_VENCTO With SubStr(cVencto, 1, 30)
		Replace (cAliasTemp)->D2_PAGO   With SubStr(cStatusPg, 1, 15)
		Replace (cAliasTemp)->D2_DTBAIX With dDtBaixa

		MsUnlock()
		lVend := .F.
	EndIf

	dbSelectArea(cAliasSD2)
	dbSkip()
	oReport:IncMeter()
EndDo

// Carga de Notas de Devolução (quando solicitado em MV_PAR04 == 2)
If MV_PAR04 == 2
	SF1->(dbSetOrder(1))
	dbSelectArea(cAliasSD1)
	dbGoTop()
	oReport:SetMeter(RecCount())
	While !oReport:Cancel() .And. !(cAliasSD1)->(Eof()) .And. (cAliasSD1)->D1_FILIAL == cFilSD1

		dbSelectArea(cAliasSF2)
		If cPaisLoc == "BRA"
			dbSeek(cFilSF2 + (cAliasSD1)->D1_NFORI + (cAliasSD1)->D1_SERIORI)
		Else
			dbSeek(cFilSF2 + (cAliasSD1)->D1_NFORI + (cAliasSD1)->D1_SERIORI + (cAliasSD1)->D1_FORNECE + (cAliasSD1)->D1_LOJA)
		EndIf

		If !Empty(cFilterSF2) .And. !(&cFilterSF2)
			dbSelectArea(cAliasSD1)
			dbSkip()
			Loop
		EndIf

		If (cAliasSF2)->(Found())
			For nCntFor := 1 To nVend
				cVendedor := (cAliasSF2)->(FieldGet((cAliasSF2)->(ColumnPos("F2_VEND" + cVend))))
				If cVendedor >= MV_PAR09 .And. cVendedor <= MV_PAR10
					lVend := .T.
					Exit
				EndIf
				cVend := Soma1(cVend, 1)
			Next nCntFor
			cVend := "1"
		EndIf

		If lVend
			SF1->(dbSeek((cAliasSD1)->D1_FILIAL + (cAliasSD1)->D1_DOC + (cAliasSD1)->D1_SERIE + (cAliasSD1)->D1_FORNECE + (cAliasSD1)->D1_LOJA))

			cCodCli  := (cAliasSD1)->D1_FORNECE
			cLojaCli := (cAliasSD1)->D1_LOJA
			cNomCli  := Posicione("SA1", 1, xFilial("SA1") + cCodCli + cLojaCli, "A1_NOME")
			cCodVend := IIf((cAliasSF2)->(Found()), (cAliasSF2)->F2_VEND1, "")
			cNomVend := IIf(!Empty(cCodVend), Posicione("SA3", 1, xFilial("SA3") + cCodVend, "A3_NOME"), "")

			dbSelectArea(cAliasTemp)
			RecLock(cAliasTemp, .T.)
			Replace (cAliasTemp)->D2_FILIAL  With (cAliasSD1)->D1_FILIAL
			Replace (cAliasTemp)->D2_COD     With (cAliasSD1)->D1_COD
			Replace (cAliasTemp)->D2_LOCAL   With (cAliasSD1)->D1_LOCAL
			Replace (cAliasTemp)->D2_SERIE   With If(MV_PAR12 == 1, (cAliasSD1)->D1_SERIORI, (cAliasSD1)->D1_SERIE)
			If AllTrim(cSeNFIdSD2) <> "D2_SERIE"
				Replace (cAliasTemp)->D2_SDOC With If(MV_PAR12 == 1, (cAliasSD1)->D1_SDOCORI, (cAliasSD1)->D1_SDOC)
			EndIf
			Replace (cAliasTemp)->D2_TES     With (cAliasSD1)->D1_TES
			Replace (cAliasTemp)->D2_TP      With (cAliasSD1)->D1_TP
			Replace (cAliasTemp)->D2_GRUPO   With (cAliasSD1)->D1_GRUPO
			Replace (cAliasTemp)->D2_CONTA   With (cAliasSD1)->D1_CONTA
			Replace (cAliasTemp)->D2_EMISSAO With (cAliasSD1)->D1_DTDIGIT
			Replace (cAliasTemp)->D2_TIPO    With (cAliasSD1)->D1_TIPO
			Replace (cAliasTemp)->D2_DOC     With If(MV_PAR12 == 1, (cAliasSD1)->D1_NFORI, (cAliasSD1)->D1_DOC)
			Replace (cAliasTemp)->D2_QUANT   With -((cAliasSD1)->D1_QUANT)
			Replace (cAliasTemp)->D2_TOTAL   With -((cAliasSD1)->D1_TOTAL - (cAliasSD1)->D1_VALDESC)
			If cPaisLoc <> "BRA"
				Replace (cAliasTemp)->D2_VALIMP1 With -((cAliasSD1)->D1_VALIMP1)
			Else
				Replace (cAliasTemp)->D2_VALIPI With -((cAliasSD1)->D1_VALIPI)
			EndIf
			Replace (cAliasTemp)->D2_PRCVEN  With (cAliasSD1)->D1_VUNIT
			Replace (cAliasTemp)->D2_ITEM    With (cAliasSD1)->D1_ITEM
			Replace (cAliasTemp)->D2_CLIENTE With (cAliasSD1)->D1_FORNECE
			Replace (cAliasTemp)->D2_LOJA    With (cAliasSD1)->D1_LOJA
			Replace (cAliasTemp)->D2_MOEDA   With SF1->F1_MOEDA
			Replace (cAliasTemp)->D2_TXMOEDA With SF1->F1_TXMOEDA

			Replace (cAliasTemp)->D2_NOMCLI  With SubStr(cNomCli, 1, 40)
			Replace (cAliasTemp)->D2_VEND1   With cCodVend
			Replace (cAliasTemp)->D2_NOMVEN  With SubStr(cNomVend, 1, 40)
			Replace (cAliasTemp)->D2_VENCTO  With "Devolucao"
			Replace (cAliasTemp)->D2_PAGO    With "Devolvido"
			Replace (cAliasTemp)->D2_DTBAIX  With CToD("//")

			MsUnlock()
			lVend := .F.
		EndIf
		dbSelectArea(cAliasSD1)
		dbSkip()
		oReport:IncMeter()
	EndDo
EndIf

// Laco principal de impressao
dbSelectArea(cAliasTemp)
dbGoTop()
oReport:SetMeter(RecCount())

While !oReport:Cancel() .And. !(cAliasTemp)->(Eof()) .And. lImprime

	cCurVend    := (cAliasTemp)->D2_VEND1
	cCurNomVend := (cAliasTemp)->D2_NOMVEN
	cCodVendH   := IIf(Empty(cCurVend), "-", cCurVend)
	cNomVendH   := IIf(Empty(cCurNomVend), "SEM VENDEDOR", cCurNomVend)

	// Imprime cabecalho do Vendedor (Secao Pai)
	oSecVend:Init()
	oSecVend:PrintLine()

	// Inicializa a secao de itens para este Vendedor
	oResumoVen:Init()

	While !oReport:Cancel() .And. !(cAliasTemp)->(Eof()) .And. (cAliasTemp)->D2_VEND1 == cCurVend .And. lImprime

		cColuna := (cAliasTemp)->D2_DOC + "/" + AllTrim((cAliasTemp)->&(cSeNFIdSD2))
		cTexto  := ""

		If oSecVend:GetOrder() = 1 .Or. oSecVend:GetOrder() = 6
			dbSelectArea("SF4")
			dbSeek(cFilSF4 + (cAliasTemp)->D2_TES)
			dbSelectArea(cAliasTemp)
			If MV_PAR07 == 1
				cTexto := "TES: " + (cAliasTemp)->D2_TES + " - " + SF4->F4_TEXTO
			Else
				cColuna := (cAliasTemp)->D2_TES + " - " + SF4->F4_TEXTO
			EndIf
			cCpo := (cAliasTemp)->D2_TES
		ElseIf oSecVend:GetOrder() = 2
			If MV_PAR07 == 1
				cTexto := "Tipo de Produto: " + (cAliasTemp)->D2_TP
			Else
				cColuna := (cAliasTemp)->D2_TP
			EndIf
			cCpo := (cAliasTemp)->D2_TP
		ElseIf oSecVend:GetOrder() = 3
			dbSelectArea("SBM")
			dbSeek(cFilSBM + (cAliasTemp)->D2_GRUPO)
			dbSelectArea(cAliasTemp)
			If MV_PAR07 == 1
				cTexto := "Grupo: " + (cAliasTemp)->D2_GRUPO + " - " + SBM->BM_DESC
			Else
				cColuna := (cAliasTemp)->D2_GRUPO + " - " + SBM->BM_DESC
			EndIf
			cCpo := (cAliasTemp)->D2_GRUPO
		ElseIf oSecVend:GetOrder() = 4
			dbSelectArea("SI1")
			dbSetOrder(1)
			dbSeek(cFilSI1 + (cAliasTemp)->D2_CONTA)
			dbSelectArea(cAliasTemp)
			If MV_PAR07 == 1
				cTexto := "Conta Contabil: " + (cAliasTemp)->D2_CONTA + " - " + SI1->I1_DESC
			Else
				cColuna := (cAliasTemp)->D2_CONTA
			EndIf
			cCpo := (cAliasTemp)->D2_CONTA
		Else
			dbSelectArea("SB1")
			dbSetOrder(1)
			SB1->(dbSeek(cFilSB1 + (cAliasTemp)->D2_COD))
			dbSelectArea(cAliasTemp)
			If MV_PAR07 == 1
				cTexto := "Produto: " + (cAliasTemp)->D2_COD + " - " + SB1->B1_DESC
			Else
				cColuna := (cAliasTemp)->D2_COD
			EndIf
			cCpo := (cAliasTemp)->D2_COD
		EndIf

		cCampo   := "cCpo"
		nQuant   := 0
		nTotal   := 0
		nValIpi  := 0
		nQuant1  := 0
		nTotal1  := 0
		nValIpi1 := 0

		If MV_PAR07 == 1 .And. !Empty(cTexto)
			oReport:PrintText(cTexto)
		EndIf

		dbSelectArea(cAliasTemp)
		While !oReport:Cancel() .And. !Eof() .And. (cAliasTemp)->D2_VEND1 == cCurVend .And. &cCampo == &cVaria .And. lImprime

			nDevQtd  := 0
			nDevVal  := 0
			nDevIPI  := 0
			nDevQtd1 := 0
			nDevVal1 := 0

			If MV_PAR04 == 1
				fCalcDev(cDupli, cEstoq, cAliasTemp, @nDevQtd, @nDevVal, @nDevIPI, @nDevQtd1, @nDevVal1)
			EndIf

			dbSelectArea(cAliasTemp)
			If AvalTes((cAliasTemp)->D2_TES, cEstoq, cDupli)
				oResumoVen:Cell("NQUANT" ):Show()
				oResumoVen:Cell("NTOTAL" ):Show()
				oResumoVen:Cell("NVALIPI"):Show()

				If MV_PAR07 == 1
					oResumoVen:Cell("NPRCVEN" ):Show()
					oResumoVen:Cell("DEMISSAO"):Show()
					oResumoVen:Cell("CNOMCLI" ):Show()
					oResumoVen:Cell("CVENCTO" ):Show()
					oResumoVen:Cell("CPAGO"   ):Show()

					oResumoVen:Cell("NQUANT1" ):Hide()
					oResumoVen:Cell("NPRCVEN1"):Hide()
					oResumoVen:Cell("NTOTAL1" ):Hide()
					oResumoVen:Cell("NVALIPI1"):Hide()

					cColuna  := (cAliasTemp)->D2_DOC + "/" + AllTrim((cAliasTemp)->&(cSeNFIdSD2))
					cEmissao := DToC((cAliasTemp)->D2_EMISSAO)
					cNomCli  := AllTrim((cAliasTemp)->D2_CLIENTE) + " " + AllTrim((cAliasTemp)->D2_NOMCLI)
					cVencto  := AllTrim((cAliasTemp)->D2_VENCTO)
					cPago    := AllTrim((cAliasTemp)->D2_PAGO)

					nQuant   := (cAliasTemp)->D2_QUANT - nDevQtd
					nTotal   := xMoeda((cAliasTemp)->D2_TOTAL, (cAliasTemp)->D2_MOEDA, MV_PAR08, (cAliasTemp)->D2_EMISSAO, nDecs + 1, (cAliasTemp)->D2_TXMOEDA) - nDevVal
					nPrcVen  := xMoeda((cAliasTemp)->D2_PRCVEN, (cAliasTemp)->D2_MOEDA, MV_PAR08, (cAliasTemp)->D2_EMISSAO, nDecs + 1, (cAliasTemp)->D2_TXMOEDA)
					nValIpi  := xMoeda((cAliasTemp)->D2_VALIPI, 1, MV_PAR08, (cAliasTemp)->D2_EMISSAO) - nDevIpi

					nQuant1  := 0
					nPrcVen1 := 0
					nTotal1  := 0
					nValIpi1 := 0
				Else
					oResumoVen:Cell("DEMISSAO"):Hide()
					oResumoVen:Cell("CNOMCLI" ):Hide()
					oResumoVen:Cell("CVENCTO" ):Hide()
					oResumoVen:Cell("CPAGO"   ):Hide()
					oResumoVen:Cell("NPRCVEN" ):Hide()
					oResumoVen:Cell("NQUANT1" ):Hide()
					oResumoVen:Cell("NPRCVEN1"):Hide()
					oResumoVen:Cell("NTOTAL1" ):Hide()
					oResumoVen:Cell("NVALIPI1"):Hide()

					nQuant += ((cAliasTemp)->D2_QUANT - nDevQtd)
					nTotal += (xMoeda((cAliasTemp)->D2_TOTAL, (cAliasTemp)->D2_MOEDA, MV_PAR08, (cAliasTemp)->D2_EMISSAO, nDecs + 1, (cAliasTemp)->D2_TXMOEDA) - nDevVal)
					nValIpi += (xMoeda((cAliasTemp)->D2_VALIPI, 1, MV_PAR08, (cAliasTemp)->D2_EMISSAO) - nDevIpi)
				EndIf
			Else
				If MV_PAR07 == 1
					oResumoVen:Cell("NQUANT" ):Hide()
					oResumoVen:Cell("NPRCVEN"):Hide()
					oResumoVen:Cell("NTOTAL" ):Hide()
					oResumoVen:Cell("NVALIPI"):Hide()

					oResumoVen:Cell("DEMISSAO"):Show()
					oResumoVen:Cell("CNOMCLI" ):Show()
					oResumoVen:Cell("CVENCTO" ):Show()
					oResumoVen:Cell("CPAGO"   ):Show()
					oResumoVen:Cell("NQUANT1" ):Show()
					oResumoVen:Cell("NPRCVEN1"):Show()
					oResumoVen:Cell("NTOTAL1" ):Show()
					oResumoVen:Cell("NVALIPI1"):Show()

					cColuna  := (cAliasTemp)->D2_DOC + "/" + AllTrim((cAliasTemp)->&(cSeNFIdSD2))
					cEmissao := DToC((cAliasTemp)->D2_EMISSAO)
					cNomCli  := AllTrim((cAliasTemp)->D2_CLIENTE) + " " + AllTrim((cAliasTemp)->D2_NOMCLI)
					cVencto  := AllTrim((cAliasTemp)->D2_VENCTO)
					cPago    := AllTrim((cAliasTemp)->D2_PAGO)

					nQuant1  := (cAliasTemp)->D2_QUANT - nDevQtd1
					If (cAliasTemp)->D2_TIPO <> "P"
						nPrcVen1 := xMoeda((cAliasTemp)->D2_PRCVEN, (cAliasTemp)->D2_MOEDA, MV_PAR08, (cAliasTemp)->D2_EMISSAO, nDecs + 1, (cAliasTemp)->D2_TXMOEDA)
						nTotal1  := xMoeda((cAliasTemp)->D2_TOTAL, (cAliasTemp)->D2_MOEDA, MV_PAR08, (cAliasTemp)->D2_EMISSAO, nDecs + 1, (cAliasTemp)->D2_TXMOEDA) - nDevVal1
					Else
						nPrcVen1 := 0
						nTotal1  := 0
					EndIf
					nValIpi1 := xMoeda((cAliasTemp)->D2_VALIPI, 1, MV_PAR08, (cAliasTemp)->D2_EMISSAO) - nDevIpi

					nQuant   := 0
					nPrcVen  := 0
					nTotal   := 0
					nValIpi  := 0
				Else
					oResumoVen:Cell("DEMISSAO"):Hide()
					oResumoVen:Cell("CNOMCLI" ):Hide()
					oResumoVen:Cell("CVENCTO" ):Hide()
					oResumoVen:Cell("CPAGO"   ):Hide()
					oResumoVen:Cell("NPRCVEN" ):Hide()
					oResumoVen:Cell("NPRCVEN1"):Hide()
					oResumoVen:Cell("NQUANT"  ):Hide()
					oResumoVen:Cell("NTOTAL"  ):Hide()
					oResumoVen:Cell("NVALIPI" ):Hide()
					oResumoVen:Cell("NQUANT1" ):Show()
					oResumoVen:Cell("NTOTAL1" ):Show()
					oResumoVen:Cell("NVALIPI1"):Show()

					nQuant1 += ((cAliasTemp)->D2_QUANT - nDevQtd1)
					If (cAliasTemp)->D2_TIPO <> "P"
						nTotal1 += (xMoeda((cAliasTemp)->D2_TOTAL, (cAliasTemp)->D2_MOEDA, MV_PAR08, (cAliasTemp)->D2_EMISSAO, nDecs + 1, (cAliasTemp)->D2_TXMOEDA) - nDevVal1)
					EndIf
					nValIpi1 += (xMoeda((cAliasTemp)->D2_VALIPI, 1, MV_PAR08, (cAliasTemp)->D2_EMISSAO) - nDevIpi)
				EndIf
			EndIf

			If MV_PAR07 == 1
				oResumoVen:PrintLine()
			EndIf

			dbSelectArea(cAliasTemp)
			dbSkip()
			oReport:IncMeter()
		EndDo

		If MV_PAR07 == 2
			oResumoVen:PrintLine()
			oReport:ThinLine()
		EndIf

		dbSelectArea(cAliasTemp)
	EndDo

	// Finaliza a secao de itens para este Vendedor e imprime o total do Vendedor
	oResumoVen:SetTotalText("Total do Vendedor " + AllTrim(cCurVend))
	oResumoVen:Finish()
	oSecVend:Finish()
	oReport:ThinLine()

	dbSelectArea(cAliasTemp)
EndDo

oSecVend:SetPageBreak()

If MV_PAR04 # 3
	(cAliasSD1)->(dbCloseArea())
EndIf
If Select(cQuerySD1) > 0
	(cQuerySD1)->(dbCloseArea())
EndIf
(cAliasSF2)->(dbCloseArea())
(cAliasSD2)->(dbCloseArea())

If ValType(oTempTable) == "O"
	oTempTable:Delete()
	FreeObj(oTempTable)
	oTempTable := Nil
EndIf

SF1->(dbSetOrder(1))
SD1->(dbSetOrder(1))
SF2->(dbSetOrder(1))
SD2->(dbSetOrder(1))
SI1->(dbSetOrder(1))
SB1->(dbSetOrder(1))
SF4->(dbSetOrder(1))

Return Nil

/*/{Protheus.doc} fGetFin
Pesquisa tÃ­tulos a receber no SE1 correspondentes Ã  Nota Fiscal,
apurando datas de vencimento e status de pagamento/baixa.
@param cPrefixo  Prefixo da nota fiscal (SF2->F2_PREFIXO / F2_SERIE)
@param cNum      NÃºmero da nota fiscal (SF2->F2_DOC)
@param cCliente  CÃ³digo do cliente (SF2->F2_CLIENTE)
@param cLoja     Loja do cliente (SF2->F2_LOJA)
@param cVencto   (ReferÃªncia) Texto contendo os vencimentos
@param cStatusPg (ReferÃªncia) Status ("Sim", "Nao", "Parcial", "Nao Gera")
@param dDtBaixa  (ReferÃªncia) Maior data de baixa encontrada
/*/
Static Function fGetFin(cPrefixo, cNum, cCliente, cLoja, cVencto, cStatusPg, dDtBaixa)
Local cFilSE1   := xFilial("SE1")
Local aAreaSE1  := SE1->(GetArea())
Local nTotTit   := 0
Local nTotPago  := 0
Local nTotAbert := 0
Local cVencs    := ""
Local dUltBaixa := CToD("//")
Local lFound    := .F.
Local cPrefSE1  := PadR(AllTrim(cPrefixo), TamSx3("E1_PREFIXO")[1])
Local cNumSE1   := PadR(AllTrim(cNum), TamSx3("E1_NUM")[1])

cVencto   := ""
cStatusPg := "Nao Gera"
dDtBaixa  := CToD("//")

// Índice 1: E1_FILIAL + E1_PREFIXO + E1_NUM + E1_PARCELA + E1_TIPO
SE1->(dbSetOrder(1))
If SE1->(dbSeek(cFilSE1 + cPrefSE1 + cNumSE1))
	While SE1->(!Eof()) .And. SE1->E1_FILIAL == cFilSE1 ;
		.And. AllTrim(SE1->E1_PREFIXO) == AllTrim(cPrefixo) ;
		.And. AllTrim(SE1->E1_NUM) == AllTrim(cNum)

		If Empty(cCliente) .Or. (SE1->E1_CLIENTE == cCliente .And. SE1->E1_LOJA == cLoja)
			If !(SE1->E1_TIPO $ "RA /NCC/AB-")
				lFound := .T.
				nTotTit++

				If !Empty(SE1->E1_VENCREA)
					If Empty(cVencs)
						cVencs := DToC(SE1->E1_VENCREA)
					ElseIf Len(cVencs) < 22
						cVencs += "/" + DToC(SE1->E1_VENCREA)
					EndIf
				ElseIf !Empty(SE1->E1_VENCTO)
					If Empty(cVencs)
						cVencs := DToC(SE1->E1_VENCTO)
					ElseIf Len(cVencs) < 22
						cVencs += "/" + DToC(SE1->E1_VENCTO)
					EndIf
				EndIf

				// Apuração de quitação / baixa
				If SE1->E1_SALDO <= 0 .And. (!Empty(SE1->E1_BAIXA) .Or. SE1->E1_VALOR == 0)
					nTotPago++
					If Empty(dUltBaixa) .Or. SE1->E1_BAIXA > dUltBaixa
						dUltBaixa := SE1->E1_BAIXA
					EndIf
				ElseIf SE1->E1_SALDO > 0 .And. SE1->E1_SALDO < SE1->E1_VALOR
					nTotPago += 0.5
					nTotAbert++
					If Empty(dUltBaixa) .Or. SE1->E1_BAIXA > dUltBaixa
						dUltBaixa := SE1->E1_BAIXA
					EndIf
				Else
					nTotAbert++
				EndIf
			EndIf
		EndIf

		SE1->(dbSkip())
	EndDo
EndIf

// Busca alternativa pelo indice 2 (E1_FILIAL + E1_CLIENTE + E1_LOJA + E1_PREFIXO + E1_NUM)
If !lFound .And. !Empty(cCliente)
	SE1->(dbSetOrder(2))
	If SE1->(dbSeek(cFilSE1 + cCliente + cLoja + cPrefSE1 + cNumSE1))
		While SE1->(!Eof()) .And. SE1->E1_FILIAL == cFilSE1 ;
			.And. SE1->E1_CLIENTE == cCliente .And. SE1->E1_LOJA == cLoja ;
			.And. AllTrim(SE1->E1_PREFIXO) == AllTrim(cPrefixo) ;
			.And. AllTrim(SE1->E1_NUM) == AllTrim(cNum)

			If !(SE1->E1_TIPO $ "RA /NCC/AB-")
				lFound := .T.
				nTotTit++

				If !Empty(SE1->E1_VENCREA)
					If Empty(cVencs)
						cVencs := DToC(SE1->E1_VENCREA)
					ElseIf Len(cVencs) < 22
						cVencs += "/" + DToC(SE1->E1_VENCREA)
					EndIf
				ElseIf !Empty(SE1->E1_VENCTO)
					If Empty(cVencs)
						cVencs := DToC(SE1->E1_VENCTO)
					ElseIf Len(cVencs) < 22
						cVencs += "/" + DToC(SE1->E1_VENCTO)
					EndIf
				EndIf

				If SE1->E1_SALDO <= 0 .And. (!Empty(SE1->E1_BAIXA) .Or. SE1->E1_VALOR == 0)
					nTotPago++
					If Empty(dUltBaixa) .Or. SE1->E1_BAIXA > dUltBaixa
						dUltBaixa := SE1->E1_BAIXA
					EndIf
				ElseIf SE1->E1_SALDO > 0 .And. SE1->E1_SALDO < SE1->E1_VALOR
					nTotPago += 0.5
					nTotAbert++
					If Empty(dUltBaixa) .Or. SE1->E1_BAIXA > dUltBaixa
						dUltBaixa := SE1->E1_BAIXA
					EndIf
				Else
					nTotAbert++
				EndIf
			EndIf

			SE1->(dbSkip())
		EndDo
	EndIf
EndIf

RestArea(aAreaSE1)

If lFound
	cVencto  := cVencs
	dDtBaixa := dUltBaixa
	If nTotAbert == 0 .And. nTotPago > 0
		cStatusPg := "Sim"
	ElseIf nTotPago > 0 .And. nTotAbert > 0
		cStatusPg := "Parcial"
	Else
		cStatusPg := "Nao"
	EndIf
Else
	cVencto   := ""
	cStatusPg := "Nao Gera"
EndIf

Return lFound

/*/{Protheus.doc} fCalcDev
Cálculo de Devoluções correspondentes à nota original.
/*/
Static Function fCalcDev(cDup, cEst, cAliasTemp, nDevQtd, nDevVal, nDevIPI, nDevQtd1, nDevVal1)
Default nDevQtd  := 0
Default nDevVal  := 0
Default nDevIPI  := 0
Default nDevQtd1 := 0
Default nDevVal1 := 0

dbSelectArea("SD1")
If dbSeek(xFilial("SD1") + (cAliasTemp)->D2_COD + (cAliasTemp)->D2_SERIE + (cAliasTemp)->D2_DOC + (cAliasTemp)->D2_ITEM)
	If (cAliasTemp)->D2_CLIENTE + (cAliasTemp)->D2_LOJA == D1_FORNECE + D1_LOJA
		If !(D1_ORIGLAN == "LF")
			If AvalTes(D1_TES, cEst, cDup)
				If AvalTes(D1_TES, cEst) .And. (cEst == "S" .Or. cEst == "SN")
					nDevQtd += D1_QUANT
				EndIf
				nDevVal += xMoeda((D1_TOTAL - D1_VALDESC), (cAliasTemp)->D2_MOEDA, MV_PAR08, D1_DTDIGIT, nDecs + 1, (cAliasTemp)->D2_TXMOEDA)
				If cPaisLoc <> "BRA"
					nDevIPI += xMoeda(D1_VALIMP1, (cAliasTemp)->D2_MOEDA, MV_PAR08, D1_DTDIGIT, nDecs + 1, (cAliasTemp)->D2_TXMOEDA)
				Else
					nDevIPI += xMoeda(D1_VALIPI, 1, MV_PAR08, D1_DTDIGIT)
				EndIf
			Else
				If AvalTes(D1_TES, cEst) .And. (cEst == "S" .Or. cEst == "SN")
					nDevQtd1 += D1_QUANT
				EndIf
				nDevVal1 += xMoeda((D1_TOTAL - D1_VALDESC), (cAliasTemp)->D2_MOEDA, MV_PAR08, D1_DTDIGIT, nDecs + 1, (cAliasTemp)->D2_TXMOEDA)
			EndIf
		EndIf
	EndIf
EndIf

Return .T.

/*/{Protheus.doc} fAjustaPerg
Garante a existência e integridade do grupo de perguntas no SX1.
/*/
Static Function fAjustaPerg(cPerg)
Local aArea := GetArea()

// Garante que o tamanho da pergunta seja 10 posições
cPerg := PadR(AllTrim(cPerg), 10)

PutSx1(cPerg, "01", "A partir da data ?"           , "", "", "mv_ch1" , "D", 08, 0, 0, "G", "", ""   , "", "", "mv_par01")
PutSx1(cPerg, "02", "Ate a data ?"                , "", "", "mv_ch2" , "D", 08, 0, 0, "G", "", ""   , "", "", "mv_par02")
PutSx1(cPerg, "03", "Juros p/ valor presente ?"   , "", "", "mv_ch3" , "N", 01, 0, 1, "C", "", ""   , "", "", "mv_par03", "Sim", "Nao")
PutSx1(cPerg, "04", "Considera Devolucao ?"        , "", "", "mv_ch4" , "N", 01, 0, 1, "C", "", ""   , "", "", "mv_par04", "NF Orig.", "NF Dev.", "Nao Cons.")
PutSx1(cPerg, "05", "TES quanto ao estoque ?"     , "", "", "mv_ch5" , "N", 01, 0, 3, "C", "", ""   , "", "", "mv_par05", "Movimenta", "Nao Mov.", "Ambas")
PutSx1(cPerg, "06", "TES quanto a duplicata ?"    , "", "", "mv_ch6" , "N", 01, 0, 3, "C", "", ""   , "", "", "mv_par06", "Gera", "Nao Gera", "Ambas")
PutSx1(cPerg, "07", "Tipo de Relatorio ?"         , "", "", "mv_ch7" , "N", 01, 0, 1, "C", "", ""   , "", "", "mv_par07", "Analitico", "Sintetico")
PutSx1(cPerg, "08", "Qual Moeda ?"                , "", "", "mv_ch8" , "N", 02, 0, 0, "G", "", ""   , "", "", "mv_par08")
PutSx1(cPerg, "09", "Vendedor de ?"               , "", "", "mv_ch9" , "C", 06, 0, 0, "G", "", "SA3", "", "", "mv_par09")
PutSx1(cPerg, "10", "Vendedor ate ?"              , "", "", "mv_ch10", "C", 06, 0, 0, "G", "", "SA3", "", "", "mv_par10")
PutSx1(cPerg, "11", "Consid. devolucao compras ?", "", "", "mv_ch11", "N", 01, 0, 2, "C", "", ""   , "", "", "mv_par11", "Sim", "Nao")
PutSx1(cPerg, "12", "Imprimir documento ?"        , "", "", "mv_ch12", "N", 01, 0, 1, "C", "", ""   , "", "", "mv_par12", "Original", "Devolucao")
PutSx1(cPerg, "13", "Produto de ?"                , "", "", "mv_ch13", "C", 15, 0, 0, "G", "", "SB1", "", "", "mv_par13")
PutSx1(cPerg, "14", "Produto ate ?"               , "", "", "mv_ch14", "C", 15, 0, 0, "G", "", "SB1", "", "", "mv_par14")

RestArea(aArea)
Return Nil
