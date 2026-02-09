CREATE TABLE [dbo].[AICandidateScore] (
    [AICandidateScoreID]  INT      IDENTITY (1, 1) NOT NULL,
    [ScoreID]             INT      NULL,
    [Technical_Skills]    INT      NULL,
    [Must_Have_Skills]    INT      NULL,
    [Nice_to_Have_Skills] INT      NULL,
    [Soft_Skills]         INT      NULL,
    [Industry_Match]      INT      NULL,
    [Job_Title_Match]     INT      NULL,
    [Company]             INT      NULL,
    [Certification]       INT      NULL,
    [Domain]              INT      NULL,
    [Education_Degree]    INT      NULL,
    [Education_Semantic]  INT      NULL,
    [Total]               INT      NULL,
    [IsActive]            BIT      NULL,
    [ActivationDate]      DATETIME NULL,
    [DeactivationDate]    DATETIME NULL,
    [CreatedDate]         DATETIME NULL,
    [ModefiedDate]        DATETIME NULL,
    CONSTRAINT [PK__AICandid__2F5D6B9FECF3903E] PRIMARY KEY CLUSTERED ([AICandidateScoreID] ASC) WITH (FILLFACTOR = 90)
);


GO

