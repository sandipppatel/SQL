CREATE TABLE [dbo].[OnBoardingConfiguration] (
    [ConfigurationId] TINYINT          IDENTITY (1, 1) NOT NULL,
    [Email]           VARCHAR (100)    NULL,
    [AccountId]       VARCHAR (500)    NULL,
    [APIAccountId]    VARCHAR (500)    NULL,
    [ClientId]        VARCHAR (500)    NULL,
    [APIUsername]     VARCHAR (500)    NULL,
    [Privatekey]      VARCHAR (MAX)    NULL,
    [Publickey]       VARCHAR (MAX)    NULL,
    [IsSandbox]       BIT              CONSTRAINT [DF_OnBoardingConfiguration_IsSandbox] DEFAULT ((0)) NOT NULL,
    [ReturnURL]       VARCHAR (100)    NULL,
    [OuthBasePath]    VARCHAR (100)    NULL,
    [HostName]        VARCHAR (100)    NULL,
    [HostURL]         VARCHAR (100)    NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnBoardingConfiguration] PRIMARY KEY CLUSTERED ([ConfigurationId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'This is the Integration Key', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OnBoardingConfiguration', @level2type = N'COLUMN', @level2name = N'ClientId';


GO

