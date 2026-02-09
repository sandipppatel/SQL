CREATE TABLE [dbo].[CandidateLanguageFluency] (
    [CandidateLanguageFluencyID] INT              IDENTITY (1, 1) NOT NULL,
    [IsSpeakOtherLanguage]       BIT              NOT NULL,
    [listOfLanguages]            VARCHAR (500)    NULL,
    [CandidateID]                INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateLanguageFluency] PRIMARY KEY CLUSTERED ([CandidateLanguageFluencyID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateMaster_CandidateLanguageFluency] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

