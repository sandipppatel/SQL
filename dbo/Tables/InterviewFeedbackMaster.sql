CREATE TABLE [dbo].[InterviewFeedbackMaster] (
    [InterviewFeedbackID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [QuestionText]        VARCHAR (250)    NOT NULL,
    [QuestionType]        INT              NOT NULL,
    [InterviewRound]      INT              NOT NULL,
    [IsActive]            BIT              NOT NULL,
    [CreatedBy]           INT              NOT NULL,
    [CreatedDate]         DATETIME         NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewFeedbackMaster] PRIMARY KEY CLUSTERED ([InterviewFeedbackID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

