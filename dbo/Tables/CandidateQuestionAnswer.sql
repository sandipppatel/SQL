CREATE TABLE [dbo].[CandidateQuestionAnswer] (
    [CandidateID]       INT              NOT NULL,
    [RequirementID]     INT              NOT NULL,
    [QuestionID]        INT              NOT NULL,
    [QuestionChoicesID] INT              NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [FK_CandidateQuestionAnswer_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateQuestionAnswer_QuestionChoices] FOREIGN KEY ([QuestionChoicesID]) REFERENCES [dbo].[QuestionChoices] ([QuestionChoicesID]),
    CONSTRAINT [FK_CandidateQuestionAnswer_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

