CREATE TABLE [dbo].[CandidateEngagementProgram] (
    [CandidateEngagementProgramID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                  INT              NOT NULL,
    [CompanyEngagementProgramID]   INT              NOT NULL,
    [EngagementProgramGroupID]     INT              NULL,
    [EngagementProgramCohortID]    INT              NULL,
    [CoachUserID]                  INT              NOT NULL,
    [IsActive]                     BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                    INT              NOT NULL,
    [CreatedDate]                  DATETIME         NOT NULL,
    [ModifiedBy]                   INT              NULL,
    [ModifiedDate]                 DATETIME         NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEngagementProgram] PRIMARY KEY CLUSTERED ([CandidateEngagementProgramID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateEngagementProgram_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateEngagementProgram_EngagementProgramCohort] FOREIGN KEY ([EngagementProgramCohortID]) REFERENCES [dbo].[EngagementProgramCohort] ([EngagementProgramCohortID]),
    CONSTRAINT [FK_CandidateEngagementProgram_EngagementProgramGroup] FOREIGN KEY ([EngagementProgramGroupID]) REFERENCES [dbo].[EngagementProgramGroup] ([EngagementProgramGroupID]),
    CONSTRAINT [FK_CandidateEngagementProgram_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

