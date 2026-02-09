CREATE TABLE [dbo].[OnBoardingConfiguration_backup17Jun2023] (
    [ConfigurationId] TINYINT          IDENTITY (1, 1) NOT NULL,
    [Email]           VARCHAR (100)    NULL,
    [AccountId]       VARCHAR (500)    NULL,
    [APIAccountId]    VARCHAR (500)    NULL,
    [ClientId]        VARCHAR (500)    NULL,
    [APIUsername]     VARCHAR (500)    NULL,
    [Privatekey]      VARCHAR (MAX)    NULL,
    [Publickey]       VARCHAR (MAX)    NULL,
    [IsSandbox]       BIT              NOT NULL,
    [ReturnURL]       VARCHAR (100)    NULL,
    [OuthBasePath]    VARCHAR (100)    NULL,
    [HostName]        VARCHAR (100)    NULL,
    [HostURL]         VARCHAR (100)    NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO

