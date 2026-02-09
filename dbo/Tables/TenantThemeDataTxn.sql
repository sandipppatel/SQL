CREATE TABLE [dbo].[TenantThemeDataTxn] (
    [TenantThemeDataTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId]       INT              NOT NULL,
    [KeyName]              NVARCHAR (128)   NOT NULL,
    [Value]                NVARCHAR (1024)  NOT NULL,
    [IsCustom]             BIT              CONSTRAINT [DF_TenantThemeDataTxn_IsCustom] DEFAULT ((0)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantThemeDataTxn] PRIMARY KEY CLUSTERED ([TenantThemeDataTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TenantThemeDataTxn_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

