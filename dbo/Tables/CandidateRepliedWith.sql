CREATE TABLE [dbo].[CandidateRepliedWith] (
    [CandidateRepliedWithID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]            INT              NOT NULL,
    [SurveyQuestionID]       INT              NOT NULL,
    [SurveyOfferedAnswerID]  INT              NULL,
    [RepliedWithOtherText]   VARCHAR (1000)   NULL,
    [RepliedDate]            DATETIME         CONSTRAINT [DF_CandidateRepliedWith_RepliedDate] DEFAULT (getdate()) NOT NULL,
    [UserID]                 INT              NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_CandidateRepliedWith_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsSurveyApproved]       BIT              NULL,
    [IsDisplayOnTestimonial] BIT              NULL,
    [CaseMasterID]           INT              NULL,
    [ISSurveyType]           INT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateRepliedWith] PRIMARY KEY CLUSTERED ([CandidateRepliedWithID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateRepliedWith_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateRepliedWith_SurveyOfferedAnswer] FOREIGN KEY ([SurveyOfferedAnswerID]) REFERENCES [dbo].[SurveyOfferedAnswer] ([SurveyOfferedAnswerID]),
    CONSTRAINT [FK_CandidateRepliedWith_SurveyQuestion] FOREIGN KEY ([SurveyQuestionID]) REFERENCES [dbo].[SurveyQuestion] ([SurveyQuestionID]),
    CONSTRAINT [FK_CandidateRepliedWith_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateRepliedWith_SurveyOfferedAnswerID_CompanyID_RepliedDate]
    ON [dbo].[CandidateRepliedWith]([SurveyOfferedAnswerID] ASC, [CompanyID] ASC, [RepliedDate] ASC)
    INCLUDE([CandidateID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateRepliedWith_UserID]
    ON [dbo].[CandidateRepliedWith]([UserID] ASC)
    INCLUDE([CandidateID], [SurveyQuestionID], [RepliedDate]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_RepliedDate]
    ON [dbo].[CandidateRepliedWith]([RepliedDate] ASC)
    INCLUDE([CandidateID], [SurveyQuestionID], [SurveyOfferedAnswerID], [UserID]) WITH (FILLFACTOR = 90);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'RepliedDate - refers to the Created Date - Which is the Date (current date) when candidate has replied survey answers.', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'CandidateRepliedWith', @level2type = N'COLUMN', @level2name = N'RepliedDate';


GO

