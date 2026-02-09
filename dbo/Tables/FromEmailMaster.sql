CREATE TABLE [dbo].[FromEmailMaster] (
    [FromEmailID]         INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [Email]               VARCHAR (255)    NOT NULL,
    [UserName]            VARCHAR (250)    NULL,
    [Password]            VARCHAR (255)    NULL,
    [CompanyServerID]     INT              NOT NULL,
    [IsActive]            BIT              CONSTRAINT [DF__FromEmail__IsAct__6521F869] DEFAULT ((1)) NOT NULL,
    [UserID]              INT              NULL,
    [ClientAccountTypeID] INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_FromEmailMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsClientEmail]       BIT              DEFAULT ((0)) NOT NULL,
    [PWDText]             VARCHAR (250)    NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [PasswordHashEncoded] NVARCHAR (4000)  NULL,
    [Salt]                VARBINARY (32)   NULL,
    [IsPersonalEmail]     BIT              NULL,
    CONSTRAINT [PK__FromEmailMaster__62458BBE] PRIMARY KEY CLUSTERED ([FromEmailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__FromEmail__Serve__642DD430] FOREIGN KEY ([CompanyServerID]) REFERENCES [dbo].[CompanyServerMaster] ([CompanyServerID]) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT [FK_FromEmailMaster_ClientAccountTypeID] FOREIGN KEY ([ClientAccountTypeID]) REFERENCES [dbo].[ClientAccountType] ([ClientAccountTypeID]),
    CONSTRAINT [FK_FromEmailMaster_UserID] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

