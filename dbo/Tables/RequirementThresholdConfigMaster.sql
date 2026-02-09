CREATE TABLE [dbo].[RequirementThresholdConfigMaster] (
    [RequirementThresholdConfigMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [CountryID]                          INT              NOT NULL,
    [ThresholdValue]                     NUMERIC (18, 2)  NOT NULL,
    [EffectiveDate]                      DATETIME         NULL,
    [IsActive]                           BIT              CONSTRAINT [DF_RequirementThresholdConfigMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CompanyID]                          INT              NOT NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementThresholdConfigMaster] PRIMARY KEY CLUSTERED ([RequirementThresholdConfigMasterID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementThresholdConfigMaster_CountryMaster] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID])
);


GO

