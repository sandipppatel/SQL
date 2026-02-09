CREATE TYPE [dbo].[Submit_Imported_QBTimesheetType] AS TABLE (
    [QBHours]                  VARCHAR (6)   NULL,
    [QBTPayRollTypeID]         INT           NULL,
    [QBTNotes]                 VARCHAR (500) NULL,
    [QBTIsBillable]            BIT           NULL,
    [QBTWeekNo]                INT           NULL,
    [EmployeeName]             VARCHAR (100) NULL,
    [QBTDate]                  DATE          NOT NULL,
    [IsChecked]                BIT           NOT NULL,
    [Status]                   TINYINT       NOT NULL,
    [QBTimesheetID]            INT           NULL,
    [DBHours]                  VARCHAR (6)   NULL,
    [EmploymentMasterID]       INT           NULL,
    [CandidateID]              INT           NULL,
    [ApprovedDate]             DATE          NULL,
    [FinanceTimeSheetStatusID] INT           NULL);


GO

