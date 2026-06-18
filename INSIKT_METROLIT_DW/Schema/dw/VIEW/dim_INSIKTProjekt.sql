SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE view [dw].[dim_INSIKTProjekt]
as
      select
            [FCProjectID] = p.FCProjectID
            ,[Code] = p.Code
            ,[Name] = p.Name
            ,[DisplayName] = p.DisplayName
            ,[ProjektID] = p.ProjektID
            -- Pga av någon oklar anledning så har man nullat projektledare i sourcevyn för dw.base_FCProject
            -- För att förhindra att laddningarna smäller så löser jag det så här fult
            ,[Projektledare] = isnull(p.Projektledare, p.DisplayName)
            ,[Projektstatus] = p.Projektstatus
      from
            dw.base_FCProject p

GO
