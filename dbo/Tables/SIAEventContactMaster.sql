CREATE TABLE [dbo].[SIAEventContactMaster] (
    [SIAEventContactMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]               VARCHAR (100)    NOT NULL,
    [LastName]                VARCHAR (100)    NULL,
    [Email]                   VARCHAR (255)    NOT NULL,
    [Mobile]                  VARCHAR (50)     NULL,
    [SIAEventMoreAbout]       VARCHAR (500)    NULL,
    [CreatedDate]             DATETIME         NULL,
    [ModifiedDate]            DATETIME         NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SIAEventContactMaster] PRIMARY KEY CLUSTERED ([SIAEventContactMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

