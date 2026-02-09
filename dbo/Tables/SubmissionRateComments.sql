CREATE TABLE [dbo].[SubmissionRateComments] (
    [SubmissionRateCommentID] INT           IDENTITY (1, 1) NOT NULL,
    [SelectionID]             INT           NULL,
    [ActionDateTime]          DATETIME      NULL,
    [Comments]                VARCHAR (255) NULL,
    [CommentedBy]             INT           NULL,
    CONSTRAINT [PK__Submissi__964A051DBBF8E2A1] PRIMARY KEY CLUSTERED ([SubmissionRateCommentID] ASC) WITH (FILLFACTOR = 90)
);


GO

