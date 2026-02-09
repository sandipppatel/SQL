CREATE TABLE [dbo].[MediaCategoryMappingTxn] (
    [MediaCategoryTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [MediaCategoryID]    INT              NOT NULL,
    [MediaMasterID]      INT              NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MediaCategoryMappingTxn] PRIMARY KEY CLUSTERED ([MediaCategoryTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

