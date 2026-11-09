SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO









CREATE view [insikt].[FCObject_Fakturaunderlagsrader_Send_SalesOrder_ROT] as 


/*
 Detta är för Send_SalesOrder logik samt för RS rapport. Ett bättre namn kanske?

*/
with pivot_rot as
(
SELECT
    v.Property,
    v.Summa,
	v.artikel,
	v.Timpris, -- det är inte timpris utan det är totala arbetskostnaden för varje artikel
	v.FakturaunderlagID,
	v.FCProjectID,
	v.ID,
	v.sequenceNumber,
	v.Property_Personnummer_1,
	v.Property_Lägenhetsnummer
FROM
(
    SELECT
        Property_Timmar_Bygg_Platssättning,
        Property_Timmar_El,
        Property_Timmar_Glas_Plåt,
        Property_Timmar_Mark_Dränering,
        Property_Timmar_Murning,
        Property_Timmar_Målning_Tapetsering,
        Property_Timmar_VVS,
		--Property_Arbetskostnad_Totalt_Arbetade_Timmar, Vi har inte fått svar på denna så vi tar bort den nu vid test
		Property_Matrialkostnad_Bygg_Platssättning,
		Property_Matrialkostnad_El,
		Property_Matrialkostnad_Glas_Plåt,
		Property_Matrialkostnad_Mark_Dränering,
		Property_Matrialkostnad_Murning,
		Property_Matrialkostnad_Målning_Tapetsering,
		Property_Matrialkostnad_VVS,
		Property_Övrig_Kostnad,
		Property_Begärt_belopp,
		Property_Timpris_Bygg,
		Property_Timpris_El,
		Property_Timpris_GlasPlåt,
		Property_Timpris_MarkDränering,
		Property_Timpris_Murning,
		Property_Timpris_MålningTapetsering,
		Property_Timpris_VVS,
		FakturaunderlagID = f.ID,
		f.FCProjectID,
		ROT.ID,
		ROT.Property_Personnummer_1,
		ROT.Property_Lägenhetsnummer
		-- select * 
		from [insikt].[FCObject_Fakturaunderlag] f
        inner join [insikt].[FCObject_Fakturaunderlagsrader] fRad on 
            fRad.[Property_Fakturaunderlag] = f.[ID]
        inner join [insikt].[FCObject_Fakturaunderlag_Underlag_ROT] ROT on 
            ROT.[FCObjectID] = fRad.[Property_Underlag]
	
) s
CROSS APPLY (VALUES
	('Timmar Bygg Platssättning', s.Property_Timmar_Bygg_Platssättning,'ROT01ARB',Property_Timpris_Bygg ,s.FakturaunderlagID,s.FCProjectID, s.ID,1,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Timmar El', s.Property_Timmar_El,'ROT02ARB',Property_Timpris_El,s.FakturaunderlagID,s.FCProjectID,s.ID,2,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Timmar Glas Plåt', s.Property_Timmar_Glas_Plåt,'ROT03ARB',Property_Timpris_GlasPlåt,s.FakturaunderlagID,s.FCProjectID,s.ID,3,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Timmar Mark Dränering', s.Property_Timmar_Mark_Dränering,'ROT04ARB',Property_Timpris_MarkDränering,s.FakturaunderlagID,s.FCProjectID,s.ID,4,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Timmar Murning', s.Property_Timmar_Murning,'ROT05ARB',Property_Timpris_Murning ,s.FakturaunderlagID,s.FCProjectID,s.ID,5,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Timmar Målning Tapetsering', s.Property_Timmar_Målning_Tapetsering,'ROT06ARB', Property_Timpris_MålningTapetsering,s.FakturaunderlagID,s.FCProjectID,s.ID,6,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Timmar VVS', s.Property_Timmar_VVS,'ROT07ARB',Property_Timpris_VVS ,s.FakturaunderlagID,s.FCProjectID,s.ID,7,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	--('Arbetskostnad Totalt Arbetade Timmar', s.Property_Arbetskostnad_Totalt_Arbetade_Timmar,'ROTSMM',s.FakturaunderlagID,s.FCProjectID,s.ID), Vi har inte fått svar på denna så vi tar bort den nu vid test
	('Matrialkostnad Bygg Platssättning', s.Property_Matrialkostnad_Bygg_Platssättning,'ROT01MTRL',NULL,s.FakturaunderlagID,s.FCProjectID,s.ID,8,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Matrialkostnad El', s.Property_Matrialkostnad_El,'ROT02MTRL',NULL ,s.FakturaunderlagID,s.FCProjectID,s.ID,9,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Matrialkostnad Glas Plåt', s.Property_Matrialkostnad_Glas_Plåt,'ROT03MTRL',NULL,s.FakturaunderlagID,s.FCProjectID,s.ID,10,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Matrialkostnad Mark Dränering', s.Property_Matrialkostnad_Mark_Dränering,'ROT04MTRL',NULL ,s.FakturaunderlagID,s.FCProjectID,s.ID,11,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Matrialkostnad Murning', s.Property_Matrialkostnad_Murning,'ROT05MTRL',NULL ,s.FakturaunderlagID,s.FCProjectID,s.ID,12,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Matrialkostnad Målning Tapetsering', s.Property_Matrialkostnad_Målning_Tapetsering,'ROT06MTRL',NULL,s.FakturaunderlagID,s.FCProjectID,s.ID,13,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Matrialkostnad VVS', s.Property_Matrialkostnad_VVS,'ROT07MTRL',NULL ,s.FakturaunderlagID,s.FCProjectID,s.ID,14,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('Övrig Kostnad', s.Property_Övrig_Kostnad,'ROTOVR',NULL,s.FakturaunderlagID,s.FCProjectID,s.ID,15,s.Property_Personnummer_1,s.Property_Lägenhetsnummer),
	('ROT AVDRAG',-1 * s.Property_Begärt_belopp,'ROTAVDR',NULL,s.FakturaunderlagID,s.FCProjectID,s.ID,16,s.Property_Personnummer_1,s.Property_Lägenhetsnummer)
) v(Property, Summa,Artikel,Timpris,FakturaunderlagID,FCProjectID,ID,sequenceNumber,Property_Personnummer_1,Property_Lägenhetsnummer)
)
select 
	Property
	,Summa = 
		case 
			when artikel in ('ROT01MTRL','ROT02MTRL','ROT03MTRL','ROT04MTRL','ROT05MTRL','ROT06MTRL','ROT07MTRL','ROTOVR') then Summa/1.25 
			else Summa
		end
	,Artikel
	,Timpris = 
				case when artikel in ('ROT01ARB','ROT02ARB','ROT03ARB','ROT04ARB','ROT05ARB','ROT06ARB','ROT07ARB')
					 then (timpris/1.25) / nullif(Summa, 0)
					 else
						null
					 end
	,FakturaunderlagID
	,ID -- ROT id. Alltså DWid i rot. Den här kanske jag kan ta bort. Har jag haft den i felsökning? bc\triandori
	,FCProjectID
	,sequenceNumber  --sequencenumber i cross apply istället för rownumber() så slipper vi ha en sort i query plan. bc\triandori
	,Property_Personnummer_1
	,Property_Lägenhetsnummer
 from pivot_rot

GO
