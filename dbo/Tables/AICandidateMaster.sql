CREATE TABLE [dbo].[AICandidateMaster] (
    [CandidateID] INT              NOT NULL,
    [Name]        VARCHAR (100)    NULL,
    [Email]       VARCHAR (255)    NULL,
    [phone]       VARCHAR (15)     NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

