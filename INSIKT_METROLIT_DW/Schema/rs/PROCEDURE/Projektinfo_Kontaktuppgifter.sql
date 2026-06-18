SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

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
			[FCProjectID] = ppv.[ProjectID],
			[Arbetschef] = isnull(max(case when ppv.ProjectPropertyID = 26 then anst.DisplayName end), 'Ej angivet'),
			[Projektchef] = isnull(max(case when ppv.ProjectPropertyID = 27 then anst.DisplayName end), 'Ej angivet'),
			[Platschef] = isnull(max(case when ppv.ProjectPropertyID = 37 then anst.DisplayName end), 'Ej angivet'),
			[Projektingenjör] = isnull(max(case when ppv.ProjectPropertyID = 29 then anst.DisplayName end), 'Ej angivet'),
			[Arbetsledare] = isnull(max(case when ppv.ProjectPropertyID = 22 then anst.DisplayName end), 'Ej angivet'),
			[Övriga Projektmedlemmar] = isnull(string_agg(case when ppv.ProjectPropertyID = 16 then anst.DisplayName end, ', '), 'Ej angivet'),
			[Beställare] = isnull(max(case when ppv.ProjectPropertyID = 61 then anst.DisplayName end), 'Ej angivet')
		from 
			INSIKT_METROLIT_SYS.dbo.FCProjectPropertyValue ppv
			inner join dw.base_Anställd anst on
				ppv.ValueNumeric = anst.AnställdID
		where
			ppv.[ProjectID] = @INSIKT_FCProjectID
			and ppv.ProjectPropertyID in (16, 22, 26, 27, 29, 37, 61) -- Övriga Projektmedlemmar, Arbetsledare, Arbetschef, Projektchef, Projektingenjör, Platschef, Beställare
		group by
			ppv.[ProjectID]
		
		

	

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
