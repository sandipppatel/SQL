CREATE TYPE [dbo].[QuestionChoicesType] AS TABLE (
    [QuestionChoicesID] INT           NULL,
    [QuestionID]        INT           NULL,
    [IsRightChoice]     BIT           NULL,
    [Choice]            VARCHAR (500) NULL,
    [SequenceNumber]    INT           NULL);


GO

