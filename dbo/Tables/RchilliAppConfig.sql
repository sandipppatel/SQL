CREATE TABLE [dbo].[RchilliAppConfig] (
    [RchiliKeyID]     INT              IDENTITY (1, 1) NOT NULL,
    [RchilliKeyText]  VARCHAR (50)     NULL,
    [RchilliKeyValue] VARCHAR (200)    NULL,
    [CompanyID]       TINYINT          NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RchilliAppConfig] PRIMARY KEY CLUSTERED ([RchiliKeyID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90)
);


GO

