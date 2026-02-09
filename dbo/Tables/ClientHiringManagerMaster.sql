CREATE TABLE [dbo].[ClientHiringManagerMaster] (
    [ClientHiringManagerID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientHiringManagerName] VARCHAR (100)    NOT NULL,
    [ClientID]                INT              NOT NULL,
    [DepartmentID]            INT              NULL,
    [Email]                   VARCHAR (255)    NULL,
    [Phone]                   VARCHAR (15)     NULL,
    [Fax]                     VARCHAR (15)     NULL,
    [Extension]               VARCHAR (5)      NULL,
    [CreatedBy]               INT              NULL,
    [CreatedDate]             DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]              INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [Title]                   VARCHAR (100)    NULL,
    [IsActive]                BIT              CONSTRAINT [DF_ClientHiringManagerMaster_IsActive] DEFAULT ((0)) NOT NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_ClientHiringManagerMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkedInProfile]         VARCHAR (500)    NULL,
    [Password]                NVARCHAR (500)   NULL,
    [PasswordHashEncoded]     NVARCHAR (2048)  NULL,
    [Salt]                    VARBINARY (32)   NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    [EmailToManager]          INT              NULL,
    [CountryID]               INT              NULL,
    CONSTRAINT [PK_ClientHiringManagerMaster] PRIMARY KEY CLUSTERED ([ClientHiringManagerID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientHiringManagerMaster_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientHiringManagerMaster_DepartmentMaster] FOREIGN KEY ([DepartmentID]) REFERENCES [dbo].[DepartmentMaster] ([DepartmentID]),
    CONSTRAINT [FK_ClientHiringManagerMasterClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]) NOT FOR REPLICATION,
    CONSTRAINT [FK_ClientHiringManagerMasterDepartmentMaster] FOREIGN KEY ([DepartmentID]) REFERENCES [dbo].[DepartmentMaster] ([DepartmentID]) NOT FOR REPLICATION
);


GO

CREATE NONCLUSTERED INDEX [Ix_ClientHiringManagerMaster_ClientID]
    ON [dbo].[ClientHiringManagerMaster]([ClientID] ASC, [CompanyID] ASC)
    INCLUDE([ClientHiringManagerID], [ClientHiringManagerName], [DepartmentID], [Email], [Phone], [Fax], [Extension], [CreatedBy], [CreatedDate], [ModifiedBy], [ModifiedDate], [Title], [IsActive]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_ClientHiringManagerMaster_Email]
    ON [dbo].[ClientHiringManagerMaster]([Email] ASC)
    INCLUDE([ClientHiringManagerID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_ClientID_CompanyID]
    ON [dbo].[ClientHiringManagerMaster]([ClientID] ASC, [CompanyID] ASC)
    INCLUDE([ClientHiringManagerID], [ClientHiringManagerName], [DepartmentID], [Email], [Extension], [Title], [IsActive]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE FULLTEXT INDEX ON [dbo].[ClientHiringManagerMaster]
    ([ClientHiringManagerName] LANGUAGE 1033, [Email] LANGUAGE 1033)
    KEY INDEX [PK_ClientHiringManagerMaster]
    ON [ftCatalog];


GO

