CREATE VIEW [dbo].[vw_RequirementShiftPreferencesWithTimings] AS
SELECT 
    RM.RequirementID,
    ROW_NUMBER() OVER (PARTITION BY RM.RequirementID ORDER BY RST.RequirementShiftTimingFrom, 
	RST.RequirementShiftTimingTo) AS ShiftPreference,
    COUNT(*) OVER (PARTITION BY RM.RequirementID) AS TotalCount,
    RST.RequirementShiftTimingFrom,
    RST.RequirementShiftTimingTo
FROM 
    RequirementMaster RM WITH (NOLOCK)
INNER JOIN 
    RequirementShiftTimings RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
WHERE 
    RST.RequirementShiftTimingFrom IS NOT NULL 
    AND RST.RequirementShiftTimingTo IS NOT NULL
    AND RST.RequirementShiftTimingFrom <> '' 
    AND RST.RequirementShiftTimingTo <> '';

GO

