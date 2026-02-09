CREATE TABLE [dbo].[CaseManagementLoginToken] (
    [Token]          UNIQUEIDENTIFIER NOT NULL,
    [TableName]      VARCHAR (200)    NOT NULL,
    [CreatedDate]    DATETIME         NOT NULL,
    [ExpiryDate]     DATETIME         NULL,
    [FromPlatformId] INT              NOT NULL,
    [ToPlatformId]   INT              NOT NULL,
    [IdentityKey]    VARCHAR (512)    NOT NULL,
    PRIMARY KEY CLUSTERED ([Token] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

