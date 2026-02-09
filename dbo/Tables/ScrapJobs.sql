CREATE TABLE [dbo].[ScrapJobs] (
    [ScrapJobsID]     INT              IDENTITY (1, 1) NOT NULL,
    [Client]          VARCHAR (250)    NOT NULL,
    [JobTitle]        VARCHAR (250)    NOT NULL,
    [ScrapJobsDate]   DATETIME         NULL,
    [Location]        VARCHAR (105)    NULL,
    [Href]            VARCHAR (255)    NULL,
    [JobDescription]  VARCHAR (MAX)    NULL,
    [OtherDetails]    VARCHAR (4000)   NULL,
    [Functions]       VARCHAR (100)    NULL,
    [JobID]           VARCHAR (100)    NULL,
    [JobCollectionID] INT              NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ScrapJobs] PRIMARY KEY CLUSTERED ([ScrapJobsID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

