CREATE TABLE [dbo].[CandidateExperienceLevel] (
    [CandidateExperienceLevelID] INT            IDENTITY (1, 1) NOT NULL,
    [CandidateID]                INT            NOT NULL,
    [ExperienceID]               INT            NOT NULL,
    [CreatedDate]                DATETIME       NOT NULL,
    [CreatedBy]                  NVARCHAR (100) NULL,
    [ModifiedDate]               DATETIME       NULL,
    [ModifiedBy]                 NVARCHAR (100) NULL,
    CONSTRAINT [PK_CandidateExperienceLevel] PRIMARY KEY CLUSTERED ([CandidateExperienceLevelID] ASC),
    CONSTRAINT [FK_CandidateExperienceLevel_Candidate] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateExperienceLevel_Experience] FOREIGN KEY ([ExperienceID]) REFERENCES [dbo].[ExperienceLevelMaster] ([ExperienceID])
);


GO

