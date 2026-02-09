CREATE TABLE [dbo].[FeedbackFromClient] (
    [ClientFeedbackID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientFeedbackDescription] VARCHAR (MAX)    NULL,
    [InterviewID]               INT              NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_FeedbackFromClient_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FeedbackFromClient] PRIMARY KEY CLUSTERED ([ClientFeedbackID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_FeedbackFromClient_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID])
);


GO

CREATE NONCLUSTERED INDEX [IX_FeedbackFromClient_InterviewID_CompanyID]
    ON [dbo].[FeedbackFromClient]([InterviewID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

