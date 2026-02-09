CREATE TABLE [dbo].[CandidateOtherDocument] (
    [CandidateOtherDocumentID]    INT              IDENTITY (1, 1) NOT NULL,
    [CandidateCareerAspirationID] INT              NOT NULL,
    [DocumentName]                VARCHAR (100)    NULL,
    [DocumentContent]             VARBINARY (MAX)  NULL,
    [DocumentExtention]           VARCHAR (50)     NULL,
    [DocumentType]                VARCHAR (255)    NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateOtherDocument] PRIMARY KEY CLUSTERED ([CandidateOtherDocumentID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateOtherDocument_CandidateCareerAspiration] FOREIGN KEY ([CandidateCareerAspirationID]) REFERENCES [dbo].[CandidateCareerAspiration] ([CandidateCareerAspirationID])
);


GO

