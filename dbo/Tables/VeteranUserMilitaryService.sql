CREATE TABLE [dbo].[VeteranUserMilitaryService] (
    [VeteranUserMilitaryServiceID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MilitaryInstallation]             VARCHAR (150)    NULL,
    [VeteranUserMilitaryServiceTypeID] INT              NULL,
    [ServiceToDisabilitiesID]          INT              NULL,
    [BarriersToEmployment]             VARCHAR (250)    NULL,
    [CreatedBy]                        INT              NULL,
    [CreatedDate]                      DATETIME         CONSTRAINT [DF_VeteranUserMilitaryService_CreatedDate] DEFAULT (getdate()) NULL,
    [EASAndETS]                        VARCHAR (150)    NULL,
    [UserID]                           INT              NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserMilitaryService] PRIMARY KEY CLUSTERED ([VeteranUserMilitaryServiceID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserMilitaryService_VeteranUserMilitaryServiceTypeMaster] FOREIGN KEY ([VeteranUserMilitaryServiceTypeID]) REFERENCES [dbo].[VeteranUserMilitaryServiceTypeMaster] ([VeteranUserMilitaryServiceTypeID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1- yes ,2 - no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserMilitaryService', @level2type = N'COLUMN', @level2name = N'ServiceToDisabilitiesID';


GO

