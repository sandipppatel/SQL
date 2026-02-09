CREATE TABLE [dbo].[ClientMaster] (
    [ClientID]                         INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientName]                       VARCHAR (100)    NOT NULL,
    [CompanyID]                        TINYINT          CONSTRAINT [DF_ClientMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [Email]                            VARCHAR (255)    NULL,
    [Mobile]                           VARCHAR (20)     NULL,
    [Office]                           VARCHAR (20)     NULL,
    [Fax]                              VARCHAR (20)     NULL,
    [IsDisplayCareerPage]              BIT              CONSTRAINT [DF_ClientMaster_IsDisplayCareerPage] DEFAULT ((1)) NOT NULL,
    [IsActive]                         BIT              CONSTRAINT [DF_ClientMaster_IsActive] DEFAULT ((1)) NULL,
    [ClientAccountTypeID]              INT              NULL,
    [IsSubmissionConfirmationRequired] BIT              CONSTRAINT [DF__ClientMas__IsSub__2A6B46EF] DEFAULT ((1)) NOT NULL,
    [CoolingOffPeriod]                 INT              NULL,
    [DrugTestCheckUrl]                 VARCHAR (MAX)    NULL,
    [BackGroundCheckUrl]               VARCHAR (MAX)    NULL,
    [CreatedBy]                        INT              NULL,
    [CreatedDate]                      DATETIME         CONSTRAINT [DF__ClientMas__Creat__2B5F6B28] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                       INT              NULL,
    [ModifiedDate]                     DATETIME         NULL,
    [Weekend]                          VARCHAR (15)     NULL,
    [ShortName]                        VARCHAR (5)      NULL,
    [ClientPortalID]                   INT              NULL,
    [MSPMasterID]                      INT              NULL,
    [Category]                         VARCHAR (100)    NULL,
    [EntranceFile]                     VARBINARY (MAX)  NULL,
    [EntranceFileName]                 VARCHAR (300)    NULL,
    [EntranceFileType]                 VARCHAR (255)    NULL,
    [ClientTypeID]                     INT              NULL,
    [IsTwoStepEnableForUser]           BIT              CONSTRAINT [DF_ClientMaster_IsTwoStepEnableForUser] DEFAULT ((0)) NULL,
    [IndustryLevel]                    VARCHAR (200)    NULL,
    [PriorityCategoryID]               INT              NULL,
    [IsVisible]                        BIT              NULL,
    [ColorCode]                        VARCHAR (20)     NULL,
    [ParentClientID]                   INT              NULL,
    [AllowTraditionalStaffing]         BIT              NULL,
    [IsPilot]                          BIT              NULL,
    [EmployerManageMasterId]           INT              NULL,
    [ISSalaryVisible]                  BIT              NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    [IndustryTypeID]                   INT              NULL,
    [RegistrationSource]               VARCHAR (50)     NULL,
    CONSTRAINT [PK_ClientMaster] PRIMARY KEY CLUSTERED ([ClientID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [ClientMAster_MSPMaster_FK] FOREIGN KEY ([MSPMasterID]) REFERENCES [dbo].[MSPMaster] ([MSPMasterID]),
    CONSTRAINT [FK_clientMaster_ClientAccountType] FOREIGN KEY ([ClientAccountTypeID]) REFERENCES [dbo].[ClientAccountType] ([ClientAccountTypeID]),
    CONSTRAINT [FK_ClientMaster_ClientPortalMaster] FOREIGN KEY ([ClientPortalID]) REFERENCES [dbo].[ClientPortalMaster] ([ClientPortalID]),
    CONSTRAINT [FK_ClientMaster_ClientTypeMaster] FOREIGN KEY ([ClientTypeID]) REFERENCES [dbo].[ClientTypeMaster] ([ClientTypeID]),
    CONSTRAINT [FK_ClientMaster_EmployerManageMaster] FOREIGN KEY ([EmployerManageMasterId]) REFERENCES [dbo].[EmployerManageMaster] ([EmployerManageMasterId]),
    CONSTRAINT [FK_ClientMaster_MSPMaster] FOREIGN KEY ([MSPMasterID]) REFERENCES [dbo].[MSPMaster] ([MSPMasterID]),
    CONSTRAINT [FK_ClientMaster_PriorityCategoryMaster] FOREIGN KEY ([PriorityCategoryID]) REFERENCES [dbo].[PriorityCategoryMaster] ([PriorityCategoryID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_ClientMaster_ClientName]
    ON [dbo].[ClientMaster]([ClientID] ASC)
    INCLUDE([ClientName]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE FULLTEXT INDEX ON [dbo].[ClientMaster]
    ([ClientName] LANGUAGE 1033)
    KEY INDEX [PK_ClientMaster]
    ON [ClientMasterCatalog];


GO

