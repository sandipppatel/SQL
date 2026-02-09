CREATE TABLE [dbo].[CandidateCareerAspiration] (
    [CandidateCareerAspirationID]    INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                    INT              NOT NULL,
    [CareerAspirationInFuture]       VARCHAR (100)    NULL,
    [IsCandidateDigitalProfileAdded] BIT              NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateCareerAspiration] PRIMARY KEY CLUSTERED ([CandidateCareerAspirationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateCareerAspiration_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

