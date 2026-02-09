CREATE TYPE [dbo].[TT_SC_CandidatePastEmploymentType] AS TABLE (
    [EmployerName]                       VARCHAR (500)  NULL,
    [StartDate]                          DATETIME       NULL,
    [EndDate]                            DATETIME       NULL,
    [Comments]                           VARCHAR (1000) NULL,
    [Location]                           VARCHAR (500)  NULL,
    [JobTitle]                           VARCHAR (500)  NULL,
    [CandidatePastEmploymentDescription] VARCHAR (MAX)  NULL,
    [IsCurrentlyWorkingHere]             BIT            NULL);


GO

