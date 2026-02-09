CREATE TABLE [dbo].[TenantSeoManager] (
    [TenantSeoManagerId] INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId]     INT              NOT NULL,
    [ClientMenuId]       INT              NOT NULL,
    [RenderMetaTag]      BIT              CONSTRAINT [DF_TenantSeoManager_RenderMetaTag] DEFAULT ((1)) NOT NULL,
    [MetaDescription]    NVARCHAR (MAX)   NULL,
    [MetaKeywords]       NVARCHAR (2000)  NULL,
    [MetaCanonical]      NVARCHAR (1000)  NULL,
    [MetaImagePath]      NVARCHAR (1000)  NULL,
    [CreatedAt]          DATETIME         NOT NULL,
    [CreatedBy]          INT              NOT NULL,
    [UpdatedAt]          DATETIME         NULL,
    [UpdatedBy]          INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantSeoManager] PRIMARY KEY CLUSTERED ([TenantSeoManagerId] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_TenantSeoManager_ClientMenu] FOREIGN KEY ([ClientMenuId]) REFERENCES [dbo].[ClientMenu] ([ClientMenuId]),
    CONSTRAINT [FK_TenantSeoManager_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

