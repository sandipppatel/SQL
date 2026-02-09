CREATE TABLE [dbo].[ImportCandidatesParsingLog] (
    [CandidateID]                  INT           NULL,
    [UserID]                       INT           NULL,
    [ParsingTime]                  DATETIME      NULL,
    [FileName]                     VARCHAR (MAX) NULL,
    [ImportCandidatesParsingLogID] INT           IDENTITY (1, 1) NOT NULL,
    [ParsedBy]                     VARCHAR (MAX) NULL
);


GO

