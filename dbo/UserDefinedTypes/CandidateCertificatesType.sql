CREATE TYPE [dbo].[CandidateCertificatesType] AS TABLE (
    [ID]              INT            IDENTITY (1, 1) NOT NULL,
    [CertificateName] VARCHAR (1000) NULL,
    [InstituteName]   VARCHAR (255)  NULL,
    [IssueDate]       VARCHAR (50)   NULL);


GO

