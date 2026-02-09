CREATE TABLE [dbo].[AIScoreWeightage] (
    [AIScoreWeightageID] INT           IDENTITY (1, 1) NOT NULL,
    [SchemeID]           INT           NULL,
    [Parameters]         VARCHAR (100) NULL,
    [CreatedDate]        DATETIME      NULL,
    CONSTRAINT [PK__AIScoreW__D6B8B6C90827F689] PRIMARY KEY CLUSTERED ([AIScoreWeightageID] ASC) WITH (FILLFACTOR = 90)
);


GO

