CREATE TABLE [dbo].[RequirementThresholdConfigLog] (
    [RequirementThresholdConfigLogID]    INT              IDENTITY (1, 1) NOT NULL,
    [RequirementThresholdConfigMasterID] INT              NOT NULL,
    [ThresholdValue]                     NUMERIC (18, 2)  NULL,
    [EffectiveDate]                      DATETIME         NULL,
    [ModifiedBy]                         INT              NOT NULL,
    [ModifiedDate]                       DATETIME         NOT NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementThresholdConfigLog] PRIMARY KEY CLUSTERED ([RequirementThresholdConfigLogID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementThresholdConfigLog_RequirementThresholdConfigMaster] FOREIGN KEY ([RequirementThresholdConfigMasterID]) REFERENCES [dbo].[RequirementThresholdConfigMaster] ([RequirementThresholdConfigMasterID])
);


GO

