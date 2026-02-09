CREATE TYPE [dbo].[Beta_CheckListAnswerType] AS TABLE (
    [CheckListSubProcessID] INT           NOT NULL,
    [RepliedWithOtherText]  VARCHAR (MAX) NULL,
    [Answer]                INT           NULL,
    [CheckListProcessTXNID] INT           NULL);


GO

