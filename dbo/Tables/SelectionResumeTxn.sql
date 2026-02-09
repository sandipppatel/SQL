CREATE TABLE [dbo].[SelectionResumeTxn] (
    [SelectionResumeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SelectionID]          INT              NOT NULL,
    [ResumeID]             INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SelectionResumeTxnID] PRIMARY KEY CLUSTERED ([SelectionResumeTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SelectionResumeTxn_Selection_SelectionID] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID]),
    CONSTRAINT [FK_SelectionResumeTxn_submissionResume] FOREIGN KEY ([ResumeID]) REFERENCES [dbo].[SubmissionResume] ([ResumeID])
);


GO

