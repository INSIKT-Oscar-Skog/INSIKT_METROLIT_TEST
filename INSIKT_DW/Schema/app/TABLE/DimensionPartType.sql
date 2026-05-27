CREATE TABLE [app].[DimensionPartType](	 [DimensionPartTypeID] INT NOT NULL	,[Name] NVARCHAR(100) COLLATE Finnish_Swedish_CI_AS NOT NULL	,[Description] NVARCHAR(512) COLLATE Finnish_Swedish_CI_AS NULL	,[IDColumnName] NVARCHAR(100) COLLATE Finnish_Swedish_CI_AS NULL	,[AddNullMembers] BIT NOT NULL CONSTRAINT [DF_DimensionPartType_AddNullMembers] DEFAULT((0))	,[TableName]  AS ('[dw].'+quotename('base_'+[Name]))	, CONSTRAINT [PK_app_DimensionPartType] PRIMARY KEY CLUSTERED([DimensionPartTypeID] ASC))CREATE UNIQUE NONCLUSTERED INDEX [IX_DimensionPartType] ON [app].[DimensionPartType] ([Name] ASC)GOCREATE trigger [app].[AppDimensionPartTypeCheckTrigger] on [app].[DimensionPartType]
   after insert,update
as 
begin
	set nocount on;

	if update(IDColumnName) or update(Name)
		begin		
			if exists
			(
				select
					*
				from
					inserted i						
						inner join app.DimensionPartType t on
							isnull(parsename(t.IDColumnName, 1), t.Name + 'ID') = isnull(parsename(i.IDColumnName, 1), i.Name + 'ID')																
							and t.DimensionPartTypeID <> i.DimensionPartTypeID
			)
			begin
				raiserror('IDColumnName must be unique in table app.DimensionPartType (Default IDColumnName when NULL is <Name>ID.', 16, 10)
				rollback tran		
			end
	end
endGO
