CREATE TABLE [dbo].[ZipcodeAddTXnHistory] (
    [ZipcodeAddTXnHistoryID] INT              IDENTITY (1, 1) NOT NULL,
    [ZipcodeID]              INT              NULL,
    [CreatedBy]              INT              NULL,
    [CreatedDate]            DATETIME         NULL,
    [ModifiedBy]             INT              NULL,
    [ModifiedDate]           DATETIME         NULL,
    [Source]                 NVARCHAR (50)    NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ZipcodeAddTXnHistory] PRIMARY KEY CLUSTERED ([ZipcodeAddTXnHistoryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

