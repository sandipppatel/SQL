CREATE TABLE [dbo].[ScoreCardCalculation] (
    [ScoreCardCalculationID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ScoreCardCategoryID]    INT              NOT NULL,
    [SCCalculation]          VARCHAR (MAX)    CONSTRAINT [DF_ScoreCardCalculation_SCCalculation] DEFAULT ('NA') NOT NULL,
    [SCGoals]                NUMERIC (5, 2)   NOT NULL,
    [SCPoints]               NUMERIC (5, 2)   CONSTRAINT [DF_ScoreCardCalculation_SCGoals] DEFAULT ((0.00)) NOT NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_ScoreCardCalculation_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ScoreCardCalculation] PRIMARY KEY CLUSTERED ([ScoreCardCalculationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ScoreCardCalculation_ScoreCardCategory] FOREIGN KEY ([ScoreCardCategoryID]) REFERENCES [dbo].[ScoreCardCategory] ([ScoreCardCategoryID])
);


GO

