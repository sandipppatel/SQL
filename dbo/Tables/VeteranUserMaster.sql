CREATE TABLE [dbo].[VeteranUserMaster] (
    [VeteranUserID]              INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]                     INT              NOT NULL,
    [FirstName]                  VARCHAR (50)     NOT NULL,
    [MiddleName]                 VARCHAR (50)     NOT NULL,
    [LastName]                   VARCHAR (50)     NOT NULL,
    [PreferredName]              VARCHAR (150)    NULL,
    [GenderID]                   INT              NULL,
    [HumanRaceID]                INT              NULL,
    [ServiceBranchID]            INT              NULL,
    [PresentStatusID]            INT              NULL,
    [ServiceDate]                VARCHAR (20)     NULL,
    [ServiceCompletingDate]      DATETIME         NULL,
    [OtherEmail]                 VARCHAR (150)    NULL,
    [CellPhone]                  VARCHAR (25)     NULL,
    [CreatedDate]                DATETIME         NOT NULL,
    [ModifiedBy]                 INT              NULL,
    [ModifiedDate]               DATETIME         NULL,
    [CareerStartID]              INT              NULL,
    [IsApprovedByCaseWorker]     BIT              CONSTRAINT [DF_VeteranUserMaster_IsApprovedByCaseWorker] DEFAULT ((0)) NOT NULL,
    [ConvictedID]                INT              NULL,
    [VeteranServiceMasterID]     INT              NULL,
    [HearAboutVQVeteranServices] VARCHAR (150)    NULL,
    [VeteranUniqueID]            VARCHAR (250)    NOT NULL,
    [SecurityClearanceID]        INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserMaster] PRIMARY KEY CLUSTERED ([VeteranUserID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserMaster_CareerStartMaster] FOREIGN KEY ([CareerStartID]) REFERENCES [dbo].[CareerStartMaster] ([CareerStartID]),
    CONSTRAINT [FK_VeteranUserMaster_GenderMaster] FOREIGN KEY ([GenderID]) REFERENCES [dbo].[GenderMaster] ([GenderID]),
    CONSTRAINT [FK_VeteranUserMaster_HumanRaceMaster] FOREIGN KEY ([HumanRaceID]) REFERENCES [dbo].[HumanRaceMaster] ([HumanRaceID]),
    CONSTRAINT [FK_VeteranUserMaster_PresentStatusMaster] FOREIGN KEY ([PresentStatusID]) REFERENCES [dbo].[PresentStatusMaster] ([PresentStatusID]),
    CONSTRAINT [FK_VeteranUserMaster_ServiceBranchMaster] FOREIGN KEY ([ServiceBranchID]) REFERENCES [dbo].[ServiceBranchMaster] ([ServiceBranchID]),
    CONSTRAINT [FK_VeteranUserMaster_VeteranServiceMaster] FOREIGN KEY ([VeteranServiceMasterID]) REFERENCES [dbo].[VeteranServiceMaster] ([VeteranServiceMasterID])
);


GO

CREATE FULLTEXT INDEX ON [dbo].[VeteranUserMaster]
    ([FirstName] LANGUAGE 1033, [MiddleName] LANGUAGE 1033, [LastName] LANGUAGE 1033, [OtherEmail] LANGUAGE 1033, [CellPhone] LANGUAGE 1033)
    KEY INDEX [PK_VeteranUserMaster]
    ON [VeteranUserMasterCatalog];


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-yes,2-no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserMaster', @level2type = N'COLUMN', @level2name = N'ConvictedID';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'In SourcePros, UserID is same become a VeteranUserID because we can not create user in user master in sourcepros when we migrate veteran''s records, whereas we create user in usermaster in veteran db. ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserMaster', @level2type = N'COLUMN', @level2name = N'UserID';


GO

