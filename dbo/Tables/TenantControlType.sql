CREATE TABLE [dbo].[TenantControlType] (
    [TenantControlTypeId] INT              NOT NULL,
    [TypeName]            NVARCHAR (64)    NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantControlType] PRIMARY KEY CLUSTERED ([TenantControlTypeId] ASC) WITH (FILLFACTOR = 90)
);


GO

