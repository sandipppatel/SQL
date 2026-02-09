CREATE TYPE [dbo].[RequirementQuestionTxnType] AS TABLE (
    [RequirementQuestionID] INT           NULL,
    [QuestionID]            INT           NULL,
    [QuestionText]          VARCHAR (500) NULL,
    [QuestionTypeID]        INT           NULL,
    [SequenceNumber]        INT           NULL);


GO

