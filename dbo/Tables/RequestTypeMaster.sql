CREATE TABLE [dbo].[RequestTypeMaster] (
    [RequestTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [RequestTypeText] VARCHAR (50)     NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequestTypeMaster] PRIMARY KEY CLUSTERED ([RequestTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

