CREATE   PROCEDURE [dbo].[GetTopJobRequirementDescriptions]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (10)
        [RequirementID],
        [RequirementJobDescription]
    FROM [TalentArbor].[dbo].[NexiRequirementCopy]
    WHERE [IsDeleted] = 0
    ORDER BY [CreatedDate] DESC;
END

GO

