CREATE TABLE [dbo].[ClientReferralDocumentTxn] (
    [ClientReferralDocumentID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientReferralTxnId]      INT              NULL,
    [IsActive]                 BIT              NULL,
    [CreatedBy]                INT              NULL,
    [CreatedDate]              DATETIME         NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [FileName]                 VARCHAR (100)    NULL,
    [FileContent]              VARBINARY (MAX)  NULL,
    [FileType]                 VARCHAR (200)    NULL,
    [FileExtention]            VARCHAR (50)     NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ClientReferralDocumentID] ASC) WITH (FILLFACTOR = 90)
);


GO

