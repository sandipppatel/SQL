CREATE TABLE [dbo].[InterviewFeedbackTxn] (
    [InterviewFeedbackTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [InterviewID]            INT              NOT NULL,
    [InterviewRound]         INT              NOT NULL,
    [InterviewFeedbackID]    INT              NOT NULL,
    [AnswerText]             VARCHAR (250)    NULL,
    [UserID]                 INT              NOT NULL,
    [CreatedDate]            DATETIME         NOT NULL,
    [InterviewDetailID]      INT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewFeedbackTxn] PRIMARY KEY CLUSTERED ([InterviewFeedbackTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([InterviewDetailID]) REFERENCES [dbo].[InterviewDetail] ([InterviewDetailID]),
    CONSTRAINT [FK_InterviewFeedbackTxn_ClientHiringManagerMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID]),
    CONSTRAINT [FK_InterviewFeedbackTxn_InterviewFeedbackMaster] FOREIGN KEY ([InterviewFeedbackID]) REFERENCES [dbo].[InterviewFeedbackMaster] ([InterviewFeedbackID]),
    CONSTRAINT [FK_InterviewFeedbackTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

