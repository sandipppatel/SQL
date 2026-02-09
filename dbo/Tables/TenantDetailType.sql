CREATE TABLE [dbo].[TenantDetailType] (
    [TenantDetailTypeId]  INT              NOT NULL,
    [TenantControlTypeId] INT              NOT NULL,
    [TypeName]            NVARCHAR (256)   NOT NULL,
    [ControlName]         NVARCHAR (64)    NULL,
    [Placeholder]         NVARCHAR (512)   NULL,
    [ChildPlaceholder]    NVARCHAR (512)   NULL,
    [IsMultiple]          BIT              CONSTRAINT [DF_TeanantDetailType_IsMultiple] DEFAULT ((0)) NOT NULL,
    [IsChildValue]        BIT              CONSTRAINT [DF_TenantDetailType_IsChildValue] DEFAULT ((0)) NOT NULL,
    [IsSiteLevel]         BIT              CONSTRAINT [DF_TenantDetailType_IsSiteLevel] DEFAULT ((0)) NOT NULL,
    [IsActive]            BIT              CONSTRAINT [DF_TanantDetailType_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TanantDetailType] PRIMARY KEY CLUSTERED ([TenantDetailTypeId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TenantDetailType_TenantControlType] FOREIGN KEY ([TenantControlTypeId]) REFERENCES [dbo].[TenantControlType] ([TenantControlTypeId])
);


GO

