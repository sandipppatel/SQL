CREATE TABLE [dbo].[BulkUploadProfileEtagTxn] (
    [BulkUploadProfileEtagTxnID] INT           IDENTITY (1, 1) NOT NULL,
    [ETagId]                     VARCHAR (250) NOT NULL,
    [UserID]                     INT           NOT NULL,
    [CreatedDate]                DATETIME      NOT NULL,
    [CompanyID]                  INT           NOT NULL,
    CONSTRAINT [PK_BulkUploadProfileEtagTxn] PRIMARY KEY CLUSTERED ([BulkUploadProfileEtagTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

