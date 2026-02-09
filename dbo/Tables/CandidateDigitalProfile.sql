CREATE TABLE [dbo].[CandidateDigitalProfile] (
    [CandidateDigitalProfileID]   INT              IDENTITY (1, 1) NOT NULL,
    [CandidateCareerAspirationID] INT              NOT NULL,
    [ProfileUrl]                  VARCHAR (100)    NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateDigitalProfile] PRIMARY KEY CLUSTERED ([CandidateDigitalProfileID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateDigitalProfile_CandidateMaster] FOREIGN KEY ([CandidateCareerAspirationID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

