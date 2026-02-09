

CREATE PROCEDURE [Beta_usp_Get_RequirementPriority] 
/*
	Author: Haresh 
	Created On : 29-08-2015
	Decription : Get Requirement as non priority...
	Parameters : ---Exec Usp_Get_RequirementPriority  1
*/
@RequirementID INT
AS
BEGIN
  BEGIN TRY
		SELECT  PriorityID
				,PriorityDateFrom
				,PriorityDateTo
				,Comments
				,RequirementID
				,IsPriority FROM RequirementPriorityStartDate WITH(NOLOCK)    
			WHERE RequirementID = @RequirementID AND IsPriority=1

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling

  END CATCH;
END

GO

