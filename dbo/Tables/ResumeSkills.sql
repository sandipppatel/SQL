CREATE TABLE [dbo].[ResumeSkills] (
    [SkillsID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ResumeID]  INT              NOT NULL,
    [CompanyID] TINYINT          CONSTRAINT [DF_ResumeSkills_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ResumeSkills] PRIMARY KEY CLUSTERED ([SkillsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ResumeSkills_CandidateResume] FOREIGN KEY ([ResumeID]) REFERENCES [dbo].[CandidateResume] ([ResumeID])
);


GO

CREATE NONCLUSTERED INDEX [IX_ResumeSkills_ResumeID]
    ON [dbo].[ResumeSkills]([ResumeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

