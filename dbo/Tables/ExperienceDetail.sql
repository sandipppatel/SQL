CREATE TABLE [dbo].[ExperienceDetail] (
    [ExperienceDetailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [TotalYears]         NUMERIC (5, 2)   NULL,
    [USExperience]       NUMERIC (5, 2)   NULL,
    [Notes]              VARCHAR (MAX)    NULL,
    [ExperiencesID]      INT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_ExperienceDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExperienceDetail] PRIMARY KEY CLUSTERED ([ExperienceDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ExperienceDetail_ResumeExperiences] FOREIGN KEY ([ExperiencesID]) REFERENCES [dbo].[ResumeExperiences] ([ExperiencesID])
);


GO

CREATE NONCLUSTERED INDEX [IX_ExperienceDetail_ExperiencesID]
    ON [dbo].[ExperienceDetail]([ExperiencesID] ASC)
    INCLUDE([TotalYears]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

