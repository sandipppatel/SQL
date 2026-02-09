CREATE TABLE [dbo].[TsRoleMaster] (
    [TsRoleMasterID] INT              NOT NULL,
    [Name]           NVARCHAR (50)    NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TsRoleMaster] PRIMARY KEY CLUSTERED ([TsRoleMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

