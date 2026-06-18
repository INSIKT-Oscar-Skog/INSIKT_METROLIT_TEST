SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




create   view dw.base_FCProject_FCProjectSource_PropertyValues as
select
    FCProjectID = ppv.ProjectID
    ,[Startdatum_3] = max(case when ppv.ProjectPropertyID = 3 then cast(ppv.ValueString as Date) end) 
    ,[Slutdatum_4] = max(case when ppv.ProjectPropertyID = 4 then cast(ppv.ValueString as Date) end) 
    ,[Projektstatus_5] = max(case when ppv.ProjectPropertyID = 5 then ppv.FCProjectPropertyPredefinedValueID end) 
    ,[Projekttyp_6] = max(case when ppv.ProjectPropertyID = 6 then ppv.FCProjectPropertyPredefinedValueID end) 
    ,[Anbudsnummer_7] = max(case when ppv.ProjectPropertyID = 7 then cast(ppv.ValueNumeric as int) end) 
    ,[Affärsområde Anbud_8] = max(case when ppv.ProjectPropertyID = 8 then ppv.ValueString end) 
    ,[Arbetschef anbud_9] = max(case when ppv.ProjectPropertyID = 9 then ppv.ValueString end) 
    ,[Kalkylator_10] = max(case when ppv.ProjectPropertyID = 10 then ppv.ValueString end) 
    ,[Projektchef anbud_11] = max(case when ppv.ProjectPropertyID = 11 then ppv.ValueString end) 
    ,[Kund_12] = max(case when ppv.ProjectPropertyID = 12 then ppv.ValueString end) 
    ,[Anbud startdatum_13] = max(case when ppv.ProjectPropertyID = 13 then cast(ppv.ValueString as Date) end) 
    ,[Anbud inlämningsdatum_14] = max(case when ppv.ProjectPropertyID = 14 then cast(ppv.ValueString as Date) end) 
    ,[Anbudssuma_15] = max(case when ppv.ProjectPropertyID = 15 then ppv.ValueNumeric end) 
    ,[Affärsområde_17] = max(case when ppv.ProjectPropertyID = 17 then ppv.FCProjectPropertyPredefinedValueID end) 
    ,[tillkommande projektnummer_18] = max(case when ppv.ProjectPropertyID = 18 then ppv.ValueString end) 
    ,[Ersättningsform_19] = max(case when ppv.ProjectPropertyID = 19 then ppv.ValueString end) 
    ,[tillkommande projektnamn_20] = max(case when ppv.ProjectPropertyID = 20 then ppv.ValueString end) 
    ,[Garantiunderprojekt_21] = max(case when ppv.ProjectPropertyID = 21 then ppv.ValueString end) 
    ,[Adress för arbetsplatskontor_23] = max(case when ppv.ProjectPropertyID = 23 then ppv.ValueString end) 
    ,[Postnr för arbetsplatskontor_24] = max(case when ppv.ProjectPropertyID = 24 then ppv.ValueString end) 
    ,[Ort för arbetsplatskontor_25] = max(case when ppv.ProjectPropertyID = 25 then ppv.ValueString end) 
    ,[Leveransadress för byggarbetsplats_28] = max(case when ppv.ProjectPropertyID = 28 then ppv.ValueString end) 
    ,[Postnr för byggarbetsplats_30] = max(case when ppv.ProjectPropertyID = 30 then ppv.ValueString end) 
    ,[Ort för byggarbetsplats_31] = max(case when ppv.ProjectPropertyID = 31 then ppv.ValueString end) 
    ,[Kundnummer_32] = max(case when ppv.ProjectPropertyID = 32 then ppv.ValueNumeric end) 
    ,[Kundnamn_33] = max(case when ppv.ProjectPropertyID = 33 then ppv.ValueNumeric end) 
    ,[Entreprenadsform_34] = max(case when ppv.ProjectPropertyID = 34 then ppv.ValueString end) 
    ,[Samverkan_35] = max(case when ppv.ProjectPropertyID = 35 then ppv.ValueString end) 
    ,[Byggstart datum_36] = max(case when ppv.ProjectPropertyID = 36 then cast(ppv.ValueString as Date) end) 
    ,[Byggslut datum_38] = max(case when ppv.ProjectPropertyID = 38 then cast(ppv.ValueString as Date) end) 
    ,[Slutbesiktning_39] = max(case when ppv.ProjectPropertyID = 39 then cast(ppv.ValueString as Date) end) 
    ,[Garantibesiktning nr1 (2år)_40] = max(case when ppv.ProjectPropertyID = 40 then cast(ppv.ValueString as Date) end) 
    ,[Garantibesiktning nr2 (5år)_41] = max(case when ppv.ProjectPropertyID = 41 then cast(ppv.ValueString as Date) end) 
    ,[Datum överlämning till kund_42] = max(case when ppv.ProjectPropertyID = 42 then cast(ppv.ValueString as Date) end) 
    ,[Datum överlämning eftermarknad_43] = max(case when ppv.ProjectPropertyID = 43 then cast(ppv.ValueString as Date) end) 
    ,[Kallande till garantibesiktning_44] = max(case when ppv.ProjectPropertyID = 44 then ppv.ValueString end) 
    ,[Kontraktssumma_45] = max(case when ppv.ProjectPropertyID = 45 then ppv.ValueNumeric end) 
    ,[Attestant 1 - Rillion_46] = max(case when ppv.ProjectPropertyID = 46 then ppv.ValueNumeric end) 
    ,[Attestant 2 - Rillion_47] = max(case when ppv.ProjectPropertyID = 47 then ppv.ValueNumeric end) 
    ,[Attestant 3 - Rillion_48] = max(case when ppv.ProjectPropertyID = 48 then ppv.ValueNumeric end) 
    ,[Attestant Arbetschef - Rillion_49] = max(case when ppv.ProjectPropertyID = 49 then ppv.ValueNumeric end) 
    ,[Projektattestant för tid_50] = max(case when ppv.ProjectPropertyID = 50 then ppv.ValueNumeric end) 
    ,[Uppdaterad_51] = max(case when ppv.ProjectPropertyID = 51 then ppv.ValueNumeric end) 
    --,[Anmälan till Arbetsmiljöverket_52] = max(case when ppv.ProjectPropertyID = 52 then cast(ppv.ValueString as Date) end) --Blir fel i cast date
    --,[Anmälan till Skatteverket_53] = max(case when ppv.ProjectPropertyID = 53 then cast(ppv.ValueString as Date) end)      -- Samma som ovanstående
    ,[PL-nummer_54] = max(case when ppv.ProjectPropertyID = 54 then ppv.ValueString end) 
    ,[Ramavtal_55] = max(case when ppv.ProjectPropertyID = 55 then ppv.ValueString end) 
    ,[Ramavtalsnummer_56] = max(case when ppv.ProjectPropertyID = 56 then ppv.ValueString end) 
    ,[Kundtyp_57] = max(case when ppv.ProjectPropertyID = 57 then ppv.ValueString end) 
    ,[Projektkategori_58] = max(case when ppv.ProjectPropertyID = 58 then ppv.ValueString end) 
    ,[Upphandlingsform_59] = max(case when ppv.ProjectPropertyID = 59 then ppv.ValueString end) 
    ,[Projekt_60] = max(case when ppv.ProjectPropertyID = 60 then ppv.ValueNumeric end) 
    ,[Beställare_61] = max(case when ppv.ProjectPropertyID = 61 then ppv.ValueNumeric end) 
    ,[IsHuvudProjekt_62] = max(case when ppv.ProjectPropertyID = 62 then ppv.ValueNumeric end) 
    ,[Innehållet belopp_63] = max(case when ppv.ProjectPropertyID = 63 then ppv.ValueNumeric end) 
    ,[Totalt innehållet belopp_64] = max(case when ppv.ProjectPropertyID = 64 then ppv.ValueNumeric end) 
    ,[Arbetsmiljöverket_65] = max(case when ppv.ProjectPropertyID = 65 then ppv.ValueString end) 
    ,[Byggnads_66] = max(case when ppv.ProjectPropertyID = 66 then ppv.ValueString end) 
    ,[Elektriker_67] = max(case when ppv.ProjectPropertyID = 67 then ppv.ValueString end) 
    ,[Rörmokare_68] = max(case when ppv.ProjectPropertyID = 68 then ppv.ValueString end) 
    ,[Ventilation_69] = max(case when ppv.ProjectPropertyID = 69 then ppv.ValueString end) 
    ,[Styr_70] = max(case when ppv.ProjectPropertyID = 70 then ppv.ValueString end) 
    ,[Målare_71] = max(case when ppv.ProjectPropertyID = 71 then ppv.ValueString end) 
    ,[Plattsättare_72] = max(case when ppv.ProjectPropertyID = 72 then ppv.ValueString end) 
    ,[Golv_73] = max(case when ppv.ProjectPropertyID = 73 then ppv.ValueString end) 
    ,[Bygg_74] = max(case when ppv.ProjectPropertyID = 74 then ppv.ValueString end) 
    ,[Puts_75] = max(case when ppv.ProjectPropertyID = 75 then ppv.ValueString end) 
    ,[Plåtslagare_76] = max(case when ppv.ProjectPropertyID = 76 then ppv.ValueString end) 
    ,[Timpris_77] = max(case when ppv.ProjectPropertyID = 77 then ppv.ValueNumeric end) 
    ,[Märkning_78] = max(case when ppv.ProjectPropertyID = 78 then ppv.ValueString end) 
    ,[Referens_79] = max(case when ppv.ProjectPropertyID = 79 then ppv.ValueString end) 
    ,[Artikelnummer_80] = max(case when ppv.ProjectPropertyID = 80 then ppv.ValueNumeric end) 
    ,[Fakturaadress_81] = max(case when ppv.ProjectPropertyID = 81 then ppv.ValueString end) 
    ,[Huvudprojekt_82] = max(case when ppv.ProjectPropertyID = 82 then ppv.ValueNumeric end) 
    ,[Arvode UE/UE-INST_83] = max(case when ppv.ProjectPropertyID = 83 then ppv.ValueNumeric end) 
    ,[Arvode Matrial_84] = max(case when ppv.ProjectPropertyID = 84 then ppv.ValueNumeric end) 
    ,[Arvode Konsult_85] = max(case when ppv.ProjectPropertyID = 85 then ppv.ValueNumeric end) 
    ,[Arvode Hjälpmedel enligt ab/abt_86] = max(case when ppv.ProjectPropertyID = 86 then ppv.ValueNumeric end) 
    ,[ProjektPropertyFilter_113] = max(case when ppv.ProjectPropertyID = 113 then ppv.ValueNumeric end) 

from
    [insikt_metrolit_sys].dbo.FCProjectPropertyValue ppv
group by
    ppv.ProjectID
GO
