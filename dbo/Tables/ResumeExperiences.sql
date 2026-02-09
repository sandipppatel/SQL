CREATE TABLE [dbo].[ResumeExperiences] (
    [ExperiencesID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ResumeID]      INT              NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_ResumeExperiences_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ResumeExperiences] PRIMARY KEY CLUSTERED ([ExperiencesID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ResumeExperiences_ResumeExperiences] FOREIGN KEY ([ResumeID]) REFERENCES [dbo].[CandidateResume] ([ResumeID])
);


GO

CREATE NONCLUSTERED INDEX [IX_ResumeExperiences_ResumeID]
    ON [dbo].[ResumeExperiences]([ResumeID] ASC)
    INCLUDE([ExperiencesID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

