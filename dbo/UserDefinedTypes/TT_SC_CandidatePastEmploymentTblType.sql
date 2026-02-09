CREATE TYPE [dbo].[TT_SC_CandidatePastEmploymentTblType] AS TABLE (
    [CandidateId]            INT           NULL,
    [StartDate]              DATETIME      NULL,
    [Company]                VARCHAR (500) NULL,
    [EndDate]                DATETIME      NULL,
    [JobTitle]               VARCHAR (500) NULL,
    [IsCurrentlyWorkingHere] BIT           NULL);


GO

