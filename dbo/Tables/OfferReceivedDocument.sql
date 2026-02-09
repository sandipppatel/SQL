CREATE TABLE [dbo].[OfferReceivedDocument] (
    [OfferReceivedDocumentID]    INT              IDENTITY (1, 1) NOT NULL,
    [OfferReceivedInformationID] INT              NOT NULL,
    [AttachmentName]             VARCHAR (300)    NULL,
    [AttachedDocument]           VARBINARY (MAX)  NULL,
    [DocumentExtension]          VARCHAR (10)     NULL,
    [DocumentType]               VARCHAR (255)    NULL,
    [CreatedBy]                  INT              NULL,
    [CreatedDate]                DATETIME         NULL,
    [CompanyID]                  INT              NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferReceivedDocument] PRIMARY KEY CLUSTERED ([OfferReceivedDocumentID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([OfferReceivedInformationID]) REFERENCES [dbo].[OfferReceivedInformation] ([OfferReceivedInformationID])
);


GO

