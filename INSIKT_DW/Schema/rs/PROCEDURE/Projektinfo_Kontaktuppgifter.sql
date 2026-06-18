
CREATE procedure [rs].[Projektinfo_Kontaktuppgifter]
	@INSIKT_FCProjectID	int = null
	,@INSIKT_UserID	int = null
	,@INSIKT_UserName nvarchar(max) = null
	,@INSIKT_LanguageID	int = null
as
--
-- Standardvariabler
--
declare @ProcName sysname, @TranCount int, @EventIDStack varbinary(max), @Type nvarchar(4000), @ParamList nvarchar(4000), @ParentEventID int
set @ProcName = app.GetObjectFullName(@@procid)
set @TranCount = @@trancount
set xact_abort, nocount on;
  
begin try
    --------------------------------------------------------------------------
    -- Start
    --------------------------------------------------------------------------
    declare @Desc nvarchar(max) = concat('@INSIKT_FCProjectID ='	,@INSIKT_FCProjectID	 ,','
										 ,'@INSIKT_UserID ='			,@INSIKT_UserID			 ,','
										 ,'@INSIKT_UserName='		,@INSIKT_UserName		 ,','
										 ,'@INSIKT_LanguageID ='		,@INSIKT_LanguageID		 ,','
										 )

	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output, @EventObject = @ProcName
            ,@EventTitle = 'RS: Projektinfo_Kontaktuppgifter'
            ,@Description = @Desc

	select 
		[FCProjectID] = fcp.[FCProjectID]
		,[Arbetschef] = max(anst26.DisplayName)
		,[Projektchef] = max (anst27.DisplayName)
		,[Platschef] = max (anst37.DisplayName)
		,[Projektingenjör] = max( anst29.DisplayName)
		,[Arbetsledare] = max( anst22.DisplayName)
		,[Övriga Projektmedlemmar] = STRING_AGG(anst16.DisplayName, ', ')
		,[Beställare] = ISNULL(max(anst61.DisplayName), 'Ej angivet')
	from [dw].[base_FCProject] fcp
		inner join [dw].[base_Projekt] p on 
			p.[ProjektID] = fcp.[ProjektID]
		left join INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue ppv26 on --Arbetschef
			ppv26.ProjectID = fcp.FCProjectID
			and ppv26.ProjectPropertyID = 26
		left join INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue ppv27 on --Projekchef
			ppv27.ProjectID = fcp.FCProjectID
			and ppv27.ProjectPropertyID = 27
		left join INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue ppv37 on --Platschef
			ppv37.ProjectID = fcp.FCProjectID
			and ppv37.ProjectPropertyID = 37
		left join INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue ppv29 on --Projektingenjör
			ppv29.ProjectID = fcp.FCProjectID
			and ppv29.ProjectPropertyID = 29
		left join INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue ppv22 on --Arbetsleadre
			ppv22.ProjectID = fcp.FCProjectID
			and ppv22.ProjectPropertyID = 22
		left join INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue ppv16 on --Övriga Projektmedlemmar
			ppv16.ProjectID = fcp.FCProjectID
			and ppv16.ProjectPropertyID = 16
		left join INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue ppv61 on --Beställare
			ppv61.ProjectID = fcp.FCProjectID
			and ppv61.ProjectPropertyID = 61
		left join dw.base_Anställd anst26 on 
			anst26.AnställdID = ppv26.ValueNumeric
		left join dw.base_Anställd anst27 on 
			anst27.AnställdID = ppv27.ValueNumeric
		left join dw.base_Anställd anst37 on 
			anst37.AnställdID = ppv37.ValueNumeric
		left join dw.base_Anställd anst29 on 
			anst29.AnställdID = ppv29.ValueNumeric
		left join dw.base_Anställd anst22 on 
			anst22.AnställdID = ppv29.ValueNumeric
		left join dw.base_Anställd anst16 on 
			anst16.AnställdID = ppv16.ValueNumeric
		left join dw.base_Anställd anst61 on 
			anst61.AnställdID = ppv61.ValueNumeric		
	where
		[FCProjectID] = @INSIKT_FCProjectID
	group by
		fcp.[FCProjectID]

	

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

