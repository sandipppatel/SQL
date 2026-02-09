CREATE TABLE [dbo].[SubmissionCRATxn] (
    [SubmissionCRATxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionID]       INT              NOT NULL,
    [IsAccepted]         BIT              NOT NULL,
    [Comment]            VARCHAR (500)    NULL,
    [CreatedDate]        DATETIME         NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SubmissionCRATxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([SubmissionID]) REFERENCES [dbo].[SubmissionMaster] ([SubmissionID]),
    FOREIGN KEY ([SubmissionID]) REFERENCES [dbo].[SubmissionMaster] ([SubmissionID]),
    FOREIGN KEY ([SubmissionID]) REFERENCES [dbo].[SubmissionMaster] ([SubmissionID])
);


GO

