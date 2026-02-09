CREATE TABLE [dbo].[SubmissionMaster] (
    [SubmissionID]              INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [BillRateFromClient]        NUMERIC (9, 2)   NOT NULL,
    [PayRateToCandidate]        NUMERIC (9, 2)   NOT NULL,
    [PayRateTypeID]             INT              NOT NULL,
    [SubmissionStatus]          INT              NOT NULL,
    [Availability]              VARCHAR (100)    NULL,
    [ResumeID]                  INT              NULL,
    [FederalID]                 VARCHAR (15)     NULL,
    [IsReadyForBackgroundCheck] BIT              DEFAULT ((0)) NOT NULL,
    [IsReadyForDrugTest]        BIT              DEFAULT ((0)) NOT NULL,
    [IsRTS]                     BIT              DEFAULT ((0)) NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_SubmissionMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ShiftPreference]           INT              NULL,
    [CurrencyID]                INT              NULL,
    [IsCRAChecked]              BIT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubmissionMaster] PRIMARY KEY CLUSTERED ([SubmissionID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SubmissionMaster_CurrencyMaster] FOREIGN KEY ([CurrencyID]) REFERENCES [dbo].[CurrencyMaster] ([CurrencyID]),
    CONSTRAINT [FK_SubmissionMaster_PayRateTypeID] FOREIGN KEY ([PayRateTypeID]) REFERENCES [dbo].[PayRateTypeMaster] ([PayRateTypeID]),
    CONSTRAINT [FK_SubmissionMaster_SubmissionResume] FOREIGN KEY ([ResumeID]) REFERENCES [dbo].[SubmissionResume] ([ResumeID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_SubmissionMaster_SubmissionStatus]
    ON [dbo].[SubmissionMaster]([SubmissionStatus] ASC)
    INCLUDE([SubmissionID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

