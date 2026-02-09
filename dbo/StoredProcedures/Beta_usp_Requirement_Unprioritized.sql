

CREATE PROCEDURE [Beta_usp_Requirement_Unprioritized] 
/*
	Author: Haresh Kyada
	Created On : 29-10-2017
	Decription : Update the Requirement as non priority...
	Parameters : ---Exec usp_Requirement_Unprioritized  156425
*/
@RequirementID INT
,@CompanyID TINYINT=0
AS
BEGIN
  BEGIN TRY

    SET NOCOUNT ON
		UPDATE RequirementPriorityStartDate
			SET PriorityDateTo = GETDATE(),
				IsPriority = 0
			WHERE RequirementID = @RequirementID AND CompanyID=@CompanyID
			AND PriorityDateTo IS NULL
		SELECT 1 AS SUCCESS
    SET NOCOUNT OFF
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
	SELECT 0 AS SUCCESS
  END CATCH;
END

GO

