CREATE TABLE [dbo].[HiredQuestionMaster] (
    [QuestionID]     INT           IDENTITY (1, 1) NOT NULL,
    [QuestionText]   VARCHAR (MAX) NOT NULL,
    [FollowUpTypeID] INT           NOT NULL,
    [CompanyID]      TINYINT       NOT NULL,
    PRIMARY KEY CLUSTERED ([QuestionID] ASC),
    CONSTRAINT [FK_FeedbackQuestionMaster_FollowUpTypeMaster] FOREIGN KEY ([FollowUpTypeID]) REFERENCES [dbo].[FollowUpTypeMaster] ([FollowUpTypeID])
);


GO

