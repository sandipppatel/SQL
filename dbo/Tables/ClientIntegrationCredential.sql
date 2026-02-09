CREATE TABLE [dbo].[ClientIntegrationCredential] (
    [ClientIntegrationCredentialID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                      INT              NOT NULL,
    [Url]                           VARCHAR (255)    NOT NULL,
    [UserName]                      VARCHAR (100)    NULL,
    [Password]                      VARCHAR (250)    NULL,
    [ApiKey]                        NVARCHAR (250)   NULL,
    [ApiSecret]                     NVARCHAR (250)   NULL,
    [IsActive]                      BIT              CONSTRAINT [DF_ClientIntegrationCredential_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientIntegrationCredential] PRIMARY KEY CLUSTERED ([ClientIntegrationCredentialID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientIntegrationCredential_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

