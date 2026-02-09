CREATE TABLE [dbo].[CandidateSSN] (
    [ID]          INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID] INT              NULL,
    [PlainText]   VARCHAR (1000)   NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL
);


GO

