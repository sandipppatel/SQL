CREATE TABLE [dbo].[TenantFooter] (
    [TenantFooterId] INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId] INT              NOT NULL,
    [Footer]         NVARCHAR (MAX)   NOT NULL,
    [CreatedDate]    DATETIME         NOT NULL,
    [CreatedBy]      INT              NOT NULL,
    [UpdatedDate]    DATETIME         NULL,
    [UpdatedBy]      INT              NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantFooter] PRIMARY KEY CLUSTERED ([TenantFooterId] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_TenantFooter_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

