CREATE TABLE [dbo].[TenantSectionHistoryTxn] (
    [TenantSectionHistoryTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [TenantSectionTxnId]        INT              NOT NULL,
    [TenantMasterId]            INT              NOT NULL,
    [ClientMenuId]              INT              NOT NULL,
    [TenantDataSectionMasterId] INT              NULL,
    [SectionName]               NVARCHAR (128)   NOT NULL,
    [SectionContent]            NVARCHAR (MAX)   NOT NULL,
    [InternalStyle]             NVARCHAR (MAX)   NULL,
    [InternalScript]            NVARCHAR (MAX)   NULL,
    [ExternalStyle]             NVARCHAR (MAX)   NULL,
    [ExternalScript]            NVARCHAR (MAX)   NULL,
    [IsDynamicDataLoad]         BIT              CONSTRAINT [DF_TenantSectionHistoryTxn_IsDynamicDataLoad] DEFAULT ((0)) NOT NULL,
    [SortIndex]                 TINYINT          NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    [CreatedBy]                 INT              CONSTRAINT [DF_TenantSectionHistoryTxn_CreatedBy] DEFAULT ((0)) NOT NULL,
    [CreatedDate]               DATETIME         CONSTRAINT [DF_TenantSectionHistoryTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [UpdatedBy]                 INT              NULL,
    [UpdatedDate]               DATETIME         NULL,
    CONSTRAINT [PK_TenantSectionHistoryTxn] PRIMARY KEY CLUSTERED ([TenantSectionHistoryTxnId] ASC) WITH (FILLFACTOR = 90)
);


GO

