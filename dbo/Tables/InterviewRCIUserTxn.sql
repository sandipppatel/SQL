CREATE TABLE [dbo].[InterviewRCIUserTxn] (
    [InterviewRCIUserTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [InterviewID]           INT              NOT NULL,
    [UserID]                INT              NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([InterviewRCIUserTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID]),
    CONSTRAINT [FK__Interview__UserI__6475BCB8] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

