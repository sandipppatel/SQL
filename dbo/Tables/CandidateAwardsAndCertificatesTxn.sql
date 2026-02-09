CREATE TABLE [dbo].[CandidateAwardsAndCertificatesTxn] (
    [CandidateAwardsAndCertificatesTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                         INT              NOT NULL,
    [CertificateName]                     VARCHAR (1000)   NULL,
    [IssueDate]                           DATETIME         NULL,
    [CompanyID]                           INT              NOT NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateAwardsAndCertificatesTxn] PRIMARY KEY CLUSTERED ([CandidateAwardsAndCertificatesTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateAwardsAndCertificatesTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateID_CertificateName]
    ON [dbo].[CandidateAwardsAndCertificatesTxn]([CandidateID] ASC, [CertificateName] ASC) WITH (FILLFACTOR = 85);


GO

CREATE FULLTEXT INDEX ON [dbo].[CandidateAwardsAndCertificatesTxn]
    ([CertificateName] LANGUAGE 1033)
    KEY INDEX [PK_CandidateAwardsAndCertificatesTxn]
    ON [CandidateAwardsAndCertificatesTxnCatalog];


GO

