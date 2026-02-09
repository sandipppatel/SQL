CREATE TABLE [dbo].[TenantDataSectionMaster] (
    [TenantDataSectionMasterId] INT              NOT NULL,
    [Name]                      NVARCHAR (128)   NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantDataSectionMaster] PRIMARY KEY CLUSTERED ([TenantDataSectionMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO

