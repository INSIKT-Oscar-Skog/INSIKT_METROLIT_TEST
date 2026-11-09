SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE view [insikt].[FCProject_Versions_IsWriteEnabled]
as
    select
        FCProjectID = fcp.FCProjectID
        ,FCVersionID = fcp.FCVersionID
        ,ProcessIsWriteEabled = isnull(fcst.ProcessIsWriteEnabled, 0)
        ,CreatedDate = fcp.CreatedDate
        ,ModifiedDate = fcp.ModifiedDate
    from
        [INSIKT_METROLIT_SYS].dbo.FCProjectCalcProcess fcp
            left join [INSIKT_METROLIT_SYS].dbo.fcprojectcalcstep fcs on 
                fcp.currentstepid = fcs.id
            left join [INSIKT_METROLIT_SYS].dbo.FCProjectCalcStepType fcst on 
                fcs.FCProjectCalcStepTypeID = fcst.id

GO
