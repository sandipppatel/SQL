CREATE TABLE [dbo].[FeedbackByAnotherUser] (
    [FeedbackByAnotherUserID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FeedbackID]              INT              NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         NOT NULL,
    [YourComment]             VARCHAR (MAX)    NOT NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_FeedbackByAnotherUser_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FeedbackByAnotherUser] PRIMARY KEY CLUSTERED ([FeedbackByAnotherUserID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_FeedbackByAnotherUser_Feedback] FOREIGN KEY ([FeedbackID]) REFERENCES [dbo].[Feedback] ([FeedbackID]),
    CONSTRAINT [fk_FeedbackByAnotherUser_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

