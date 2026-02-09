CREATE TABLE [dbo].[WorkedforClientDtlAtSubmissionChkl] (
    [WorkedforClientDetailID]              INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionConfirmationChecklistTxnID] INT              NOT NULL,
    [HaveWorkedFortheclient]               BIT              NULL,
    [JobTypeID]                            INT              NULL,
    [ManagerName]                          VARCHAR (200)    NULL,
    [AnyRestriction]                       INT              NULL,
    [AnyRestrictionText]                   VARCHAR (200)    NULL,
    [CompanyID]                            TINYINT          NOT NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_WorkedforClientDtlAtSubmissionChkl] PRIMARY KEY CLUSTERED ([WorkedforClientDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_WorkedforClientDtlAtSubmissionChkl_SubmissionConfirmationChecklistTxn] FOREIGN KEY ([SubmissionConfirmationChecklistTxnID]) REFERENCES [dbo].[SubmissionConfirmationChecklistTxn] ([SubmissionConfirmationChecklistTxnID])
);


GO

CREATE NONCLUSTERED INDEX [IX_SubmissionConfirmationChecklistTxnID]
    ON [dbo].[WorkedforClientDtlAtSubmissionChkl]([SubmissionConfirmationChecklistTxnID] ASC)
    INCLUDE([HaveWorkedFortheclient], [JobTypeID], [ManagerName], [AnyRestriction], [AnyRestrictionText]) WITH (FILLFACTOR = 90);


GO

