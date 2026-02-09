CREATE PROCEDURE [Usp_Requirement_GetKeywords_Details] 
/*

Author		 :	Haresh
Created ON.	 :	10-Dec-2015
Description	 :	Get Requirement Keywords Details
Parameter		 :	exec [Usp_Requirement_GetKeywords_Details]
				@RequirementID = 31877 
				
Commented By	 :	Sandip Patel 
Dated & Reason	 :	22-05-2017, Fetch only distinct string record and duplicate record inserted lastly in RequirementSearchString,

*/
@RequirementID int = NULL

AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		  SELECT RequirementSearchStringID,
				SearchString,
				RS.UserID,
				um.DisplayUserName,
				CreatedDate=CONVERT(VARCHAR(15),RS.CreatedDate,101)
		  FROM RequirementSearchString RS WITH(NOLOCK)
			INNER JOIN UserMaster UM WITH(NOLOCK)
				ON UM.UserID= RS.UserID
		  WHERE RequirementSearchStringID IN
		  (
			 SELECT MIN(RequirementSearchStringID)
			 FROM RequirementSearchString
			 WHERE RequirementID = @RequirementID
			 GROUP BY SearchString
		  );
 
    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

