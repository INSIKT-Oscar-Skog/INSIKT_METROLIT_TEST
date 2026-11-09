SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[ETL_DimensionPart_ROT_Kund]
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
           ,@EventTitle = 'ETL ROT-kund'
           ,@Description = null

    --------------------------------------------------------------------------
    -- Extract and transform data
        drop table if exists #ROT_kund
       select
            [Code] = src.customerId
            ,[Name] = src.customerName
            ,[DisplayName] = src.customerName
            ,[KundID] = rot.customerId
            ,[Namn 1] = isnull(src.customerName, '') --src.customerName1
            ,[Namn 2] = '' --src.customerName2
            ,[Namn 3] = '' --src.customerName3
            ,[Personnummer 1] = rot.customFieldGroups_rot_personnr_1_fx
            ,[Personnummer 2] = rot.customFieldGroups_rot_personnr_2_fx
            ,[Personnummer 3] = rot.customFieldGroups_rot_personnr_3_fx
            ,[Fastighetsbeteckning] = rot.customFieldGroups_rot3_fastighetsbeteckning_fx
            ,[Lägenhetsnummer] = rot.customFieldGroups_rot2_flatnr_fx
            ,[BRF Org nr] = rot.customFieldGroups_rot2_brf_orgnr_fx
            ,[Andel 1] = rot.customFieldGroups_rot_andel_1_fx
            ,[Andel 2] = rot.customFieldGroups_rot_andel_2_fx
            ,[Andel 3] = rot.customFieldGroups_rot_andel_3_fx
            ,[Flatnr] = rot.customFieldGroups_rot_flatnr_fx
        into #ROT_kund
        -- select *
        from [INSIKT_METROLIT_SA].[unit4].[Customers] src
            inner join [INSIKT_METROLIT_SA].[unit4].[CustomersRotDetails] rot
                on src.customerId = rot.customerId
            inner join  [INSIKT_METROLIT_SA].[unit4].[AttributeValues] av on
		        av.attributeValue = src.customerId 
        where src.customerGroupId = 4  and status = 'N' 
		and src.companyId = '34'
		and av.companyId = '34' -- ROT customers only 

    -- select * from #ROT_kund
    
    --------------------------------------------------------------------------
    -- Sync Dimension Part
       exec [app].[SyncDimensionPart]
            @DimensionPartTypeID = 31 -- ROT-kund
            ,@InputTable = '#ROT_kund'
            ,@ChangesBy = @ProcName	
            ,@ParentEventID = @EventIDStack       

       -- select * from app.DimensionPartType
   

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
