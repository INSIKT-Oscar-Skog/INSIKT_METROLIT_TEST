SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


create view [dw].[fact_SecurityMemberAccess_Projektanalys_INSIKTProjekt] as

select
    [UserName] = f.UserName
    ,[FCProjectID] = f.FCProjectID
    ,[HasINSIKTProjektAccess] = f.HasINSIKTProjektAccess

from [dw].[fact_SecurityMemberAccess_Projektanalys_INSIKTProjekt_SourceView]  f


GO
