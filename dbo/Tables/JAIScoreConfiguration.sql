CREATE TABLE [dbo].[JAIScoreConfiguration] (
    [JAIScoreConfigurationID] INT              IDENTITY (1, 1) NOT NULL,
    [AIJobMatchingScore]      DECIMAL (5, 2)   NULL,
    [PositiveAutismKeywords]  DECIMAL (5, 2)   NULL,
    [NegativeAutismKeywords]  DECIMAL (5, 2)   NULL,
    [ManualScore]             DECIMAL (5, 2)   NULL,
    [CreatedDate]             DATETIME         NULL,
    [CreatedBy]               INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [ModifiedBy]              INT              NULL,
    [IsActive]                BIT              NULL,
    [Comment]                 VARCHAR (500)    NULL,
    [IsCheckpoint]            BIT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JAIScoreConfiguration] PRIMARY KEY CLUSTERED ([JAIScoreConfigurationID] ASC) WITH (FILLFACTOR = 90)
);


GO

