CREATE TABLE [dbo].[InterviewDtlAtSubmissionChkl] (
    [InterviewedDetailID]                  INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionConfirmationChecklistTxnID] INT              NOT NULL,
    [InterviewedInLast3Month]              BIT              NULL,
    [JobTypeID]                            INT              NULL,
    [InterviewForPostion]                  VARCHAR (200)    NULL,
    [IsInterviewWithClient]                BIT              NULL,
    [InterviewResult]                      INT              NULL,
    [InterviewResultText]                  VARCHAR (200)    NULL,
    [CompanyID]                            TINYINT          NOT NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewDtlAtSubmissionChkl] PRIMARY KEY CLUSTERED ([InterviewedDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_InterviewDtlAtSubmissionChkl_SubmissionConfirmationChecklistTxn] FOREIGN KEY ([SubmissionConfirmationChecklistTxnID]) REFERENCES [dbo].[SubmissionConfirmationChecklistTxn] ([SubmissionConfirmationChecklistTxnID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_SubmissionConfirmationChecklistTxnID]
    ON [dbo].[InterviewDtlAtSubmissionChkl]([SubmissionConfirmationChecklistTxnID] ASC)
    INCLUDE([InterviewedInLast3Month], [JobTypeID], [InterviewForPostion], [IsInterviewWithClient], [InterviewResult], [InterviewResultText]) WITH (FILLFACTOR = 85);


GO

