CREATE TABLE [dbo].[TenantLayout] (
    [TenantLayoutId]       INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId]       INT              NOT NULL,
    [HeaderLayoutGridName] NVARCHAR (128)   NOT NULL,
    [FooterLayoutGridName] NVARCHAR (128)   NOT NULL,
    [HeaderContent]        NVARCHAR (MAX)   NOT NULL,
    [HeaderNavCss]         NVARCHAR (MAX)   NOT NULL,
    [HeaderNavLightCss]    NVARCHAR (MAX)   NOT NULL,
    [HeaderNavDarkCss]     NVARCHAR (MAX)   NOT NULL,
    [FooterContent]        NVARCHAR (MAX)   NOT NULL,
    [FooterCss]            NVARCHAR (MAX)   NOT NULL,
    [FooterLightCss]       NVARCHAR (MAX)   NOT NULL,
    [FooterDarkCss]        NVARCHAR (MAX)   NOT NULL,
    [CreatedBy]            INT              NOT NULL,
    [CreatedDate]          DATETIME         NOT NULL,
    [UpdatedBy]            INT              NULL,
    [UpdatedDate]          DATETIME         NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantLayout] PRIMARY KEY CLUSTERED ([TenantLayoutId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TenantLayout_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

