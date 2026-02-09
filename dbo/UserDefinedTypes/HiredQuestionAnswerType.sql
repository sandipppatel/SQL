CREATE TYPE [dbo].[HiredQuestionAnswerType] AS TABLE (
    [HiredQuestionAnswerTxnID] INT           NULL,
    [HiredQuestionsMetaDataID] INT           NOT NULL,
    [Answer]                   VARCHAR (MAX) NULL);


GO

