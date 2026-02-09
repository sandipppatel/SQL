CREATE TABLE [dbo].[AICandidateCertificates] (
    [AiCandidateCertificatesID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]               INT              NULL,
    [CertificateName]           VARCHAR (500)    NULL,
    [InstituteName]             VARCHAR (255)    NULL,
    [StartDate]                 VARCHAR (50)     NULL,
    [EndDate]                   VARCHAR (50)     NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([AiCandidateCertificatesID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

