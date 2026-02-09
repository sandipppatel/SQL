CREATE TABLE [dbo].[RequirementMaster] (
    [RequirementID]                 INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementCode]               VARCHAR (150)    NOT NULL,
    [JobTitleID]                    INT              NULL,
    [JobTypeID]                     INT              NOT NULL,
    [ClientID]                      INT              NOT NULL,
    [CategoryID]                    INT              NOT NULL,
    [PositionsOpened]               INT              NULL,
    [Slots]                         INT              NULL,
    [RequirementOpenDate]           DATETIME         NULL,
    [RequirementCloseTentativeDate] DATETIME         NULL,
    [RequirementDuration]           VARCHAR (120)    NULL,
    [RequirementJobDescription]     VARCHAR (MAX)    NULL,
    [ActualRequirement]             VARCHAR (MAX)    NULL,
    [IsClientUpdated]               BIT              CONSTRAINT [DF_RequirementMaster_IsClientUpdated] DEFAULT ((0)) NULL,
    [IsDeleted]                     BIT              CONSTRAINT [DF_RequirementMaster_IsDeleted] DEFAULT ((0)) NULL,
    [IsRequirementOpenDateASAP]     BIT              CONSTRAINT [DF_RequirementMaster_IsRequirementOpenDateASAP] DEFAULT ((0)) NOT NULL,
    [SubjectLine]                   VARCHAR (255)    NULL,
    [CreatedBy]                     INT              NULL,
    [CreatedDate]                   DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [ClientJobCode]                 VARCHAR (100)    NULL,
    [DueDate]                       DATETIME         NULL,
    [IsRAR]                         BIT              CONSTRAINT [DF_RequirementMaster_IsRAR] DEFAULT ((0)) NOT NULL,
    [IsVetsRequirement]             BIT              CONSTRAINT [DF_RequirementMaster_IsVetsRequirement] DEFAULT ((0)) NOT NULL,
    [FLSAClassificationID]          INT              NULL,
    [IsUnescortedNuclearAccess]     BIT              NULL,
    [IsExportControlRequirement]    BIT              NULL,
    [IsHeroBridgeRequirement]       BIT              NULL,
    [CompanyID]                     TINYINT          CONSTRAINT [DF_RequirementMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsRemoteLocation]              BIT              CONSTRAINT [D_IsRemoteLocation_IsRemoteLocation] DEFAULT ((0)) NULL,
    [ClientJobTitle]                VARCHAR (205)    NULL,
    [IsJobPostInZipRecruiter]       BIT              NULL,
    [IsEmailToClientPartner]        BIT              NULL,
    [IsRequiredCFRCompliance]       BIT              NULL,
    [IsDOTPosition]                 BIT              NULL,
    [ReasonForDeclinationID]        INT              NULL,
    [DepartmentID]                  INT              NULL,
    [TimeSheetEntryID]              INT              NULL,
    [CostCenterNumber]              VARCHAR (100)    NULL,
    [TentativeDate]                 DATETIME         NULL,
    [IsNeurodiversity]              BIT              NULL,
    [ManagedBy]                     INT              NULL,
    [JobTypeTimeMasterId]           INT              NULL,
    [IsNationwide]                  BIT              NULL,
    [RecurringFrequency]            INT              NULL,
    [RemoteOptionTypeID]            INT              NULL,
    [IsGlobal]                      BIT              NULL,
    [Experience]                    VARCHAR (20)     NULL,
    [CountryID]                     INT              NULL,
    [IsDisplayOnRangamSite]         BIT              NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    [RequirementCloseStatusID]      INT              NULL,
    [SupportProviderID]             INT              NULL,
    CONSTRAINT [PK_RequirementMaster] PRIMARY KEY CLUSTERED ([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementMaster_CategoryMaster] FOREIGN KEY ([CategoryID]) REFERENCES [dbo].[CategoryMaster] ([CategoryID]),
    CONSTRAINT [FK_RequirementMaster_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_RequirementMaster_DepartmentMaster] FOREIGN KEY ([DepartmentID]) REFERENCES [dbo].[DepartmentMaster] ([DepartmentID]),
    CONSTRAINT [FK_RequirementMaster_JobTitleMaster] FOREIGN KEY ([JobTitleID]) REFERENCES [dbo].[JobTitleMaster] ([JobTitleID]),
    CONSTRAINT [FK_RequirementMaster_JobTypeMaster] FOREIGN KEY ([JobTypeID]) REFERENCES [dbo].[JobTypeMaster] ([JobTypeID]),
    CONSTRAINT [FK_RequirementMaster_ReasonForDeclinationMaster] FOREIGN KEY ([ReasonForDeclinationID]) REFERENCES [dbo].[ReasonForDeclinationMaster] ([ReasonForDeclinationID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_IsDisplayOnRangamSite]
    ON [dbo].[RequirementMaster]([IsDisplayOnRangamSite] ASC)
    INCLUDE([JobTitleID], [JobTypeID], [RequirementDuration], [RequirementJobDescription], [IsRemoteLocation]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementMaster_RequirementCode]
    ON [dbo].[RequirementMaster]([RequirementCode] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementMaster_CreatedDate_ClientID_CategoryID]
    ON [dbo].[RequirementMaster]([CreatedDate] ASC)
    INCLUDE([ClientID], [CategoryID]);


GO

CREATE NONCLUSTERED INDEX [Ix_IsRemoteLocation]
    ON [dbo].[RequirementMaster]([IsRemoteLocation] ASC)
    INCLUDE([RequirementID], [JobTitleID], [RequirementJobDescription], [CreatedDate]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementMaster_clientID]
    ON [dbo].[RequirementMaster]([ClientID] ASC, [CompanyID] ASC)
    INCLUDE([RequirementID], [JobTitleID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_ClientID]
    ON [dbo].[RequirementMaster]([ClientID] ASC)
    INCLUDE([RequirementID], [RequirementCode], [JobTitleID], [IsRemoteLocation], [CreatedDate], [DepartmentID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementMaster_ClientID_CountryId]
    ON [dbo].[RequirementMaster]([ClientID] ASC)
    INCLUDE([CategoryID], [PositionsOpened], [CreatedDate], [CountryID]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [Ix_ClientJobCode]
    ON [dbo].[RequirementMaster]([ClientJobCode] ASC) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementMaster_clientIDCompanyID]
    ON [dbo].[RequirementMaster]([ClientID] ASC, [CompanyID] ASC)
    INCLUDE([CategoryID], [CountryID]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_CompanyID]
    ON [dbo].[RequirementMaster]([CompanyID] ASC, [CategoryID] ASC)
    INCLUDE([RequirementID], [CreatedDate], [ModifiedDate], [ClientID], [RequirementCode]) WITH (FILLFACTOR = 85)
    ON [Index];


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementMaster_CreatedDate_CreatedBy]
    ON [dbo].[RequirementMaster]([CreatedDate] ASC)
    INCLUDE([PositionsOpened], [CreatedBy]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementMaster_CompanyID_CreatedDate]
    ON [dbo].[RequirementMaster]([CompanyID] ASC, [CreatedDate] ASC)
    INCLUDE([RequirementID], [ClientID], [PositionsOpened], [CountryID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementMaster_CreatedDate]
    ON [dbo].[RequirementMaster]([CreatedDate] ASC)
    INCLUDE([PositionsOpened]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_CompanyID_IsRemoteLocation]
    ON [dbo].[RequirementMaster]([CompanyID] ASC, [IsRemoteLocation] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementMaster_IsRAR]
    ON [dbo].[RequirementMaster]([IsRAR] ASC, [IsVetsRequirement] ASC)
    INCLUDE([RequirementID], [JobTitleID], [ClientID], [RequirementCloseTentativeDate], [CreatedDate], [ClientJobCode], [DueDate]) WITH (FILLFACTOR = 85)
    ON [Index];


GO

CREATE NONCLUSTERED INDEX [Ix_CountryID]
    ON [dbo].[RequirementMaster]([CountryID] ASC) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementMaster_JobTitleID]
    ON [dbo].[RequirementMaster]([JobTitleID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_DepartmentID]
    ON [dbo].[RequirementMaster]([DepartmentID] ASC) WITH (FILLFACTOR = 90);


GO

CREATE FULLTEXT INDEX ON [dbo].[RequirementMaster]
    ([RequirementCode] LANGUAGE 1033, [RequirementJobDescription] LANGUAGE 1033, [ActualRequirement] LANGUAGE 1033, [ClientJobCode] LANGUAGE 1033)
    KEY INDEX [PK_RequirementMaster]
    ON ([RequirementMasterCatalog], FILEGROUP [FG_SQLFullText]);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'RAR(Reasonable Accommodation Requested). This is for special needs – The Spectrum Careers', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'RequirementMaster', @level2type = N'COLUMN', @level2name = N'IsRAR';


GO

