CREATE TABLE [dbo].[FromEmailMasterBackUp] (
    [FromEmailID]         INT              IDENTITY (1, 1) NOT NULL,
    [Email]               VARCHAR (255)    NOT NULL,
    [UserName]            VARCHAR (250)    NULL,
    [Password]            VARCHAR (255)    NULL,
    [CompanyServerID]     INT              NOT NULL,
    [IsActive]            BIT              NOT NULL,
    [UserID]              INT              NULL,
    [ClientAccountTypeID] INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_FromEmailMasterBackUp_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

