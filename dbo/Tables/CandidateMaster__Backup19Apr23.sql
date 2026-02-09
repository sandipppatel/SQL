CREATE TABLE [dbo].[CandidateMaster__Backup19Apr23] (
    [ID]            INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]   INT              NULL,
    [PlainSSN]      VARCHAR (1000)   NULL,
    [PlainPassword] VARCHAR (1000)   NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL
);


GO

