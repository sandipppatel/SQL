CREATE TABLE [dbo].[LoginToken] (
    [Token]          UNIQUEIDENTIFIER DEFAULT (newid()) NOT NULL,
    [TableName]      VARCHAR (200)    NOT NULL,
    [CreatedDate]    DATETIME         DEFAULT (getdate()) NOT NULL,
    [ExpiryDate]     DATETIME         NULL,
    [FromPlatformId] INT              NOT NULL,
    [ToPlatformId]   INT              NOT NULL,
    [IdentityKey]    VARCHAR (512)    NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([Token] ASC) WITH (FILLFACTOR = 90)
);


GO

