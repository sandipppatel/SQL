CREATE PROCEDURE [usp_RequirementUnprioritized] 
/*
	Author: Nehal & Haresh & Nikita
	Created On : 29-08-2015
	Decription : Update the Requirement as non priority...
	Parameters : ---Exec usp_RequirementUnprioritized  156425
*/
@RequirementID INT
AS
BEGIN
  BEGIN TRY

    SET NOCOUNT ON
    UPDATE RequirementPriorityStartDate
    SET PriorityDateTo = GETDATE(),
        IsPriority = 0
    WHERE RequirementID = @RequirementID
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

