CREATE TABLE [dbo].[TalentPoolContactMaster] (
    [TalentPoolContactID] INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]           VARCHAR (50)     NULL,
    [LastName]            VARCHAR (50)     NULL,
    [Phone]               VARCHAR (50)     NULL,
    [Email]               VARCHAR (255)    NULL,
    [Password]            VARCHAR (250)    NULL,
    [CreatedDate]         DATETIME         NULL,
    [ModifiedDate]        DATETIME         NULL,
    [CompanyID]           TINYINT          NULL,
    [RoleID]              INT              NULL,
    [IsActive]            BIT              NOT NULL,
    [IsVerify]            BIT              NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [PWDText]             VARCHAR (250)    NULL,
    CONSTRAINT [PK_TalentPoolContactMaster] PRIMARY KEY CLUSTERED ([TalentPoolContactID] ASC) WITH (FILLFACTOR = 90)
);


GO

