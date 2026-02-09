CREATE TYPE [dbo].[TT_SC_RequirementShiftTimingsType] AS TABLE (
    [ID]                         INT            NULL,
    [RequirementShiftTimingID]   INT            NULL,
    [RequirementShiftTimingFrom] VARCHAR (8)    NULL,
    [RequirementShiftTimingTo]   VARCHAR (8)    NULL,
    [RequirementHoursPerWeek]    NUMERIC (8, 2) NULL,
    [TimeZoneID]                 INT            NULL);


GO

