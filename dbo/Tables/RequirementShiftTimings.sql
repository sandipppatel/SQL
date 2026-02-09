CREATE TABLE [dbo].[RequirementShiftTimings] (
    [RequirementShiftTimingID]         INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementShiftTimingFrom]       VARCHAR (8)      CONSTRAINT [DF_RequirementShiftTimings_RequirementShiftTimingFrom] DEFAULT ((9)) NOT NULL,
    [RequirementShiftTimingTo]         VARCHAR (8)      CONSTRAINT [DF_RequirementShiftTimings_RequirementShiftTimingTo] DEFAULT ((17)) NOT NULL,
    [RequirementHoursPerWeek]          NUMERIC (8, 2)   CONSTRAINT [DF_RequirementShiftTimings_RequirementHoursPerWeek] DEFAULT ((40)) NOT NULL,
    [RequirementID]                    INT              NOT NULL,
    [CompanyID]                        TINYINT          CONSTRAINT [DF_RequirementShiftTimings_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [RequirementSecondShiftTimingFrom] VARCHAR (8)      NULL,
    [RequirementSecondShiftTimingTo]   VARCHAR (8)      NULL,
    [RequirementThirdShiftTimingFrom]  VARCHAR (8)      NULL,
    [RequirementThirdShiftTimingTo]    VARCHAR (8)      NULL,
    [FirstTimeZoneId]                  INT              NULL,
    [SecondTimeZoneId]                 INT              NULL,
    [ThirdTimeZoneId]                  INT              NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementShiftTimings] PRIMARY KEY CLUSTERED ([RequirementShiftTimingID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementShiftTimings_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementShiftTimings_RequirementID]
    ON [dbo].[RequirementShiftTimings]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

