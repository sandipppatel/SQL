CREATE TABLE [dbo].[jobswithscore] (
    [jobid]          FLOAT (53)       NULL,
    [client]         NVARCHAR (255)   NULL,
    [jobtitle]       NVARCHAR (255)   NULL,
    [source]         NVARCHAR (255)   NULL,
    [location]       NVARCHAR (255)   NULL,
    [jobdescription] NVARCHAR (MAX)   NULL,
    [Score]          FLOAT (53)       NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL
);


GO

