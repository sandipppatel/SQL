CREATE TYPE [dbo].[Beta_RequirementShiftTimingsType] AS TABLE (
    [RequirementShiftTimingID]   INT            NULL,
    [RequirementShiftTimingFrom] VARCHAR (8)    NULL,
    [RequirementShiftTimingTo]   VARCHAR (8)    NULL,
    [RequirementHoursPerWeek]    NUMERIC (8, 2) NULL,
    [TimeZoneCode]               INT            NULL);


GO

