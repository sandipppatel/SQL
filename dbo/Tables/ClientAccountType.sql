CREATE TABLE [dbo].[ClientAccountType] (
    [ClientAccountTypeID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [Perfix]              VARCHAR (50)     NULL,
    [ClientAccountName]   VARCHAR (500)    NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_ClientAccountType_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientAccountType] PRIMARY KEY CLUSTERED ([ClientAccountTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

