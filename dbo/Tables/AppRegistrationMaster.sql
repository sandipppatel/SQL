CREATE TABLE [dbo].[AppRegistrationMaster] (
    [AppRegistrationID] INT           IDENTITY (1, 1) NOT NULL,
    [ClientID]          VARCHAR (100) NULL,
    [ClientSecret]      VARCHAR (200) NULL,
    [Scope]             VARCHAR (200) NULL,
    [TokenUrl]          VARCHAR (500) NULL,
    CONSTRAINT [PK_AppRegistrationMaster] PRIMARY KEY CLUSTERED ([AppRegistrationID] ASC) WITH (FILLFACTOR = 90)
);


GO

