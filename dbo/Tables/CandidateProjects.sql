CREATE TABLE [dbo].[CandidateProjects] (
    [CandidateProjectID] INT            IDENTITY (1, 1) NOT NULL,
    [CandidateID]        INT            NULL,
    [ProjectTitle]       VARCHAR (500)  NULL,
    [Description]        VARCHAR (1000) NULL,
    [ProjectDuration]    VARCHAR (100)  NULL,
    [LinkofProject]      NVARCHAR (MAX) NULL,
    CONSTRAINT [PK__Candidat__0A863463E17E63F2] PRIMARY KEY CLUSTERED ([CandidateProjectID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK__Candidate__Candi__6531B895] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

