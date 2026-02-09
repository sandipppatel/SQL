CREATE TABLE [dbo].[TenantSectionTxn] (
    [TenantSectionTxnId]        INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId]            INT              NOT NULL,
    [ClientMenuId]              INT              NOT NULL,
    [TenantDataSectionMasterId] INT              NULL,
    [SectionName]               NVARCHAR (128)   NOT NULL,
    [SectionContent]            NVARCHAR (MAX)   NOT NULL,
    [InternalStyle]             NVARCHAR (MAX)   NULL,
    [InternalScript]            NVARCHAR (MAX)   NULL,
    [ExternalStyle]             NVARCHAR (MAX)   NULL,
    [ExternalScript]            NVARCHAR (MAX)   NULL,
    [IsDynamicDataLoad]         BIT              CONSTRAINT [DF_TenantSectionTxn_IsDynamicDataLoad] DEFAULT ((0)) NOT NULL,
    [SortIndex]                 TINYINT          NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    [CreatedBy]                 INT              CONSTRAINT [DF_TenantSectionTxn_CreatedBy] DEFAULT ((0)) NOT NULL,
    [CreatedDate]               DATETIME         CONSTRAINT [DF_TenantSectionTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [UpdatedBy]                 INT              NULL,
    [UpdatedDate]               DATETIME         NULL,
    CONSTRAINT [PK_TenantSectionTxn] PRIMARY KEY CLUSTERED ([TenantSectionTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TenantSectionTxn_ClientMenu] FOREIGN KEY ([ClientMenuId]) REFERENCES [dbo].[ClientMenu] ([ClientMenuId]),
    CONSTRAINT [FK_TenantSectionTxn_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

