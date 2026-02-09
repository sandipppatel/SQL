CREATE TABLE [dbo].[VideoAppFeedback] (
    [FeedbackId]     INT              IDENTITY (1, 1) NOT NULL,
    [Username]       NVARCHAR (128)   NOT NULL,
    [MeetingId]      UNIQUEIDENTIFIER NOT NULL,
    [FeedbackType]   NVARCHAR (128)   NOT NULL,
    [Description]    NVARCHAR (MAX)   NOT NULL,
    [Screenshot]     VARBINARY (MAX)  NULL,
    [BrowserDetails] NVARCHAR (MAX)   NOT NULL,
    [CreatedOn]      DATETIME         NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VideoAppFeedback] PRIMARY KEY CLUSTERED ([FeedbackId] ASC) WITH (FILLFACTOR = 90)
);


GO

