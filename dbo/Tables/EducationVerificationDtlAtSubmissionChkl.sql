CREATE TABLE [dbo].[EducationVerificationDtlAtSubmissionChkl] (
    [EducationVerificationAtSubmissionID]  INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionConfirmationChecklistTxnID] INT              NULL,
    [IsEducationVerified]                  BIT              NULL,
    [HighestDegreeID]                      INT              NULL,
    [HaveCopyOfHighestDegree]              BIT              NULL,
    [CompanyID]                            TINYINT          NOT NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EducationVerificationDtlAtSubmissionChkl_1] PRIMARY KEY CLUSTERED ([EducationVerificationAtSubmissionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EducationVerificationDtlAtSubmissionChkl_SubmissionConfirmationChecklistTxn] FOREIGN KEY ([EducationVerificationAtSubmissionID]) REFERENCES [dbo].[SubmissionConfirmationChecklistTxn] ([SubmissionConfirmationChecklistTxnID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_SubmissionConfirmationChecklistTxnID]
    ON [dbo].[EducationVerificationDtlAtSubmissionChkl]([SubmissionConfirmationChecklistTxnID] ASC)
    INCLUDE([IsEducationVerified], [HighestDegreeID], [HaveCopyOfHighestDegree]) WITH (FILLFACTOR = 85);


GO

