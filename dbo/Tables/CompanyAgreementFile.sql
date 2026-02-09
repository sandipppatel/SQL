CREATE TABLE [dbo].[CompanyAgreementFile] (
    [CompanyAgreementFileID]     INT              IDENTITY (1, 1) NOT NULL,
    [CompanyID]                  INT              NOT NULL,
    [AttachmentName]             VARCHAR (300)    NULL,
    [AttachedDocument]           VARBINARY (MAX)  NULL,
    [DocumentExtension]          VARCHAR (10)     NULL,
    [DocumentType]               VARCHAR (255)    NULL,
    [CreatedModifiedDate]        DATETIME         NULL,
    [TermsAndCondsFileVersionID] INT              NULL,
    [CountryID]                  INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyAgreementFile] PRIMARY KEY CLUSTERED ([CompanyAgreementFileID] ASC) WITH (FILLFACTOR = 90)
);


GO

