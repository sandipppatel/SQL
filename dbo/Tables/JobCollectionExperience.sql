CREATE TABLE [dbo].[JobCollectionExperience] (
    [JobCollectionExperienceID] INT              IDENTITY (1, 1) NOT NULL,
    [JobCollectionID]           INT              NULL,
    [MinExperience]             VARCHAR (10)     NULL,
    [MaxExperience]             VARCHAR (10)     NULL,
    [ExperienceSourceText]      VARCHAR (4000)   NULL,
    [SourceID]                  INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobCollectionExperience] PRIMARY KEY CLUSTERED ([JobCollectionExperienceID] ASC) WITH (FILLFACTOR = 90)
);


GO

