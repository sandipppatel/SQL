CREATE TABLE [dbo].[ExperienceJobTitle] (
    [ExperienceJobTitleID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [JobTitleID]           INT              NOT NULL,
    [ExperienceDetailID]   INT              NOT NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_ExperienceJobTitle_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExperienceJobTitle_1] PRIMARY KEY CLUSTERED ([ExperienceJobTitleID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ExperienceJobTitle_ExperienceDetail] FOREIGN KEY ([ExperienceDetailID]) REFERENCES [dbo].[ExperienceDetail] ([ExperienceDetailID]),
    CONSTRAINT [FK_ExperienceJobTitle_JobTitleMaster] FOREIGN KEY ([JobTitleID]) REFERENCES [dbo].[JobTitleMaster] ([JobTitleID])
);


GO

CREATE NONCLUSTERED INDEX [IX_ExperienceJobTitle_ExperienceDetailID]
    ON [dbo].[ExperienceJobTitle]([ExperienceDetailID] ASC)
    INCLUDE([JobTitleID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_ExperienceJobTitle_JobTitleID]
    ON [dbo].[ExperienceJobTitle]([JobTitleID] ASC)
    INCLUDE([ExperienceDetailID]) WITH (FILLFACTOR = 85);


GO

