CREATE TABLE [dbo].[OffBoardingChecklistAttachment] (
    [OffBoardChecklistAttachmentID] INT              IDENTITY (1, 1) NOT NULL,
    [OffBoardingChecklistTxnID]     INT              NULL,
    [AttachmentName]                VARCHAR (300)    NULL,
    [AttachedDocument]              VARBINARY (MAX)  NULL,
    [DocumentExtension]             VARCHAR (10)     NULL,
    [DocumentType]                  VARCHAR (255)    NULL,
    [IsKT]                          BIT              NULL,
    [CreatedModifiedDate]           DATETIME         NULL,
    [CompanyID]                     TINYINT          NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OffBoardingChecklistAttachment] PRIMARY KEY CLUSTERED ([OffBoardChecklistAttachmentID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90)
);


GO

