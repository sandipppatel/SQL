CREATE TABLE [dbo].[ImportCandidatesFromExcel] (
    [index]           BIGINT           NULL,
    [Last Name]       VARCHAR (MAX)    NULL,
    [First Name]      VARCHAR (MAX)    NULL,
    [Middle Name]     VARCHAR (MAX)    NULL,
    [Mobile Phone]    VARCHAR (MAX)    NULL,
    [Personal Email]  VARCHAR (MAX)    NULL,
    [Work Phone]      VARCHAR (MAX)    NULL,
    [Work Email]      VARCHAR (MAX)    NULL,
    [LinkedIn]        VARCHAR (MAX)    NULL,
    [Job Title]       VARCHAR (MAX)    NULL,
    [Person City]     VARCHAR (MAX)    NULL,
    [Person State]    VARCHAR (MAX)    NULL,
    [Person Zip Code] VARCHAR (MAX)    NULL,
    [Country]         VARCHAR (MAX)    NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO

