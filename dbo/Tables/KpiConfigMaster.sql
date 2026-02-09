CREATE TABLE [dbo].[KpiConfigMaster] (
    [KpiConfigID]    INT              IDENTITY (1, 1) NOT NULL,
    [KpiLableID]     TINYINT          NOT NULL,
    [PeriodTypeID]   TINYINT          NOT NULL,
    [CalculateType]  BIT              NOT NULL,
    [CalculationVal] NUMERIC (12, 2)  NOT NULL,
    [AccountManager] INT              NOT NULL,
    [Year]           INT              NOT NULL,
    [CreatedBy]      INT              NOT NULL,
    [CreatedDate]    DATETIME         CONSTRAINT [DF_KpiConfigMaster_CreatedDate] DEFAULT (getdate()) NULL,
    [ModifiedBy]     INT              NULL,
    [ModifiedDate]   DATETIME         NULL,
    [MonthlyValue]   NUMERIC (12, 2)  NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_KpiConfigMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [KPIReportType]  TINYINT          DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_KpiConfigMaster] PRIMARY KEY CLUSTERED ([KpiConfigID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_KpiConfigMaster_KpiLableMaster] FOREIGN KEY ([KpiLableID]) REFERENCES [dbo].[KpiLableMaster] ([KpiLableID]),
    CONSTRAINT [FK_KpiConfigMaster_PeriodTypeMaster] FOREIGN KEY ([PeriodTypeID]) REFERENCES [dbo].[PeriodTypeMaster] ([PeriodTypeID]),
    CONSTRAINT [FK_KpiConfigMaster_UserMaster] FOREIGN KEY ([AccountManager]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

