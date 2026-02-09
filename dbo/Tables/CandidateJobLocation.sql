CREATE TABLE [dbo].[CandidateJobLocation] (
    [CandidateJobLocationID]   INT              IDENTITY (1, 1) NOT NULL,
    [CandidateJobLocationName] NVARCHAR (250)   NULL,
    [IsActive]                 BIT              NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateJobLocation] PRIMARY KEY CLUSTERED ([CandidateJobLocationID] ASC) WITH (FILLFACTOR = 90)
);


GO

