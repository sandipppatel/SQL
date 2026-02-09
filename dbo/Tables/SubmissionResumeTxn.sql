CREATE TABLE [dbo].[SubmissionResumeTxn] (
    [SubmissionResumeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionID]          INT              NOT NULL,
    [ResumeID]              INT              NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubmissionResumeTxn] PRIMARY KEY CLUSTERED ([SubmissionResumeTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SubmissionResumeTxn_SubmissionMaster] FOREIGN KEY ([SubmissionID]) REFERENCES [dbo].[SubmissionMaster] ([SubmissionID]),
    CONSTRAINT [FK_SubmissionResumeTxn_SubmissionResume] FOREIGN KEY ([ResumeID]) REFERENCES [dbo].[SubmissionResume] ([ResumeID])
);


GO

