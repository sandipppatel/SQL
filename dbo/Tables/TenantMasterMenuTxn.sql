CREATE TABLE [dbo].[TenantMasterMenuTxn] (
    [TenantMasterMenuTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [ClientMenuId]          INT              NOT NULL,
    [TenantMasterId]        INT              NOT NULL,
    [CustomMenuName]        NVARCHAR (128)   NULL,
    [ForEmployee]           BIT              CONSTRAINT [DF_TenantMasterMenuTxn_ForEmployee] DEFAULT ((0)) NOT NULL,
    [ForGuest]              BIT              CONSTRAINT [DF_TenantMasterMenuTxn_ForGuest] DEFAULT ((0)) NOT NULL,
    [RenderEmployeeMenu]    BIT              CONSTRAINT [DF_TenantMasterMenuTxn_RenderEmployeeMenu] DEFAULT ((0)) NOT NULL,
    [RenderGuestMenu]       BIT              CONSTRAINT [DF_TenantMasterMenuTxn_RenderGuestMenu] DEFAULT ((0)) NOT NULL,
    [TenantHeaderId]        INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantMasterMenuTxn] PRIMARY KEY CLUSTERED ([TenantMasterMenuTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TenantMasterMenuTxn_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

