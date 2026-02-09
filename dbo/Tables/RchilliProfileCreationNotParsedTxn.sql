CREATE TABLE [dbo].[RchilliProfileCreationNotParsedTxn] (
    [RchilliPastCandidateNotParsedID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                     INT              NULL,
    [CreatedDate]                     DATETIME         NULL,
    [ParsedFrom]                      INT              NULL,
    [ProfileClickUsed]                INT              NULL,
    [CompanyID]                       TINYINT          NULL,
    [FileName]                        VARCHAR (250)    NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RchilliProfileCreationNotParsedTxn] PRIMARY KEY CLUSTERED ([RchilliPastCandidateNotParsedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

