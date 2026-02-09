CREATE TABLE [dbo].[JobChangeDtlAtSubmissionChkl] (
    [JobChangeDetailID]                    INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionConfirmationChecklistTxnID] INT              NOT NULL,
    [ReasonForChange]                      INT              NULL,
    [ReasonForChangeText]                  VARCHAR (200)    NULL,
    [IsLookingForChangeLong]               BIT              NULL,
    [LookingForChangeNotes]                VARCHAR (200)    NULL,
    [HaveYouBeenInterviewing]              BIT              NULL,
    [InterviewJobType]                     INT              NULL,
    [IsExpectingOfferSoon]                 BIT              NULL,
    [OfferJobType]                         INT              NULL,
    [CompanyID]                            TINYINT          NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobChangeDtlAtSubmissionChkl] PRIMARY KEY CLUSTERED ([JobChangeDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_JobChangeDtlAtSubmissionChkl_SubmissionConfirmationChecklistTxn] FOREIGN KEY ([SubmissionConfirmationChecklistTxnID]) REFERENCES [dbo].[SubmissionConfirmationChecklistTxn] ([SubmissionConfirmationChecklistTxnID])
);


GO

CREATE NONCLUSTERED INDEX [IX_SubmissionConfirmationChecklistTxnID]
    ON [dbo].[JobChangeDtlAtSubmissionChkl]([SubmissionConfirmationChecklistTxnID] ASC)
    INCLUDE([ReasonForChange], [ReasonForChangeText], [IsLookingForChangeLong], [LookingForChangeNotes], [HaveYouBeenInterviewing], [InterviewJobType], [IsExpectingOfferSoon], [OfferJobType]) WITH (FILLFACTOR = 90);


GO

