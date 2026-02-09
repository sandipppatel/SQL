CREATE TYPE [dbo].[RequirementQuestionAnswerType] AS TABLE (
    [RequirementQuestionAnswerTxnID] INT            NULL,
    [RequirementQuestionsMetaDataID] INT            NOT NULL,
    [Answer]                         VARCHAR (1000) NULL);


GO

