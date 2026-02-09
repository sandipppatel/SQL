CREATE TABLE [dbo].[AIScoreActivity] (
    [AIScoreActivityID] INT      IDENTITY (1, 1) NOT NULL,
    [SchemeID]          INT      NULL,
    [Score]             INT      NULL,
    [IsActive]          BIT      NULL,
    [ActivationDate]    DATETIME NULL,
    [DeactivationDate]  DATETIME NULL,
    CONSTRAINT [PK__AIScoreA__49A5A66D72A248ED] PRIMARY KEY CLUSTERED ([AIScoreActivityID] ASC) WITH (FILLFACTOR = 90)
);


GO

