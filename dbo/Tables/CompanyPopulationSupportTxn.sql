CREATE TABLE [dbo].[CompanyPopulationSupportTxn] (
    [CompanyPopulationSupportTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [PopulationSupportID]           TINYINT          NOT NULL,
    [CompanyID]                     INT              NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    [CreatedBy]                     INT              NULL,
    [CreatedDate]                   DATETIME         NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    CONSTRAINT [PK_CompanyPopulationSupportTxn] PRIMARY KEY CLUSTERED ([CompanyPopulationSupportTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CompanyPopulationSupportTxn_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID]),
    CONSTRAINT [FK_CompanyPopulationSupportTxn_PopulationSupportMaster] FOREIGN KEY ([PopulationSupportID]) REFERENCES [dbo].[PopulationSupportMaster] ([PopulationSupportID])
);


GO

