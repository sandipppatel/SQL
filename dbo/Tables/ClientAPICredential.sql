CREATE TABLE [dbo].[ClientAPICredential] (
    [ClientAPICredentialID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]              INT              NOT NULL,
    [ClientKey]             NVARCHAR (250)   NOT NULL,
    [ClientSecret]          NVARCHAR (250)   NOT NULL,
    [EnableLearnMoreEdit]   BIT              CONSTRAINT [DF_ClientAPICredential_EnableLearnMore] DEFAULT ((1)) NOT NULL,
    [IsActive]              BIT              CONSTRAINT [DF_ClientAPICredential_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientAPICredential] PRIMARY KEY CLUSTERED ([ClientAPICredentialID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientAPICredential_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

