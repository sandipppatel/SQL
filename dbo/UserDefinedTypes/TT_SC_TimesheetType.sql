CREATE TYPE [dbo].[TT_SC_TimesheetType] AS TABLE (
    [ID]            INT            NULL,
    [Hours]         NUMERIC (5, 2) NULL,
    [PayRollTypeID] INT            NULL,
    [Notes]         VARCHAR (500)  NULL,
    [IsBillable]    BIT            NULL,
    [Sno]           INT            NULL);


GO

