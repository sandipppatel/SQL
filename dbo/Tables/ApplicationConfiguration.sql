CREATE TABLE [dbo].[ApplicationConfiguration] (
    [AppConfigId]  INT              IDENTITY (1, 1) NOT NULL,
    [AppConString] VARCHAR (1000)   NOT NULL,
    [DataSource]   VARCHAR (100)    NOT NULL,
    [DataUsername] VARCHAR (100)    NOT NULL,
    [DataPassword] VARCHAR (1500)   NOT NULL,
    [DataCatalog]  VARCHAR (100)    NOT NULL,
    [DBAlias]      VARCHAR (50)     NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ApplicationConfiguration] PRIMARY KEY CLUSTERED ([AppConfigId] ASC) WITH (FILLFACTOR = 85)
);


GO

