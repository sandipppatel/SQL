CREATE TABLE [dbo].[QBTimesheetWorkedHours] (
    [QBTimesheetWorkedHoursID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [QBTimesheetID]            INT              NOT NULL,
    [QBTDated]                 DATE             NOT NULL,
    [QBTHoursWorked]           NUMERIC (5, 2)   NOT NULL,
    [QBTPayRollTypeID]         INT              NULL,
    [QBTNotes]                 VARCHAR (500)    NULL,
    [QBTIsBillable]            BIT              CONSTRAINT [DF_QBTimesheetWorkedHours_QBTIsBillable] DEFAULT ((0)) NOT NULL,
    [IsDeleted]                BIT              CONSTRAINT [DF_QBTimesheetWorkedHours_IsDeleted] DEFAULT ((0)) NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_QBTimesheetWorkedHours_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ApprovedDate]             DATE             NULL,
    [FinanceTimeSheetStatusID] INT              NULL,
    [DeletedDate]              DATETIME         NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    [SNo]                      INT              NULL,
    CONSTRAINT [PK_QBTimesheetWorkedHours] PRIMARY KEY CLUSTERED ([QBTimesheetWorkedHoursID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_QBTimesheetWorkedHours_QBTimesheet] FOREIGN KEY ([QBTimesheetID]) REFERENCES [dbo].[QBTimesheet] ([QBTimesheetID]),
    CONSTRAINT [FK_QBTimesheetWorkedHours_QBTPayRollTypeMaster] FOREIGN KEY ([QBTPayRollTypeID]) REFERENCES [dbo].[QBTPayRollTypeMaster] ([QBTPayRollTypeID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_QBTimesheetID]
    ON [dbo].[QBTimesheetWorkedHours]([QBTimesheetID] ASC)
    INCLUDE([QBTDated]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_QBTimesheetID_IsDeleted]
    ON [dbo].[QBTimesheetWorkedHours]([QBTimesheetID] ASC, [IsDeleted] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

