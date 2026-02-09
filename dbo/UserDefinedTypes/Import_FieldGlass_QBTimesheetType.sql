CREATE TYPE [dbo].[Import_FieldGlass_QBTimesheetType] AS TABLE (
    [ID]              INT           NULL,
    [QBRegularHours]  VARCHAR (6)   NULL,
    [QBOTHours]       VARCHAR (6)   NULL,
    [QBDTHours]       VARCHAR (6)   NULL,
    [QBSRHours]       VARCHAR (6)   NULL,
    [QBSOTHours]      VARCHAR (6)   NULL,
    [QBSDTHours]      VARCHAR (6)   NULL,
    [QBMPHours]       VARCHAR (6)   NULL,
    [QBRPHours]       VARCHAR (6)   NULL,
    [QBTNotes]        VARCHAR (500) NULL,
    [QBTIsBillable]   BIT           NULL,
    [QBTWeekNo]       INT           NULL,
    [EmployeeName]    VARCHAR (100) NULL,
    [QBTDate]         DATE          NOT NULL,
    [IsChecked]       BIT           NOT NULL,
    [ApprovedDate]    DATE          NULL,
    [TimesheetStatus] VARCHAR (150) NULL);


GO

