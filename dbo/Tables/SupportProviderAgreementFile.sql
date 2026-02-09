CREATE TABLE [dbo].[SupportProviderAgreementFile] (
    [SupportProviderAgreementFileID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderID]              INT              NOT NULL,
    [AttachmentName]                 VARCHAR (300)    NULL,
    [AttachedDocument]               VARBINARY (MAX)  NULL,
    [DocumentExtension]              VARCHAR (10)     NULL,
    [DocumentType]                   VARCHAR (255)    NULL,
    [CreatedModifiedDate]            DATETIME         NULL,
    [TermsAndCondsFileVersionID]     INT              NULL,
    [CountryID]                      INT              NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderAgreementFile] PRIMARY KEY CLUSTERED ([SupportProviderAgreementFileID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON)
);


GO

