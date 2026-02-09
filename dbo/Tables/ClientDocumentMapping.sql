CREATE TABLE [dbo].[ClientDocumentMapping] (
    [ClientDocumentMappingID] INT              IDENTITY (1, 1) NOT NULL,
    [OldDocumentID]           INT              NULL,
    [NewDocumentID]           INT              NULL,
    [OldClientID]             INT              NULL,
    [NewClientID]             INT              NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_ClientDocumentMapping_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL
);


GO

