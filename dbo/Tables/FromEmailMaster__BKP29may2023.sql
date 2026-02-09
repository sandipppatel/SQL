CREATE TABLE [dbo].[FromEmailMaster__BKP29may2023] (
    [FromEmailID]         INT              IDENTITY (1, 1) NOT NULL,
    [Email]               VARCHAR (255)    NOT NULL,
    [UserName]            VARCHAR (250)    NULL,
    [Password]            VARCHAR (255)    NULL,
    [CompanyServerID]     INT              NOT NULL,
    [IsActive]            BIT              NOT NULL,
    [UserID]              INT              NULL,
    [ClientAccountTypeID] INT              NOT NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [IsClientEmail]       BIT              NOT NULL,
    [PWDText]             VARCHAR (250)    NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

