SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE VIEW [insikt].[FCObject_Dagbok_Notering_View] as
(

	select
		[ID] = f.[ID]
		,[FCObjectID] = f.[FCObjectID]
		,[FCProjectID] = f.[FCProjectID]
		,[Projektnamn] = fcp.[DisplayName]
		,[DateID] = f.[Property_Datum]
		,[Datum] = t.[DateName]
		,[Notering] = fc.[Comment]
	from [insikt].[FCObject_Dagbok] f
		inner join [dw].[base_FCProject] fcp on 
			fcp.[FCProjectID] = f.[FCProjectID]
		inner join [dw].[dim_Time] t on 
			t.[DateID] = f.[Property_Datum]
		inner join [INSIKT_METROLIT_SYS].[dbo].[FCObjectComment] fc on 
			fc.[FCObjectID] = f.[FCObjectID]
)


GO
