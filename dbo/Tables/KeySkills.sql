CREATE TABLE [dbo].[KeySkills] (
    [KeySkillID]                   INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                  INT              NOT NULL,
    [Name]                         NVARCHAR (100)   NULL,
    [CurrentLocation]              NVARCHAR (255)   NULL,
    [LastAssignment]               NVARCHAR (500)   NULL,
    [TentativeEndofAssignmentDate] NVARCHAR (50)    NULL,
    [WorkAuthorizationStatus]      NVARCHAR (100)   NULL,
    [WorkhistorywithRangam]        NVARCHAR (255)   NULL,
    [OverallYearsofExperience]     NVARCHAR (55)    NULL,
    [SkillsSummary]                NVARCHAR (MAX)   NULL,
    [TravelPreference]             NVARCHAR (100)   NULL,
    [CompensationRange]            VARCHAR (100)    NULL,
    [TargetedRole]                 NVARCHAR (200)   NULL,
    [CurrentJobSearchStatus]       VARCHAR (100)    NULL,
    [Club]                         VARCHAR (200)    NULL,
    [PayRate]                      NVARCHAR (50)    NULL,
    [CreatedBy]                    INT              NULL,
    [UpdatedBy]                    INT              NULL,
    [CreatedDate]                  DATETIME         DEFAULT (getdate()) NOT NULL,
    [UpdatedDate]                  DATETIME         NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_KeySkills] PRIMARY KEY CLUSTERED ([KeySkillID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_KeySkills_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

