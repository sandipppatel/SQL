CREATE TABLE [dbo].[CandidateEngagement] (
    [CandidateEngagementID]        INT              IDENTITY (1, 1) NOT NULL,
    [CandidateEngagementProgramID] INT              NOT NULL,
    [EngagementTypeID]             INT              NOT NULL,
    [EngagementStatusID]           INT              NOT NULL,
    [JobIndustryID]                INT              NULL,
    [JobTitleID]                   INT              NULL,
    [ZIPCodeID]                    INT              NULL,
    [IsActive]                     BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                    INT              NOT NULL,
    [CreatedDate]                  DATETIME         NOT NULL,
    [ModifiedBy]                   INT              NULL,
    [ModifiedDate]                 DATETIME         NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEngagement] PRIMARY KEY CLUSTERED ([CandidateEngagementID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateEngagement_CandidateEngagementProgram] FOREIGN KEY ([CandidateEngagementProgramID]) REFERENCES [dbo].[CandidateEngagementProgram] ([CandidateEngagementProgramID]),
    CONSTRAINT [FK_CandidateEngagement_EngagementStatusMaster] FOREIGN KEY ([EngagementStatusID]) REFERENCES [dbo].[EngagementStatusMaster] ([EngagementStatusID]),
    CONSTRAINT [FK_CandidateEngagement_EngagementTypeMaster] FOREIGN KEY ([EngagementTypeID]) REFERENCES [dbo].[EngagementTypeMaster] ([EngagementTypeID])
);


GO

