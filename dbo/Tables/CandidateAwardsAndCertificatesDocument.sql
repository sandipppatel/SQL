CREATE TABLE [dbo].[CandidateAwardsAndCertificatesDocument] (
    [CandidateAwardsAndCertificatesDocumentID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateAwardsAndCertificatesTxnID]      INT              NOT NULL,
    [FileDocument]                             VARBINARY (MAX)  NOT NULL,
    [FileType]                                 VARCHAR (255)    NOT NULL,
    [FileExtension]                            VARCHAR (10)     NOT NULL,
    [FileName]                                 VARCHAR (300)    NOT NULL,
    [LinkID]                                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateAwardsAndCertificatesDocument] PRIMARY KEY CLUSTERED ([CandidateAwardsAndCertificatesDocumentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateAwardsAndCertificatesDocument_CandidateAwardsAndCertificatesTxn] FOREIGN KEY ([CandidateAwardsAndCertificatesTxnID]) REFERENCES [dbo].[CandidateAwardsAndCertificatesTxn] ([CandidateAwardsAndCertificatesTxnID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateAwardsAndCertificatesTxnID]
    ON [dbo].[CandidateAwardsAndCertificatesDocument]([CandidateAwardsAndCertificatesTxnID] ASC) WITH (FILLFACTOR = 90);


GO

