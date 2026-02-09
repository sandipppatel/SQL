CREATE PROCEDURE [GETREQUIREMENT] @ID NUMERIC AS
   SELECT
	[RequirementJobDescription], [RequirementID]
	
	FROM [SOURCEPROS].[dbo].[RequirementMaster]
    WHERE [RequirementMaster].[RequirementID] = @ID

GO

