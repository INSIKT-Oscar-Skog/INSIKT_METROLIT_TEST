SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE procedure [dbo].[ETL_Fact_Tidrapport]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
)
as
--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max)
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount


begin try
	--------------------------------------------------------------------------
	-- Start
	--------------------------------------------------------------------------
	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
			,@EventTitle = 'ETL_Fact_Tidrapport'
			,@Description = ''

	
		truncate table [dw].[fact_Tidrapport]

	


		INSERT INTO [dw].[fact_Tidrapport]
	           ([PostingDateID]
	           ,[ProjektID]
	           ,[AffärsområdeID]
	           ,[AnställdID]
	           ,[Timmar]
			   ,[Beskrivning]
			   ,[Löneart]
	           ,[RowTypeID]
			   ,[Referensnyckel])
		select 
		PostingDate = app.GetDateID(t.[Date])
		,Projekt = p.ProjektID
		,Affärsområde = af.AffärsområdeID
		,Anställd = a.AnställdID
		,Timmar = t.amount
		,Beskrivning = isnull(t.comment,'')
		,Löneart = t.salaryType
		,RowTypeID = 501
		,Referensnyckel = t.id
		-- select *
		--into #test -- drop table #test
		from 
		 [INSIKT_METROLIT_SA].[unit4].[Timmar] t 
			inner join [INSIKT_METROLIT_DW].dw.base_Anställd a on 
					a.Code = t.employeeId
			inner join [INSIKT_METROLIT_DW].dw.base_Projekt p on 
					p.Code = t.projectNumber
			inner join [INSIKT_METROLIT_DW].dw.base_Affärsområde af on 
					af.Code = p.AffärsområdeCode



	

		


	

	

	exec app.LogEventStop @EventIDStack = @EventIDStack out
	--------------------------------------------------------------------------
	-- Stop
	--------------------------------------------------------------------------
end try
begin catch	
	--
	-- Roll back any transactions and log errors
	--
	if @TranCount = 0 and @@trancount > 0 rollback tran
	exec app.HandleProcError @EventIDStack out, @ParentEventID, @ProcName
	exec app.ReThrowError
end catch

GO
