CREATE TABLE [dbo].[EmploymentSunshineAct] (
    [SunshineActID]     INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]       INT              NULL,
    [ProviderName]      VARCHAR (200)    NULL,
    [Address]           VARCHAR (200)    NULL,
    [City]              VARCHAR (100)    NULL,
    [State]             VARCHAR (100)    NULL,
    [ZipCode]           VARCHAR (15)     NULL,
    [Credential]        VARCHAR (500)    NULL,
    [PayeeName]         VARCHAR (200)    NULL,
    [FedralTaxID]       VARCHAR (20)     NULL,
    [CheckNumber]       VARCHAR (20)     NULL,
    [PaymentDate]       DATETIME         NOT NULL,
    [PaymentAmount]     NUMERIC (9, 2)   NULL,
    [EventDetails]      VARCHAR (2000)   NULL,
    [CreatedBy]         INT              NULL,
    [CreatedDate]       DATETIME         NOT NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NOT NULL,
    [CompanyID]         TINYINT          NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [OfferAceptedTxnID] INT              NULL,
    CONSTRAINT [PK_EmploymentSunshineAct] PRIMARY KEY CLUSTERED ([SunshineActID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmploymentSunshineAct_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

