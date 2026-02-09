CREATE TABLE [dbo].[KCandExcelData] (
    [Last Name]       NVARCHAR (255)   NULL,
    [First Name]      NVARCHAR (255)   NULL,
    [Middle Name]     NVARCHAR (255)   NULL,
    [Mobile Phone]    NVARCHAR (255)   NULL,
    [Personal Email]  NVARCHAR (255)   NULL,
    [Work Phone]      NVARCHAR (255)   NULL,
    [Work Email]      NVARCHAR (255)   NULL,
    [LinkedIn]        NVARCHAR (255)   NULL,
    [Job Title]       NVARCHAR (255)   NULL,
    [Person City]     NVARCHAR (255)   NULL,
    [Person State]    NVARCHAR (255)   NULL,
    [Person Zip Code] FLOAT (53)       NULL,
    [Country]         NVARCHAR (255)   NULL,
    [indexx]          INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO

CREATE NONCLUSTERED INDEX [IX_KCandExcelData_indexx]
    ON [dbo].[KCandExcelData]([indexx] ASC)
    INCLUDE([Last Name], [First Name], [Mobile Phone], [Personal Email], [Work Phone], [Work Email], [LinkedIn], [Job Title], [Person City], [Person State], [Person Zip Code], [Country]) WITH (FILLFACTOR = 90);


GO

