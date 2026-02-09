CREATE TYPE [dbo].[CandidateSubmittedResumeType] AS TABLE (
    [ResumeID]      INT             NULL,
    [FileName]      VARCHAR (300)   NULL,
    [FileContent]   VARBINARY (MAX) NULL,
    [FileExtension] VARCHAR (10)    NULL,
    [FileType]      VARCHAR (255)   NULL);


GO

