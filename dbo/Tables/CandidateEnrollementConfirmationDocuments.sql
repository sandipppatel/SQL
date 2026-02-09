CREATE TABLE [dbo].[CandidateEnrollementConfirmationDocuments] (
    [CandidateEnrollementConfirmationDocumentID] INT              IDENTITY (1, 1) NOT NULL,
    [FileDocument]                               VARBINARY (MAX)  NOT NULL,
    [FileType]                                   VARCHAR (255)    NOT NULL,
    [FileExtension]                              VARCHAR (10)     NOT NULL,
    [FileName]                                   VARCHAR (300)    NOT NULL,
    [CandidateID]                                INT              NOT NULL,
    [SelectionID]                                INT              NOT NULL,
    [CreatedDate]                                DATETIME         CONSTRAINT [DF_CandidateEnrollementConfirmationDocuments_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [Year]                                       INT              NULL,
    [LinkID]                                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEnrollementConfirmationDocument] PRIMARY KEY CLUSTERED ([CandidateEnrollementConfirmationDocumentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

