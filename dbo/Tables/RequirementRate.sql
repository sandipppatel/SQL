CREATE TABLE [dbo].[RequirementRate] (
    [RequirementRateID]            INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [BillRateFromClient]           NUMERIC (9, 2)   NULL,
    [PayRateToCandidate]           NUMERIC (9, 2)   NULL,
    [PayRateTypeID]                INT              NULL,
    [RequirementID]                INT              NOT NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_RequirementRate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [BillRateFromClientCurrencyID] INT              NULL,
    [PayRateToCandidateCurrencyID] INT              NULL,
    [Commission]                   INT              NULL,
    [MinPayRate]                   NUMERIC (9, 2)   NULL,
    [MaxPayRate]                   NUMERIC (9, 2)   NULL,
    [PayRateComments]              VARCHAR (500)    NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    [Comments]                     VARCHAR (2000)   NULL,
    CONSTRAINT [PK_RequirementRate] PRIMARY KEY CLUSTERED ([RequirementRateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementRate_PayRateTypeMaster] FOREIGN KEY ([PayRateTypeID]) REFERENCES [dbo].[PayRateTypeMaster] ([PayRateTypeID]),
    CONSTRAINT [FK_RequirementRate_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementRate_RequirementID]
    ON [dbo].[RequirementRate]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

