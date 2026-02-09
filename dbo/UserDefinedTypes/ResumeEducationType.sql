CREATE TYPE [dbo].[ResumeEducationType] AS TABLE (
    [ID]              INT            NULL,
    [DegreeType]      NVARCHAR (255) NULL,
    [Specialization]  NVARCHAR (MAX) NULL,
    [InstitutionName] NVARCHAR (255) NULL,
    [PassingYear]     DATETIME       NULL,
    [IsGraduate]      BIT            NULL,
    [StartDate]       DATETIME       NULL);


GO

