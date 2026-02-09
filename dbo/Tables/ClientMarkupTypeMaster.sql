CREATE TABLE [dbo].[ClientMarkupTypeMaster] (
    [MarkupTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [MarkupTypeText] VARCHAR (50)     NULL,
    [CompanyID]      TINYINT          NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientMarkupTypeMaster] PRIMARY KEY CLUSTERED ([MarkupTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

