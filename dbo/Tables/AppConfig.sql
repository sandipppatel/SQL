CREATE TABLE [dbo].[AppConfig] (
    [KeyID]       INT              IDENTITY (1, 1) NOT NULL,
    [KeyText]     VARCHAR (50)     NULL,
    [KeyValue]    VARCHAR (1000)   NULL,
    [CompanyID]   TINYINT          NOT NULL,
    [Description] VARCHAR (1000)   NULL,
    [ClientID]    INT              NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AppConfig] PRIMARY KEY CLUSTERED ([KeyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

