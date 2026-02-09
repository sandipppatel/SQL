CREATE TABLE [dbo].[EmploymentRate] (
    [EmploymentRateID]         INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]        INT              NOT NULL,
    [IsExempt]                 BIT              CONSTRAINT [DF_EmploymentExemptPayRate_IsExempt] DEFAULT ((1)) NOT NULL,
    [ExemptBillRateFromClient] NUMERIC (9, 2)   NOT NULL,
    [ExemptPayRateToCandidate] NUMERIC (9, 2)   NOT NULL,
    [ExemptOverTimeRate]       NUMERIC (9, 2)   NULL,
    [PayRateTypeID]            INT              NOT NULL,
    [EffectiveStartDate]       DATETIME         NOT NULL,
    [EffectiveEndDate]         DATETIME         NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_EmploymentRate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentExemptPayRate] PRIMARY KEY CLUSTERED ([EmploymentRateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentExemptPayRate_PayRateTypeMaster] FOREIGN KEY ([PayRateTypeID]) REFERENCES [dbo].[PayRateTypeMaster] ([PayRateTypeID]),
    CONSTRAINT [FK_EmploymentRate_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

