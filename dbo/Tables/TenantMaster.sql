CREATE TABLE [dbo].[TenantMaster] (
    [TenantMasterID]         INT              IDENTITY (1, 1) NOT NULL,
    [SiteName]               NVARCHAR (128)   NOT NULL,
    [FolderName]             NVARCHAR (128)   NOT NULL,
    [Host]                   NVARCHAR (128)   NOT NULL,
    [Description]            NVARCHAR (512)   NOT NULL,
    [CompanyID]              INT              NOT NULL,
    [ClientID]               INT              NULL,
    [CountryID]              INT              NOT NULL,
    [CommunityClientID]      INT              CONSTRAINT [DF_TenantMaster_CommunityClientID] DEFAULT ((0)) NOT NULL,
    [PrimaryColor]           NVARCHAR (16)    NOT NULL,
    [SecondaryColor]         NVARCHAR (16)    NOT NULL,
    [IsActive]               BIT              CONSTRAINT [DF_TenantMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [IsAllRoleAccess]        BIT              NULL,
    [DomainDirectory]        NVARCHAR (128)   NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    [Platform]               INT              DEFAULT ((2)) NOT NULL,
    [ParentTenantMasterId]   INT              NULL,
    [StateId]                INT              NULL,
    [CaseManagementClientId] INT              CONSTRAINT [DF__TenantMas__CaseM__37000D50] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_TenantMaster] PRIMARY KEY CLUSTERED ([TenantMasterID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TenantMaster_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_TenantMaster_CountryMaster] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID])
);


GO

