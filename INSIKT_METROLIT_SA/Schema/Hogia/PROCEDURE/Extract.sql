SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ==========================================================================================
-- Author:		TRIMMA Affärsutveckling AB
-- Description:	Procedur för att ladda data till datalagret.
-- ==========================================================================================
-- LOG:
--	2013-03-26, TRIMMA	Standardimplementation
-- ==========================================================================================
CREATE procedure [Hogia].[Extract]
(
	@Type nvarchar(4000) = null
	,@ParamList nvarchar(4000) = null	
	,@ParentEventID int = null
	
	--@SA_SourceSystemID int = null	
	--,@ParentEventID int = null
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
	declare @SA_SourceSystemID nvarchar(max) 
	if (@ParamList is not null)
		select @SA_SourceSystemID = @ParamList

	declare @LoadType nvarchar(4000)
	set @LoadType = @Type

	declare @Message varchar(1000)	
	
	exec app.LogEventStart @ParentEventID = @ParentEventID, @EventIDStack = @EventIDStack output
			,@EventObject = @ProcName
			,@EventTitle = 'Ladda data från källsystem ??? till SA'
			,@Description = @Message

	PRINT '-- INSIKT STUDIO --'
	PRINT '	Laddningsproceduren är inte implementerad ännu.'
	PRINT '	Modifiera proceduren enligt källsystemet som ska laddas till SA och kör igen.'
	PRINT '-- INSIKT STUDIO --'
	
	------
	-- Exempel:
	-----

	----------------------------------------------------------------------------
	---- Konton
	----------------------------------------------------------------------------
	-- Skapar automatiskt tabell med alla kolumner i källsystemets tabell
	--	exec sa.ExtractTable
	--	@SourceTable = 'dbo.accountx'
	--	,@TargetSchema = ''Hogia''
	--	,@SA_SourceSystemID = @SA_SourceSystemID
	--	,@ParentEventID = @EventIDStack

	----------------------------------------------------------------------------
	---- Verifikatrad
	----------------------------------------------------------------------------
	-- Skapa tabell med endast utvalda kolumner
	--if OBJECT_ID(''Hogia'.vourowx') is null
	--	exec sa.[CreateSATableFromSource]
	--		@SourceTable = 'dbo.vourowx'
	--		,@SourceColumns = 'date,serie,vouno,xfreetext,amount,number,account,cid,o1,o2,o3,o4,o5,o6,o8,altered'
	--		,@TargetSchema = ''Hogia''
	--		,@CreateTable = 1
	--		,@AddSaSourceSystemID = 1

	--exec sa.ExtractTable
	--	@SourceTable = 'dbo.vourowx'
	--	,@TargetSchema = ''Hogia''
	--	,@SA_SourceSystemID = @SA_SourceSystemID
	--	,@ParentEventID = @EventIDStack
	
	
	--------------------------------------------------------------------------	

	exec app.LogEventStop @EventIDStack = @EventIDStack out
	
end try
begin catch	
	--
	-- Rulla tillbaka eventualla transaktioner startade i den här procedurn och logga fel.
	--
	if @TranCount = 0 and @@trancount > 0 rollback tran
	exec app.HandleProcError @EventIDStack out, @ParentEventID, @ProcName
	exec app.ReThrowError
end catch
GO
