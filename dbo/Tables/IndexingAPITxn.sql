CREATE TABLE [dbo].[IndexingAPITxn] (
    [IndexingAPITxnID] INT              IDENTITY (1, 1) NOT NULL,
    [Request]          VARCHAR (2000)   NULL,
    [Response]         VARCHAR (2000)   NULL,
    [Code]             VARCHAR (50)     NULL,
    [RequirementID]    INT              NULL,
    [CreatedBy]        INT              NULL,
    [CreatedDate]      DATETIME         CONSTRAINT [DF_IndexingAPITxn_CreatedDate] DEFAULT (getdate()) NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    [ApiUrl]           VARCHAR (1000)   NULL,
    CONSTRAINT [PK_IndexingAPITxn] PRIMARY KEY CLUSTERED ([IndexingAPITxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

