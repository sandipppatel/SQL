CREATE TABLE [dbo].[UserMaster] (
    [UserID]                INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserEmail]             VARCHAR (255)    NOT NULL,
    [Password]              NVARCHAR (100)   NOT NULL,
    [OfficeLocation]        VARCHAR (50)     NULL,
    [RoleID]                INT              NOT NULL,
    [IsActive]              BIT              CONSTRAINT [DF_UserMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [IsRemote]              BIT              CONSTRAINT [DF_UserMaster_IsRemote] DEFAULT ((0)) NOT NULL,
    [DisplayUserName]       VARCHAR (100)    NULL,
    [WorkPhone]             VARCHAR (25)     NULL,
    [Extension]             VARCHAR (5)      NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_UserMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsCallScriptEnabled]   BIT              DEFAULT ((0)) NOT NULL,
    [LocationID]            TINYINT          NOT NULL,
    [CellPhone]             VARCHAR (25)     NULL,
    [LinkedInProfileUrl]    VARCHAR (500)    NULL,
    [IsTwoStepEnable]       BIT              CONSTRAINT [DF_UserMaster_UserMaster
IsTwoStepEnable] DEFAULT ((0)) NULL,
    [PasswordHashEncoded]   NVARCHAR (2048)  NULL,
    [Salt]                  VARBINARY (32)   NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [CityId]                INT              NULL,
    [StateID]               INT              NULL,
    [CreatedDate]           DATETIME         NULL,
    [ModifiedDate]          DATETIME         NULL,
    [PositionGroupMasterID] INT              NULL,
    [JobTitleID]            INT              NULL,
    [CountryID]             INT              NULL,
    [IsInternal]            BIT              NULL,
    [RegistrationSource]    VARCHAR (50)     NULL,
    [SupportProviderID]     INT              NULL,
    [LinkedInProfile]       VARCHAR (500)    NULL,
    CONSTRAINT [PK_UserMaster] PRIMARY KEY CLUSTERED ([UserID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserMaster_LocationMaster] FOREIGN KEY ([LocationID]) REFERENCES [dbo].[LocationMaster] ([LocationId]),
    CONSTRAINT [FK_UserMaster_RoleMaster] FOREIGN KEY ([RoleID]) REFERENCES [dbo].[RoleMaster] ([RoleID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RoleID_IsActive]
    ON [dbo].[UserMaster]([RoleID] ASC, [IsActive] ASC)
    INCLUDE([UserID], [DisplayUserName]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_IsActive]
    ON [dbo].[UserMaster]([IsActive] ASC)
    INCLUDE([UserID], [RoleID], [DisplayUserName], [UserEmail], [CompanyID]) WITH (FILLFACTOR = 90);


GO

CREATE FULLTEXT INDEX ON [dbo].[UserMaster]
    ([UserEmail] LANGUAGE 1033, [DisplayUserName] LANGUAGE 1033, [WorkPhone] LANGUAGE 1033, [Extension] LANGUAGE 1033)
    KEY INDEX [PK_UserMaster]
    ON [UserMasterCatalog];


GO

