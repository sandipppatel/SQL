CREATE TABLE [dbo].[CandidateSalary] (
    [SalaryID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MinSalary]     NUMERIC (18, 2)  NULL,
    [MaxSalary]     NUMERIC (18, 2)  NULL,
    [IsNegotiable]  BIT              CONSTRAINT [DF_CandidateSalary_IsNegotiable] DEFAULT ((0)) NOT NULL,
    [PayRateTypeID] INT              NULL,
    [CandidateID]   INT              NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_CandidateSalary_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [CurrencyID]    INT              NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateSalary] PRIMARY KEY CLUSTERED ([SalaryID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateSalary_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateSalary_CurrencyMaster] FOREIGN KEY ([CurrencyID]) REFERENCES [dbo].[CurrencyMaster] ([CurrencyID]),
    CONSTRAINT [FK_CandidateSalary_PayRateTypeMaster] FOREIGN KEY ([PayRateTypeID]) REFERENCES [dbo].[PayRateTypeMaster] ([PayRateTypeID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateSalary_CandidateID]
    ON [dbo].[CandidateSalary]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

