CREATE TABLE [dbo].[TenantHeader] (
    [TenantHeaderId] INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId] INT              NOT NULL,
    [Title]          NVARCHAR (2000)  NOT NULL,
    [Header]         NVARCHAR (MAX)   NOT NULL,
    [CreatedDate]    DATETIME         NOT NULL,
    [CreatedBy]      INT              NOT NULL,
    [UpdatedDate]    DATETIME         NULL,
    [UpdatedBy]      INT              NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantHeader] PRIMARY KEY CLUSTERED ([TenantHeaderId] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_TenantHeader_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

