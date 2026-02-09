CREATE TABLE [dbo].[GapNotesTxn] (
    [GapNotesID]                           INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionConfirmationChecklistTxnID] INT              NOT NULL,
    [GapNotes]                             VARCHAR (200)    NOT NULL,
    [CreatedDate]                          DATETIME         NULL,
    [UserID]                               INT              NOT NULL,
    [CompanyID]                            TINYINT          NOT NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_GapNotesTxn] PRIMARY KEY CLUSTERED ([GapNotesID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_GapNotesTxn_GapNotesTxn] FOREIGN KEY ([GapNotesID]) REFERENCES [dbo].[GapNotesTxn] ([GapNotesID]),
    CONSTRAINT [FK_GapNotesTxn_SubmissionConfirmationChecklistTxn] FOREIGN KEY ([SubmissionConfirmationChecklistTxnID]) REFERENCES [dbo].[SubmissionConfirmationChecklistTxn] ([SubmissionConfirmationChecklistTxnID])
);


GO

