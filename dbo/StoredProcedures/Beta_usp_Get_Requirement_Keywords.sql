
CREATE PROCEDURE [Beta_usp_Get_Requirement_Keywords] 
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
				RequirementID,
				SearchString,
				RS.UserID,
				um.DisplayUserName,
				RS.IsKeywordChecked
				,CreatedDate=CONVERT(VARCHAR(15),RS.CreatedDate,101)
		  FROM RequirementSearchString RS WITH(NOLOCK)
			INNER JOIN UserMaster UM WITH(NOLOCK)
				ON UM.UserID= RS.UserID
		  WHERE RequirementSearchStringID IN
		  (
			 SELECT MIN(RequirementSearchStringID)
			 FROM RequirementSearchString
			 WHERE RequirementID = @RequirementID
			 GROUP BY SearchString
		  )
		  ORDER BY RS.CreatedDate DESC;
 
    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

