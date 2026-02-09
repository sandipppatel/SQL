CREATE TABLE [dbo].[SponsershipDtlAtSubmissionChkl] (
    [SponsershipDtlID]                     INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionConfirmationChecklistTxnID] INT              NOT NULL,
    [IsSponsorshipRequired]                BIT              NULL,
    [VisaStatus]                           INT              NULL,
    [SponsorshipExpireDate]                DATETIME         NULL,
    [IsAuthorizeToWorkInUs]                BIT              NULL,
    [IsAuthorizeText]                      VARCHAR (200)    NULL,
    [CompanyID]                            TINYINT          NOT NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SponsershipDtlAtSubmissionChkL] PRIMARY KEY CLUSTERED ([SponsershipDtlID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SponsershipDtlAtSubmissionChkL_SubmissionConfirmationChecklistTxn] FOREIGN KEY ([SubmissionConfirmationChecklistTxnID]) REFERENCES [dbo].[SubmissionConfirmationChecklistTxn] ([SubmissionConfirmationChecklistTxnID])
);


GO

CREATE NONCLUSTERED INDEX [IX_SubmissionConfirmationChecklistTxnID]
    ON [dbo].[SponsershipDtlAtSubmissionChkl]([SubmissionConfirmationChecklistTxnID] ASC)
    INCLUDE([IsSponsorshipRequired], [VisaStatus], [SponsorshipExpireDate], [IsAuthorizeToWorkInUs], [IsAuthorizeText]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

