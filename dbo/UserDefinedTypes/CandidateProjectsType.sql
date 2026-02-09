CREATE TYPE [dbo].[CandidateProjectsType] AS TABLE (
    [ID]              INT            IDENTITY (1, 1) NOT NULL,
    [ProjectTitle]    VARCHAR (500)  NULL,
    [Description]     VARCHAR (1000) NULL,
    [ProjectDuration] VARCHAR (100)  NULL,
    [LinkofProject]   NVARCHAR (MAX) NULL);


GO

